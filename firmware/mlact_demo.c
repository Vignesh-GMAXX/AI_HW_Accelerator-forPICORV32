#include "firmware.h"

extern int32_t ml_relu(int32_t x);
extern int32_t ml_lrelu(int32_t x);
extern int32_t ml_sigm_approx(int32_t x);
extern int32_t ml_tanh_approx(int32_t x);

static int32_t relu_ref(int32_t x)
{
	return x > 0 ? x : 0;
}

static int32_t lrelu_ref(int32_t x)
{
	return x > 0 ? x : (x >> 3);
}

static int32_t sigm_ref(int32_t x)
{
	const int32_t q16_zero = 0;
	const int32_t q16_half = 32768;
	const int32_t q16_one = 65536;
	const int32_t q16_four = 262144;
	const int32_t q16_neg_four = -262144;

	if (x <= q16_neg_four)
		return q16_zero;
	if (x >= q16_four)
		return q16_one;
	return q16_half + (x >> 3);
}

static int32_t tanh_ref(int32_t x)
{
	const int32_t q16_one = 65536;
	const int32_t q16_neg_one = -65536;
	const int32_t q16_two = 131072;
	const int32_t q16_neg_two = -131072;

	if (x <= q16_neg_two)
		return q16_neg_one;
	if (x >= q16_two)
		return q16_one;
	return x >> 1;
}

static uint32_t xorshift32(void)
{
	static uint32_t x = 0x1f123bb5u;
	x ^= x << 13;
	x ^= x >> 17;
	x ^= x << 5;
	return x;
}

static void print_q16(int32_t x)
{
	uint32_t mag;

	if (x < 0) {
		print_chr('-');
		mag = (uint32_t)(-(int64_t)x);
	} else {
		mag = (uint32_t)x;
	}
	print_dec(mag >> 16);
	print_chr('.');
	print_dec((uint32_t)(((uint64_t)(mag & 0xffffu) * 10000u) >> 16));
}

static int check_one(const char *name, int32_t in,
			 int32_t hw, int32_t sw)
{
	if (hw == sw)
		return 0;

	print_str("Mismatch in ");
	print_str(name);
	print_str(" in=");
	print_q16(in);
	print_str(" hw=0x");
	print_hex((uint32_t)hw, 8);
	print_str(" sw=0x");
	print_hex((uint32_t)sw, 8);
	print_str("\n");
	return 1;
}

int mlact_demo(void)
{
	const int32_t directed[] = {
		0,
		1,
		-1,
		32768,
		-32768,
		65536,
		-65536,
		131072,
		-131072,
		262144,
		-262144,
		0x7fffffff,
		(int32_t)0x80000000u
	};
	int fails = 0;

	print_str("ML activation PCPI demo (Q16.16)\n");

	for (unsigned i = 0; i < sizeof(directed) / sizeof(directed[0]); i++) {
		int32_t x = directed[i];
		fails += check_one("relu", x, ml_relu(x), relu_ref(x));
		fails += check_one("lrelu", x, ml_lrelu(x), lrelu_ref(x));
		fails += check_one("sigm", x, ml_sigm_approx(x), sigm_ref(x));
		fails += check_one("tanh", x, ml_tanh_approx(x), tanh_ref(x));
	}

	for (int i = 0; i < 200; i++) {
		int32_t x = (int32_t)xorshift32();
		fails += check_one("relu", x, ml_relu(x), relu_ref(x));
		fails += check_one("lrelu", x, ml_lrelu(x), lrelu_ref(x));
		fails += check_one("sigm", x, ml_sigm_approx(x), sigm_ref(x));
		fails += check_one("tanh", x, ml_tanh_approx(x), tanh_ref(x));
	}

	if (fails == 0)
		print_str("ML activation tests: PASS\n");
	else
		print_str("ML activation tests: FAIL\n");

	return fails == 0 ? 0 : 1;
}

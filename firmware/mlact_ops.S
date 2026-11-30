// Assembly wrappers for ML activation custom instructions.

#define regnum_a0 10

#define r_type_insn(_f7, _rs2, _rs1, _f3, _rd, _opc) \
.word (((_f7) << 25) | ((_rs2) << 20) | ((_rs1) << 15) | ((_f3) << 12) | ((_rd) << 7) | ((_opc) << 0))

#define mlact_insn(_f7) \
r_type_insn(_f7, 0, regnum_a0, 0, regnum_a0, 0x0b)

	.section .text
	.global ml_relu
	.global ml_lrelu
	.global ml_sigm_approx
	.global ml_tanh_approx

ml_relu:
	mlact_insn(0)
	ret

ml_lrelu:
	mlact_insn(1)
	ret

ml_sigm_approx:
	mlact_insn(2)
	ret

ml_tanh_approx:
	mlact_insn(3)
	ret

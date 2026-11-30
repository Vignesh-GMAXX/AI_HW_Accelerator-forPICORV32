# ML activation coprocessor for PicoRV32

An integer-only coprocessor that adds four neural-network activation functions to the [PicoRV32](https://github.com/YosysHQ/picorv32) RISC-V core as custom instructions, through the core's PCPI (Pico Co-Processor Interface). All arithmetic is Q16.16 fixed point. Built for HackRush '26 at IIT Gandhinagar.

Portfolio page with an interactive version of the same math: <https://vignesh-gmaxx.github.io/#pcpi>

## Instructions

All four are R-type instructions on the **custom-0** opcode (`0001011`) with `funct3 = 000`; `funct7` selects the function. `rs1` holds a Q16.16 input and `rd` receives the Q16.16 result.

| Function | `funct7` | Result | PCPI state path |
|---|:---:|---|---|
| ReLU | 0 | `x` if `x > 0`, else `0` | IDLE → DONE |
| Leaky ReLU | 1 | `x` if `x > 0`, else `x >>> 3` (α = 1/8) | IDLE → DONE |
| Sigmoid (approx.) | 2 | `0` for `x ≤ −2`, `1` for `x ≥ 2`, else `clamp(0.5 + x/4 − x³/64, 0, 1)` | IDLE → SQUARE → CUBE → DONE |
| Tanh (approx.) | 3 | `−1` for `x ≤ −2`, `1` for `x ≥ 2`, else `clamp(x − x/8 − x³/8, −1, 1)` | IDLE → SQUARE → CUBE → DONE |

For example, `0x0000810B` is ReLU with `rs1 = x1`, `rd = x2`, and `0x0600810B` is tanh on the same registers.

Sigmoid and tanh need `x³`, which the unit builds from two 32 × 32 → 64-bit multiplies (square, then cube), rescaling to Q16.16 with arithmetic right shifts. That costs two extra states over ReLU. The cubic approximations are clamped at |x| = 2, so sigmoid steps from 0.875 to 1 at x = 2.

## Files

| Path | What it is |
|---|---|
| `pcpi_ml_activations.v` | The coprocessor |
| `picorv32.v` | Unmodified PicoRV32 core (ISC licence, see `COPYING`) |
| `pcpi_ml_activations_tb.v` | Unit testbench for the coprocessor alone |
| `testbench_all_acts.v` | PicoRV32 plus the coprocessor, running firmware that applies all four functions to 30 inputs and stores 120 results |
| `generate_pcpi_firmware.py`, `create_testbench_all.py`, `create_testbench_clean.py` | Encode the test firmware (LUI/ADDI operand loads, custom-0 instructions, SW stores) and build the integrated testbench from `mem_formatted.txt` / `mem_clean.txt` |
| `firmware/` | C demo and assembly wrappers (`ml_relu`, `ml_lrelu`, `ml_sigm_approx`, `ml_tanh_approx`) for the upstream PicoRV32 firmware flow |
| `upstream-integration.patch` | Changes to upstream PicoRV32's `Makefile`, `firmware/firmware.h` and `testbench.v` that build and run that firmware |
| `results/verified_results.md` | All 120 stored results, each checked against a bit-exact model |
| `results/sim_all_acts.log` | Log of the integrated simulation |
| `results/firmware_all_activations.txt`, `results/instructions_all.txt` | Generated instruction listings |

## Run it

You need [Icarus Verilog](https://steveicarus.github.io/iverilog/).

```bash
# Coprocessor on its own
iverilog -o unit.vvp pcpi_ml_activations_tb.v pcpi_ml_activations.v
vvp unit.vvp            # ends with: Test summary: PASS=124 FAIL=0

# PicoRV32 executing the custom instructions
iverilog -o all.vvp testbench_all_acts.v
vvp all.vvp             # stores 120 results at 0x000-0x1DC, then idles in a loop
```

## Results

- **Unit testbench:** 124 of 124 checks pass.
- **Integrated run:** all 120 results stored by PicoRV32 (4 functions × 30 inputs, including 0, ±1 LSB, ±1.0, ±8.0, values near `INT32_MAX` and `INT32_MIN`, and mid-range values) match a bit-exact software model of the Verilog. See [`results/verified_results.md`](results/verified_results.md).

Results are laid out as ReLU at indices 0–29 (`0x000`–`0x074`), leaky ReLU 30–59 (`0x078`–`0x0EC`), sigmoid 60–89 (`0x0F0`–`0x164`) and tanh 90–119 (`0x168`–`0x1DC`).

## Credits

PicoRV32 is by Claire Xenia Wolf and YosysHQ, released under the ISC licence reproduced in `COPYING`. The coprocessor, testbenches, scripts and firmware in this repository were written for HackRush '26.

# rtl-foundations

![simulate](https://github.com/Arnav2007-ctrl/rtl-foundations/actions/workflows/ci.yml/badge.svg)

Verilog building blocks rebuilt from my digital systems course (TMU COE328), each with a self-checking testbench that runs automatically on every push. Part of a 14-day sprint learning design verification from scratch.

| Block | What it does | Verification | Status |
| --- | --- | --- | --- |
| [`rtl/asu.v`](rtl/asu.v) | 4-bit adder/subtractor with carry out and signed overflow (COE328 Lab 3) | Exhaustive: all 512 input combinations checked against a reference model | 512/512 passing |

## 4-bit adder/subtractor

One adder does both operations. When `sub = 1`, four XOR gates invert `y` and `sub` also feeds the carry-in, so the adder computes `x + ~y + 1 = x - y` (two's complement). Signed overflow is flagged when both adder inputs have the same sign and the result's sign differs.

**How it's tested:** [`tb/tb_asu.v`](tb/tb_asu.v) drives every combination of `x`, `y` and `sub` (16 x 16 x 2 = 512 cases), computes the expected sum, carry and overflow independently, and prints any mismatch with its inputs.

**Bug found during development:** the first version checked overflow using the sign of `y` instead of the adder's actual input (`y` after the XOR gates). Addition passed, but 128 subtraction cases failed. The mismatch log showed every failure had `sub = 1`, which pointed to the signal that only changes during subtraction.

## Run it

```
make            # compile and simulate: prints RESULT: PASS or FAIL
make waves      # open the waveform in GTKWave
```

Tools: Icarus Verilog 12, GTKWave, Ubuntu 26.04 (VirtualBox VM), GitHub Actions.

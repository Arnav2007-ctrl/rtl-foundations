# rtl-foundations

![simulate](https://github.com/Arnav2007-ctrl/rtl-foundations/actions/workflows/ci.yml/badge.svg)

Verilog building blocks rebuilt from my digital systems course (TMU COE328), each with a self-checking testbench that runs automatically on every push. Part of a 14-day sprint learning design verification from scratch.

| Block | What it does | Verification | Status |
| --- | --- | --- | --- |
| [`rtl/asu.v`](rtl/asu.v) | 4-bit adder/subtractor with carry out and signed overflow (COE328 Lab 3) | Exhaustive: all 512 input combinations checked against a reference model | 512/512 passing |
| [`rtl/johnson.v`](rtl/johnson.v) | 3-bit Johnson counter with enable and async reset (COE328 Lab 4) | 60 clock cycles with enable toggling and a mid-run reset | 61/61 passing |
| [`rtl/counter4.v`](rtl/counter4.v) | 4-bit counter with enable, parallel load and terminal count (COE328 Fig. 7.25) | 300 cycles of random enable/load/data plus resets | 302/302 passing |
| [`rtl/fsm_id.v`](rtl/fsm_id.v) | 9-state Moore FSM with illegal-state recovery (COE328 Lab 5, FSM #4) | 200 random cycles against a table-based reference model, plus a forced illegal state | 202/202 passing |
| [`rtl/fifo.v`](rtl/fifo.v) | Synchronous 8x8 FIFO with full/empty protection | 2000 cycles of biased random push/pop against a queue model; catches 3 injected bugs | 2000/2000 passing |
| [`rtl/uart_tx.v`](rtl/uart_tx.v) | UART transmitter, 8N1, parameterised baud rate | 200 random bytes checked mid-bit against an expected frame, with requests while busy; catches 3 injected bugs | 2200/2200 passing |

## 4-bit adder/subtractor

One adder does both operations. When `sub = 1`, four XOR gates invert `y` and `sub` also feeds the carry-in, so the adder computes `x + ~y + 1 = x - y` (two's complement). Signed overflow is flagged when both adder inputs have the same sign and the result's sign differs.

**How it's tested:** [`tb/tb_asu.v`](tb/tb_asu.v) drives every combination of `x`, `y` and `sub` (16 x 16 x 2 = 512 cases), computes the expected sum, carry and overflow independently, and prints any mismatch with its inputs.

**Bug found during development:** the first version checked overflow using the sign of `y` instead of the adder's actual input (`y` after the XOR gates). Addition passed, but 128 subtraction cases failed. The mismatch log showed every failure had `sub = 1`, which pointed to the signal that only changes during subtraction.

## Run it

```
make TOP=asu         # compile and simulate one block: prints RESULT: PASS or FAIL
make waves TOP=asu   # open its waveform in GTKWave
make test            # run every finished block (what CI runs)
```

Tools: Icarus Verilog 12, GTKWave, Ubuntu 26.04 (VirtualBox VM), GitHub Actions.

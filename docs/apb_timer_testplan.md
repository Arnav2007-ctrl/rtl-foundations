# Test plan: APB timer

**Design under test:** `rtl/apb_timer.v`, a countdown timer with four registers on an APB bus.

**Approach:** random reads and writes, checked every clock against a reference model in the scoreboard.

## What to check

| # | Feature | What could go wrong | How it's tested | How it's checked |
| --- | --- | --- | --- | --- |
| 1 | LOAD write and read | The value isn't stored, or reads back wrong | Random writes and reads of LOAD | `prdata` against the model |
| 2 | Errors | No error for a bad address | 10% of transfers use address `0x40` | `pslverr` against the model |
| 3 | CTRL | `en` and `irq_en` swapped or not stored | Random writes and reads of CTRL | `prdata` and `irq` against the model |
| 4 | COUNT | Reads back wrong; a write changes it or gives no error | Random writes and reads of COUNT | `prdata` and `pslverr` against the model |
| 5 | Reaching zero | `timeout` not set, or at the wrong time; restarts from the wrong value | Small LOAD values, so it reaches zero often | `prdata` and `irq` against the model |
| 6 | Clearing STATUS | Writing 1 doesn't clear it; writing 0 clears it by mistake | Random writes to STATUS with bit 0 as 0 and 1 | `prdata` and `irq` against the model |
| 7 | Interrupt | `irq` high when muted or with no timeout; low when it should be high | Random writes to CTRL while the timer runs | `irq` against the model, every clock |
| 8 | Zero and clear on the same clock | The clear wins, so the new timeout is lost | Frequent STATUS writes while it runs | `prdata` and `irq` against the model |

## What must be reached (coverage)

- [ ] Every register read and written
- [ ] Timer reached zero at least 20 times
- [ ] A clear of STATUS landed on the same clock as reaching zero
- [ ] A timeout happened while the interrupt was muted

## Done when

- 2,000 random transfers run with 0 errors
- Every coverage item above is reached
- 5 planted bugs are all caught

# Test plan: APB timer

**Design under test:** `rtl/apb_timer.v`, a countdown timer with four registers on an APB bus.

**Approach:** random reads and writes, checked every clock against a reference model in the scoreboard.

## What to check

| # | Feature | What could go wrong | How it's tested | How it's checked |
| --- | --- | --- | --- | --- |
| 1 | LOAD write and read | The value isn't stored, or reads back wrong | Random writes and reads of LOAD | `prdata` against the model |
| 2 | Errors | No error for a bad address | 10% of transfers use address `0x40` | `pslverr` against the model |
| 3 | CTRL | | | |
| 4 | COUNT | | | |
| 5 | Reaching zero | | | |
| 6 | Clearing STATUS | | | |
| 7 | Interrupt | | | |
| 8 | Two things on the same clock | | | |

## What must be reached (coverage)

- [ ] Every register read and written
- [ ]
- [ ]
- [ ]

## Done when

- 2,000 random transfers run with 0 errors
- Every coverage item above is reached
- 5 planted bugs are all caught

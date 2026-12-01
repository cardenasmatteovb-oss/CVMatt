# Mistakes Log

| Date | What happened / error message | Why | Fix | How to avoid next time |
|------|-------------------------------|-----|-----|------------------------|
| | | | | |
| 2026-11-26 | E0 written without self-hold / init bit, used E15 | Copied template row count; forgot latch structure | `E0 = [(E10*D0.9)+FirstScan+E0]*/E1` | Every step = activation + self-hold (+Eₙ) − next step. Initial step also needs first-scan bit |
| 2026-12-01 | (Claude) Loop `< D10 D15` read as going to E7 | Return line on the right goes up to above step 3 | E3 gets 2 activations, E8 deactivated by E3 or E9 | Always follow return arrows to their arrival point before writing equations |

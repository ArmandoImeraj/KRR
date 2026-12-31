# Assignment 1: Prolog and ASP

Run all commands from inside the `assignment-1` folder.

| Problem | File | How to run |
|---|---|---|
| 1 | [logic.pl](logic.pl) | `swipl logic.pl`, then `?- model(imp(p,q), A).` |
| 2 | [robot.pl](robot.pl) | `swipl robot.pl`, then `?- plan(P).` |
| 3a | [diagnosis.lp](diagnosis.lp) | `python -m clingo diagnosis.lp instances/diag1.lp --opt-mode=ignore 0` (440 answer sets) |
| 3b | [diagnosis.lp](diagnosis.lp) | `python -m clingo diagnosis.lp instances/diag2.lp --opt-mode=optN 0` (2 optimal, cost 5) |

`--opt-mode=ignore 0` ignores `#minimize` and prints all solutions, while `--opt-mode=optN 0` prints all optimal ones.

If clingo is installed as a standalone program, use `clingo` instead of `python -m clingo`.

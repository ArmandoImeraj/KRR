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

## Problem statements

Translated from the original Greek assignment.

- [Problem 1: Propositional logic in Prolog (20%)](#problem-1-propositional-logic-in-prolog-20)
- [Problem 2: Search in Prolog (30%)](#problem-2-search-in-prolog-30)
- [Problem 3: Fault diagnosis in ASP (25%)](#problem-3-fault-diagnosis-in-asp-25)

### Problem 1: Propositional logic in Prolog (20%)

Formulas of propositional logic are represented as Prolog terms:

| Formula | Term |
|---|---|
| propositional variable | an atom, e.g. `p`, `q`, `rain` |
| ¬F | `neg(F)` |
| F ∧ G, F ∨ G | `and(F,G)`, `or(F,G)` |
| F → G, F ↔ G | `imp(F,G)`, `iff(F,G)` |

The built-in predicate `atom(X)` is true if `X` is an atom: `atom(p)` is true, while `atom(neg(p))` is not.

The truth values are `1` and `0`. An *assignment* is the list of the variables that are true; all others are false. For example, `[p]` makes p true and q false. The following clauses enumerate all assignments over a list of variables:

```prolog
assign([], []).
assign([P|Ps], [P|A]) :- assign(Ps, A).
assign([_|Ps], A) :- assign(Ps, A).
```

**(a)** Write `vars(F, Vs)`: `Vs` is the list of the variables of `F`, without duplicates and in any order.

```prolog
?- vars(and(p, or(q, neg(p))), Vs).
Vs = [p, q].
```

**(b)** Write `eval(F, A, V)`: `F` has value `V` under assignment `A`.

```prolog
?- eval(imp(p, q), [p], V).
V = 0.
```

**(c)** Using the above, write:

- `model(F, A)`: `A` is a model of `F`; backtracking returns all models.
- `countermodel(KB, F, A)`: `A` satisfies all formulas in the list `KB` but not `F`.
- `entails(KB, F)`: true if the list `KB` logically entails `F`.

```prolog
?- model(imp(p, q), A).
A = [p, q] ;
A = [q] ;
A = [] ;
false.
?- countermodel([imp(p, q)], p, A).
A = [q] .
?- entails([p, imp(p, q)], q).
true.
```

### Problem 2: Search in Prolog (30%)

A robot transports biological samples between the rooms of a research centre. Its world is described by the following facts:

| Fact | Meaning |
|---|---|
| `room(R)` | `R` is a room |
| `corridor(R1,R2)` | a corridor connects `R1` and `R2` (in both directions) |
| `start(S)` | the initial state (see below) |
| `target(X,R)` | sample `X` must end up in room `R` |
| `incompatible(X,Y)` | `X` and `Y` are never carried together |
| `conflict(X,Y)` | `X` and `Y` are never left in the same room without the robot |

The robot carries at most two samples. Samples being carried are not in any room. At each step the robot performs one of these actions:

- `go(R)`: moves to the adjacent room `R`.
- `pick(X)`: picks up sample `X` from the room it is in.
- `drop(X)`: drops the carried sample `X` in the room it is in.

The goal is for every sample to be in its target room. The robot may end up anywhere.

A state is a term `st(R, L)`, where `R` is the robot's room and `L` is a list with one term `at(X,P)` for each sample `X`. `P` is a room or the atom `robot`.

One instance is:

```prolog
room(lobby). room(lab_a). room(lab_b). room(store). room(cold).

corridor(lobby, lab_a). corridor(lobby, lab_b).
corridor(lobby, store). corridor(store, cold).

target(acid, lab_a).   target(base, lab_b).
target(enzyme, cold).  target(culture, lab_b).

incompatible(acid, base).
conflict(acid, enzyme).
conflict(culture, enzyme).
```

together with the fact `start(S)`, where `S` is the initial state:

```prolog
st(lobby, [at(acid,store), at(base,store),
           at(enzyme,lab_a), at(culture,cold)])
```

Write `plan(P)`: `P` is a plan, that is, a list of actions leading from the initial state to the goal without violating any constraint. `plan/1` performs depth-first search with a list of visited states. For example:

```prolog
?- plan(P).
P = [go(store), pick(acid), go(lobby), go(lab_a), pick(enzyme),
     drop(acid), go(lobby), go(store), go(cold), pick(culture),
     drop(enzyme), go(store), pick(base), go(lobby), go(lab_b),
     drop(base), drop(culture)] .
```

Your program may return a different, much longer plan. It only needs to be correct.

### Problem 3: Fault diagnosis in ASP (25%)

A laboratory's samples are stored in freezers. Each freezer is fed by one or more power supplies and monitored by one or more temperature sensors. One morning, some sensors are sounding. The task is an ASP program that finds which components may have failed.

The system works as follows:

- **D1.** A component works unless it is faulty.
- **D2.** A working power supply provides power.
- **D3.** A freezer is cold if it works and at least one of its power supplies provides power. Otherwise it is hot.
- **D4.** A working sensor sounds if and only if its freezer is hot. A faulty sensor may or may not sound, regardless of the freezer.

The input consists of the following facts:

| Fact | Meaning |
|---|---|
| `power(P)` | `P` is a power supply |
| `freezer(F)` | `F` is a freezer |
| `sensor(S)` | `S` is a sensor |
| `feeds(P,F)` | `P` feeds `F` |
| `monitors(S,F)` | `S` monitors `F` |
| `alarm(S)` | `S` is sounding |
| `-alarm(S)` | `S` was read and is not sounding |
| `-ab(C)` | component `C` was tested and works |
| `cost(C,W)` | the cost if `C` is faulty |

For some sensors neither `alarm` nor `-alarm` is given, because they were not read. Clingo allows the symbol `-` in front of a predicate name. Treat `-alarm` and `-ab` as predicates distinct from `alarm` and `ab`, as if they were called, for example, `silent` and `tested`. A *diagnosis* is a set of faulty components `ab(C)` that, together with D1–D4, is consistent with all observations.

**(a)** Write `diagnosis.lp`, whose answer sets are exactly the diagnoses. The program shows only `ab/1`. The instance [diag1.lp](instances/diag1.lp) has 440 diagnoses.

**(b)** Extend `diagnosis.lp` to find the diagnoses with the minimum total cost. A component without a `cost` costs 1. The instance from (a) has one optimal diagnosis, with cost 3. The instance [diag2.lp](instances/diag2.lp) has two, with cost 5.

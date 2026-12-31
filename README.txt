Εργασία: Prolog και ASP

Οι εντολές εκτελούνται μέσα από τον φάκελο της εργασίας.

ΘΕΜΑ 1
    swipl logic.pl
    ?- model(imp(p, q), A).

ΘΕΜΑ 2
    swipl robot.pl
    ?- plan(P).

ΘΕΜΑ 3
α) clingo diagnosis.lp instances/diag1.lp --opt-mode=ignore 0
   440 διαγνώσεις
β) clingo diagnosis.lp instances/diag1.lp --opt-mode=optN 0
   1 βέλτιστη, κόστος 3
   clingo diagnosis.lp instances/diag2.lp --opt-mode=optN 0
   2 βέλτιστες, κόστος 5

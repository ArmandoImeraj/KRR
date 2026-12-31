% Θέμα 3
% Εκτέλεση (α), όλες οι λύσεις:     clingo diagnosis.lp instance.lp --opt-mode=ignore 0
% Εκτέλεση (β), βέλτιστες λύσεις:   clingo diagnosis.lp instance.lp --opt-mode=optN 0


% Εξαρτήματα
component(C) :- power(C).
component(C) :- freezer(C).
component(C) :- sensor(C).

% Κάθε εξάρτημα μπορεί να είναι χαλασμένο ή όχι.
{ ab(C) } :- component(C).

% Ένα εξάρτημα που ελέγχθηκε και λειτουργεί δεν είναι χαλασμένο.
:- -ab(C), ab(C).

% Δ1. Ένα εξάρτημα λειτουργεί, εκτός αν είναι χαλασμένο.
works(C) :- component(C), not ab(C).

% Δ2. Ένα τροφοδοτικό που λειτουργεί δίνει ρεύμα.
gives(P) :- power(P), works(P).

% Δ3. Κρύος αν λειτουργεί και κάποιο τροφοδοτικό του δίνει ρεύμα. Αλλιώς ζεστός.
cold(F) :- freezer(F), works(F), feeds(P,F), gives(P).
hot(F)  :- freezer(F), not cold(F).

% Δ4. Αισθητήρας που λειτουργεί χτυπάει αν και μόνο αν ο καταψύκτης είναι ζεστός.
% (Για χαλασμένο ή μη αναγνωσμένο αισθητήρα δεν ελέγχουμε τίποτα.)
:- alarm(S),  works(S), monitors(S,F), cold(F).
:- -alarm(S), works(S), monitors(S,F), hot(F).

#show ab/1.

% Διαγνώσεις με το ελάχιστο συνολικό κόστος

% Κόστος κάθε εξαρτήματος: το cost(C,W) αν δίνεται, αλλιώς 1.
has_cost(C) :- cost(C,_).
weight(C,W) :- cost(C,W).
weight(C,1) :- component(C), not has_cost(C).

% Ελαχιστοποίηση του συνολικού κόστους των χαλασμένων εξαρτημάτων.
#minimize { W,C : ab(C), weight(C,W) }.

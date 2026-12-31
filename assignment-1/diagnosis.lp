% Problem 3
% Run (a), all solutions:       clingo diagnosis.lp instance.lp --opt-mode=ignore 0
% Run (b), optimal solutions:   clingo diagnosis.lp instance.lp --opt-mode=optN 0


% Components
component(C) :- power(C).
component(C) :- freezer(C).
component(C) :- sensor(C).

% Each component may or may not be faulty.
{ ab(C) } :- component(C).

% A component that was tested and works is not faulty.
:- -ab(C), ab(C).

% D1. A component works unless it is faulty.
works(C) :- component(C), not ab(C).

% D2. A working power supply provides power.
gives(P) :- power(P), works(P).

% D3. A freezer is cold if it works and at least one of its supplies provides power. Otherwise it is hot.
cold(F) :- freezer(F), works(F), feeds(P,F), gives(P).
hot(F)  :- freezer(F), not cold(F).

% D4. A working sensor sounds if and only if its freezer is hot.
% (Nothing is checked for a faulty or unread sensor.)
:- alarm(S),  works(S), monitors(S,F), cold(F).
:- -alarm(S), works(S), monitors(S,F), hot(F).

#show ab/1.

% Diagnoses with the minimum total cost

% Cost of each component: cost(C,W) if given, otherwise 1.
has_cost(C) :- cost(C,_).
weight(C,W) :- cost(C,W).
weight(C,1) :- component(C), not has_cost(C).

% Minimize the total cost of the faulty components.
#minimize { W,C : ab(C), weight(C,W) }.

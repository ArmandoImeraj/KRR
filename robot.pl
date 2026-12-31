:- encoding(utf8).   % για τα ελληνικά σχόλια

% Θέμα 2

% Δεδομένα: δωμάτια, διάδρομοι, δείγματα, στόχοι, αρχική κατάσταση.
room(lobby). room(lab_a). room(lab_b). room(store). room(cold).
corridor(lobby, lab_a). corridor(lobby, lab_b).
corridor(lobby, store). corridor(store, cold).
target(acid, lab_a). target(base, lab_b).
target(enzyme, cold). target(culture, lab_b).
incompatible(acid, base).
conflict(acid, enzyme).
conflict(culture, enzyme).
start(st(lobby, [at(acid,store), at(base,store),
                 at(enzyme,lab_a), at(culture,cold)])).

% Helpers
% Ο διάδρομος ισχύει και προς τις δύο κατευθύνσεις.
adj(X, Y) :- corridor(X, Y).
adj(X, Y) :- corridor(Y, X).

% Τα incompatible και conflict ισχύουν και προς τις δύο κατευθύνσεις.
incomp(X, Y) :- incompatible(X, Y).
incomp(X, Y) :- incompatible(Y, X).
confl(X, Y) :- conflict(X, Y).
confl(X, Y) :- conflict(Y, X).

replace(Old, New, [Old|T], [New|T]).
replace(Old, New, [H|T], [H|T2]) :- replace(Old, New, T, T2).

% two_carried(L): το ρομπότ μεταφέρει ήδη δύο δείγματα.
two_carried(L) :- select(at(_,robot), L, L1), member(at(_,robot), L1).

% bad_with_carried(X, L): το X δεν μπορεί να μεταφερθεί μαζί με κάποιο που μεταφέρεται.
bad_with_carried(X, L) :- member(at(Y,robot), L), incomp(X, Y).

% go(R2): πηγαίνει σε γειτονικό δωμάτιο.
move(st(R,L), go(R2), st(R2,L)) :-
    adj(R, R2).

% pick(X): παίρνει το X από το δωμάτιό του (το πολύ 2, όχι ασύμβατα).
move(st(R,L), pick(X), st(R,L2)) :-
    \+ two_carried(L),
    replace(at(X,R), at(X,robot), L, L2),
    \+ bad_with_carried(X, L).

% drop(X): αφήνει το X που μεταφέρει στο δωμάτιο όπου βρίσκεται.
move(st(R,L), drop(X), st(R,L2)) :-
    replace(at(X,robot), at(X,R), L, L2).

% unsafe: δύο conflict δείγματα στο ίδιο δωμάτιο χωρίς το ρομπότ.
unsafe(st(R,L)) :-
    member(at(X,P), L), member(at(Y,P), L),
    confl(X, Y), room(P), \+ P = R.

% Κάθε δείγμα βρίσκεται στο δωμάτιο προορισμού του.
goal(st(_,L)) :- placed(L).
placed([]).
placed([at(X,P)|T]) :- target(X, P), placed(T).

% Αναζήτηση
dfs(_, S, []) :- goal(S).
dfs(Visited, S, [A|Plan]) :-
    move(S, A, S2),
    \+ unsafe(S2),
    \+ member(S2, Visited),
    dfs([S2|Visited], S2, Plan).

plan(P) :- start(S), dfs([S], S, P).

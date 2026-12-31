:- encoding(utf8).   % source file encoding

% Problem 1

% All assignments over a list of variables (given)
assign([], []).
assign([P|Ps], [P|A]) :- assign(Ps, A).
assign([_|Ps], A) :- assign(Ps, A).

% (a) vars(F, Vs): the variables of F, without duplicates.
% vars/3 keeps track of the variables found so far (Seen).
vars(F, Vs) :- vars(F, [], Vs).

vars(P, Seen, Seen)  :- atom(P), member(P, Seen).
vars(P, Seen, Vs)    :- atom(P), \+ member(P, Seen), append(Seen, [P], Vs).
vars(neg(F), Seen, Vs)   :- vars(F, Seen, Vs).
vars(and(F,G), Seen, Vs) :- vars(F, Seen, S1), vars(G, S1, Vs).
vars(or(F,G), Seen, Vs)  :- vars(F, Seen, S1), vars(G, S1, Vs).
vars(imp(F,G), Seen, Vs) :- vars(F, Seen, S1), vars(G, S1, Vs).
vars(iff(F,G), Seen, Vs) :- vars(F, Seen, S1), vars(G, S1, Vs).

% (b) eval(F, A, V): F has value V under assignment A.
% Variable: 1 if it is in the list A, otherwise 0.
eval(P, A, 1) :- atom(P), member(P, A).
eval(P, A, 0) :- atom(P), \+ member(P, A).
eval(neg(F), A, V)   :- eval(F, A, X), t_neg(X, V).
eval(and(F,G), A, V) :- eval(F, A, X), eval(G, A, Y), t_and(X, Y, V).
eval(or(F,G), A, V)  :- eval(F, A, X), eval(G, A, Y), t_or(X, Y, V).
% Abbreviations: F -> G is (not F) or G,  F <-> G is (F -> G) and (G -> F)
eval(imp(F,G), A, V) :- eval(or(neg(F), G), A, V).
eval(iff(F,G), A, V) :- eval(and(imp(F,G), imp(G,F)), A, V).

% Truth tables
t_neg(0, 1).
t_neg(1, 0).

t_and(0, 0, 0).
t_and(0, 1, 0).
t_and(1, 0, 0).
t_and(1, 1, 1).

t_or(0, 0, 0).
t_or(0, 1, 1).
t_or(1, 0, 1).
t_or(1, 1, 1).

% (c)
% model(F, A): A is a model of F (backtracking yields all models).
model(F, A) :- vars(F, Vs), assign(Vs, A), eval(F, A, 1).

% vars_list(Fs, Seen, Vs): the variables of all formulas in a list.
vars_list([], Seen, Seen).
vars_list([F|Fs], Seen, Vs) :- vars(F, Seen, S1), vars_list(Fs, S1, Vs).

% sat_all(KB, A): A satisfies every formula in KB.
sat_all([], _).
sat_all([F|Fs], A) :- eval(F, A, 1), sat_all(Fs, A).

% countermodel(KB, F, A): A satisfies KB but not F.
countermodel(KB, F, A) :-
    vars_list([F|KB], [], Vs),
    assign(Vs, A),
    sat_all(KB, A),
    eval(F, A, 0).

% entails(KB, F): KB |= F if and only if there is no countermodel.
entails(KB, F) :- \+ countermodel(KB, F, _).

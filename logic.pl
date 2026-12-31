:- encoding(utf8).   % για τα ελληνικά σχόλια

% Θέμα 1

% Όλες οι αναθέσεις σε μια λίστα μεταβλητών (δίνεται)
assign([], []).
assign([P|Ps], [P|A]) :- assign(Ps, A).
assign([_|Ps], A) :- assign(Ps, A).

% (α) vars(F, Vs): οι μεταβλητές του F χωρίς επαναλήψεις.
% Το vars/3 κρατάει τις μεταβλητές που έχουμε ήδη βρει (Seen).
vars(F, Vs) :- vars(F, [], Vs).

vars(P, Seen, Seen)  :- atom(P), member(P, Seen).
vars(P, Seen, Vs)    :- atom(P), \+ member(P, Seen), append(Seen, [P], Vs).
vars(neg(F), Seen, Vs)   :- vars(F, Seen, Vs).
vars(and(F,G), Seen, Vs) :- vars(F, Seen, S1), vars(G, S1, Vs).
vars(or(F,G), Seen, Vs)  :- vars(F, Seen, S1), vars(G, S1, Vs).
vars(imp(F,G), Seen, Vs) :- vars(F, Seen, S1), vars(G, S1, Vs).
vars(iff(F,G), Seen, Vs) :- vars(F, Seen, S1), vars(G, S1, Vs).

% (β) eval(F, A, V): ο F έχει τιμή V στην ανάθεση A.
% Μεταβλητή: 1 αν είναι στη λίστα A, αλλιώς 0.
eval(P, A, 1) :- atom(P), member(P, A).
eval(P, A, 0) :- atom(P), \+ member(P, A).
eval(neg(F), A, V)   :- eval(F, A, X), t_neg(X, V).
eval(and(F,G), A, V) :- eval(F, A, X), eval(G, A, Y), t_and(X, Y, V).
eval(or(F,G), A, V)  :- eval(F, A, X), eval(G, A, Y), t_or(X, Y, V).
% Συντομογραφίες: F -> G είναι ¬F ∨ G,  F <-> G είναι (F -> G) ∧ (G -> F)
eval(imp(F,G), A, V) :- eval(or(neg(F), G), A, V).
eval(iff(F,G), A, V) :- eval(and(imp(F,G), imp(G,F)), A, V).

% Πίνακες αλήθειας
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

% (γ)
% model(F, A): η A είναι μοντέλο του F (με backtracking όλα τα μοντέλα).
model(F, A) :- vars(F, Vs), assign(Vs, A), eval(F, A, 1).

% vars_list(Fs, Seen, Vs): οι μεταβλητές όλων των τύπων μιας λίστας.
vars_list([], Seen, Seen).
vars_list([F|Fs], Seen, Vs) :- vars(F, Seen, S1), vars_list(Fs, S1, Vs).

% sat_all(KB, A): η A ικανοποιεί όλους τους τύπους της KB.
sat_all([], _).
sat_all([F|Fs], A) :- eval(F, A, 1), sat_all(Fs, A).

% countermodel(KB, F, A): η A ικανοποιεί την KB αλλά όχι τον F.
countermodel(KB, F, A) :-
    vars_list([F|KB], [], Vs),
    assign(Vs, A),
    sat_all(KB, A),
    eval(F, A, 0).

% entails(KB, F): KB |= F αν και μόνο αν δεν υπάρχει countermodel.
entails(KB, F) :- \+ countermodel(KB, F, _).

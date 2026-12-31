:- encoding(utf8).   % source file encoding

% Problem 2

% Data: rooms, corridors, samples, targets, initial state.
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
% Corridors work in both directions.
adj(X, Y) :- corridor(X, Y).
adj(X, Y) :- corridor(Y, X).

% incompatible and conflict are symmetric.
incomp(X, Y) :- incompatible(X, Y).
incomp(X, Y) :- incompatible(Y, X).
confl(X, Y) :- conflict(X, Y).
confl(X, Y) :- conflict(Y, X).

replace(Old, New, [Old|T], [New|T]).
replace(Old, New, [H|T], [H|T2]) :- replace(Old, New, T, T2).

% two_carried(L): the robot is already carrying two samples.
two_carried(L) :- select(at(_,robot), L, L1), member(at(_,robot), L1).

% bad_with_carried(X, L): X cannot be carried together with a sample already being carried.
bad_with_carried(X, L) :- member(at(Y,robot), L), incomp(X, Y).

% go(R2): move to an adjacent room.
move(st(R,L), go(R2), st(R2,L)) :-
    adj(R, R2).

% pick(X): pick up X from its room (at most 2 samples, no incompatible ones).
move(st(R,L), pick(X), st(R,L2)) :-
    \+ two_carried(L),
    replace(at(X,R), at(X,robot), L, L2),
    \+ bad_with_carried(X, L).

% drop(X): drop the carried sample X in the current room.
move(st(R,L), drop(X), st(R,L2)) :-
    replace(at(X,robot), at(X,R), L, L2).

% unsafe: two conflicting samples in the same room without the robot.
unsafe(st(R,L)) :-
    member(at(X,P), L), member(at(Y,P), L),
    confl(X, Y), room(P), \+ P = R.

% Every sample is in its target room.
goal(st(_,L)) :- placed(L).
placed([]).
placed([at(X,P)|T]) :- target(X, P), placed(T).

% Search
dfs(_, S, []) :- goal(S).
dfs(Visited, S, [A|Plan]) :-
    move(S, A, S2),
    \+ unsafe(S2),
    \+ member(S2, Visited),
    dfs([S2|Visited], S2, Plan).

plan(P) :- start(S), dfs([S], S, P).

:- module(planner,[transition/3,plan/2,plan_dfs/2,search/4]).
:- use_module(world).
:- use_module(medicine).
:- reexport(movement,[transition/3]).

plan(S,P) :- search(bfs,S,found(P),_).
plan_dfs(S,P) :- search(dfs,S,found(P),_).

% Pops mark expansion candidates. DFS may reach a pending node by a deeper route.
search(Mode,S,Result,stats(Expanded,Visited,Ms)) :-
    memberchk(Mode,[bfs,dfs]), ground(S),
    statistics(cputime,T0),
    ( valid_state(S), S=state(R,_), \+ blocked(R)
    -> walk(Mode,[S-[]],[],[S],0,Outcome,Expanded,Visited)
    ;  Outcome=invalid, Expanded=0, Visited=0 ),
    statistics(cputime,T1), Ms is (T1-T0)*1000, Result=Outcome.

walk(_,[],_,Seen,N,no_path,N,V) :- length(Seen,V).
walk(M,[S-Path|Rest],Done,Seen,N,Answer,E,V) :-
    ( memberchk(S,Done) -> walk(M,Rest,Done,Seen,N,Answer,E,V)
    ; goal(S) -> reverse(Path,Plan), Answer=found(Plan), E=N, length(Seen,V)
    ; D=[S|Done], N1 is N+1,
      ( M==bfs -> Exclude=Seen ; Exclude=D ),
      findall(X-[A|Path],(transition(S,A,X), \+ memberchk(X,Exclude)),Kids),
      findall(X,member(X-_,Kids),Names), union(Seen,Names,NextSeen),
      ( M==bfs -> append(Rest,Kids,Q) ; append(Kids,Rest,Q) ),
      walk(M,Q,D,NextSeen,N1,Answer,E,V)
    ).

:- use_module(planner).
:- use_module(world).
:- use_module(movement).
:- use_module(medicine).
:- begin_tests(planner).
check(M,S,N) :- search(M,S,found(P),_),length(P,N),once(execute_plan(S,P,F)),goal(F).

test(first) :- check(bfs,state(pharmacy,pharmacy),5).
test(second) :- check(bfs,state(corridor,pharmacy),6).
test(third) :- check(bfs,state(corridor,carried),3).
test(dfs) :- check(dfs,state(pharmacy,pharmacy),6).
test(already) :- search(bfs,state(icu,patient_room_3),found([]),stats(0,1,_)).
test(invalid) :- search(bfs,state(foo,pharmacy),invalid,_).
test(blocked_start) :- snapshot((block(corridor),search(bfs,state(corridor,carried),invalid,_))).
test(detour) :- snapshot((block(corridor_south),check(bfs,state(pharmacy,pharmacy),6))).
test(isolated) :- snapshot((block(corridor_north),block(corridor_south),
    forall(member(M,[bfs,dfs]),search(M,state(pharmacy,pharmacy),no_path,stats(4,4,_))))).
test(link_change) :- snapshot((connect(pharmacy,patient_room_3),check(bfs,state(pharmacy,pharmacy),3),
    block_edge(patient_room_3,pharmacy),check(bfs,state(pharmacy,pharmacy),5))).
test(new_room) :- snapshot((add_patient_room(ward_5),set_target_room(ward_5),
    check(bfs,state(pharmacy,pharmacy),4))).
test(transfer) :- snapshot((set_target_room(icu),check(bfs,state(patient_room_3,patient_room_3),4))).
% Independent oracle: enumerate simple physical paths, then add pickup/drop costs.
path(A,A,_,0).
path(A,B,Seen,N) :- A\=B, connected(A,X), \+memberchk(X,Seen),
    path(X,B,[X|Seen],K), N is K+1.
distance(A,B,N) :- aggregate_all(min(K),path(A,B,[A],K),N).
cost(state(R,M),T,N) :-
    ( M==T -> N=0
    ; M==carried -> distance(R,T,K),N is K+1
    ; distance(R,M,A),distance(M,T,B),N is A+B+2 ).
test(all_350) :- snapshot(forall(room(T),(set_target_room(T),
    forall(valid_state(S),(cost(S,T,N),check(bfs,S,N),check(dfs,S,D),D>=N))))).
:- end_tests(planner).

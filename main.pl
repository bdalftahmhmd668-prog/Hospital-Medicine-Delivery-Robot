:- use_module(world).
:- use_module(medicine).
:- use_module(movement).
:- use_module(planner).

demo :-
    snapshot((reset_map,set_target_room(patient_room_3),
        forall(member(S,[state(pharmacy,pharmacy),state(corridor,pharmacy),
                         state(corridor,carried)]), show(bfs,S)),
        show(dfs,state(pharmacy,pharmacy)),
        block(corridor_south), writeln('South closed'), show(bfs,state(pharmacy,pharmacy)),
        block(corridor_north), writeln('Both wings closed'), show(bfs,state(pharmacy,pharmacy)))).

show(M,S) :-
    search(M,S,Result,stats(E,V,T)),
    format('~w ~w  expanded=~d visited=~d cpu_ms=~3f~n',[M,S,E,V,T]),
    ( Result=found(P) -> execute_plan(S,P,F), goal(F), length(P,N),
      format('~d actions ~w~nVerified ~w~n',[N,P,F])
    ; writeln(Result) ).

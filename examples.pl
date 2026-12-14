:- [server].
:- use_module(library(http/json)).
subset_of([],[]).
subset_of([H|T],[H|R]) :- subset_of(T,R).
subset_of([_|T],R) :- subset_of(T,R).
generate :-
    tell('web/examples.js'),
    findall([A,B],edge(A,B),Links),findall(P,place(P),Places),findall(R,room(R),Rooms),
    write('window.layout='),json_write_dict(current_output,_{edges:Links,places:Places,rooms:Rooms}),
    writeln(';window.samples={'),
    findall(C,passage(C),Cs),
    forall((subset_of(Cs,Blocked),member(Mode,[bfs,dfs]),room(T),valid_state(state(X,Y))),
      ( D=_{mode:Mode,robot:X,dose:Y,target:T,blocked:Blocked,links:[],closed:[],rooms:[]},
        snapshot(simulate(D,Ans)),atomic_list_concat([Mode,X,Y,T|Blocked],':',Key),
        format('"~w":',[Key]),json_write_dict(current_output,Ans,[width(0)]),writeln(','))),
    writeln('};'),told.

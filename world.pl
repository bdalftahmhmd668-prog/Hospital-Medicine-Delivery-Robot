:- module(world,[place/1,medicine_place/1,connected/2,carrying/1,valid_state/1,
    add_patient_room/1,room/1,passage/1,edge/2,blocked/1,closed/2,
    connect/2,block_edge/2,open_edge/2,block/1,unblock/1,reset_map/0]).
:- dynamic extra_room/1, extra_edge/2, blocked/1, shut/2.

passage(corridor).
passage(corridor_north).
passage(corridor_south).
passage(corridor_east).
each_room(patient_room_3).
each_room(patient_room_1).
each_room(patient_room_2).
each_room(patient_room_4).
each_room(icu).
each_room(X) :- extra_room(X).
each_place(pharmacy).
each_place(X) :- passage(X).
each_place(X) :- room(X).
each_medicine_place(pharmacy).
each_medicine_place(carried).
each_medicine_place(X) :- room(X).
carrying(state(_,carried)).
valid_state(state(R,M)) :- place(R), medicine_place(M).

% Each physical link is stored once. Neighbour order matters for DFS.
edge(pharmacy,corridor).
edge(corridor,corridor_north).
edge(corridor,corridor_south).
edge(corridor_north,patient_room_1).
edge(corridor_north,patient_room_2).
edge(corridor_north,corridor_east).
edge(corridor_east,icu).
edge(corridor_east,patient_room_3).
edge(corridor_south,patient_room_3).
edge(corridor_south,patient_room_4).
edge(X,Y) :- extra_edge(X,Y).

link(X,Y) :- edge(X,Y).
link(X,Y) :- edge(Y,X).
closed(X,Y) :- shut(X,Y).
closed(X,Y) :- shut(Y,X).
usable(X,Y) :- link(X,Y), \+ blocked(X), \+ blocked(Y), \+ closed(X,Y).
connected(X,Y) :-
    ( ground(X-Y) -> once(usable(X,Y)) ; usable(X,Y) ).

add_patient_room(R) :-
    atom(R), atom_length(R,N), between(1,32,N), R \= carried,
    \+ place(R), atom_codes(R,[H|T]), code_type(H,lower),
    forall(member(C,T),(code_type(C,alnum); C=:=95)),
    assertz(extra_room(R)), assertz(extra_edge(corridor,R)).
connect(A,B) :-
    ground(A-B), place(A), place(B), A \= B, \+ link(A,B),
    assertz(extra_edge(A,B)).
block_edge(A,B) :-
    ground(A-B), once(link(A,B)), \+ closed(A,B), assertz(shut(A,B)).
open_edge(A,B) :-
    ground(A-B), ( retract(shut(A,B)) -> true ; retract(shut(B,A)) ).
block(A) :- atom(A), passage(A), \+ blocked(A), assertz(blocked(A)).
unblock(A) :- atom(A), retract(blocked(A)).
reset_map :-
    retractall(extra_room(_)), retractall(extra_edge(_,_)),
    retractall(shut(_,_)), retractall(blocked(_)).

place(X) :- ( nonvar(X) -> once(each_place(X)) ; each_place(X) ).

medicine_place(X) :- ( nonvar(X) -> once(each_medicine_place(X)) ; each_medicine_place(X) ).

room(X) :- ( nonvar(X) -> once(each_room(X)) ; each_room(X) ).

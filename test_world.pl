:- use_module(world).
:- begin_tests(world).
test(size) :- findall(S,valid_state(S),L),length(L,70),sort(L,U),length(U,70).
test(bidirectional) :- forall(edge(A,B),(connected(A,B),connected(B,A))).
test(invalid_dose,[fail]) :- valid_state(state(icu,corridor_north)).
test(no_jump,[fail]) :- connected(pharmacy,patient_room_3).
test(closure) :- snapshot((block(corridor_south),\+connected(_,corridor_south),
    \+connected(corridor_south,_),unblock(corridor_south),connected(corridor,corridor_south))).
test(edge_cycle) :- snapshot((block_edge(corridor,pharmacy),\+connected(pharmacy,corridor),
    open_edge(pharmacy,corridor),connected(corridor,pharmacy))).
test(new_link) :- snapshot((connect(icu,pharmacy),connected(pharmacy,icu),\+connect(pharmacy,icu))).
test(room) :- snapshot((add_patient_room(ward_5),connected(ward_5,corridor),
    medicine_place(ward_5),\+add_patient_room(ward_5))).
test(reject) :- forall(member(A,[carried,pharmacy,'',corridor_east,icu]),\+add_patient_room(A)).
test(no_loop,[fail]) :- connect(icu,icu).
:- end_tests(world).

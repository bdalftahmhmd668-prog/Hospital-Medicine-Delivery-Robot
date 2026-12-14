:- use_module(world).
:- use_module(movement).
:- use_module(medicine).
:- begin_tests(movement).
test(held) :- move(pharmacy,corridor,state(pharmacy,carried),state(corridor,carried)).
test(leave) :- move(pharmacy,corridor,state(pharmacy,pharmacy),state(corridor,pharmacy)).
test(jump,[fail]) :- move(pharmacy,icu,state(pharmacy,carried),_).
test(blocked) :- snapshot((block(corridor_south),
    \+execute_plan(state(corridor,carried),[move(corridor,corridor_south)],_))).
test(incomplete) :- findall(E,execute_plan(state(pharmacy,pharmacy),[pick_up_medicine],E),[F]),\+goal(F).
test(empty_invalid,[fail]) :- execute_plan(state(icu,corridor),[],_).
:- end_tests(movement).

% movement.pl
% Member 3: Bidirectional movement action and plan replay

:- module(movement, [
    move/4,
    transition/3,
    execute_plan/3
]).

:- use_module(world).
:- use_module(medicine).

% move(From, To, CurrentState, NextState)
% Preconditions: CurrentState is valid, robot is at From, From and To are connected.
% Effect: Robot moves to To while MedicinePlace remains unchanged.
move(From, To, state(From, MedPlace), state(To, MedPlace)) :-
    valid_state(state(From, MedPlace)),
    connected(From, To).

% execute_plan(InitialState, Plan, FinalState)
% Replays a list of actions sequentially from InitialState to FinalState.
execute_plan(State, [], State) :-
    valid_state(State).

execute_plan(State, [Action | Rest], FinalState) :-
    transition(State, Action, NextState),
    execute_plan(NextState, Rest, FinalState).

% Internal dispatcher linking action terms to their transition predicates
transition(State, move(From, To), NextState) :-
    move(From, To, State, NextState).
transition(State, pick_up_medicine, NextState) :-
    pick_up_medicine(State, NextState).
transition(State, drop_medicine, NextState) :-
    drop_medicine(State, NextState).

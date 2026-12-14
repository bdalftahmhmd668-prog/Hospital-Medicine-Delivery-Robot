:- [main].
:- use_module(library(http/thread_httpd)).
:- use_module(library(http/http_dispatch)).
:- use_module(library(http/http_json)).
:- use_module(library(http/http_files)).
:- use_module(library(www_browser)).
:- prolog_load_context(directory,D),directory_file_path(D,web,W),asserta(user:file_search_path(mediweb,W)).
:- http_handler(root(.),http_reply_from_files(mediweb(.),[indexes(['index.html'])]),[prefix]).
:- http_handler(root(route),route,[method(post)]).
:- http_handler(root(map),map_data,[]).

serve(Port) :- http_server(http_dispatch,[port('127.0.0.1':Port),workers(2)]).
start :-
    serve(Port),format(atom(U),'http://127.0.0.1:~w/',[Port]),
    format('MediRoute running at ~w~nClose this console to stop the simulator.~n',[U]),
    (catch(www_open_url(U),_,fail)->true;true), thread_get_message(stop).
map_data(_) :- snapshot((reset_map,findall([A,B],edge(A,B),Links),
    findall(P,place(P),Places),findall(R,room(R),Rooms))),
    reply_json_dict(_{edges:Links,places:Places,rooms:Rooms}).
route(Request) :-
    http_read_json_dict(Request,D,[value_string_as(atom)]),
    ( catch(snapshot(simulate(D,Reply)),_,fail) -> reply_json_dict(Reply)
    ; reply_json_dict(_{status:invalid}) ).
pair_link([A,B]) :- connect(A,B).
pair_block([A,B]) :- block_edge(A,B).
simulate(D,Reply) :-
    reset_map, length(D.rooms,K), K=<5, maplist(add_patient_room,D.rooms),
    maplist(pair_link,D.links), maplist(pair_block,D.closed), maplist(block,D.blocked),
    set_target_room(D.target), S=state(D.robot,D.dose),
    search(D.mode,S,Result,stats(E,V,Ms)),
    (Result=found(P) ->
        replay(S,P,Steps,F),goal(F), execute_plan(S,P,F),Status=verified
    ; Steps=[],Status=Result),
    Reply=_{status:Status,steps:Steps,expanded:E,visited:V,cpu:Ms}.
replay(S,[],[],S).
replay(S,[A|As],[_{action:Name,robot:R,dose:M}|Tail],F) :-
    transition(S,A,state(R,M)),functor(A,Name,_),replay(state(R,M),As,Tail,F).

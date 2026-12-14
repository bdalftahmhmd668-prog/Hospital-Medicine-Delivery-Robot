# MediRoute

Use Start_MediRoute.cmd on Windows or run `swipl -q -s server.pl -g start -t halt`. The loopback server chooses a free port and opens the browser. The /map and /route handlers read the Prolog world and replay each planned action inside a snapshot. Close the console to stop the server. No Python dependencies.

Open web/index.html directly for the offline demonstration. examples.pl generates web/examples.js using 2 algorithms, 16 closure patterns, 5 destinations and 70 start states. Regenerate after changing the logic with `swipl -q -s examples.pl -g generate -t halt` from this folder. The offline version cannot edit the graph beyond corridor closures.

The browser UI supports light and dark themes, zoom, pan, playback, single stepping and exporting a verified simulation to Downloads. Added rooms and direct shortcuts are schematic overlays on the fixed perspective background. A refresh clears the edits. See the Arabic quick start for a live demonstration.

## Original XPCE interface and CLI

# Hospital Robot | Route Lab

Extract the entire folder. Run the following commands from the folder containing main.pl. Use SWI-Prolog with XPCE for the desktop application. Windows users can double-click Start_GUI.cmd when swipl is on PATH or in its default installation directory.

```sh
swipl -s gui.pl -g start_gui -t halt
swipl -s main.pl -g demo -t halt
swipl -g "[test_world,test_movement,test_medicine,test_planner],run_tests" -t halt
```

Run each command separately. The CLI and tests do not require XPCE. Use a fresh Prolog session for tests. For a repository, place the contents of this folder, including .github, at its root. The workflow runs the four test files on push and pull_request. Local verification does not imply a hosted CI run.

## Demonstration

1. Compute, then Play. Pause, resume with Play or use Next step. The robot marker R moves at 0.8 second intervals. The plus sign turns orange while carried. The delivered target turns green. Gold links show the route. The plan window follows the current step.
2. Export log after completion. The app appends a timestamped simulation to delivery_log.txt beside gui.pl. Use a writable folder. Compute again to replay.
3. Choose DFS and compute again. On the original map DFS returns six steps via North and East. BFS returns five via South.
4. Switch to BFS. Block corridor with South selected and recompute. Then block North too. A disconnected map reports no path. A robot starting inside a closed corridor is rejected.
5. Restore map. Use From and To to connect pharmacy and patient_room_3. Compute to see a three-action plan. Block link disables both directions. Open link restores that link but cannot reopen a blocked corridor.
6. Add a room such as ward_5. It connects to Main. GUI limit is five extra rooms with names up to 12 characters starting with a letter, then letters, digits or underscores. Choose a new target before computing. Reset restores the original selections but keeps edits. Restore map clears all temporary changes. Edits do not persist across sessions.

## Interactive queries

Start with swipl -s main.pl and run each query at the prompt. The atom corridor denotes Main. The other corridor atoms are corridor_north, corridor_south and corridor_east.

```prolog
plan(state(pharmacy,pharmacy), P).
plan(state(corridor,pharmacy), P).
plan(state(corridor,carried), P).
plan_dfs(state(pharmacy,pharmacy), P).
snapshot((block(corridor_south), search(bfs,state(pharmacy,pharmacy), Result, Stats))).
snapshot((set_target_room(icu), S=state(patient_room_3,patient_room_3), plan(S,P), execute_plan(S,P,F), goal(F))).
```

Pass a fully specified starting state. search/4 distinguishes invalid, no_path and found(Plan). Statistics are stats(Expanded,Visited,CPUms). A very short run can report 0.000 ms at timer resolution. The program does not model real clinical operations.

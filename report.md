# Hospital Medicine Delivery Robot

The objective is to deliver one dose to patient_room_3, with optional alternate targets. The pharmacy connects to Main (corridor). Main branches to North and South. North serves rooms 1 and 2 and leads to East. East serves the ICU and room 3. South serves rooms 3 and 4. Each link is bidirectional.

## Actions and goal

state(RobotPlace, MedicinePlace) has 10 possible robot positions and 7 possible dose values on the open map. The dose can be at the pharmacy, carried, or in any of five patient rooms. A move requires an open adjacent link and leaves the second value unchanged. Pickup requires co-location at a valid dose location and changes it to carried. Drop requires carriage in the selected target room and leaves the dose there. A goal state requires a recognized robot position and the dose at the target, even if the robot has since left.

## Search

The shared transition/3 rules generate successors and replay the returned plan. Each action costs one. BFS queues new states behind pending ones and marks them when discovered. DFS places successors first and skips states already expanded when they reappear. Each search tracks the whole state. The planner returns an empty list for a goal at the start and fails cleanly for unreachable goals. The GUI invalidates old plans when the map changes.

| Closed corridors | Search | Steps | Expanded | Unique discovered |
|---|---|---:|---:|---:|
| None | BFS | 5 | 20 | 21 |
| None | DFS | 6 | 20 | 21 |
| South | Both | 6 | 16 | 17 |
| South and North | Both | No path | 4 | 4 |

DFS follows North first in the supplied edge order. BFS finds the shortest open route through South. These observations do not imply DFS always returns a longer route. Expansion counts exclude the terminal goal. The map and target stay fixed during each search.

## Three sample queries

With the default target, all end at state(patient_room_3,patient_room_3) and pass goal/1 after replay.

1. plan(state(pharmacy,pharmacy), P). Pick up, move to Main, South and room 3, then deliver (5).
2. plan(state(corridor,pharmacy), P). Return to the pharmacy and follow the first route (6).
3. plan(state(corridor,carried), P). Go through South to room 3 and deliver (3).

![Detour during step three](GUI.png)

## Verification and responsibilities

The 39 PLUnit tests include a cross-check of 70 starts against five targets. An independent enumeration of simple physical paths determines the expected minimum length. Every BFS plan matches it, and both algorithms reach the goal in these 350 open-map cases. Other tests exercise closures, invalid input, room addition and transfers.

Members 1 to 6 cover integration and documentation, world topology, movement and replay, medicine and goal, search and metrics, and GUI and presentation respectively. Sources include the course guide, Project Ideas section 1.2 and the robot planning handout.

## MediRoute interface
The local browser client draws a moving robot over a fixed perspective floor plan. server.pl sends verified transitions and statistics from Prolog. The offline demonstration replays precomputed Prolog results. Dynamic room and link edits require the local server. The original XPCE interface remains available.

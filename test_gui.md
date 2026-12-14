# XPCE verification on Windows

| Exercise | Result |
|---|---|
| Compute and play the default route with the timer | Verified in 5 actions |
| Pause and advance manually | Step index and robot position advance |
| Export a completed plan | Timestamped entry written with steps and verified state |
| Block South | Six actions via North and East |
| Block North as well | No active plan |
| Restore and connect pharmacy to room 3 | Three actions |
| Close and reopen the new link | Both operations succeed |
| Add ward_5, select it, reset, restore map | Room added then removed on restore |

For a visual check use the XPCE route map, captured at step 3 of the six-action detour. The GUI test is separate from the headless CI suite.

## MediRoute
The offline file passed playback, pause, step, speed change, export, search comparison, detour and no-route checks. Browser requests passed through SWI-Prolog's HTTP dispatcher using an in-memory browser adapter and file streams, since local network access was restricted during testing. The new room took four actions, then three with a direct link, then four after link closure. GUI.png shows this browser interface. The local server could bind, but native browser-to-server loopback remains to be checked on the presentation machine.

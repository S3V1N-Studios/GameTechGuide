[Home](../../README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Enemies and online play

Enemies get stuck, crowds bunch up or online players jump around. Pick the closest match below.

| I want to… | Try first | Format | Options |
| --- | --- | --- | --- |
| [Help characters find a route](routes.md) | [Enemies cannot find a route](routes.md#item-371) | Motion | 7 |
| [Give enemies believable decisions](decisions.md) | [A guard forgets the player](decisions.md#item-381) | Motion | 6 |
| [Keep players in agreement](network.md) | [Players disagree about the result](network.md#item-424) | Motion | 7 |
| [Hide network delay and correct mistakes](lag.md) | [Remote movement jumps around](lag.md#item-429) | Motion | 6 |

## How much of the map must the courier search?

[A* pathfinding](../../wiki/logic/routes.md#item-371) — A* compares routes by adding the cost so far to an estimate of the cost left to reach the goal. It explores the lowest total first.

[![A* pathfinding. A, left — The courier walks straight into the first wall. B, right — A* finds a route around both walls.](../../comparisons/previews/371.png)](../../comparisons/371.gif)

<!-- capture 371 -->
**Gameplay** · [Watch the GIF](../../comparisons/371.gif)

| A · Direct walk | B · A* route search |
| --- | --- |
| The courier walks straight into the first wall. | A* finds a route around both walls. |

Watch the mint cells spread before the gold route appears. The estimate counts horizontal and vertical steps to the ring while ignoring walls.

`./capture --play 371` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)
<!-- /capture -->

## All options

**[Help characters find a route](routes.md)**

[Navigation mesh (navmesh)](routes.md#item-370) · [A* pathfinding](routes.md#item-371) · [Dijkstra’s algorithm](routes.md#item-372) · [Flow fields](routes.md#item-373) · [Local avoidance / RVO](routes.md#item-374) · [Steering and flocking](routes.md#item-375) · [Off-mesh links](routes.md#item-376)

**[Give enemies believable decisions](decisions.md)**

[Behavior trees](decisions.md#item-377) · [Blackboard](decisions.md#item-378) · [Utility AI](decisions.md#item-379) · [Goal-oriented action planning (GOAP)](decisions.md#item-380) · [AI perception and memory](decisions.md#item-381) · [Environment query system (EQS)](decisions.md#item-382)

**[Keep players in agreement](network.md)**

[Server authority](network.md#item-424) · [Tick rate](network.md#item-425) · [State replication](network.md#item-426) · [Deterministic lockstep](network.md#item-433) · [Delta compression](network.md#item-434) · [Interest management](network.md#item-435) · [Matchmaking](network.md#item-436)

**[Hide network delay and correct mistakes](lag.md)**

[Client-side prediction](lag.md#item-427) · [Server reconciliation](lag.md#item-428) · [Snapshot interpolation](lag.md#item-429) · [Extrapolation](lag.md#item-430) · [Lag compensation / server rewind](lag.md#item-431) · [Rollback netcode (GGPO)](lag.md#item-432)

[Home](../../README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

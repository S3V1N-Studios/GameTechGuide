[Home](../../README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Enemies and online play

Enemies get stuck, crowds bunch up or online players jump around. Pick the closest match below.

| I want to… | Examples | Options |
| --- | --- | --- |
| [Help characters find a route](routes.md) | Navigation mesh (navmesh), A* pathfinding, Dijkstra’s algorithm | 7 |
| [Give enemies believable decisions](decisions.md) | Behavior trees, Blackboard, Utility AI | 6 |
| [Keep players in agreement](network.md) | Server authority, Tick rate, State replication | 7 |
| [Hide network delay and correct mistakes](lag.md) | Client-side prediction, Server reconciliation, Snapshot interpolation | 6 |

## One change to look for

[A* pathfinding](../../wiki/logic/routes.md#item-371) — Searches for a low-cost route by combining the distance already traveled with a guess at what’s left.

![A* pathfinding GIF. Without on the left, with on the right.](../../comparisons/371.gif)

<!-- capture 371 -->
**Game capture** · [Replay 371](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)

Compare the route to the gold ring through the same level.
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

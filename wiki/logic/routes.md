[Home](../../README.md) · [Enemies and online play](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Help characters find a route

**Try this.** Send one character and then a crowd through a narrow door. Separate finding a route from steering around the person ahead.

## On this page

**Try first** · [Enemies cannot find a route](#item-371) — A* pathfinding

**If the problem persists** · [Crowds block one another](#item-374) — Local avoidance / RVO

**Go deeper** · [Connect paths across a gap](#item-376) — Off-mesh links

[Navigation mesh (navmesh)](#item-370) · [A* pathfinding](#item-371) · [Dijkstra’s algorithm](#item-372) · [Flow fields](#item-373) · [Local avoidance / RVO](#item-374) · [Steering and flocking](#item-375) · [Off-mesh links](#item-376)

<a name="item-370"></a>

## Navigation mesh (navmesh)

**In short** — Maps walkable ground as connected patches. A character can plan a route around a wall by crossing from one patch to the next at their shared edges.

[![Navigation mesh (navmesh). A, left — The courier walks straight into the wall. B, right — The courier follows the connected polygons around it.](../../comparisons/previews/370.png)](../../comparisons/370.gif)

<!-- capture 370 -->
**Gameplay** · [Watch the GIF](../../comparisons/370.gif)

| A · Straight toward the ring | B · Follow shared edges |
| --- | --- |
| The courier walks straight into the wall. | The courier follows the connected polygons around it. |

Trace the route through each shared edge above the wall and spot the gap below. This search visits neighboring polygons and crosses each edge at its midpoint, which can add bends.

`./capture --play 370` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/strategy.gd)
<!-- /capture -->

**Related choices**

- [A* pathfinding](../../wiki/logic/routes.md#item-371) — A* compares routes by adding the cost so far to an estimate of the cost left to reach the goal. It explores the lowest total first.
- [Local avoidance / RVO](../../wiki/logic/routes.md#item-374) — Local avoidance helps characters steer around nearby obstacles. RVO predicts a collision and assumes both moving characters will adjust their paths to avoid it.

[↑ All options](#on-this-page)

<a name="item-371"></a>

## A* pathfinding

**In short** — A* compares routes by adding the cost so far to an estimate of the cost left to reach the goal. It explores the lowest total first.

[![A* pathfinding. A, left — The courier walks straight into the first wall. B, right — A* finds a route around both walls.](../../comparisons/previews/371.png)](../../comparisons/371.gif)

<!-- capture 371 -->
**Gameplay** · [Watch the GIF](../../comparisons/371.gif)

| A · Direct walk | B · A* route search |
| --- | --- |
| The courier walks straight into the first wall. | A* finds a route around both walls. |

Watch the mint cells spread before the gold route appears. The estimate counts horizontal and vertical steps to the ring while ignoring walls.

`./capture --play 371` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-372"></a>

## Dijkstra’s algorithm

**In short** — Dijkstra’s algorithm explores locations in order of travel cost from the start. When sand is hard to cross, a longer route around it can cost less.

[![Dijkstra’s algorithm. A, left — The 14-step crossing costs 59 on sand. B, right — The 18-step detour costs 18.](../../comparisons/previews/372.png)](../../comparisons/372.gif)

<!-- capture 372 -->
**Gameplay** · [Watch the GIF](../../comparisons/372.gif)

| A · Dijkstra with uniform costs | B · Dijkstra with terrain costs |
| --- | --- |
| The 14-step crossing costs 59 on sand. | The 18-step detour costs 18. |

Watch the mint search front skirt the sand when each sandy step counts as six. Both sides use Dijkstra’s algorithm and score the final route with the same terrain prices.

`./capture --play 372` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-373"></a>

## Flow fields

**In short** — Give each patch of ground a direction toward a shared goal so crowds can follow the same route map.

[![Flow fields. A, left — The couriers bunch up against the wall. B, right — Six couriers follow the same arrows around the corner.](../../comparisons/previews/373.png)](../../comparisons/373.gif)

<!-- capture 373 -->
**Gameplay** · [Watch the GIF](../../comparisons/373.gif)

| A · Direct pursuit | B · Shared flow field |
| --- | --- |
| The couriers bunch up against the wall. | Six couriers follow the same arrows around the corner. |

Follow the arrows down to the opening and then back up the far side. A reverse search from the ring assigns one direction per tile and allows couriers to overlap.

`./capture --play 373` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-374"></a>

## Local avoidance / RVO

**In short** — Local avoidance helps characters steer around nearby obstacles. RVO predicts a collision and assumes both moving characters will adjust their paths to avoid it.

[![Local avoidance / RVO. A, left — Two couriers overlap as they pass. B, right — Both step aside and continue to their rings.](../../comparisons/previews/374.png)](../../comparisons/374.gif)

<!-- capture 374 -->
**Gameplay** · [Watch the GIF](../../comparisons/374.gif)

| A · No local avoidance | B · Reciprocal avoidance (RVO) |
| --- | --- |
| Two couriers overlap as they pass. | Both step aside and continue to their rings. |

Compare the heading arrows where the couriers meet, then check their closest distance. Each courier samples possible speeds and directions and takes half the responsibility for avoiding a collision over the next 32 ticks.

`./capture --play 374` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-375"></a>

## Steering and flocking

**In short** — Combine simple rules like staying together, matching direction and keeping personal space so a flock moves naturally.

[![Steering and flocking. A, left — The followers bunch up behind the leader. B, right — Followers turn together while keeping space.](../../comparisons/previews/375.png)](../../comparisons/375.gif)

<!-- capture 375 -->
**Gameplay** · [Watch the GIF](../../comparisons/375.gif)

| A · Chase the leader | B · Flock with neighbors |
| --- | --- |
| The followers bunch up behind the leader. | Followers turn together while keeping space. |

Watch the three mint heading arrows as the gold leader changes direction. Each follower combines nearby headings, attraction to the group and separation from close neighbors.

`./capture --play 375` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-376"></a>

## Off-mesh links

**In short** — Tell a character where it can jump a gap, climb a ladder or take a lift between walkable areas.

[![Off-mesh links. A, left — The walking route costs 20. B, right — The shortcut costs 14.](../../comparisons/previews/376.png)](../../comparisons/376.gif)

<!-- capture 376 -->
**Gameplay** · [Watch the GIF](../../comparisons/376.gif)

| A · Walk around the wall | B · Allow a jump link |
| --- | --- |
| The walking route costs 20. | The shortcut costs 14. |

Watch the courier leave the blue circle and land on mint along the dashed arc. The search treats the jump as a one-way edge costing four walking steps.

`./capture --play 376` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

## Further reading

[Pathfinding diagrams](https://www.redblobgames.com/pathfinding/a-star/introduction.html) · [Flow fields](https://www.redblobgames.com/pathfinding/tower-defense/index.html) · [Navigation](https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationmeshes.html) · [AI perception](https://dev.epicgames.com/documentation/en-us/unreal-engine/ai-perception-in-unreal-engine) · [Scoring locations](https://dev.epicgames.com/documentation/unreal-engine/environment-query-system-quick-start-in-unreal-engine)

---

[Enemies and online play](README.md) · [A–Z](../../INDEX.md) · [Give enemies believable decisions →](decisions.md)

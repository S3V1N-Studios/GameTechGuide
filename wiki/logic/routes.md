[Home](../../README.md) · [Enemies and online play](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Help characters find a route

**Try this.** Send one character and then a crowd through a narrow door. Separate finding a route from steering around the person ahead.

## On this page

[Navigation mesh (navmesh)](#item-370) · [A* pathfinding](#item-371) · [Dijkstra’s algorithm](#item-372) · [Flow fields](#item-373) · [Local avoidance / RVO](#item-374) · [Steering and flocking](#item-375) · [Off-mesh links](#item-376)

<a name="item-370"></a>

## Navigation mesh (navmesh)

**In short** — Marks walkable surfaces so characters can plan a route around walls and gaps.

![Navigation mesh (navmesh). Without — Characters head into a wall. With — Walkable areas lead around it.](../../comparisons/370.png)

<!-- capture 370 -->
*Illustration* · [Contribute footage for 370](../../game/README.md#import-matched-footage)
<!-- /capture -->

Compare [A* pathfinding](../../wiki/logic/routes.md#item-371) · [Local avoidance / RVO](../../wiki/logic/routes.md#item-374) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-371"></a>

## A* pathfinding

**In short** — Searches for a low-cost route by combining the distance already traveled with a guess at what’s left.

![A* pathfinding GIF. Without on the left, with on the right.](../../comparisons/371.gif)

<!-- capture 371 -->
**Game capture** · [Replay 371](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)

Compare the route to the gold ring through the same level.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-372"></a>

## Dijkstra’s algorithm

**In short** — Spreads outward along the cheapest routes first, useful for showing every square a unit can reach this turn.

![Dijkstra’s algorithm GIF. Without on the left, with on the right.](../../comparisons/372.gif)

<!-- capture 372 -->
**Game capture** · [Replay 372](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)

Compare the route to the gold ring through the same level.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-373"></a>

## Flow fields

**In short** — Give each patch of ground a direction toward a shared goal so crowds can follow the same route map.

![Flow fields GIF. Without on the left, with on the right.](../../comparisons/373.gif)

<!-- capture 373 -->
**Game capture** · [Replay 373](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)

Watch the blue guards steer toward the ring.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-374"></a>

## Local avoidance / RVO

**In short** — Helps moving characters steer around each other without planning their whole route again.

![Local avoidance / RVO GIF. Without on the left, with on the right.](../../comparisons/374.gif)

<!-- capture 374 -->
**Game capture** · [Replay 374](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)

Watch the blue guards steer toward the ring.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-375"></a>

## Steering and flocking

**In short** — Combine simple rules like staying together, matching direction and keeping personal space so a flock moves naturally.

![Steering and flocking GIF. Without on the left, with on the right.](../../comparisons/375.gif)

<!-- capture 375 -->
**Game capture** · [Replay 375](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)

Watch the blue guards steer toward the ring.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-376"></a>

## Off-mesh links

**In short** — Tell a character where it can jump a gap, climb a ladder or take a lift between walkable areas.

![Off-mesh links GIF. Without on the left, with on the right.](../../comparisons/376.gif)

<!-- capture 376 -->
**Game capture** · [Replay 376](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)

Compare the route to the gold ring through the same level.
<!-- /capture -->

[↑ Top](#on-this-page)

## Further reading

[Pathfinding diagrams](https://www.redblobgames.com/pathfinding/a-star/introduction.html) · [Flow fields](https://www.redblobgames.com/pathfinding/tower-defense/index.html) · [Navigation](https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationmeshes.html) · [AI perception](https://dev.epicgames.com/documentation/en-us/unreal-engine/ai-perception-in-unreal-engine) · [Scoring locations](https://dev.epicgames.com/documentation/unreal-engine/environment-query-system-quick-start-in-unreal-engine)

---

[Enemies and online play](README.md) · [A–Z](../../INDEX.md) · [Give enemies believable decisions →](decisions.md)

[Home](../../README.md) · [Enemies and online play](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Give enemies believable decisions

**Try this.** Make a noise, hide and move. Watch what the guard can actually know, which clue it remembers and when it gives up.

## On this page

**Try first** · [A guard forgets the player](#item-381) — AI perception and memory

**If the problem persists** · [Share a clue between decisions](#item-378) — Blackboard

**Go deeper** · [Score competing actions](#item-379) — Utility AI

[Behavior trees](#item-377) · [Blackboard](#item-378) · [Utility AI](#item-379) · [Goal-oriented action planning (GOAP)](#item-380) · [AI perception and memory](#item-381) · [Environment query system (EQS)](#item-382)

<a name="item-377"></a>

## Behavior trees

**In short** — Organize decisions into branches so a guard can take cover when an enemy appears and resume patrol when the area clears.

[![Behavior trees. A, left — The guard keeps walking past the crate. B, right — The guard takes cover until the enemy leaves.](../../comparisons/previews/377.png)](../../comparisons/377.gif)

<!-- capture 377 -->
**Gameplay** · [Watch the GIF](../../comparisons/377.gif)

| A · Always patrol | B · Check for danger |
| --- | --- |
| The guard keeps walking past the crate. | The guard takes cover until the enemy leaves. |

Watch which branch lights up when the red enemy arrives and again when it leaves. This small tree checks for an enemy every tick and falls back to patrol when the area clears.

`./capture --play 377` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/strategy.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-378"></a>

## Blackboard

**In short** — A blackboard stores facts that different decisions or characters can share. One guard can record a sighting so another knows where to look.

[![Blackboard. A, left — Pip sees the courier while Kit stays on patrol. B, right — Kit reads Pip’s sighting and turns toward the opening.](../../comparisons/previews/378.png)](../../comparisons/378.gif)

<!-- capture 378 -->
**Gameplay** · [Watch the GIF](../../comparisons/378.gif)

| A · Private sighting | B · Shared blackboard |
| --- | --- |
| Pip sees the courier while Kit stays on patrol. | Kit reads Pip’s sighting and turns toward the opening. |

Watch blue Kit turn while the wall still blocks the view of the courier. The board stores the writer, position and time of the latest sighting.

`./capture --play 378` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-379"></a>

## Utility AI

**In short** — Scores possible actions based on current needs. As hunger grows, finding food can score higher than staying on patrol.

[![Utility AI. A, left — The courier stays on patrol even as hunger rises. B, right — The courier turns toward the apple once hunger beats 60.](../../comparisons/previews/379.png)](../../comparisons/379.gif)

<!-- capture 379 -->
**Gameplay** · [Watch the GIF](../../comparisons/379.gif)

| A · Patrol always comes first | B · Choose the higher score |
| --- | --- |
| The courier stays on patrol even as hunger rises. | The courier turns toward the apple once hunger beats 60. |

Watch the mint food score cross the gold patrol line and compare the next move. Hunger supplies the food score directly, while the patrol score stays fixed at 60.

`./capture --play 379` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/strategy.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-380"></a>

## Goal-oriented action planning (GOAP)

**In short** — Works out a sequence of actions to reach a goal, like finding a key before unlocking a door.

[![Goal-oriented action planning (GOAP). A, left — The courier reaches the door empty-handed and stops. B, right — The courier switches to key 2 and opens the door.](../../comparisons/previews/380.png)](../../comparisons/380.gif)

<!-- capture 380 -->
**Gameplay** · [Watch the GIF](../../comparisons/380.gif)

| A · Try the door directly | B · Replan when a key disappears |
| --- | --- |
| The courier reaches the door empty-handed and stops. | The courier switches to key 2 and opens the door. |

Watch the plan change as key 1 disappears before the courier can reach it. The planner searches actions that change two facts, whether a key is held and whether the door is open.

`./capture --play 380` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/strategy.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-381"></a>

## AI perception and memory

**In short** — Let characters notice sights and sounds, remember clues for a while and lose track of a hiding player.

[![AI perception and memory. A, left — The guard stops when the courier slips behind cover. B, right — The guard checks the last sighting and then forgets it.](../../comparisons/previews/381.png)](../../comparisons/381.gif)

<!-- capture 381 -->
**Gameplay** · [Watch the GIF](../../comparisons/381.gif)

| A · Live sight only | B · Remember the last sighting |
| --- | --- |
| The guard stops when the courier slips behind cover. | The guard checks the last sighting and then forgets it. |

Follow the mint marker until the countdown reaches zero. This guard remembers one position for 100 simulation ticks after the last sighting.

`./capture --play 381` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-382"></a>

## Environment query system (EQS)

**In short** — Compares possible places to act, like picking cover that’s nearby and out of the enemy’s sight.

[![Environment query system (EQS). A, left — The courier picks nearby spot 2 in plain sight. B, right — The courier picks spot 1 behind the crate.](../../comparisons/previews/382.png)](../../comparisons/382.gif)

<!-- capture 382 -->
**Gameplay** · [Watch the GIF](../../comparisons/382.gif)

| A · Choose the nearest spot | B · Add the cost of exposure |
| --- | --- |
| The courier picks nearby spot 2 in plain sight. | The courier picks spot 1 behind the crate. |

Trace the red sight lines to the gold impact ring and compare each spot’s travel cost and risk. This 2D environment query rejects blocked paths and adds 10 to a spot’s cost if the enemy can see it.

`./capture --play 382` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/strategy.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

## Further reading

[Pathfinding diagrams](https://www.redblobgames.com/pathfinding/a-star/introduction.html) · [Flow fields](https://www.redblobgames.com/pathfinding/tower-defense/index.html) · [Navigation](https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationmeshes.html) · [AI perception](https://dev.epicgames.com/documentation/en-us/unreal-engine/ai-perception-in-unreal-engine) · [Scoring locations](https://dev.epicgames.com/documentation/unreal-engine/environment-query-system-quick-start-in-unreal-engine)

---

[← Help characters find a route](routes.md) · [Enemies and online play](README.md) · [A–Z](../../INDEX.md) · [Keep players in agreement →](network.md)

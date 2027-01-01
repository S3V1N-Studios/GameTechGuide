[Home](../../README.md) · [Enemies and online play](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Give enemies believable decisions

**Try this.** Make a noise, hide and move. Watch what the guard can actually know, which clue it remembers and when it gives up.

## On this page

[Behavior trees](#item-377) · [Blackboard](#item-378) · [Utility AI](#item-379) · [Goal-oriented action planning (GOAP)](#item-380) · [AI perception and memory](#item-381) · [Environment query system (EQS)](#item-382)

<a name="item-377"></a>

## Behavior trees

**In short** — Organize decisions into branches, like looking for cover if hurt and patrolling when all is quiet.

![Behavior trees. Without — One fixed action. With — Choose an action by condition.](../../comparisons/377.png)

<!-- capture 377 -->
*Illustration* · [Contribute footage for 377](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-378"></a>

## Blackboard

**In short** — Gives decision-making routines a shared notebook, like the last spot where a guard heard footsteps.

![Blackboard GIF. Without on the left, with on the right.](../../comparisons/378.gif)

<!-- capture 378 -->
**Game capture** · [Replay 378](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)

Watch what the guards can see, remember and share.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-379"></a>

## Utility AI

**In short** — Scores possible actions by how useful each one is right now, so hunger can outweigh curiosity.

![Utility AI. Without — Always patrol first. With — Choose the highest score.](../../comparisons/379.png)

<!-- capture 379 -->
*Illustration* · [Contribute footage for 379](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-380"></a>

## Goal-oriented action planning (GOAP)

**In short** — Works out a sequence of actions to reach a goal, like finding a key before unlocking a door.

![Goal-oriented action planning (GOAP). Without — Goal blocked by a locked door. With — Plan steps to reach the goal.](../../comparisons/380.png)

<!-- capture 380 -->
*Illustration* · [Contribute footage for 380](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-381"></a>

## AI perception and memory

**In short** — Let characters notice sights and sounds, remember clues for a while and lose track of a hiding player.

![AI perception and memory GIF. Without on the left, with on the right.](../../comparisons/381.gif)

<!-- capture 381 -->
**Game capture** · [Replay 381](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)

Watch what the guards can see, remember and share.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-382"></a>

## Environment query system (EQS)

**In short** — Compares possible places to act, like picking cover that’s nearby and out of the enemy’s sight.

![Environment query system (EQS). Without — Try the nearest spot. With — Score possible places to stand.](../../comparisons/382.png)

<!-- capture 382 -->
*Illustration* · [Contribute footage for 382](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

## Further reading

[Pathfinding diagrams](https://www.redblobgames.com/pathfinding/a-star/introduction.html) · [Flow fields](https://www.redblobgames.com/pathfinding/tower-defense/index.html) · [Navigation](https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationmeshes.html) · [AI perception](https://dev.epicgames.com/documentation/en-us/unreal-engine/ai-perception-in-unreal-engine) · [Scoring locations](https://dev.epicgames.com/documentation/unreal-engine/environment-query-system-quick-start-in-unreal-engine)

---

[← Help characters find a route](routes.md) · [Enemies and online play](README.md) · [A–Z](../../INDEX.md) · [Keep players in agreement →](network.md)

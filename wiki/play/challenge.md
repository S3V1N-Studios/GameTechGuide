[Home](../../README.md) · [Controls, game feel and accessibility](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Balance challenge and choice

**Try this.** Replay an encounter using a different approach. Try an environmental shortcut and see whether repeated failures create frustration or an opportunity to learn.

## On this page

**Try first** · [Give the player another way past a pursuer](#item-540) — Environmental Hazards & Interactive Props

**If the problem persists** · [Difficulty stays too high](#item-539) — Dynamic Difficulty Adjustment (DDA)

**Go deeper** · [Adjust the pressure of encounters](#item-383) — AI director

[Emergent Gameplay / Systemic Physics](#item-538) · [Dynamic Difficulty Adjustment (DDA)](#item-539) · [Environmental Hazards & Interactive Props](#item-540) · [Traversal & Parkour Flow](#item-542) · [AI director](#item-383)

<a name="item-538"></a>

## Emergent Gameplay / Systemic Physics

**In short** — Lets simple rules interact to produce unexpected outcomes, like a burning cart setting fire to a bridge support and bringing down the deck.

[![Emergent Gameplay / Systemic Physics. A, left — The cart burns without damaging the bridge. B, right — Heat ignites a support and the deck drops.](../../comparisons/previews/538.png)](../../comparisons/538.gif)

<!-- capture 538 -->
**Teaching model** · [Watch the GIF](../../comparisons/538.gif)

| A · Fire stays on the cart | B · Heat can spread downwind |
| --- | --- |
| The cart burns without damaging the bridge. | Heat ignites a support and the deck drops. |

Watch heat rise before support strength falls, then compare the second roll that stops farther away. This model heats wood within a fixed downwind range, and the arrow keys let you change the cart position in play.

`./capture --play 538` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/strategy.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#emergent-gameplay-systemic-physics) · [↑ All options](#on-this-page)

<a name="item-539"></a>

## Dynamic Difficulty Adjustment (DDA)

**In short** — Adjusts the challenge based on how the player is doing, like offering a shield after repeated losses.

[![Dynamic Difficulty Adjustment (DDA). A, left — The third run ends at the same spikes. B, right — One extra shield absorbs a hit and lets the courier finish.](../../comparisons/previews/539.png)](../../comparisons/539.gif)

<!-- capture 539 -->
**Gameplay** · [Watch the GIF](../../comparisons/539.gif)

| A · Repeat the same supplies | B · Add a shield after two losses |
| --- | --- |
| The third run ends at the same spikes. | One extra shield absorbs a hit and lets the courier finish. |

At the third start, watch the courier collect the shield and count how many hits it survives. The same hazards repeat every run, and Space lets you decline assistance before the third spawn.

`./capture --play 539` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/strategy.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#dynamic-difficulty-adjustment-dda) · [↑ All options](#on-this-page)

<a name="item-540"></a>

## Environmental Hazards & Interactive Props

**In short** — Give players things to use or avoid, like a hanging load they can drop onto a path.

[![Environmental Hazards & Interactive Props. A, left — The pursuer follows the runner straight through the lane. B, right — The dropped crate sends the pursuer around the lower path.](../../comparisons/previews/540.png)](../../comparisons/540.gif)

<!-- capture 540 -->
**Gameplay** · [Watch the GIF](../../comparisons/540.gif)

| A · Decorative hanging crate | B · Lever releases the crate |
| --- | --- |
| The pursuer follows the runner straight through the lane. | The dropped crate sends the pursuer around the lower path. |

Wait for the runner to pull the lever and compare the red pursuer’s route after the crate lands. The pursuer uses a fixed detour when the crate blocks the lane.

`./capture --play 540` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/strategy.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#environmental-hazards-and-interactive-props) · [↑ All options](#on-this-page)

<a name="item-542"></a>

## Traversal & Parkour Flow

**In short** — Connects moves like sprinting, vaulting and climbing so obstacles don’t constantly break momentum.

[![Traversal & Parkour Flow. A, left — The runner stops at the low wall. B, right — The runner plants a hand and exits at 216 pixels per second.](../../comparisons/previews/542.png)](../../comparisons/542.gif)

<!-- capture 542 -->
**Teaching model** · [Watch the GIF](../../comparisons/542.gif)

| A · Stop at the wall | B · Vault without losing speed |
| --- | --- |
| The runner stops at the low wall. | The runner plants a hand and exits at 216 pixels per second. |

Look for the mint ring around the planted hand and compare the speed before and after contact. This traversal model blends a hand contact and tucked legs over one fixed wall while preserving horizontal speed.

`./capture --play 542` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/strategy.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#traversal-and-parkour-flow) · [↑ All options](#on-this-page)

<a name="item-383"></a>

## AI director

**In short** — Adjusts the timing and placement of events to give players breathing room between bursts of action.

[![AI director. A, left — Wave 2 arrives while health is down to 25. B, right — Wave 2 waits until health recovers to 75.](../../comparisons/previews/383.png)](../../comparisons/383.gif)

<!-- capture 383 -->
**Gameplay** · [Watch the GIF](../../comparisons/383.gif)

| A · Send waves on schedule | B · Pause at low health |
| --- | --- |
| Wave 2 arrives while health is down to 25. | Wave 2 waits until health recovers to 75. |

Watch the gold mark at 30 health and compare when the second group enters. The same damage, recovery and enemy positions play twice, with one health threshold controlling the delay.

`./capture --play 383` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/strategy.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

## Further reading

[Pathfinding diagrams](https://www.redblobgames.com/pathfinding/a-star/introduction.html) · [Flow fields](https://www.redblobgames.com/pathfinding/tower-defense/index.html) · [Navigation](https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationmeshes.html) · [AI perception](https://dev.epicgames.com/documentation/en-us/unreal-engine/ai-perception-in-unreal-engine) · [Scoring locations](https://dev.epicgames.com/documentation/unreal-engine/environment-query-system-quick-start-in-unreal-engine)

---

[← Make the game easier to see, hear and operate](access.md) · [Controls, game feel and accessibility](README.md) · [A–Z](../../INDEX.md)

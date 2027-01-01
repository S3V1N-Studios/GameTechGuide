[Home](../../README.md) · [Controls, game feel and accessibility](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Show players what to do

**Try this.** Walk up to a door, swap from keyboard to controller and move away. The prompt should change with the device and disappear out of reach.

## On this page

**Try first** · [The player misses an action](#item-402) — Context-sensitive prompts

**If the problem persists** · [The button icon is wrong](#item-403) — Input glyph switching

**Go deeper** · [Put health on the character](#item-530) — Diegetic UI (In-World HUD)

[Context-sensitive prompts](#item-402) · [Input glyph switching](#item-403) · [Diegetic UI (In-World HUD)](#item-530) · [Spatial UI / World-Space Markers](#item-531) · [Photo Mode & Free Cam](#item-543)

<a name="item-402"></a>

## Context-sensitive prompts

**In short** — Show the action available right now and the actual button assigned to it.

[![Context-sensitive prompts. A, left — The courier can take the gem without a hint. B, right — A Space prompt appears in reach and disappears on pickup.](../../comparisons/previews/402.png)](../../comparisons/402.gif)

<!-- capture 402 -->
**Gameplay** · [Watch the GIF](../../comparisons/402.gif)

| A · Unmarked pickup | B · Pickup hint in reach |
| --- | --- |
| The courier can take the gem without a hint. | A Space prompt appears in reach and disappears on pickup. |

Watch the space above the gem during the pause. Both views use the same pickup distance and collect the gem on the same key press.

`./capture --play 402` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/pixels.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-403"></a>

## Input glyph switching

**In short** — Swaps button pictures when a player switches from a keyboard to a controller.

[![Input glyph switching. A, left — The Space prompt stays visible when the controller triggers a second jump. B, right — The keycap changes to the controller’s A button before the second jump.](../../comparisons/previews/403.png)](../../comparisons/403.gif)

<!-- capture 403 -->
**Gameplay** · [Watch the GIF](../../comparisons/403.gif)

| A · Fixed keyboard hint | B · Device-specific hint |
| --- | --- |
| The Space prompt stays visible when the controller triggers a second jump. | The keycap changes to the controller’s A button before the second jump. |

Watch the device label change first and then compare the jump symbols. The replay sends synthetic keyboard and gamepad events through the same Godot input handler used in live play.

`./capture --play 403` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/pixels.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-530"></a>

## Diegetic UI (In-World HUD)

**In short** — Builds information into the game world, like lights on a backpack that show how much health remains.

[![Diegetic UI (In-World HUD). A, left — A corner display loses one heart at the spikes. B, right — One of four lights on the turning backpack goes dark.](../../comparisons/previews/530.png)](../../comparisons/530.gif)

<!-- capture 530 -->
**Gameplay** · [Watch the GIF](../../comparisons/530.gif)

| A · Health in the corner | B · Health lights on the pack |
| --- | --- |
| A corner display loses one heart at the spikes. | One of four lights on the turning backpack goes dark. |

Follow the fourth indicator through the hit and the turn. The backpack indicator follows the model and can become harder to see from another angle.

`./capture --play 530` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#diegetic-ui-in-world-hud) · [↑ All options](#on-this-page)

<a name="item-531"></a>

## Spatial UI / World-Space Markers

**In short** — Keep a prompt or marker attached to a place in the world as the camera moves, like a jump prompt above a ring.

[![Spatial UI / World-Space Markers. A, left — The ring crosses the view without a locator. B, right — A jump prompt stays above the ring as the camera pans.](../../comparisons/previews/531.png)](../../comparisons/531.gif)

<!-- capture 531 -->
**Gameplay** · [Watch the GIF](../../comparisons/531.gif)

| A · Ring alone | B · Marker follows the ring |
| --- | --- |
| The ring crosses the view without a locator. | A jump prompt stays above the ring as the camera pans. |

Watch the pointer follow the ring from the right edge to the left. The game projects the ring’s position into the view each frame to place the prompt.

`./capture --play 531` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#spatial-ui-world-space-markers) · [↑ All options](#on-this-page)

<a name="item-543"></a>

## Photo Mode & Free Cam

**In short** — Photo mode lets players compose a shot, often with the action paused. A free camera can move independently of the character.

[![Photo Mode & Free Cam. A, left — The view stays behind the airborne courier. B, right — The camera orbits the same frozen jump.](../../comparisons/previews/543.png)](../../comparisons/543.gif)

<!-- capture 543 -->
**Gameplay** · [Watch the GIF](../../comparisons/543.gif)

| A · Paused follow camera | B · Paused free camera |
| --- | --- |
| The view stays behind the airborne courier. | The camera orbits the same frozen jump. |

Compare the unchanged stride and rings while the camera moves. In play mode use Left and Right to orbit and Up and Down to change distance.

`./capture --play 543` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/lens.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#photo-mode-and-free-cam) · [↑ All options](#on-this-page)

## Further reading

[Game Accessibility Guidelines](https://gameaccessibilityguidelines.com/basic/) · [Visual comfort](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/117)

---

[← Make hits, dodges and warnings feel fair](combat.md) · [Controls, game feel and accessibility](README.md) · [A–Z](../../INDEX.md) · [Make the game easier to see, hear and operate →](access.md)

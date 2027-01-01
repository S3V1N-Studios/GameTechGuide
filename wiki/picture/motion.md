[Home](../../README.md) · [Picture quality and camera](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Make a moving camera comfortable

**Try this.** Run around a tight corner, stop suddenly and turn back. Check whether the camera clips a wall or drifts past the player. Offer reduced motion.

## On this page

**Try first** · [A following camera feels stiff](#item-518) — Camera Lag / Smoothing

**If the problem persists** · [The camera passes through walls](#item-357) — Camera collision / spring arm

**Go deeper** · [Reduce motion for comfort](#item-408) — Reduced motion and flash controls

[Camera Lag / Smoothing](#item-518) · [Camera Look-Ahead](#item-519) · [Camera collision / spring arm](#item-357) · [Camera Shake](#item-462) · [Screen Shake](#item-517) · [Motion Blur](#item-452) · [Per-Object Motion Blur](#item-453) · [Reduced motion and flash controls](#item-408)

<a name="item-518"></a>

## Camera Lag / Smoothing

**In short** — Lets the camera catch up gently so every little footstep doesn’t jolt the view.

[![Camera Lag / Smoothing. A, left — The courier stays under the center mark through the reversal. B, right — The camera catches up after the courier turns and stops.](../../comparisons/previews/518.png)](../../comparisons/518.gif)

<!-- capture 518 -->
**Gameplay** · [Watch the GIF](../../comparisons/518.gif)

| A · Follow the courier instantly | B · Smooth the camera turn |
| --- | --- |
| The courier stays under the center mark through the reversal. | The camera catches up after the courier turns and stops. |

Watch the gap between the helmet and the center mark close after the stop. Following a fraction of the remaining distance each tick trades quicker framing for gentler movement.

`./capture --play 518` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#camera-lag-smoothing) · [↑ All options](#on-this-page)

<a name="item-519"></a>

## Camera Look-Ahead

**In short** — Shows more space in front of the player to give them time to react.

[![Camera Look-Ahead. A, left — The right and left spikes enter later. B, right — A shift toward travel reveals each hazard sooner.](../../comparisons/previews/519.png)](../../comparisons/519.gif)

<!-- capture 519 -->
**Gameplay** · [Watch the GIF](../../comparisons/519.gif)

| A · Centered camera | B · Look ahead in travel direction |
| --- | --- |
| The right and left spikes enter later. | A shift toward travel reveals each hazard sooner. |

Compare the first visible tick for the red spikes before and after the turn. Looking ahead gives up some view behind the courier at the same running speed.

`./capture --play 519` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#camera-look-ahead) · [↑ All options](#on-this-page)

<a name="item-357"></a>

## Camera collision / spring arm

**In short** — Pulls a following camera closer when a wall would come between it and the player.

[![Camera collision / spring arm. A, left — The following camera stays behind the courtyard wall and loses the courier. B, right — The camera moves in front of the wall while the courier rounds the corner.](../../comparisons/previews/357.png)](../../comparisons/357.gif)

<!-- capture 357 -->
**Gameplay** · [Watch the GIF](../../comparisons/357.gif)

| A · Wall blocks the camera | B · Camera pulls forward |
| --- | --- |
| The following camera stays behind the courtyard wall and loses the courier. | The camera moves in front of the wall while the courier rounds the corner. |

Watch the camera line shorten in the overhead view just as the brick wall crosses the route. A line from the courier to the desired camera position tests a padded wall and shortens the arm on contact.

`./capture --play 357` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/screen.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-462"></a>

## Camera Shake

**In short** — Moves the virtual camera to suggest force or footsteps. An intensity slider lets players tone it down.

[![Camera Shake. A, left — The post stays under the crosshair and the trace stays flat. B, right — The view shifts at contact and settles as the trace falls.](../../comparisons/previews/462.png)](../../comparisons/462.gif)

<!-- capture 462 -->
**Gameplay** · [Watch the GIF](../../comparisons/462.gif)

| A · Camera stays still | B · Camera shakes on impact |
| --- | --- |
| The post stays under the crosshair and the trace stays flat. | The view shifts at contact and settles as the trace falls. |

Watch the fixed crosshair and the height of the camera displacement trace after tick 40. The shake lasts 27 ticks and example 408 shows the reduced-motion option.

`./capture --play 462` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#camera-shake) · [↑ All options](#on-this-page)

<a name="item-517"></a>

## Screen Shake

**In short** — Briefly moves the view to make an impact, like a punch, feel stronger. Players may need a way to reduce the shake.

[![Screen Shake. A, left — The striped fence post stays aligned with the fixed mark. B, right — The post and the whole scene shift together and settle.](../../comparisons/previews/517.png)](../../comparisons/517.gif)

<!-- capture 517 -->
**Gameplay** · [Watch the GIF](../../comparisons/517.gif)

| A · Steady view | B · Brief screen jolt |
| --- | --- |
| The striped fence post stays aligned with the fixed mark. | The post and the whole scene shift together and settle. |

Watch the striped post under the fixed mark at the upper right as the punch lands. Example 408 gives a still preview of the camera shift, which lasts 27 ticks in this replay.

`./capture --play 517` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#screen-shake) · [↑ All options](#on-this-page)

<a name="item-452"></a>

## Motion Blur

**In short** — Smears moving details along their path to suggest the time a camera shutter stays open.

[![Motion Blur. A, left — The frame stays sharp through the pan. B, right — The picture smears fastest in mid-pan and clears at rest.](../../comparisons/previews/452.png)](../../comparisons/452.gif)

<!-- capture 452 -->
**Gameplay** · [Watch the GIF](../../comparisons/452.gif)

| A · Sharp camera pan | B · Velocity-based camera blur |
| --- | --- |
| The frame stays sharp through the pan. | The picture smears fastest in mid-pan and clears at rest. |

Compare tower edges during the turn and after the camera stops. This camera-only approximation uses the screen motion of one fixed landmark across the frame.

`./capture --play 452` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/lens.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#motion-blur) · [↑ All options](#on-this-page)

<a name="item-453"></a>

## Per-Object Motion Blur

**In short** — Uses each object’s movement to decide how far and in which direction to blur it. Spinning spokes can blur while the parked car stays sharp.

[![Per-Object Motion Blur. A, left — The rear spokes stay distinct as the parked car spins its wheel. B, right — Only the rear spokes spread over the angle swept during an exposure.](../../comparisons/previews/453.png)](../../comparisons/453.gif)

<!-- capture 453 -->
**Gameplay** · [Watch the GIF](../../comparisons/453.gif)

| A · Sharp spinning spokes | B · Rear spokes blurred |
| --- | --- |
| The rear spokes stay distinct as the parked car spins its wheel. | Only the rear spokes spread over the angle swept during an exposure. |

Compare the frozen rear wheel above the hood, then check the front wheel and brickwork. The wheel uses a calculated shutter interval while the camera and car body stay fixed.

`./capture --play 453` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/screen.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#per-object-motion-blur) · [↑ All options](#on-this-page)

<a name="item-408"></a>

## Reduced motion and flash controls

**In short** — Let players tone down camera bob, shake, blur and rapid flashes separately.

![Reduced motion and flash controls. A, left — The view holds steady and the hit light stays off. B, right — The post shifts and a brief warm light illuminates the crate.](../../comparisons/408.png)

<!-- capture 408 -->
**Gameplay**

| A · Motion and light reduced | B · Single impact preview |
| --- | --- |
| The view holds steady and the hit light stays off. | The post shifts and a brief warm light illuminates the crate. |

Compare the fixed crosshair against the striped post and look at the wood beside the glove. In play, press Up to replay motion alone or Down to replay light alone.

`./capture --play 408` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

## Further reading

[Physics timing](https://gafferongames.com/post/fix_your_timestep/) · [Interpolation](https://docs.godotengine.org/en/stable/tutorials/physics/interpolation/physics_interpolation_introduction.html) · [Collisions and sensors](https://box2d.org/documentation/) · [Camera collision](https://docs.godotengine.org/en/stable/tutorials/3d/spring_arm.html) · [Exposure, glow and tone mapping](https://docs.godotengine.org/en/stable/tutorials/3d/environment_and_post_processing.html) · [Game Accessibility Guidelines](https://gameaccessibilityguidelines.com/basic/) · [Visual comfort](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/117)

---

[← Choose what the player can see](framing.md) · [Picture quality and camera](README.md) · [A–Z](../../INDEX.md)

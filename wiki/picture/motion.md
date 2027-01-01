[Home](../../README.md) · [Picture quality and camera](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Make a moving camera comfortable

**Try this.** Run around a tight corner, stop suddenly and turn back. Check whether the camera clips a wall or drifts past the player. Offer reduced motion.

## On this page

[Camera Lag / Smoothing](#item-518) · [Camera Look-Ahead](#item-519) · [Camera collision / spring arm](#item-357) · [Camera Shake](#item-462) · [Screen Shake](#item-517) · [Motion Blur](#item-452) · [Per-Object Motion Blur](#item-453) · [Reduced motion and flash controls](#item-408)

The examples show the goal each option shares. Engines and devices can produce different results. Compare one option at a time in the same scene.

<a name="item-518"></a>

## Camera Lag / Smoothing

**In short** — Lets the camera catch up gently so every little footstep doesn’t jolt the view.

![Camera Lag / Smoothing GIF. Without on the left, with on the right.](../../comparisons/518.gif)

<!-- capture 518 -->
**Game capture** · [Replay 518](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)

Watch the camera when the courier reverses direction.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#camera-lag-smoothing) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-519"></a>

## Camera Look-Ahead

**In short** — Shows more space in front of the player to give them time to react.

![Camera Look-Ahead GIF. Without on the left, with on the right.](../../comparisons/519.gif)

<!-- capture 519 -->
**Game capture** · [Replay 519](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)

Watch the camera when the courier reverses direction.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#camera-look-ahead) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-357"></a>

## Camera collision / spring arm

**In short** — Pulls a following camera closer when a wall would come between it and the player.

![Camera collision / spring arm. Without — Wall between lens and player. With — Camera moves in front of wall.](../../comparisons/357.png)

<!-- capture 357 -->
*Illustration* · [Contribute footage for 357](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-462"></a>

## Camera Shake

**In short** — Moves the virtual camera to suggest force or footsteps. An intensity slider lets players tone it down.

![Camera Shake GIF. Without on the left, with on the right.](../../comparisons/462.gif)

<!-- capture 462 -->
**Game capture** · [Replay 462](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)

Follow the courier and camera at the moment of impact.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#camera-shake) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-517"></a>

## Screen Shake

**In short** — Nudges the picture when something happens, like a heavy landing. Give players a way to reduce it.

![Screen Shake GIF. Without on the left, with on the right.](../../comparisons/517.gif)

<!-- capture 517 -->
**Game capture** · [Replay 517](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)

Follow the courier and camera at the moment of impact.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#screen-shake) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-452"></a>

## Motion Blur

**In short** — Smears moving details along their path to suggest the time a camera shutter stays open.

![Motion Blur GIF. Without on the left, with on the right.](../../comparisons/452.gif)

<!-- capture 452 -->
**Game capture** · [Replay 452](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)

Watch the screen effect during the replay.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#motion-blur) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-453"></a>

## Per-Object Motion Blur

**In short** — Blurs a spinning wheel while the camera and background stay still.

![Per-Object Motion Blur. Without — Runner completely sharp. With — Only the moving runner streaks.](../../comparisons/453.png)

<!-- capture 453 -->
*Illustration* · [Contribute footage for 453](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#per-object-motion-blur) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-408"></a>

## Reduced motion and flash controls

**In short** — Let players tone down camera bob, shake, blur and rapid flashes separately.

![Reduced motion and flash controls GIF. Without on the left, with on the right.](../../comparisons/408.gif)

<!-- capture 408 -->
**Game capture** · [Replay 408](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)

Compare flash and camera movement during the hit.
<!-- /capture -->

[↑ Top](#on-this-page)

## Further reading

[Physics timing](https://gafferongames.com/post/fix_your_timestep/) · [Interpolation](https://docs.godotengine.org/en/stable/tutorials/physics/interpolation/physics_interpolation_introduction.html) · [Collisions and sensors](https://box2d.org/documentation/) · [Camera collision](https://docs.godotengine.org/en/stable/tutorials/3d/spring_arm.html) · [Exposure, glow and tone mapping](https://docs.godotengine.org/en/stable/tutorials/3d/environment_and_post_processing.html) · [Game Accessibility Guidelines](https://gameaccessibilityguidelines.com/basic/) · [Visual comfort](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/117)

---

[← Choose what the player can see](framing.md) · [Picture quality and camera](README.md) · [A–Z](../../INDEX.md)

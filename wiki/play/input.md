[Home](../../README.md) · [Controls, game feel and accessibility](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Make buttons and aiming feel right

**Try this.** Tap jump just before landing and just after leaving a ledge. Then try light stick movements. Check for both unwanted drift and missed input.

## On this page

[Responsive Controls](#item-525) · [Coyote Time](#item-520) · [Input Buffering](#item-521) · [Animation Canceling](#item-522) · [Input mapping and rebinding](#item-396) · [Stick dead zones](#item-397) · [Sensitivity and response curves](#item-398) · [Gyro aiming](#item-399) · [Aim slowdown and magnetism](#item-400) · [Hold / toggle options](#item-401)

<a name="item-525"></a>

## Responsive Controls

**In short** — Make the character react promptly and predictably to what the player does.

![Responsive Controls GIF. Without on the left, with on the right.](../../comparisons/525.gif)

<!-- capture 525 -->
**Game capture** · [Replay 525](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)

The same stick changes direction with a twelve-tick input queue or immediate response.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#responsive-controls) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-520"></a>

## Coyote Time

**In short** — Lets a jump still count just after you’ve run off a ledge.

![Coyote Time GIF. Without on the left, with on the right.](../../comparisons/520.gif)

<!-- capture 520 -->
**Game capture** · [Replay 520](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)

The jump button is pressed four ticks after walking off the edge. The right view grants seven ticks of grace.
<!-- /capture -->

Compare [Input Buffering](../../wiki/play/input.md#item-521) · [Responsive Controls](../../wiki/play/input.md#item-525) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#coyote-time) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-521"></a>

## Input Buffering

**In short** — Remembers a button pressed a little early, like a jump tapped just before landing.

![Input Buffering GIF. Without on the left, with on the right.](../../comparisons/521.gif)

<!-- capture 521 -->
**Game capture** · [Replay 521](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)

The button is pressed just before landing. The right view remembers it for nine ticks.
<!-- /capture -->

Compare [Coyote Time](../../wiki/play/input.md#item-520) · [Animation Canceling](../../wiki/play/input.md#item-522) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#input-buffering) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-522"></a>

## Animation Canceling

**In short** — Lets players interrupt one move with another at chosen moments, like dodging out of a swing.

![Animation Canceling GIF. Without on the left, with on the right.](../../comparisons/522.gif)

<!-- capture 522 -->
**Game capture** · [Replay 522](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)

Cancel the attack’s recovery with a movement input.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#animation-canceling) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-396"></a>

## Input mapping and rebinding

**In short** — Connect actions like jump to buttons so players can choose the keyboard, controller or layout that works for them.

![Input mapping and rebinding GIF. Without on the left, with on the right.](../../comparisons/396.gif)

<!-- capture 396 -->
**Game capture** · [Replay 396](../../game/README.md#play-a-comparison) · [Scene code](../../game/pixels.gd)

Watch the controls, cues or targeting during the run.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-397"></a>

## Stick dead zones

**In short** — Ignore tiny stick movements near the center to prevent drift. Too large a zone makes aiming feel unresponsive.

![Stick dead zones GIF. Without on the left, with on the right.](../../comparisons/397.gif)

<!-- capture 397 -->
**Game capture** · [Replay 397](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)

Replay the same stick deflection with a different response.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-398"></a>

## Sensitivity and response curves

**In short** — Decide how much the camera moves for a given input, allowing both careful aiming and fast turns.

![Sensitivity and response curves GIF. Without on the left, with on the right.](../../comparisons/398.gif)

<!-- capture 398 -->
**Game capture** · [Replay 398](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)

Replay the same stick deflection with a different response.
<!-- /capture -->

Compare [Stick dead zones](../../wiki/play/input.md#item-397) · [Aim slowdown and magnetism](../../wiki/play/input.md#item-400) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-399"></a>

## Gyro aiming

**In short** — Lets players fine-tune their aim by tilting the controller or device.

![Gyro aiming. Without — Only the stick changes aim. With — Tilt for small corrections.](../../comparisons/399.png)

<!-- capture 399 -->
*Illustration* · [Contribute footage for 399](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-400"></a>

## Aim slowdown and magnetism

**In short** — Gently slow the aim near a target or bend a near miss toward it. Make the strength adjustable.

![Aim slowdown and magnetism GIF. Without on the left, with on the right.](../../comparisons/400.gif)

<!-- capture 400 -->
**Game capture** · [Replay 400](../../game/README.md#play-a-comparison) · [Scene code](../../game/pixels.gd)

Watch the controls, cues or targeting during the run.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-401"></a>

## Hold / toggle options

**In short** — Let players choose between holding a button to crouch and tapping once to stay crouched.

![Hold / toggle options GIF. Without on the left, with on the right.](../../comparisons/401.gif)

<!-- capture 401 -->
**Game capture** · [Replay 401](../../game/README.md#play-a-comparison) · [Scene code](../../game/pixels.gd)

Watch the controls, cues or targeting during the run.
<!-- /capture -->

[↑ Top](#on-this-page)

## Further reading

[Game Accessibility Guidelines](https://gameaccessibilityguidelines.com/basic/) · [Visual comfort](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/117)

---

[Controls, game feel and accessibility](README.md) · [A–Z](../../INDEX.md) · [Make hits, dodges and warnings feel fair →](combat.md)

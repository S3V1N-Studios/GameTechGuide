[Home](../../README.md) · [Controls, game feel and accessibility](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Make buttons and aiming feel right

**Try this.** Tap jump just before landing and just after leaving a ledge. Then try light stick movements. Check for both unwanted drift and missed input.

## On this page

**Try first** · [Missed jump just after the edge](#item-520) — Coyote Time

**If the problem persists** · [Jump pressed before landing](#item-521) — Input Buffering

**Go deeper** · [A stick drifts at rest](#item-397) — Stick dead zones

[Responsive Controls](#item-525) · [Coyote Time](#item-520) · [Input Buffering](#item-521) · [Animation Canceling](#item-522) · [Input mapping and rebinding](#item-396) · [Stick dead zones](#item-397) · [Sensitivity and response curves](#item-398) · [Gyro aiming](#item-399) · [Aim slowdown and magnetism](#item-400) · [Hold / toggle options](#item-401)

<a name="item-525"></a>

## Responsive Controls

**In short** — Make the character react promptly and predictably to what the player does.

[![Responsive Controls. A, left — The courier keeps going right for 12 ticks after the stick turns left. B, right — The courier reverses at the same tick as the stick.](../../comparisons/previews/525.png)](../../comparisons/525.gif)

<!-- capture 525 -->
**Gameplay** · [Watch the GIF](../../comparisons/525.gif)

| A · Delayed reversal | B · Turn with the stick |
| --- | --- |
| The courier keeps going right for 12 ticks after the stick turns left. | The courier reverses at the same tick as the stick. |

Watch the big arrow at tick 60 and compare the first leftward step on the clock. The queued turn adds 200 ms at 60 game ticks per second.

`./capture --play 525` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#responsive-controls) · [↑ All options](#on-this-page)

<a name="item-520"></a>

## Coyote Time

**In short** — Lets a jump still count just after you’ve run off a ledge.

[![Coyote Time. A, left — The courier walks off the edge and misses a jump pressed four ticks later. B, right — The same jump clears the gap and lands on the far side.](../../comparisons/previews/520.png)](../../comparisons/520.gif)

<!-- capture 520 -->
**Gameplay** · [Watch the GIF](../../comparisons/520.gif)

| A · Too late to jump | B · Seven ticks of grace |
| --- | --- |
| The courier walks off the edge and misses a jump pressed four ticks later. | The same jump clears the gap and lands on the far side. |

Watch for the gold jump mark just beyond the lip and compare the landings. The game accepts jumps for seven ticks after leaving the ground, about 117 ms at 60 ticks per second.

`./capture --play 520` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)
<!-- /capture -->

**Related choices**

- [Input Buffering](../../wiki/play/input.md#item-521) — Remembers a button pressed a little early, like a jump tapped just before landing.
- [Responsive Controls](../../wiki/play/input.md#item-525) — Make the character react promptly and predictably to what the player does.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#coyote-time) · [↑ All options](#on-this-page)

<a name="item-521"></a>

## Input Buffering

**In short** — Remembers a button pressed a little early, like a jump tapped just before landing.

[![Input Buffering. A, left — The courier lands and stays on the lower deck. B, right — The stored press launches a jump as soon as the courier can jump again.](../../comparisons/previews/521.png)](../../comparisons/521.gif)

<!-- capture 521 -->
**Gameplay** · [Watch the GIF](../../comparisons/521.gif)

| A · Early tap discarded | B · Remember the tap |
| --- | --- |
| The courier lands and stays on the lower deck. | The stored press launches a jump as soon as the courier can jump again. |

Watch for the gold tap just before touchdown and compare the final height. The buffer keeps a press for up to nine ticks and this one waits four ticks before use.

`./capture --play 521` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)
<!-- /capture -->

**Related choices**

- [Coyote Time](../../wiki/play/input.md#item-520) — Lets a jump still count just after you’ve run off a ledge.
- [Animation Canceling](../../wiki/play/input.md#item-522) — Lets players interrupt one move with another at chosen moments, like dodging out of a swing.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#input-buffering) · [↑ All options](#on-this-page)

<a name="item-522"></a>

## Animation Canceling

**In short** — Lets players interrupt one move with another at chosen moments, like dodging out of a swing.

[![Animation Canceling. A, left — The dodge waits until tick 80 while the blade returns. B, right — The same dodge starts halfway through recovery at tick 60.](../../comparisons/previews/522.png)](../../comparisons/522.gif)

<!-- capture 522 -->
**Gameplay** · [Watch the GIF](../../comparisons/522.gif)

| A · Finish recovery before dodging | B · Dodge cancels recovery |
| --- | --- |
| The dodge waits until tick 80 while the blade returns. | The same dodge starts halfway through recovery at tick 60. |

Follow the blade into recovery and compare when the courier lunges. Only the recovery portion of this swing can be interrupted.

`./capture --play 522` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#animation-canceling) · [↑ All options](#on-this-page)

<a name="item-396"></a>

## Input mapping and rebinding

**In short** — Connect actions like jump to buttons so players can choose the keyboard, controller or layout that works for them.

[![Input mapping and rebinding. A, left — Pressing W leaves the courier on the ground. B, right — Pressing W sends the courier into the air.](../../comparisons/previews/396.png)](../../comparisons/396.gif)

<!-- capture 396 -->
**Gameplay** · [Watch the GIF](../../comparisons/396.gif)

| A · Jump assigned to Space | B · Jump reassigned to W |
| --- | --- |
| Pressing W leaves the courier on the ground. | Pressing W sends the courier into the air. |

Watch the binding change before the menu closes and the W key lights up. The replay changes the jump binding and then sends both views the same key press.

`./capture --play 396` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/pixels.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-397"></a>

## Stick dead zones

**In short** — Ignore tiny stick movements near the center to prevent drift. Too large a zone makes aiming feel unresponsive.

[![Stick dead zones. A, left — A small stick offset makes the courier drift away from the line. B, right — The courier stays on the line until the stick moves farther.](../../comparisons/previews/397.png)](../../comparisons/397.gif)

<!-- capture 397 -->
**Gameplay** · [Watch the GIF](../../comparisons/397.gif)

| A · No dead zone | B · Dead zone of 0.23 |
| --- | --- |
| A small stick offset makes the courier drift away from the line. | The courier stays on the line until the stick moves farther. |

Compare the boots at a stick reading of 0.18 and again when it reaches 0.68. A wider dead zone also filters out some small intentional movements.

`./capture --play 397` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-398"></a>

## Sensitivity and response curves

**In short** — Sensitivity sets how fast you aim. A response curve can make small stick movements precise while keeping full turns fast.

[![Sensitivity and response curves. A, left — The reticle moves at 46% of full speed with the stick at 0.46. B, right — The same input produces about 21% of full speed.](../../comparisons/previews/398.png)](../../comparisons/398.gif)

<!-- capture 398 -->
**Gameplay** · [Watch the GIF](../../comparisons/398.gif)

| A · Linear aim speed | B · Squared aim speed |
| --- | --- |
| The reticle moves at 46% of full speed with the stick at 0.46. | The same input produces about 21% of full speed. |

Track the crosshair and the dot on the curve as the stick goes from partial to full tilt. The graph maps stick tilt to aiming speed, with the same top speed at full tilt.

`./capture --play 398` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)
<!-- /capture -->

**Related choices**

- [Stick dead zones](../../wiki/play/input.md#item-397) — Ignore tiny stick movements near the center to prevent drift. Too large a zone makes aiming feel unresponsive.
- [Aim slowdown and magnetism](../../wiki/play/input.md#item-400) — Slowdown reduces aiming speed near a target. Magnetism nudges the aim or shot toward the target.

[↑ All options](#on-this-page)

<a name="item-399"></a>

## Gyro aiming

**In short** — Lets players fine-tune their aim by tilting the controller or device.

[![Gyro aiming. A, left — The stick leaves the sight 48 pixels short of center. B, right — The phone turn carries the sight past center and back to within one pixel.](../../comparisons/previews/399.png)](../../comparisons/399.gif)

<!-- capture 399 -->
**Gameplay** · [Watch the GIF](../../comparisons/399.gif)

| A · Stick input only | B · Stick plus recorded gyro |
| --- | --- |
| The stick leaves the sight 48 pixels short of center. | The phone turn carries the sight past center and back to within one pixel. |

Watch the angle trace and the gap to the bullseye after the stick stops. This replay uses one axis from a recorded phone turn in a walking study, with six pixels per degree and aim assist off.

`./capture --play 399` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/strategy.gd)

Adapted from [Accelerometer Gyro Mobile Phone](https://archive.ics.uci.edu/dataset/755/accelerometer+gyro+mobile+phone+dataset) by Abdullah AlSahly (2022), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The game uses [1.1 seconds of phone rotation](../../game/gyro_data.gd) from an activity study as input. The study did not measure aiming skill.
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-400"></a>

## Aim slowdown and magnetism

**In short** — Slowdown reduces aiming speed near a target. Magnetism nudges the aim or shot toward the target.

[![Aim slowdown and magnetism. A, left — Both sights follow the straight input path. B, right — The upper sight slows near the target and the lower sight curves toward it.](../../comparisons/previews/400.png)](../../comparisons/400.gif)

<!-- capture 400 -->
**Gameplay** · [Watch the GIF](../../comparisons/400.gif)

| A · Unassisted aim | B · Slowdown and attraction |
| --- | --- |
| Both sights follow the straight input path. | The upper sight slows near the target and the lower sight curves toward it. |

Follow each mint sight against the white circle showing the original aim. The two lanes isolate the effects and the up and down keys adjust their strength in play.

`./capture --play 400` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/pixels.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-401"></a>

## Hold / toggle options

**In short** — Choose whether to hold a button to run or tap once to start and again to stop.

[![Hold / toggle options. A, left — The courier stops on each release. B, right — The courier runs after the first release and stops on the next press.](../../comparisons/previews/401.png)](../../comparisons/401.gif)

<!-- capture 401 -->
**Gameplay** · [Watch the GIF](../../comparisons/401.gif)

| A · Hold Space to run | B · Tap Space to toggle running |
| --- | --- |
| The courier stops on each release. | The courier runs after the first release and stops on the next press. |

When the first gold bar stops growing, watch which courier keeps running. Only the first frame of each press changes the toggle.

`./capture --play 401` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/pixels.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

## Further reading

[Game Accessibility Guidelines](https://gameaccessibilityguidelines.com/basic/) · [Visual comfort](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/117)

---

[Controls, game feel and accessibility](README.md) · [A–Z](../../INDEX.md) · [Make hits, dodges and warnings feel fair →](combat.md)

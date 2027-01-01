[Home](../../README.md) · [Movement, animation and physics](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Make faces, hair and clothing react

**Try this.** Let a character run, stop and look sideways. Let clothing finish its movement after the body stops. Avoid hair going through the shoulders.

## On this page

**Try first** · [Eyes look lifeless](#item-497) — Eye Shading

**If the problem persists** · [Add an expression](#item-496) — Blend Shapes / Morph Targets

**Go deeper** · [Let clothing follow a turn](#item-492) — Cloth Simulation

[Facial Animation](#item-495) · [Blend Shapes / Morph Targets](#item-496) · [Eye Shading](#item-497) · [Skin Shading](#item-498) · [Hair / Groom](#item-493) · [Strand Hair](#item-494) · [Cloth Simulation](#item-492) · [Secondary Motion](#item-499) · [Ragdoll](#item-490) · [Physical Animation](#item-491)

<a name="item-495"></a>

## Facial Animation

**In short** — Moves features like brows, eyelids and lips to express emotion or match speech.

[![Facial Animation. A, left — The courier turns with both eyes open. B, right — The same head turn includes a slow blink and a quicker one.](../../comparisons/previews/495.png)](../../comparisons/495.gif)

<!-- capture 495 -->
**Gameplay** · [Watch the GIF](../../comparisons/495.gif)

| A · Eyes stay open | B · Animated blink |
| --- | --- |
| The courier turns with both eyes open. | The same head turn includes a slow blink and a quicker one. |

Watch the bright eyes narrow to lines under the brim and open again. The eye shader moves the eyelid edges across each eye to show one facial action.

`./capture --play 495` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/rig.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#facial-animation) · [↑ All options](#on-this-page)

<a name="item-496"></a>

## Blend Shapes / Morph Targets

**In short** — Mix alternate versions of a shape, like blending a neutral face with a smile.

[![Blend Shapes / Morph Targets. A, left — The mouth corners stay level. B, right — The corners rise as the smile weight increases.](../../comparisons/previews/496.png)](../../comparisons/496.gif)

<!-- capture 496 -->
**Gameplay** · [Watch the GIF](../../comparisons/496.gif)

| A · Neutral mouth | B · Blend toward a smile |
| --- | --- |
| The mouth corners stay level. | The corners rise as the smile weight increases. |

Compare the corners at zero, half and full weight while the chin stays still. The smile weight controls how far each point on the mouth moves toward its smiling position.

`./capture --play 496` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/motion.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#blend-shapes-morph-targets) · [↑ All options](#on-this-page)

<a name="item-497"></a>

## Eye Shading

**In short** — Models how light reflects from the eye’s curved, moist surface, creating a moving glint.

[![Eye Shading. A, left — The iris pattern lies on the outer surface. B, right — A bright reflection moves over an iris behind the curved surface.](../../comparisons/previews/497.png)](../../comparisons/497.gif)

<!-- capture 497 -->
**Gameplay** · [Watch the GIF](../../comparisons/497.gif)

| A · Diffuse eye | B · Reflection and refraction |
| --- | --- |
| The iris pattern lies on the outer surface. | A bright reflection moves over an iris behind the curved surface. |

Follow the white glint across the top of the eye and compare the size of the dark pupil. The shader bends viewing rays at one curved surface to find the iris on a flat layer behind it.

`./capture --play 497` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/rig.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#eye-shading) · [↑ All options](#on-this-page)

<a name="item-498"></a>

## Skin Shading

**In short** — Models how light reflects off skin and spreads beneath it. Thin areas like the edge of an ear can glow when lit from behind.

[![Skin Shading. A, left — The ear catches a small surface highlight. B, right — The thin edge also glows warm red under the passing light.](../../comparisons/previews/498.png)](../../comparisons/498.gif)

<!-- capture 498 -->
**Gameplay** · [Watch the GIF](../../comparisons/498.gif)

| A · Opaque ear | B · Thin rim transmits light |
| --- | --- |
| The ear catches a small surface highlight. | The thin edge also glows warm red under the passing light. |

Look just beyond the sharp glint for the soft band of light along the rim. The shader spreads red light farther through a thin surface while keeping the reflection sharp.

`./capture --play 498` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/motion.gd)
<!-- /capture -->

**Related choices**

- [Subsurface Scattering (SSS)](../../wiki/surfaces/coatings.md#item-114) — Lets light enter a material and come out nearby, giving skin or wax a soft glow.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#skin-shading) · [↑ All options](#on-this-page)

<a name="item-493"></a>

## Hair / Groom

**In short** — Describes the shape, direction and clumping of hair or fur so it follows a chosen style.

![Hair / Groom. A, left — Hairs fall straight down from evenly spaced roots. B, right — Hairs follow curved guides and gather into tapered locks.](../../comparisons/493.png)

<!-- capture 493 -->
**Gameplay**

| A · Straight rows | B · Parted locks |
| --- | --- |
| Hairs fall straight down from evenly spaced roots. | Hairs follow curved guides and gather into tapered locks. |

Trace the mint lines from the gold root markers and compare how the hair parts down the middle. Both styles start with the same 680 roots on the curved scalp, and the lines show the outer layer’s guides.

`./capture --play 493` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/rig.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#hair-groom) · [↑ All options](#on-this-page)

<a name="item-494"></a>

## Strand Hair

**In short** — Draws many individual hairs so light can catch fine wisps around the head.

![Strand Hair. A, left — The lock has a smooth, continuous outline. B, right — Fine lit hairs and stray wisps break up the outline.](../../comparisons/494.png)

<!-- capture 494 -->
**Gameplay**

| A · Solid lock | B · Individual strands |
| --- | --- |
| The lock has a smooth, continuous outline. | Fine lit hairs and stray wisps break up the outline. |

Look for dark gaps between the bright strands at the curved tip on the right. Both versions follow one curved path, but drawing each hair separately gives light more surfaces to catch and costs more triangles.

`./capture --play 494` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/rig.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#strand-hair) · [↑ All options](#on-this-page)

<a name="item-492"></a>

## Cloth Simulation

**In short** — Lets fabric fold, flap and catch on things as the character moves.

[![Cloth Simulation. A, left — The scarf sticks straight out from the collar. B, right — A fold travels along the cloth and the tip settles lower.](../../comparisons/previews/492.png)](../../comparisons/492.gif)

<!-- capture 492 -->
**Gameplay** · [Watch the GIF](../../comparisons/492.gif)

| A · Rigid scarf | B · Cloth in a gust |
| --- | --- |
| The scarf sticks straight out from the collar. | A fold travels along the cloth and the tip settles lower. |

Watch the loose tip lift, twist and settle below the collar after the gust. The scarf is a grid of linked points pinned along one edge, with gravity and a steady breeze beneath the gust.

`./capture --play 492` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/rig.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#cloth-simulation) · [↑ All options](#on-this-page)

<a name="item-499"></a>

## Secondary Motion

**In short** — Adds motion caused by a main action, like a scarf rippling with each running step.

[![Secondary Motion. A, left — The whole scarf rises with the shoulders. B, right — A ripple travels down the trailing cloth.](../../comparisons/previews/499.png)](../../comparisons/499.gif)

<!-- capture 499 -->
**Gameplay** · [Watch the GIF](../../comparisons/499.gif)

| A · Scarf fixed to the coat | B · Scarf follows with a delay |
| --- | --- |
| The whole scarf rises with the shoulders. | A ripple travels down the trailing cloth. |

Watch the gold stripe near the scarf tip as the courier’s shoulders rise and fall. Each section follows an older shoulder height to approximate cloth lag.

`./capture --play 499` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/physics.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#secondary-motion) · [↑ All options](#on-this-page)

<a name="item-490"></a>

## Ragdoll

**In short** — Lets physics take over a jointed body so it tumbles down stairs.

[![Ragdoll. A, left — The entire courier tips as one piece. B, right — The shoulders and knees fold separately down the steps.](../../comparisons/previews/490.png)](../../comparisons/490.gif)

<!-- capture 490 -->
**Gameplay** · [Watch the GIF](../../comparisons/490.gif)

| A · Locked joints | B · Free joints |
| --- | --- |
| The entire courier tips as one piece. | The shoulders and knees fold separately down the steps. |

Follow the knee and shoulder dots through the first two impacts. The simulation keeps the bones connected and limits how far knees and elbows can fold.

`./capture --play 490` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/motion.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#ragdoll) · [↑ All options](#on-this-page)

<a name="item-491"></a>

## Physical Animation

**In short** — Uses simulated forces to follow an animated pose while still reacting to pushes.

[![Physical Animation. A, left — The shoulder ignores the bumper. B, right — The shoulder gives way and returns to its target.](../../comparisons/previews/491.png)](../../comparisons/491.gif)

<!-- capture 491 -->
**Gameplay** · [Watch the GIF](../../comparisons/491.gif)

| A · Follow the pose exactly | B · Spring back after a push |
| --- | --- |
| The shoulder ignores the bumper. | The shoulder gives way and returns to its target. |

Watch the shoulder separate from its pale target and settle back onto it. The moving pad applies torque to the torso and a damped motor pulls it back toward the animated pose.

`./capture --play 491` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/motion.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#physical-animation) · [↑ All options](#on-this-page)

## Further reading

[Skeletons and joints](https://learnopengl.com/Guest-Articles/2020/Skeletal-Animation) · [Motion warping](https://dev.epicgames.com/documentation/unreal-engine/motion-warping-in-unreal-engine)

---

[← Plant feet and connect movements](feet.md) · [Movement, animation and physics](README.md) · [A–Z](../../INDEX.md)

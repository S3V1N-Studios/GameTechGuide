[Home](../../README.md) · [Picture quality and camera](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Control glow, focus and lens effects

**Try this.** Frame a face against bright streetlights. Keep the face readable, then check whether the glow or blur hides a hazard.

## On this page

**Try first** · [Lamps lack a halo](#item-447) — Bloom

**If the problem persists** · [Separate the subject from the background](#item-450) — Depth of Field (DoF)

**Go deeper** · [Shape the out-of-focus lights](#item-451) — Bokeh

[Bloom](#item-447) · [Lens Flare](#item-448) · [Anamorphic Flare](#item-449) · [Depth of Field (DoF)](#item-450) · [Bokeh](#item-451) · [Rack Focus / Focus Pull](#item-467) · [Lens Distortion](#item-457)

<a name="item-447"></a>

## Bloom

**In short** — Spreads a soft halo around bright spots. A sign can look luminous without lighting the wall beside it.

![Bloom. A, left — Each hanging lamp has a crisp boundary. B, right — A glow extends beyond the edges of the bulbs.](../../comparisons/447.png)

<!-- capture 447 -->
**Gameplay**

| A · Bloom off | B · Bloom on |
| --- | --- |
| Each hanging lamp has a crisp boundary. | A glow extends beyond the edges of the bulbs. |

Check the dark background immediately below each lampshade. Bloom spreads bright pixels without changing the light cast on nearby objects.

`./capture --play 447` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/optics.gd)
<!-- /capture -->

**Related choices**

- [Emissive Lighting](../../wiki/lighting/direction.md#item-27) — Lets a glowing surface cast light onto nearby objects. A red panel can light the floor and tint a white ball.
- [Lens Flare](../../wiki/picture/lens.md#item-448) — Adds bright streaks or spots as if a lamp were reflecting inside a camera lens.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#bloom) · [↑ All options](#on-this-page)

<a name="item-448"></a>

## Lens Flare

**In short** — Adds bright streaks or spots as if a lamp were reflecting inside a camera lens.

[![Lens Flare. A, left — The moving bright disk stays compact. B, right — Colored reflections line up with the disk and the center of the view.](../../comparisons/previews/448.png)](../../comparisons/448.gif)

<!-- capture 448 -->
**Gameplay** · [Watch the GIF](../../comparisons/448.gif)

| A · Dusk sun | B · Lens ghosts |
| --- | --- |
| The moving bright disk stays compact. | Colored reflections line up with the disk and the center of the view. |

Follow the smaller spots as the sun moves through the dusk sky. The shader positions synthetic ghosts using the projected light location.

`./capture --play 448` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/lens.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#lens-flare) · [↑ All options](#on-this-page)

<a name="item-449"></a>

## Anamorphic Flare

**In short** — Stretches a bright light into a sideways streak, like a headlight in a widescreen movie.

[![Anamorphic Flare. A, left — A vehicle carries a bright lamp toward the camera. B, right — A horizontal streak follows the lamp across and down the frame.](../../comparisons/previews/449.png)](../../comparisons/449.gif)

<!-- capture 449 -->
**Gameplay** · [Watch the GIF](../../comparisons/449.gif)

| A · Compact headlamp | B · Anamorphic streak |
| --- | --- |
| A vehicle carries a bright lamp toward the camera. | A horizontal streak follows the lamp across and down the frame. |

Watch where the streak meets the lamp as the vehicle approaches. The shader imitates a lens streak with a narrow horizontal glow.

`./capture --play 449` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/lens.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#anamorphic-flare) · [↑ All options](#on-this-page)

<a name="item-450"></a>

## Depth of Field (DoF)

**In short** — Describes the range of distances that look sharp. With a narrow range, a face can stay sharp while a sign behind it blurs.

![Depth of Field (DoF). A, left — The eyes and the pier sign are both sharp. B, right — The courier stays sharp as the pier sign blurs.](../../comparisons/450.png)

<!-- capture 450 -->
**Gameplay**

| A · Deep focus | B · Focus on the courier |
| --- | --- |
| The eyes and the pier sign are both sharp. | The courier stays sharp as the pier sign blurs. |

Compare the sharp edges of the eyes with the lettering on the right. The focus range is centered on the camera depth of the courier’s eyes.

`./capture --play 450` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/optics.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#depth-of-field-dof) · [↑ All options](#on-this-page)

<a name="item-451"></a>

## Bokeh

**In short** — Describes the appearance of out-of-focus areas. A blurred point of light can take the shape of the lens opening.

![Bokeh. A, left — Distant bulbs spread into round spots. B, right — The same bulbs spread into diamonds.](../../comparisons/451.png)

<!-- capture 451 -->
**Gameplay**

| A · Round aperture | B · Diamond aperture |
| --- | --- |
| Distant bulbs spread into round spots. | The same bulbs spread into diamonds. |

Compare the outlines of the blurred colored lights to the right of the courier. The shader tests 400 aperture positions and averages accepted samples with the center pixel. It excludes the nearby courier from the background blur.

`./capture --play 451` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/optics.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#bokeh) · [↑ All options](#on-this-page)

<a name="item-467"></a>

## Rack Focus / Focus Pull

**In short** — Shifts focus during a shot to guide attention, for example from a courier’s eyes to a distant sign.

[![Rack Focus / Focus Pull. A, left — The courier stays sharp throughout. B, right — The sign sharpens as the courier softens.](../../comparisons/previews/467.png)](../../comparisons/467.gif)

<!-- capture 467 -->
**Gameplay** · [Watch the GIF](../../comparisons/467.gif)

| A · Focus held at the eyes | B · Focus shifts to the sign |
| --- | --- |
| The courier stays sharp throughout. | The sign sharpens as the courier softens. |

Watch the eyes first and then read the pier number at the end. The camera holds at each target before and after the focus pull.

`./capture --play 467` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/optics.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#rack-focus-focus-pull) · [↑ All options](#on-this-page)

<a name="item-457"></a>

## Lens Distortion

**In short** — Bows straight lines outward or inward, as a wide-angle or other imperfect lens can do.

[![Lens Distortion. A, left — Straight beams follow the dashed guides. B, right — The beams bow away from the guides and then bend more subtly.](../../comparisons/previews/457.png)](../../comparisons/457.gif)

<!-- capture 457 -->
**Gameplay** · [Watch the GIF](../../comparisons/457.gif)

| A · Straight rails | B · Lens distortion |
| --- | --- |
| Straight beams follow the dashed guides. | The beams bow away from the guides and then bend more subtly. |

Follow the gap between each guide and the beam at the corners. The shader first exaggerates radial distortion and then reduces its strength.

`./capture --play 457` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/lens.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#lens-distortion) · [↑ All options](#on-this-page)

## Further reading

[Exposure, glow and tone mapping](https://docs.godotengine.org/en/stable/tutorials/3d/environment_and_post_processing.html)

---

[← Give the scene a consistent mood](color.md) · [Picture quality and camera](README.md) · [A–Z](../../INDEX.md) · [Choose what the player can see →](framing.md)

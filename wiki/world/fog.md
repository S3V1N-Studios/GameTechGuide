[Home](../../README.md) · [Worlds, sky and water](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Make mist, haze and light beams

**Try this.** Put a lamp behind a gate. Check whether the beam shows up in the air and whether you can still see the path.

## On this page

**Try first** · [Put mist near the ground](#item-169) — Height Fog

**If the problem persists** · [Show light through gaps](#item-173) — God Rays / Light Shafts

**Go deeper** · [Light the fog itself](#item-171) — Volumetric Fog

[Height Fog](#item-169) · [Exponential Height Fog](#item-170) · [Volumetric Fog](#item-171) · [Froxel Fog](#item-172) · [God Rays / Light Shafts](#item-173) · [Crepuscular Rays](#item-174) · [Dust / Haze](#item-183) · [Heat Shimmer](#item-184)

<a name="item-169"></a>

## Height Fog

**In short** — Ties fog thickness to altitude so valley floors can fill with mist while hilltops stay clear.

![Height Fog. A, left — Mist softens the low ground and the high trees. B, right — The lower slopes fill with mist while the tops stay clear.](../../comparisons/169.png)

<!-- capture 169 -->
**Gameplay**

| A · Mist at every height | B · Mist in the valley |
| --- | --- |
| Mist softens the low ground and the high trees. | The lower slopes fill with mist while the tops stay clear. |

Look from the valley floor up to the treetops on either side. The shader adds up the fog between the camera and each surface so a view above the mist stays clear.

`./capture --play 169` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#height-fog) · [↑ All options](#on-this-page)

<a name="item-170"></a>

## Exponential Height Fog

**In short** — Reduces fog density by the same fraction for each equal rise in height. The biggest change happens near the ground.

![Exponential Height Fog. A, left — Fog density drops by a constant amount per metre. B, right — Fog density drops fastest near the base and more slowly above it.](../../comparisons/170.png)

<!-- capture 170 -->
**Gameplay**

| A · Linear falloff | B · Exponential falloff |
| --- | --- |
| Fog density drops by a constant amount per metre. | Fog density drops fastest near the base and more slowly above it. |

Compare the tower stripes at two, four and six metres above the base. Both profiles start at the same density and the shader sums the fog along each line of sight.

`./capture --play 170` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#exponential-height-fog) · [↑ All options](#on-this-page)

<a name="item-171"></a>

## Volumetric Fog

**In short** — Fills a region of space with mist that scatters light, making the cone of a spotlight visible in midair.

![Volumetric Fog. A, left — The spotlight makes a bright patch on the floor. B, right — A cone of light appears above the floor.](../../comparisons/171.png)

<!-- capture 171 -->
**Gameplay**

| A · Clear workshop air | B · Volumetric fog |
| --- | --- |
| The spotlight makes a bright patch on the floor. | A cone of light appears above the floor. |

Trace the light back from the floor toward the lamp beside the courier. Godot scatters the spotlight through a volume of fog.

`./capture --play 171` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/optics.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#volumetric-fog) · [↑ All options](#on-this-page)

<a name="item-172"></a>

## Froxel Fog

**In short** — Cuts the space in front of the camera into little 3D cells so the game can light fog in patches.

![Froxel Fog. A, left — Light builds up through the fog until it reaches a solid surface. B, right — A top view reveals the same lit cells at different distances.](../../comparisons/172.png)

<!-- capture 172 -->
**Gameplay**

| A · Light through the fog | B · Debug view of a fog slice |
| --- | --- |
| Light builds up through the fog until it reaches a solid surface. | A top view reveals the same lit cells at different distances. |

Follow the widening rows away from the eye to find the brightest cells. The game lights a 24 by 14 by 10 grid and uses scene depth to stop the fog at each visible surface.

`./capture --play 172` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/optics.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#froxel-fog) · [↑ All options](#on-this-page)

<a name="item-173"></a>

## God Rays / Light Shafts

**In short** — Reveal visible beams when light passes through gaps into dusty or misty air.

![God Rays / Light Shafts. A, left — An uninterrupted cone lights the fog. B, right — Shadows from the slats divide the cone into shafts.](../../comparisons/173.png)

<!-- capture 173 -->
**Gameplay**

| A · Open spotlight | B · Slats across the beam |
| --- | --- |
| An uninterrupted cone lights the fog. | Shadows from the slats divide the cone into shafts. |

Look for dark gaps between the bright streaks below the lamp. The same fog and spotlight stay active while three slats move into the light path.

`./capture --play 173` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/optics.gd)
<!-- /capture -->

**Related choices**

- [Crepuscular Rays](../../wiki/world/fog.md#item-174) — Sunbeams become visible when sunlight streams through gaps in trees or clouds and scatters in hazy air.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#god-rays-light-shafts) · [↑ All options](#on-this-page)

<a name="item-174"></a>

## Crepuscular Rays

**In short** — Sunbeams become visible when sunlight streams through gaps in trees or clouds and scatters in hazy air.

![Crepuscular Rays. A, left — Thin haze softens the trees. B, right — Slanted bands of sunlight cross the same haze.](../../comparisons/174.png)

<!-- capture 174 -->
**Gameplay**

| A · Even haze | B · Sunlight through gaps |
| --- | --- |
| Thin haze softens the trees. | Slanted bands of sunlight cross the same haze. |

Trace the bright shafts across the dark trees beside the tower. Sunlight passes through four openings above a local bank of fog and Godot calculates how much light scatters toward the camera.

`./capture --play 174` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)
<!-- /capture -->

**Related choices**

- [God Rays / Light Shafts](../../wiki/world/fog.md#item-173) — Reveal visible beams when light passes through gaps into dusty or misty air.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#crepuscular-rays) · [↑ All options](#on-this-page)

<a name="item-183"></a>

## Dust / Haze

**In short** — Makes air visible by scattering light, softening the view across a dusty road.

![Dust / Haze. A, left — Distant posts stand out against the roadside. B, right — Dust makes each successive pair of posts harder to see.](../../comparisons/183.png)

<!-- capture 183 -->
**Gameplay**

| A · Clear road | B · Dusty road |
| --- | --- |
| Distant posts stand out against the roadside. | Dust makes each successive pair of posts harder to see. |

Compare the closest yellow bands with the bands near the horizon. Distance fog approximates suspended dust across the whole road.

`./capture --play 183` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/optics.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#dust-haze) · [↑ All options](#on-this-page)

<a name="item-184"></a>

## Heat Shimmer

**In short** — Hot air bends light unevenly, making straight lines appear to ripple above a hot surface such as a grate.

[![Heat Shimmer. A, left — The rails stay straight across the view. B, right — A patch of hot air makes the rails waver above the grate.](../../comparisons/previews/184.png)](../../comparisons/184.gif)

<!-- capture 184 -->
**Gameplay** · [Watch the GIF](../../comparisons/184.gif)

| A · Straight rails | B · Heat above the grate |
| --- | --- |
| The rails stay straight across the view. | A patch of hot air makes the rails waver above the grate. |

Compare the rail directly above the glowing bars with its steady ends. The effect shifts nearby screen pixels inside a small mask.

`./capture --play 184` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#heat-shimmer) · [↑ All options](#on-this-page)

---

[← Create skies and a sense of distance](sky.md) · [Worlds, sky and water](README.md) · [A–Z](../../INDEX.md) · [Bring wind and weather into the level →](weather.md)

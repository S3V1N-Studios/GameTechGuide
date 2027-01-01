[Home](../../README.md) · [Worlds, sky and water](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Fill the landscape with life

**Try this.** Walk from grass to a rocky slope. Look for evenly spaced plants, harsh ground seams and leaves that go black against the sky.

## On this page

**Try first** · [Cover a large bare area](#item-207) — Procedural Scattering

**If the problem persists** · [Match plants to the landscape](#item-208) — Biome Rules

**Go deeper** · [Draw a dense grass patch](#item-200) — Grass Instancing

[Procedural Scattering](#item-207) · [Biome Rules](#item-208) · [Ground Cover](#item-209) · [Rocks & Debris Scattering](#item-210) · [Terrain Blending](#item-211) · [Landscape Layers](#item-212) · [Grass Instancing](#item-200) · [Tree Impostors](#item-202) · [Two-Sided Foliage Shading](#item-117) · [Foliage Translucency](#item-203) · [Leaf Backlighting](#item-204)

<a name="item-207"></a>

## Procedural Scattering

**In short** — Places many objects using rules and a little randomness, saving artists from planting every tree.

[![Procedural Scattering. A, left — Sixteen pines stay at fixed positions throughout the replay. B, right — Each new seed places sixteen trees around the path.](../../comparisons/previews/207.png)](../../comparisons/207.gif)

<!-- capture 207 -->
**Gameplay** · [Watch the GIF](../../comparisons/207.gif)

| A · Hand-placed pines | B · Seeded placement |
| --- | --- |
| Sixteen pines stay at fixed positions throughout the replay. | Each new seed places sixteen trees around the path. |

Watch the dots on the treetops when the seed changes from 23 to 24. The placement rule favors the outer edges, leaves room between trees and keeps the path clear.

`./capture --play 207` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/water.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#procedural-scattering) · [↑ All options](#on-this-page)

<a name="item-208"></a>

## Biome Rules

**In short** — Decide what grows where based on conditions like rainfall, altitude and slope.

![Biome Rules. A, left — Grass covers the steep bank and both flat areas. B, right — The steep bank stays bare while both flat areas keep their grass.](../../comparisons/208.png)

<!-- capture 208 -->
**Gameplay**

| A · Grass on every slope | B · Grass on gentle ground |
| --- | --- |
| Grass covers the steep bank and both flat areas. | The steep bank stays bare while both flat areas keep their grass. |

Compare the brown bank in the middle with the ground above and below it. This example uses one biome rule that rejects slopes steeper than 30 degrees.

`./capture --play 208` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/water.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#biome-rules) · [↑ All options](#on-this-page)

<a name="item-209"></a>

## Ground Cover

**In short** — Fills bare ground with small details like twigs, weeds and fallen leaves.

![Ground Cover. A, left — The courier stands on plain green ground. B, right — Twigs, leaves and low weeds break up the surface.](../../comparisons/209.png)

<!-- capture 209 -->
**Gameplay**

| A · Bare ground | B · Low ground cover |
| --- | --- |
| The courier stands on plain green ground. | Twigs, leaves and low weeds break up the surface. |

Use the courier’s boots to judge the size of the small weeds and fallen leaves. These details are decorative and have no collision shapes.

`./capture --play 209` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/water.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#ground-cover) · [↑ All options](#on-this-page)

<a name="item-210"></a>

## Rocks & Debris Scattering

**In short** — Places stones and loose pieces in believable groups, like rubble beneath a cliff.

![Rocks & Debris Scattering. A, left — The cliff meets a clear strip of sand. B, right — Partly buried stones and gravel gather in groups below the cliff.](../../comparisons/210.png)

<!-- capture 210 -->
**Gameplay**

| A · Clear cliff base | B · Clusters of fallen stone |
| --- | --- |
| The cliff meets a clear strip of sand. | Partly buried stones and gravel gather in groups below the cliff. |

Compare the sizes and spacing of the stones at the foot of the rock face. Five scatter centers place the debris without simulating a rockfall.

`./capture --play 210` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/water.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#rocks-and-debris-scattering) · [↑ All options](#on-this-page)

<a name="item-211"></a>

## Terrain Blending

**In short** — Softens the seam where a rock or building meets the ground by mixing their surface details.

![Terrain Blending. A, left — Gray stone meets brown ground along a sharp edge. B, right — Soil color and grain climb the base of the stone.](../../comparisons/211.png)

<!-- capture 211 -->
**Gameplay**

| A · Hard rock and soil boundary | B · Soil blends onto the rock |
| --- | --- |
| Gray stone meets brown ground along a sharp edge. | Soil color and grain climb the base of the stone. |

Check the lower edge where the stone enters the soil. A shader fades from stone to soil near the ground while keeping both meshes separate.

`./capture --play 211` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/optics.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#terrain-blending) · [↑ All options](#on-this-page)

<a name="item-212"></a>

## Landscape Layers

**In short** — Let artists paint or combine grass, dirt, rock and other surfaces across a landscape.

![Landscape Layers. A, left — Grass covers the whole slope. B, right — A dirt trail winds beside a bank of loose rock.](../../comparisons/212.png)

<!-- capture 212 -->
**Gameplay**

| A · Grass only | B · Grass, soil and scree |
| --- | --- |
| Grass covers the whole slope. | A dirt trail winds beside a bank of loose rock. |

Match the orange trail and gray bank in the inset to the slope. The inset shows how much of each material the shader mixes across the hill.

`./capture --play 212` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/optics.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#landscape-layers) · [↑ All options](#on-this-page)

<a name="item-200"></a>

## Grass Instancing

**In short** — Draws a patch of grass as a group of copies of the same blade or clump. Each copy can have its own position, size and angle.

![Grass Instancing. A, left — The scene manages 540 separate grass blades. B, right — One node manages all 540 blades in the same positions.](../../comparisons/200.png)

<!-- capture 200 -->
**Measured in this scene**

| A · One node per blade | B · One group for the patch |
| --- | --- |
| The scene manages 540 separate grass blades. | One node manages all 540 blades in the same positions. |

Look for the same gaps between blades. The node count changes underneath. One large group is easier to manage but may keep unseen grass in the draw list. The draw count includes the rest of the scene.

`./capture --play 200` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/work.gd)
<!-- /capture -->

**Related choices**

- [Instancing](../../wiki/speed/distance.md#item-144) — Draws many copies of one model together while letting each copy have its own position, size or color.
- [Level of Detail (LOD)](../../wiki/speed/distance.md#item-138) — Uses simpler models as objects get smaller on screen.

[Godot automatic instancing](https://docs.godotengine.org/en/stable/tutorials/performance/optimizing_3d_performance.html#use-automatic-instancing) · [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#grass-instancing) · [↑ All options](#on-this-page)

<a name="item-202"></a>

## Tree Impostors

**In short** — Swap distant trees for pictures to keep a forest affordable to draw.

[![Tree Impostors. A, left — Every visible tree has a crown made from triangles. B, right — The far trees share one picture while nearby trees keep their triangles.](../../comparisons/previews/202.png)](../../comparisons/202.gif)

<!-- capture 202 -->
**Gameplay** · [Watch the GIF](../../comparisons/202.gif)

| A · All trees use geometry | B · Distant trees use pictures |
| --- | --- |
| Every visible tree has a crown made from triangles. | The far trees share one picture while nearby trees keep their triangles. |

Compare the two counts as you travel down the path and a tree draws near. The counts describe visible tree representations in this projected forest and do not measure frame rate.

`./capture --play 202` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/land.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#tree-impostors) · [↑ All options](#on-this-page)

<a name="item-117"></a>

## Two-Sided Foliage Shading

**In short** — Lights both sides of a thin leaf so you can see its underside when the leaf flips over.

[![Two-Sided Foliage Shading. A, left — The leaf disappears when its back turns toward you. B, right — The same leaf stays green after it flips.](../../comparisons/previews/117.png)](../../comparisons/117.gif)

<!-- capture 117 -->
**Gameplay** · [Watch the GIF](../../comparisons/117.gif)

| A · Front face only | B · Both faces lit |
| --- | --- |
| The leaf disappears when its back turns toward you. | The same leaf stays green after it flips. |

Follow the tip past the instant the leaf turns edge-on. One thin sheet rotates in both views, and only the treatment of the back face changes.

`./capture --play 117` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/water.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#two-sided-foliage-shading) · [↑ All options](#on-this-page)

<a name="item-203"></a>

## Foliage Translucency

**In short** — Lets light filter through thin leaves, tinting the light you see from underneath.

![Foliage Translucency. A, left — The leaf blocks the bright disk. B, right — Thin tissue transmits more green light than the thicker veins.](../../comparisons/203.png)

<!-- capture 203 -->
**Gameplay**

| A · Opaque leaf | B · Light through thin tissue |
| --- | --- |
| The leaf blocks the bright disk. | Thin tissue transmits more green light than the thicker veins. |

Compare the light beside the middle vein with the light through the vein itself. The shader samples the bright disk at twelve points and uses separate absorption rates for red, green and blue light.

`./capture --play 203` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/water.gd)
<!-- /capture -->

**Related choices**

- [Two-Sided Foliage Shading](../../wiki/world/plants.md#item-117) — Lights both sides of a thin leaf so you can see its underside when the leaf flips over.
- [Leaf Backlighting](../../wiki/world/plants.md#item-204) — Makes leaves glow when you look through them toward the sun.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#foliage-translucency) · [↑ All options](#on-this-page)

<a name="item-204"></a>

## Leaf Backlighting

**In short** — Makes leaves glow when you look through them toward the sun.

[![Leaf Backlighting. A, left — The leaf goes dark as the light moves behind it. B, right — The rim and veins brighten as the light moves behind it.](../../comparisons/previews/204.png)](../../comparisons/204.gif)

<!-- capture 204 -->
**Gameplay** · [Watch the GIF](../../comparisons/204.gif)

| A · Front lighting only | B · Backlighting added |
| --- | --- |
| The leaf goes dark as the light moves behind it. | The rim and veins brighten as the light moves behind it. |

Follow the light direction at the bottom and compare the edges when the bright disk moves behind the leaf. The shader adds a rim and vein pattern according to the angle of the light.

`./capture --play 204` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/water.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#leaf-backlighting) · [↑ All options](#on-this-page)

## Further reading

[PBR basics](https://learnopengl.com/PBR/Theory) · [Detailed material models](https://google.github.io/filament/Filament.md.html)

---

[← Bring wind and weather into the level](weather.md) · [Worlds, sky and water](README.md) · [A–Z](../../INDEX.md) · [Make rivers and oceans move →](water.md)

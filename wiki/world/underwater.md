[Home](../../README.md) · [Worlds, sky and water](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Show depth, reflections and light in water

**Try this.** Stand in shallow water facing a deep pool. Follow the rocks below the surface, the reflected sky and the way a submerged stick bends.

## On this page

**Try first** · [Bend the view through water](#item-189) — Refraction

**If the problem persists** · [Tint deeper water](#item-193) — Depth-Based Water Color

**Go deeper** · [Move the camera underwater](#item-188) — Underwater Fog

[Water Reflections](#item-194) · [Refraction](#item-189) · [Depth-Based Water Color](#item-193) · [Water Caustics](#item-187) · [Underwater Fog](#item-188)

<a name="item-194"></a>

## Water Reflections

**In short** — Show the sky and surroundings on water, with waves breaking the reflected picture into moving pieces.

[![Water Reflections. A, left — Only the water color appears below the tower. B, right — The inverted tower appears first in calm water and then breaks into moving strips.](../../comparisons/previews/194.png)](../../comparisons/194.gif)

<!-- capture 194 -->
**Gameplay** · [Watch the GIF](../../comparisons/194.gif)

| A · Plain water | B · Lighthouse reflection |
| --- | --- |
| Only the water color appears below the tower. | The inverted tower appears first in calm water and then breaks into moving strips. |

Find the red roof at the bottom of the reflection before the waves start. A mirrored copy of the tower supplies the reflection and the shader shifts it as waves pass.

`./capture --play 194` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/water.gd)
<!-- /capture -->

**Related choices**

- [Screen-Space Reflections (SSR)](../../wiki/lighting/mirrors.md#item-66) — Reuses visible pixels for reflections. A mirror can lose an object as soon as it leaves the screen.
- [Planar Reflections](../../wiki/lighting/mirrors.md#item-71) — Draw the scene again from a mirrored camera for a convincing flat mirror or still lake.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#water-reflections) · [↑ All options](#on-this-page)

<a name="item-189"></a>

## Refraction

**In short** — Light changes direction as it passes between materials. That can make a straight post look bent at the waterline.

[![Refraction. A, left — The striped post runs straight through the waterline. B, right — The submerged stripes bend from side to side.](../../comparisons/previews/189.png)](../../comparisons/189.gif)

<!-- capture 189 -->
**Gameplay** · [Watch the GIF](../../comparisons/189.gif)

| A · Straight stripes | B · Distorted under water |
| --- | --- |
| The striped post runs straight through the waterline. | The submerged stripes bend from side to side. |

Compare the two halves of the post as a ripple passes. The shader shifts samples of the visible scene below the waterline, so hidden surfaces cannot appear.

`./capture --play 189` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/water.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#refraction) · [↑ All options](#on-this-page)

<a name="item-193"></a>

## Depth-Based Water Color

**In short** — Uses the amount of water you look through to tint deep pools differently from shallow edges.

![Depth-Based Water Color. A, left — The three white steps share one water tint. B, right — The shallow step stays pale while the deep step darkens to blue.](../../comparisons/193.png)

<!-- capture 193 -->
**Gameplay**

| A · One tint at every depth | B · Tint follows water depth |
| --- | --- |
| The three white steps share one water tint. | The shallow step stays pale while the deep step darkens to blue. |

Compare the top of the 0.25 m step with the top of the 2.4 m step. The labels give vertical depths while the shader measures the distance along the viewing ray under water.

`./capture --play 193` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/water.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#depth-based-water-color) · [↑ All options](#on-this-page)

<a name="item-187"></a>

## Water Caustics

**In short** — Make moving webs of light on a pool floor where ripples concentrate sunlight.

[![Water Caustics. A, left — Each tile keeps its original shade. B, right — A bright web moves over the floor and disappears under the rock.](../../comparisons/previews/187.png)](../../comparisons/187.gif)

<!-- capture 187 -->
**Gameplay** · [Watch the GIF](../../comparisons/187.gif)

| A · Light through still water | B · Light through ripples |
| --- | --- |
| Each tile keeps its original shade. | A bright web moves over the floor and disappears under the rock. |

Follow a bright line as it crosses a tile seam and reaches the rock. The game bends rays through a rippling surface and adds their energy where they land on the pool floor.

`./capture --play 187` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/water.gd)
<!-- /capture -->

**Related choices**

- [RT Caustics](../../wiki/lighting/rays.md#item-87) — Trace how glass or water bends and concentrates light, creating bright patterns like the moving bands on a pool floor.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#water-caustics) · [↑ All options](#on-this-page)

<a name="item-188"></a>

## Underwater Fog

**In short** — Fades distant objects and filters their colors to make the camera feel submerged.

![Underwater Fog. A, left — Rocks retain their colors along the whole channel. B, right — The nearest rock stays clear while distant ones fade to blue-green.](../../comparisons/188.png)

<!-- capture 188 -->
**Gameplay**

| A · Clear underwater view | B · Fog increases with distance |
| --- | --- |
| Rocks retain their colors along the whole channel. | The nearest rock stays clear while distant ones fade to blue-green. |

Compare the large rock on the left with the smaller rocks near the center. Fog begins four meters from the camera and builds with distance.

`./capture --play 188` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/water.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#underwater-fog) · [↑ All options](#on-this-page)

---

[← Make rivers and oceans move](water.md) · [Worlds, sky and water](README.md) · [A–Z](../../INDEX.md)

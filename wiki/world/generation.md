[Home](../../README.md) · [Worlds, sky and water](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Create varied maps with rules

**Try this.** Generate the same level twice with one seed. Change the seed, then walk every route. Check that doors connect and players can reach the exit.

## On this page

**Try first** · [Reproduce the same random level](#item-384) — Seeded generation

**If the problem persists** · [Scattered props overlap](#item-388) — Poisson disk sampling

**Go deeper** · [Make neighboring tiles agree](#item-389) — Wave Function Collapse (WFC)

[Procedural Content Generation (PCG)](#item-546) · [Seeded generation](#item-384) · [Perlin and simplex noise](#item-385) · [Fractal Brownian motion (fBm)](#item-386) · [Voronoi / cellular noise](#item-387) · [Poisson disk sampling](#item-388) · [Wave Function Collapse (WFC)](#item-389) · [Procedural Dungeon Generation](#item-537)

<a name="item-546"></a>

## Procedural Content Generation (PCG)

**In short** — Uses rules to create content like hills, towns or loot instead of placing each piece by hand.

[![Procedural Content Generation (PCG). A, left — The same trees appear on both runs. B, right — Trees and rocks move while the road stays fixed.](../../comparisons/previews/546.png)](../../comparisons/546.gif)

<!-- capture 546 -->
**Gameplay** · [Watch the GIF](../../comparisons/546.gif)

| A · Fixed rows of trees | B · Seeded forest placement |
| --- | --- |
| The same trees appear on both runs. | Trees and rocks move while the road stays fixed. |

Compare the scenery beside the first bend on runs one and two. The generator rejects centers less than 47 pixels apart or within 53 pixels of a road sample.

`./capture --play 546` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#procedural-content-generation-pcg) · [↑ All options](#on-this-page)

<a name="item-384"></a>

## Seeded generation

**In short** — Starts a repeatable sequence of choices from a number, letting players share a world made with the same rules.

[![Seeded generation. A, left — Switching from seed 43 to 42 changes four of the six props. B, right — Reusing seed 43 repeats all six choices.](../../comparisons/previews/384.png)](../../comparisons/384.gif)

<!-- capture 384 -->
**Gameplay** · [Watch the GIF](../../comparisons/384.gif)

| A · New seed for the second build | B · Same seed for both builds |
| --- | --- |
| Switching from seed 43 to 42 changes four of the six props. | Reusing seed 43 repeats all six choices. |

Watch the first crate when the row clears and the second build begins. Each build starts a fresh generator and makes the same six draws in order.

`./capture --play 384` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/garden.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-385"></a>

## Perlin and simplex noise

**In short** — Produce smoothly changing random-looking values for hills, clouds or patches of vegetation.

![Perlin and simplex noise. A, left — Each new height can jump sharply away from its neighbors. B, right — Nearby samples form smoother slopes in both profiles.](../../comparisons/385.png)

<!-- capture 385 -->
**Gameplay**

| A · Independent samples | B · Perlin and OpenSimplex2 |
| --- | --- |
| Each new height can jump sharply away from its neighbors. | Nearby samples form smoother slopes in both profiles. |

Compare each skyline with the light and dark patches in its height map below. The gold dots mark the same sample on the map and the profile, with heights scaled from zero to one.

`./capture --play 385` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/layout.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-386"></a>

## Fractal Brownian motion (fBm)

**In short** — Layers broad and fine noise patterns so a mountain can have ridges and little bumps at the same time.

[![Fractal Brownian motion (fBm). A, left — One noise layer shapes a broad hill. B, right — Each extra layer adds smaller ridges across the same hill.](../../comparisons/previews/386.png)](../../comparisons/386.gif)

<!-- capture 386 -->
**Gameplay** · [Watch the GIF](../../comparisons/386.gif)

| A · One broad layer | B · Five layers in sequence |
| --- | --- |
| One noise layer shapes a broad hill. | Each extra layer adds smaller ridges across the same hill. |

Watch the crest develop finer bumps as the layer count rises. Each new Perlin layer doubles the frequency and uses 56 percent of the previous strength.

`./capture --play 386` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/layout.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-387"></a>

## Voronoi / cellular noise

**In short** — Divides a surface into regions by assigning each spot to the nearest scattered point. A border forms where two points are equally close.

[![Voronoi / cellular noise. A, left — Nearby dots contribute to a smooth blend. B, right — Each location takes the color of the nearest seed.](../../comparisons/previews/387.png)](../../comparisons/387.gif)

<!-- capture 387 -->
**Gameplay** · [Watch the GIF](../../comparisons/387.gif)

| A · Blended colors | B · Nearest seed wins |
| --- | --- |
| Nearby dots contribute to a smooth blend. | Each location takes the color of the nearest seed. |

Watch the gold ring cross a dark border and follow the line to the new nearest dot. The shader compares distances to thirteen dots at every pixel and the arrow keys move one dot.

`./capture --play 387` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/layout.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-388"></a>

## Poisson disk sampling

**In short** — Scatters points with a minimum gap, keeping trees from piling up or lining up in a grid.

![Poisson disk sampling. A, left — Other centers fall inside the two gold circles. B, right — Each gold circle contains only its marked center.](../../comparisons/388.png)

<!-- capture 388 -->
**Gameplay**

| A · 48 independent centers | B · 48 centers with a minimum gap |
| --- | --- |
| Other centers fall inside the two gold circles. | Each gold circle contains only its marked center. |

Count the neighboring centers inside each ring, ignoring the outer edges of the plants. Both plots accept 48 points and the second rejects candidates within 0.78 m of any accepted point.

`./capture --play 388` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/water.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-389"></a>

## Wave Function Collapse (WFC)

**In short** — Builds a map by choosing one tile at a time. Each choice rules out incompatible neighbors, so roads can line up across tile edges.

[![Wave Function Collapse (WFC). A, left — The first choice leaves neighboring tiles unrestricted. B, right — Each exit limits the next tile to matching roads.](../../comparisons/previews/389.png)](../../comparisons/389.gif)

<!-- capture 389 -->
**Gameplay** · [Watch the GIF](../../comparisons/389.gif)

| A · Independent road tiles | B · Roads follow neighbor rules |
| --- | --- |
| The first choice leaves neighboring tiles unrestricted. | Each exit limits the next tile to matching roads. |

Watch the four counts around the center tile fall from 16 to 8, then look for broken roads on the finished map. This small tile set permits dead ends inside a tile and checks connections at tile edges.

`./capture --play 389` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/land.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-537"></a>

## Procedural Dungeon Generation

**In short** — Arranges rooms, passages and encounters by rules so each run can give you a different map.

[![Procedural Dungeon Generation. A, left — The same six rooms and doors appear twice. B, right — The passage shifts from the left side to the right.](../../comparisons/previews/537.png)](../../comparisons/537.gif)

<!-- capture 537 -->
**Gameplay** · [Watch the GIF](../../comparisons/537.gif)

| A · Repeat a fixed dungeon | B · Generate connected rooms |
| --- | --- |
| The same six rooms and doors appear twice. | The passage shifts from the left side to the right. |

Follow the gold route to the exit before and after the run changes. Each generated map joins two rows of three rooms with a single connecting passage.

`./capture --play 537` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#procedural-dungeon-generation) · [↑ All options](#on-this-page)

## Further reading

[Noise functions](https://docs.godotengine.org/en/stable/classes/class_fastnoiselite.html) · [Wave Function Collapse](https://github.com/mxgmn/WaveFunctionCollapse) · [Voxel surfaces](https://0fps.net/2012/06/30/meshing-in-a-minecraft-game/) · [Terrain detail](https://developer.nvidia.com/gpugems/gpugems2/part-i-geometric-complexity/chapter-2-terrain-rendering-using-gpu-based-geometry) · [Gaussian splatting](https://repo-sam.inria.fr/fungraph/3d-gaussian-splatting/)

---

[← Make hills, cliffs and caves](terrain.md) · [Worlds, sky and water](README.md) · [A–Z](../../INDEX.md) · [Create skies and a sense of distance →](sky.md)

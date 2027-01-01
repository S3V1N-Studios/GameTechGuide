[Home](../../README.md) · [Worlds, sky and water](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Create varied maps with rules

**Try this.** Generate the same level twice with one seed. Change the seed, then walk every route. Check that doors connect and players can reach the exit.

## On this page

[Procedural Content Generation (PCG)](#item-546) · [Seeded generation](#item-384) · [Perlin and simplex noise](#item-385) · [Fractal Brownian motion (fBm)](#item-386) · [Voronoi / cellular noise](#item-387) · [Poisson disk sampling](#item-388) · [Wave Function Collapse (WFC)](#item-389) · [Procedural Dungeon Generation](#item-537)

<a name="item-546"></a>

## Procedural Content Generation (PCG)

**In short** — Uses rules to create content like hills, towns or loot instead of placing each piece by hand.

![Procedural Content Generation (PCG) screenshot. Without on the left, with on the right.](../../comparisons/546.png)

<!-- capture 546 -->
**Game capture** · [Replay 546](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)

Compare the available routes around the walls.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#procedural-content-generation-pcg) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-384"></a>

## Seeded generation

**In short** — Starts a repeatable sequence of choices from a number, letting players share a world made with the same rules.

![Seeded generation screenshot. Without on the left, with on the right.](../../comparisons/384.png)

<!-- capture 384 -->
**Game capture** · [Replay 384](../../game/README.md#play-a-comparison) · [Scene code](../../game/garden.gd)

Both rows use the same random seed on the right. Compare the order of the props.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-385"></a>

## Perlin and simplex noise

**In short** — Produce smoothly changing random-looking values for hills, clouds or patches of vegetation.

![Perlin and simplex noise screenshot. Without on the left, with on the right.](../../comparisons/385.png)

<!-- capture 385 -->
**Game capture** · [Replay 385](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)

Look at the height of the terrain tiles along the shore.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-386"></a>

## Fractal Brownian motion (fBm)

**In short** — Layers broad and fine noise patterns so a mountain can have ridges and little bumps at the same time.

![Fractal Brownian motion (fBm) screenshot. Without on the left, with on the right.](../../comparisons/386.png)

<!-- capture 386 -->
**Game capture** · [Replay 386](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)

Look at the height of the terrain tiles along the shore.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-387"></a>

## Voronoi / cellular noise

**In short** — Splits space into regions around scattered points, useful for cracked mud, stones and territories.

![Voronoi / cellular noise screenshot. Without on the left, with on the right.](../../comparisons/387.png)

<!-- capture 387 -->
**Game capture** · [Replay 387](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)

Look at the height of the terrain tiles along the shore.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-388"></a>

## Poisson disk sampling

**In short** — Scatters points with a minimum gap, keeping trees from piling up or lining up in a grid.

![Poisson disk sampling screenshot. Without on the left, with on the right.](../../comparisons/388.png)

<!-- capture 388 -->
**Game capture** · [Replay 388](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)

Compare the distribution of plants or stones beside the path.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-389"></a>

## Wave Function Collapse (WFC)

**In short** — Builds a pattern by picking tiles that fit neighboring tiles, like connecting road pieces in a puzzle.

![Wave Function Collapse (WFC). Without — Path pieces fail to meet. With — Only neighboring tiles that fit.](../../comparisons/389.png)

<!-- capture 389 -->
*Illustration* · [Contribute footage for 389](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-537"></a>

## Procedural Dungeon Generation

**In short** — Arranges rooms, passages and encounters by rules so each run can give you a different map.

![Procedural Dungeon Generation screenshot. Without on the left, with on the right.](../../comparisons/537.png)

<!-- capture 537 -->
**Game capture** · [Replay 537](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)

Compare the available routes around the walls.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#procedural-dungeon-generation) &nbsp; · &nbsp; [↑ Top](#on-this-page)

## Further reading

[Noise functions](https://docs.godotengine.org/en/stable/classes/class_fastnoiselite.html) · [Wave Function Collapse](https://github.com/mxgmn/WaveFunctionCollapse) · [Voxel surfaces](https://0fps.net/2012/06/30/meshing-in-a-minecraft-game/) · [Terrain detail](https://developer.nvidia.com/gpugems/gpugems2/part-i-geometric-complexity/chapter-2-terrain-rendering-using-gpu-based-geometry) · [Gaussian splatting](https://repo-sam.inria.fr/fungraph/3d-gaussian-splatting/)

---

[← Make hills, cliffs and caves](terrain.md) · [Worlds, sky and water](README.md) · [A–Z](../../INDEX.md) · [Create skies and a sense of distance →](sky.md)

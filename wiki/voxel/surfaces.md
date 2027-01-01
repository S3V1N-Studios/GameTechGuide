[Home](../../README.md) · [Voxel games](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Shape smooth caves and sharp ridges

Compare the curve of the arch with the corners of the gate. Both start with samples in a grid. Where the renderer puts a vertex changes which features survive. At the boundary between resolutions, check for gaps.

## On this page

[Round off a rocky arch](#item-608) · [Keep a square gateway sharp](#item-609) · [Join two terrain resolutions](#item-610)

[Surface nets](#item-608) · [Dual contouring](#item-609) · [Transvoxel](#item-610)

Each table reports the recorded run. [Read the timing method](../../game/README.md#voxel-benchmark) or open the TSV for individual trials and the test hardware.

<a name="item-608"></a>

## Surface nets

**In short** — A surface net places one vertex in each cell crossed by the surface and connects neighboring vertices around edges that pass from solid to air.

![Surface nets. A, left — Placing every vertex at its cell center turns the curve into steps. B, right — Moving each vertex to the average crossing point rounds the arch with the same triangle count.](../../comparisons/608.png)

<!-- capture 608 -->
**Gameplay** · [Measurements (TSV)](../../comparisons/measurements/608.tsv)

| A · Cell centers | B · Surface nets |
| --- | --- |
| Placing every vertex at its cell center turns the curve into steps. | Moving each vertex to the average crossing point rounds the arch with the same triangle count. |

Trace the sandstone arch around the sky opening and along its top edge. Both builds sample the same 57 × 20 × 33 grid and measure the mean absolute field value at active cell vertices. A smaller value is closer to the target zero. GPU time covers drawing the resident mesh.

| Measurement | A | B |
| --- | ---: | ---: |
| Mesh build (ms) · median of 31 | 1.706 | 1.773 |
| Triangles (triangles) | 7,174 | 7,174 |
| Active cells (cells) | 3,665 | 3,665 |
| Field residual (units) | 0.342 | 0.047 |
| GPU draw (µs) · median of 51 | 7.168 | 6.144 |

`./capture --play 608` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/voxel/smooth.cpp) · [Further reading](https://0fps.net/2012/07/12/smooth-voxel-terrain-part-2/) · [↑ All options](#on-this-page)

<a name="item-609"></a>

## Dual contouring

**In short** — Dual contouring estimates the direction of the surface at each edge crossing. A quadratic error function finds a vertex close to all those local planes.

![Dual contouring. A, left — Averaging crossing points rounds off the square corners. B, right — Fitting the surrounding planes brings the corners back into focus without adding triangles.](../../comparisons/609.png)

<!-- capture 609 -->
**Gameplay** · [Measurements (TSV)](../../comparisons/measurements/609.tsv)

| A · Average crossings | B · Dual contouring |
| --- | --- |
| Averaging crossing points rounds off the square corners. | Fitting the surrounding planes brings the corners back into focus without adding triangles. |

Inspect the golden battlements and the two upper corners of the gateway. Both builds locate crossings by bisection and measure the mean absolute field value at cell vertices. The plane fit favors the average slightly and stays within the cell. GPU time covers the resident draw.

| Measurement | A | B |
| --- | ---: | ---: |
| Mesh build (ms) · median of 31 | 3.488 | 4.319 |
| Triangles (triangles) | 5,546 | 5,546 |
| Active cells (cells) | 2,858 | 2,858 |
| Field residual (units) | 0.039 | 0.006 |
| GPU draw (µs) · median of 51 | 5.12 | 6.144 |

`./capture --play 609` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/voxel/smooth.cpp) · [Further reading](https://www.cs.rice.edu/~jwarren/papers/dualcontour.pdf) · [↑ All options](#on-this-page)

<a name="item-610"></a>

## Transvoxel

**In short** — Transvoxel uses nine samples on the fine side to choose triangles that connect the terrain to a grid with twice the cell spacing.

![Transvoxel. A, left — The fine hillside and coarse ridge disagree about the terrain height along their shared edge. B, right — Transition triangles join both contours and close the gaps.](../../comparisons/610.png)

<!-- capture 610 -->
**Gameplay** · [Measurements (TSV)](../../comparisons/measurements/610.tsv)

| A · Separate resolutions | B · Transvoxel transition |
| --- | --- |
| The fine hillside and coarse ridge disagree about the terrain height along their shared edge. | Transition triangles join both contours and close the gaps. |

Look for pale triangles of sky between the green hills below the snowy peaks. The test checks edge incidence across one 2:1 boundary, excluding the outer rim. It covers a single height field. CPU time includes both regular meshes and any patch. GPU time covers the resident draw.

| Measurement | A | B |
| --- | ---: | ---: |
| Mesh build (ms) · median of 31 | 0.639 | 0.656 |
| Triangles (triangles) | 4,692 | 4,921 |
| Unpaired seam edges (edges) | 229 | 0 |
| Patch triangles (triangles) | 0 | 229 |
| GPU draw (µs) · median of 51 | 5.12 | 5.12 |

`./capture --play 610` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/voxel/smooth.cpp) · [Further reading](https://transvoxel.org/) · [↑ All options](#on-this-page)

[Back to voxel games](README.md) · [Run the valley benchmark](../../game/README.md#voxel-benchmark)

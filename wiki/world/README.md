[Home](../../README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Worlds, sky and water

The level feels empty, hard to explore or frozen in place. Pick the closest match below.

| I want to… | Try first | Format | Options |
| --- | --- | --- | --- |
| [Build a level people can read](layout.md) | [Test the route before decorating](layout.md#item-564) | Motion | 10 |
| [Build places quickly and tell a story](building.md) | [Reuse walls and corners](building.md#item-155) | Still | 10 |
| [Make hills, cliffs and caves](terrain.md) | [Build hills from a height map](terrain.md#item-391) | Still | 8 |
| [Create varied maps with rules](generation.md) | [Reproduce the same random level](generation.md#item-384) | Motion | 8 |
| [Create skies and a sense of distance](sky.md) | [The sky looks flat](sky.md#item-165) | Motion | 8 |
| [Make mist, haze and light beams](fog.md) | [Put mist near the ground](fog.md#item-169) | Still | 8 |
| [Bring wind and weather into the level](weather.md) | [Make rain visible](weather.md#item-181) | Motion | 8 |
| [Fill the landscape with life](plants.md) | [Cover a large bare area](plants.md#item-207) | Motion | 11 |
| [Make rivers and oceans move](water.md) | [Give open water a rhythm](water.md#item-186) | Motion | 9 |
| [Show depth, reflections and light in water](underwater.md) | [Bend the view through water](underwater.md#item-189) | Motion | 5 |

## Can you see the path after dark?

[Moonlight](../../wiki/world/sky.md#item-179) — Lights the scene faintly from the moon’s direction so roof edges and shadows remain visible at night.

![Moonlight. A, left — The windows stand out against dim houses. B, right — Cool light picks out the roof edges and casts long post shadows.](../../comparisons/179.png)

<!-- capture 179 -->
**Gameplay**

| A · Window glow alone | B · Cool moonlight |
| --- | --- |
| The windows stand out against dim houses. | Cool light picks out the roof edges and casts long post shadows. |

Compare the roof slopes and the ground behind each post while the windows stay equally bright. One dim directional light represents the moon.

`./capture --play 179` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)
<!-- /capture -->

## All options

**[Build a level people can read](layout.md)**

[Grayboxing / Whiteboxing](layout.md#item-564) · [Scale Reference](layout.md#item-559) · [Composition](layout.md#item-554) · [Leading Lines](layout.md#item-555) · [Value Hierarchy](layout.md#item-556) · [Silhouette Readability](layout.md#item-558) · [Sightlines & Framing Corridors](layout.md#item-561) · [Landmarks & Wayfinding](layout.md#item-562) · [Verticality & Multi-Level Design](layout.md#item-563) · [Chokepoints & Flanking Routes](layout.md#item-565)

**[Build places quickly and tell a story](building.md)**

[Kitbashing](building.md#item-154) · [Modular Assets](building.md#item-155) · [Level Instances](building.md#item-548) · [Data Layers](building.md#item-547) · [Spline Tools](building.md#item-550) · [Road Generation](building.md#item-551) · [Set Dressing](building.md#item-552) · [Environmental Storytelling](building.md#item-553) · [Clutter / Props](building.md#item-560) · [Color Scripting](building.md#item-557)

**[Make hills, cliffs and caves](terrain.md)**

[Landscape Sculpting](terrain.md#item-549) · [Heightfield terrain](terrain.md#item-391) · [Marching cubes](terrain.md#item-392) · [Greedy voxel meshing](terrain.md#item-393) · [Geometry clipmaps](terrain.md#item-395) · [Hydraulic erosion](terrain.md#item-390) · [3D Gaussian splatting](terrain.md#item-394) · [Photogrammetry Realism](terrain.md#item-476)

**[Create varied maps with rules](generation.md)**

[Procedural Content Generation (PCG)](generation.md#item-546) · [Seeded generation](generation.md#item-384) · [Perlin and simplex noise](generation.md#item-385) · [Fractal Brownian motion (fBm)](generation.md#item-386) · [Voronoi / cellular noise](generation.md#item-387) · [Poisson disk sampling](generation.md#item-388) · [Wave Function Collapse (WFC)](generation.md#item-389) · [Procedural Dungeon Generation](generation.md#item-537)

**[Create skies and a sense of distance](sky.md)**

[Physical Sky Atmosphere](sky.md#item-165) · [Rayleigh Scattering](sky.md#item-166) · [Mie Scattering](sky.md#item-167) · [Aerial Perspective](sky.md#item-168) · [Sky Dome](sky.md#item-177) · [Star Field / Night Sky](sky.md#item-178) · [Moonlight](sky.md#item-179) · [Volumetric Clouds](sky.md#item-175)

**[Make mist, haze and light beams](fog.md)**

[Height Fog](fog.md#item-169) · [Exponential Height Fog](fog.md#item-170) · [Volumetric Fog](fog.md#item-171) · [Froxel Fog](fog.md#item-172) · [God Rays / Light Shafts](fog.md#item-173) · [Crepuscular Rays](fog.md#item-174) · [Dust / Haze](fog.md#item-183) · [Heat Shimmer](fog.md#item-184)

**[Bring wind and weather into the level](weather.md)**

[Weather System](weather.md#item-180) · [Rain / Snow Particles](weather.md#item-181) · [Wind System](weather.md#item-182) · [Foliage Wind Animation](weather.md#item-197) · [Vertex Wind](weather.md#item-198) · [Pivot Painter](weather.md#item-199) · [Grass Interaction](weather.md#item-201) · [Wet Surfaces](weather.md#item-195)

**[Fill the landscape with life](plants.md)**

[Procedural Scattering](plants.md#item-207) · [Biome Rules](plants.md#item-208) · [Ground Cover](plants.md#item-209) · [Rocks & Debris Scattering](plants.md#item-210) · [Terrain Blending](plants.md#item-211) · [Landscape Layers](plants.md#item-212) · [Grass Instancing](plants.md#item-200) · [Tree Impostors](plants.md#item-202) · [Two-Sided Foliage Shading](plants.md#item-117) · [Foliage Translucency](plants.md#item-203) · [Leaf Backlighting](plants.md#item-204)

**[Make rivers and oceans move](water.md)**

[FFT Ocean](water.md#item-185) · [Gerstner Waves](water.md#item-186) · [Foam](water.md#item-190) · [Shoreline Waves](water.md#item-191) · [Flow Maps](water.md#item-192) · [Ripples](water.md#item-196) · [Shallow-water simulation](water.md#item-368) · [Buoyancy](water.md#item-367) · [Fluid Simulation](water.md#item-506)

**[Show depth, reflections and light in water](underwater.md)**

[Water Reflections](underwater.md#item-194) · [Refraction](underwater.md#item-189) · [Depth-Based Water Color](underwater.md#item-193) · [Water Caustics](underwater.md#item-187) · [Underwater Fog](underwater.md#item-188)

[Home](../../README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

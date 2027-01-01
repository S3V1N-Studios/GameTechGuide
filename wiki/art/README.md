[Home](../../README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# 2D, art direction and effects

Sprites look blurry, silhouettes disappear or impacts feel weak. Pick the closest match below.

| I want to… | Try first | Format | Options |
| --- | --- | --- | --- |
| [Keep pixel art crisp and build 2D levels](pixel.md) | [Pixel art turns fuzzy](pixel.md#item-305) | Motion | 10 |
| [Choose a look for your game](style.md) | [Turn smooth shading into bands](style.md#item-469) | Motion | 8 |
| [Improve the outlines of 3D models](shape.md) | [A distant object loses its shape](shape.md#item-153) | Still | 5 |
| [Make sparks, smoke and trails](effects.md) | [Add a burst of particles](effects.md#item-501) | Motion | 10 |
| [Make hits feel powerful](impact.md) | [A hit feels weak](impact.md#item-516) | Motion | 9 |

## What gives the tower a comic-book look?

[Comic Ink & Crosshatching](../../wiki/art/style.md#item-475) — Uses outlines and crossing pen strokes to show shapes and shadows like a comic artist.

![Comic Ink & Crosshatching. A, left — The wall keeps its painted surface. B, right — Ink lines outline edges and crossing strokes deepen shadows.](../../comparisons/475.png)

<!-- capture 475 -->
**Gameplay**

| A · Colored harbor | B · Ink and crosshatching |
| --- | --- |
| The wall keeps its painted surface. | Ink lines outline edges and crossing strokes deepen shadows. |

Check the wall crop for individual strokes and the tower for simplified colors. The shader reduces colors to an ink palette and adds diagonal strokes according to brightness.

`./capture --play 475` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/lens.gd)
<!-- /capture -->

## All options

**[Keep pixel art crisp and build 2D levels](pixel.md)**

[Sprites](pixel.md#item-301) · [Tilemaps](pixel.md#item-302) · [Autotiling / terrain sets](pixel.md#item-303) · [Parallax scrolling](pixel.md#item-304) · [Integer scaling and pixel snapping](pixel.md#item-305) · [2D normal mapping](pixel.md#item-306) · [2D shadow casting](pixel.md#item-307) · [Palette swapping](pixel.md#item-308) · [Signed distance field text (SDF / MSDF)](pixel.md#item-311) · [Nine-slice scaling](pixel.md#item-312)

**[Choose a look for your game](style.md)**

[Stylized PBR (Painterly Realism)](style.md#item-468) · [Cel Shading / Toon Shading](style.md#item-469) · [Low-Poly / Retro PS1 Aesthetic](style.md#item-472) · [Pixel Art & HD-2D](style.md#item-473) · [Voxel Art](style.md#item-474) · [Comic Ink & Crosshatching](style.md#item-475) · [Outline shaders / inverted hull](style.md#item-309) · [Edge detection / Sobel filter](style.md#item-310)

**[Improve the outlines of 3D models](shape.md)**

[Mesh Simplification](shape.md#item-149) · [Bevel / Chamfer Edges](shape.md#item-150) · [Weighted Normals](shape.md#item-151) · [Smoothing Groups](shape.md#item-152) · [Silhouette Detail](shape.md#item-153)

**[Make sparks, smoke and trails](effects.md)**

[Particle Systems](effects.md#item-501) · [GPU Particles](effects.md#item-502) · [Niagara-style VFX](effects.md#item-503) · [Flipbook Textures](effects.md#item-504) · [Soft Particles](effects.md#item-505) · [Smoke / Fire Simulation](effects.md#item-507) · [Particle collision](effects.md#item-369) · [Screen-Space Effects](effects.md#item-515) · [Sprite trails / afterimages](effects.md#item-313) · [Ribbon and trail renderers](effects.md#item-314)

**[Make hits feel powerful](impact.md)**

[Hit Stop](impact.md#item-516) · [Impact Effects](impact.md#item-514) · [Juice](impact.md#item-523) · [Haptics / Rumble](impact.md#item-524) · [Squash & Stretch](impact.md#item-527) · [Impact Frames](impact.md#item-471) · [Stepped Animation (On Twos)](impact.md#item-470) · [Anticipation](impact.md#item-528) · [Follow-Through](impact.md#item-529)

[Home](../../README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

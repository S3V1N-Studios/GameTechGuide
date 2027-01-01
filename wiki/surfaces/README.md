[Home](../../README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Materials and textures

Everything looks plastic, blurry, repetitive or too clean. Pick the closest match below.

| I want to… | Try first | Format | Options |
| --- | --- | --- | --- |
| [Make metal, plastic and chalk look different](finish.md) | [Shiny plastic everywhere](finish.md#item-99) | Still | 12 |
| [Give flat stone a rough surface](depth.md) | [Flat stone needs bumps](depth.md#item-97) | Still | 8 |
| [Make paint, cloth, skin and glass believable](coatings.md) | [Car paint needs a top coat](coatings.md#item-110) | Motion | 8 |
| [Keep roads sharp and hide texture seams](coverage.md) | [A pattern stretches around corners](coverage.md#item-254) | Still | 13 |
| [Add age, dirt and weather to surfaces](age.md) | [Edges look factory new](age.md#item-130) | Still | 11 |
| [Add signs, tracks and painted details](markings.md) | [Place a single mark on a wall](markings.md#item-127) | Still | 7 |
| [Fix see-through layers and fringes](alpha.md) | [Cut holes in a leaf](alpha.md#item-264) | Still | 6 |

## Will the bumps change the outline?

[Normal Maps](../../wiki/surfaces/depth.md#item-97) — Change how light hits each spot to fake bumps without adding triangles or changing the outline.

![Normal Maps. A, left — Light rolls smoothly across the sphere. B, right — A pattern of tilted surface directions makes the sphere look bumpy.](../../comparisons/097.png)

<!-- capture 097 -->
**Gameplay**

| A · Smooth normals | B · Tiled normal map |
| --- | --- |
| Light rolls smoothly across the sphere. | A pattern of tilted surface directions makes the sphere look bumpy. |

Follow the gold arc along the right edge and check whether the bumps cross it. Displacement can move the outline by moving vertices while this normal map changes only the shading.

`./capture --play 97` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/surfaces.gd)
<!-- /capture -->

## All options

**[Make metal, plastic and chalk look different](finish.md)**

[PBR (Physically Based Rendering)](finish.md#item-94) · [Metallic / Roughness Workflow](finish.md#item-95) · [Albedo / Base Color](finish.md#item-96) · [Roughness Maps](finish.md#item-99) · [Image-Based Lighting (IBL)](finish.md#item-19) · [HDRI Environment Lighting](finish.md#item-20) · [Diffuse reflection](finish.md#item-271) · [Lambert shading](finish.md#item-272) · [Blinn–Phong shading](finish.md#item-273) · [GGX / Microfacet BRDF](finish.md#item-120) · [Multi-Scatter Energy Compensation](finish.md#item-119) · [Linear lighting and sRGB](finish.md#item-275)

**[Give flat stone a rough surface](depth.md)**

[Normal Maps](depth.md#item-97) · [Detail Normal Maps](depth.md#item-98) · [Height Maps](depth.md#item-100) · [Parallax Occlusion Mapping (POM)](depth.md#item-101) · [Displacement](depth.md#item-102) · [Tessellation](depth.md#item-103) · [Micro-Displacement](depth.md#item-104) · [Detail Textures](depth.md#item-121)

**[Make paint, cloth, skin and glass believable](coatings.md)**

[Clear Coat](coatings.md#item-110) · [Anisotropy](coatings.md#item-111) · [Sheen](coatings.md#item-112) · [Thin-Film Iridescence](coatings.md#item-113) · [Subsurface Scattering (SSS)](coatings.md#item-114) · [Screen-Space Subsurface Scattering](coatings.md#item-115) · [Translucency](coatings.md#item-116) · [Transmission](coatings.md#item-118)

**[Keep roads sharp and hide texture seams](coverage.md)**

[UV mapping](coverage.md#item-254) · [Texel density](coverage.md#item-255) · [Triplanar Mapping](coverage.md#item-105) · [Mipmapping](coverage.md#item-163) · [Nearest-neighbor filtering](coverage.md#item-256) · [Bilinear filtering](coverage.md#item-257) · [Trilinear filtering](coverage.md#item-258) · [Anisotropic filtering (AF)](coverage.md#item-259) · [Mipmap bias](coverage.md#item-260) · [Tileable Textures](coverage.md#item-124) · [Texture Bombing / Anti-Tiling](coverage.md#item-125) · [Stochastic Texturing](coverage.md#item-126) · [Procedural Materials](coverage.md#item-137)

**[Add age, dirt and weather to surfaces](age.md)**

[Layered Materials](age.md#item-106) · [Material Blending](age.md#item-107) · [Vertex Color Blending](age.md#item-108) · [Height-Based Blending](age.md#item-109) · [Wear & Tear / Edge Wear](age.md#item-130) · [Weathering](age.md#item-131) · [Grime / Dirt Masks](age.md#item-132) · [Curvature Maps](age.md#item-133) · [Wetness / Rain Puddles](age.md#item-134) · [Snow Accumulation](age.md#item-135) · [Moss / Age Layers](age.md#item-136)

**[Add signs, tracks and painted details](markings.md)**

[Decals](markings.md#item-127) · [Deferred Decals](markings.md#item-128) · [Mesh Decals](markings.md#item-129) · [Texture Atlases](markings.md#item-122) · [Trim Sheets](markings.md#item-123) · [Texture arrays](markings.md#item-261) · [Channel packing](markings.md#item-262)

**[Fix see-through layers and fringes](alpha.md)**

[Alpha testing / cutout](alpha.md#item-264) · [Alpha blending](alpha.md#item-265) · [Premultiplied alpha](alpha.md#item-266) · [Weighted blended order-independent transparency (OIT)](alpha.md#item-267) · [Depth peeling](alpha.md#item-268) · [Alpha-to-Coverage](alpha.md#item-205)

[Home](../../README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

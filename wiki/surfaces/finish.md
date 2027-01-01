[Home](../../README.md) · [Materials and textures](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Make metal, plastic and chalk look different

**Try this.** Put the same ball under a bright sky and in a dim room. Change roughness first. Metal should reflect its surroundings even in shadow.

## On this page

[PBR (Physically Based Rendering)](#item-94) · [Metallic / Roughness Workflow](#item-95) · [Albedo / Base Color](#item-96) · [Roughness Maps](#item-99) · [Image-Based Lighting (IBL)](#item-19) · [HDRI Environment Lighting](#item-20) · [Diffuse reflection](#item-271) · [Lambert shading](#item-272) · [Blinn–Phong shading](#item-273) · [GGX / Microfacet BRDF](#item-120) · [Multi-Scatter Energy Compensation](#item-119) · [Linear lighting and sRGB](#item-275)

<a name="item-94"></a>

## PBR (Physically Based Rendering)

**In short** — Uses shared rules for how light behaves so the same wood, plastic or metal looks believable in different rooms.

![PBR (Physically Based Rendering) screenshot. Without on the left, with on the right.](../../comparisons/094.png)

<!-- capture 094 -->
**Game capture** · [Replay 94](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Compare unlit albedo with the shaded sphere under the workshop lights.
<!-- /capture -->

Compare [Metallic / Roughness Workflow](../../wiki/surfaces/finish.md#item-95) · [Albedo / Base Color](../../wiki/surfaces/finish.md#item-96) · [Roughness Maps](../../wiki/surfaces/finish.md#item-99) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#pbr-physically-based-rendering) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-95"></a>

## Metallic / Roughness Workflow

**In short** — Describes a surface with two main questions. Is it metal? How smooth is it?

![Metallic / Roughness Workflow screenshot. Without on the left, with on the right.](../../comparisons/095.png)

<!-- capture 095 -->
**Game capture** · [Replay 95](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Look at the surface of the central sphere.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#metallic-roughness-workflow) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-96"></a>

## Albedo / Base Color

**In short** — Gives the material its starting color before the scene adds light and shadows.

![Albedo / Base Color screenshot. Without on the left, with on the right.](../../comparisons/096.png)

<!-- capture 096 -->
**Game capture** · [Replay 96](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Look at the surface of the central sphere.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#albedo-base-color) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-99"></a>

## Roughness Maps

**In short** — Mark which patches give a sharp reflection and which spread it out, like greasy fingerprints on glass.

![Roughness Maps screenshot. Without on the left, with on the right.](../../comparisons/099.png)

<!-- capture 099 -->
**Game capture** · [Replay 99](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Look at the surface of the central sphere.
<!-- /capture -->

Compare [Metallic / Roughness Workflow](../../wiki/surfaces/finish.md#item-95) · [Specular Highlights](../../wiki/lighting/mirrors.md#item-77) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#roughness-maps) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-19"></a>

## Image-Based Lighting (IBL)

**In short** — Uses a picture of the surroundings to light objects and give them matching reflections.

![Image-Based Lighting (IBL) screenshot. Without on the left, with on the right.](../../comparisons/019.png)

<!-- capture 019 -->
**Game capture** · [Replay 19](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Compare sky reflections on the metal.
<!-- /capture -->

Compare [Reflection Probes](../../wiki/lighting/mirrors.md#item-68) · [HDRI Environment Lighting](../../wiki/surfaces/finish.md#item-20) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#image-based-lighting-ibl) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-20"></a>

## HDRI Environment Lighting

**In short** — Uses a panorama that remembers how much brighter the sun is than the clouds.

![HDRI Environment Lighting screenshot. Without on the left, with on the right.](../../comparisons/020.png)

<!-- capture 020 -->
**Game capture** · [Replay 20](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

The same floating-point panorama has clipped or bright window radiance.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#hdri-environment-lighting) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-271"></a>

## Diffuse reflection

**In short** — Scatters light in many directions so matte surfaces like chalk look similar from different angles.

![Diffuse reflection screenshot. Without on the left, with on the right.](../../comparisons/271.png)

<!-- capture 271 -->
**Game capture** · [Replay 271](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Compare unlit albedo with the shaded sphere under the workshop lights.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-272"></a>

## Lambert shading

**In short** — Brightens a matte surface when it faces a light and dims it as it turns away.

![Lambert shading screenshot. Without on the left, with on the right.](../../comparisons/272.png)

<!-- capture 272 -->
**Game capture** · [Replay 272](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Compare unlit albedo with the shaded sphere under the workshop lights.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-273"></a>

## Blinn–Phong shading

**In short** — Adds a simple shiny spot to a surface, useful for inexpensive stylized plastic or metal.

![Blinn–Phong shading screenshot. Without on the left, with on the right.](../../comparisons/273.png)

<!-- capture 273 -->
**Game capture** · [Replay 273](../../game/README.md#play-a-comparison) · [Scene code](../../game/trace.gd)

Inspect the spheres and floor. The analytic shader uses one indirect bounce for path sampling.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-120"></a>

## GGX / Microfacet BRDF

**In short** — Models a surface as many tiny mirrors. GGX describes their tilts, which control the shape of the shine.

![GGX / Microfacet BRDF screenshot. Without on the left, with on the right.](../../comparisons/120.png)

<!-- capture 120 -->
**Game capture** · [Replay 120](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Compare direct specular response with the GGX lobe enabled.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#ggx-microfacet-brdf) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-119"></a>

## Multi-Scatter Energy Compensation

**In short** — Restores light that simpler calculations lose between tiny bumps, keeping rough metal from looking too dark.

![Multi-Scatter Energy Compensation. Without — Rough metal loses brightness. With — Lost light restored.](../../comparisons/119.png)

<!-- capture 119 -->
*Illustration* · [Contribute footage for 119](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#multi-scatter-energy-compensation) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-275"></a>

## Linear lighting and sRGB

**In short** — Does light math in values that add correctly, then converts colors for display. Helps avoid muddy blends.

![Linear lighting and sRGB. Without — Mix display colors directly. With — Mix by actual light strength.](../../comparisons/275.png)

<!-- capture 275 -->
*Illustration* · [Contribute footage for 275](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

## Further reading

[PBR basics](https://learnopengl.com/PBR/Theory) · [Detailed material models](https://google.github.io/filament/Filament.md.html) · [DDGI](https://research.nvidia.com/publication/2019-05_dynamic-diffuse-global-illumination-ray-traced-irradiance-fields) · [Lumen](https://dev.epicgames.com/documentation/en-us/unreal-engine/lumen-technical-details-in-unreal-engine) · [ReSTIR](https://developer.nvidia.com/blog/rendering-millions-of-dynamics-lights-in-realtime/) · [MegaLights](https://dev.epicgames.com/documentation/en-us/unreal-engine/megalights-in-unreal-engine) · [Light and color](https://learnopengl.com/Advanced-Lighting/Gamma-Correction) · [SDFGI](https://docs.godotengine.org/en/stable/tutorials/3d/global_illumination/using_sdfgi.html) · [Soft shadows](https://developer.nvidia.com/gpugems/gpugems3/part-ii-light-and-shadows/chapter-8-summed-area-variance-shadow-maps)

---

[Materials and textures](README.md) · [A–Z](../../INDEX.md) · [Give flat stone a rough surface →](depth.md)

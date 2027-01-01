[Home](../../README.md) · [Materials and textures](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Make metal, plastic and chalk look different

**Try this.** Put the same ball under a bright sky and in a dim room. Change roughness first. Metal should reflect its surroundings even in shadow.

## On this page

**Try first** · [Shiny plastic everywhere](#item-99) — Roughness Maps

**If the problem persists** · [Metal looks like painted plastic](#item-95) — Metallic / Roughness Workflow

**Go deeper** · [Match the shape of the glint](#item-120) — GGX / Microfacet BRDF

[PBR (Physically Based Rendering)](#item-94) · [Metallic / Roughness Workflow](#item-95) · [Albedo / Base Color](#item-96) · [Roughness Maps](#item-99) · [Image-Based Lighting (IBL)](#item-19) · [HDRI Environment Lighting](#item-20) · [Diffuse reflection](#item-271) · [Lambert shading](#item-272) · [Blinn–Phong shading](#item-273) · [GGX / Microfacet BRDF](#item-120) · [Multi-Scatter Energy Compensation](#item-119) · [Linear lighting and sRGB](#item-275)

<a name="item-94"></a>

## PBR (Physically Based Rendering)

**In short** — Uses rules based on how real surfaces reflect light. Under the same lamp, copper tints its reflection while chalk scatters light in many directions.

[![PBR (Physically Based Rendering). A, left — A moving lamp adds white highlights over all three base colors. B, right — Copper tints the white lamp’s reflection while chalk scatters light broadly.](../../comparisons/previews/094.png)](../../comparisons/094.gif)

<!-- capture 094 -->
**Gameplay** · [Watch the GIF](../../comparisons/094.gif)

| A · Diffuse and Phong highlights | B · Metallic PBR shading |
| --- | --- |
| A moving lamp adds white highlights over all three base colors. | Copper tints the white lamp’s reflection while chalk scatters light broadly. |

Follow the lamp across the three samples and compare the color of the shine on copper. Both shaders use the same moving lamp. The PBR shader splits the light between diffuse and glossy reflection.

`./capture --play 94` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/surfaces.gd)
<!-- /capture -->

**Related choices**

- [Metallic / Roughness Workflow](../../wiki/surfaces/finish.md#item-95) — Describes a surface by how metallic and how rough it is. Metal can tint a reflection, and roughness spreads it out.
- [Albedo / Base Color](../../wiki/surfaces/finish.md#item-96) — Gives the material its starting color before the scene adds light and shadows.
- [Roughness Maps](../../wiki/surfaces/finish.md#item-99) — Mark which patches give a sharp reflection and which spread it out, like greasy fingerprints on glass.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#pbr-physically-based-rendering) · [↑ All options](#on-this-page)

<a name="item-95"></a>

## Metallic / Roughness Workflow

**In short** — Describes a surface by how metallic and how rough it is. Metal can tint a reflection, and roughness spreads it out.

![Metallic / Roughness Workflow. A, left — The nonmetal retains its base color under smooth and rough finishes. B, right — The metal tints reflections and spreads them out in the rough row.](../../comparisons/095.png)

<!-- capture 095 -->
**Gameplay**

| A · Nonmetal · metalness 0 | B · Metal · metalness 1 |
| --- | --- |
| The nonmetal retains its base color under smooth and rough finishes. | The metal tints reflections and spreads them out in the rough row. |

Compare across a row for metalness, then down a column for roughness. All four samples share the same orange base color and lighting.

`./capture --play 95` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/surfaces.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#metallic-roughness-workflow) · [↑ All options](#on-this-page)

<a name="item-96"></a>

## Albedo / Base Color

**In short** — Gives the material its starting color before the scene adds light and shadows.

![Albedo / Base Color. A, left — A gray swatch supplies the starting color of the sphere. B, right — A teal swatch changes the pigment under the same lamp.](../../comparisons/096.png)

<!-- capture 096 -->
**Gameplay**

| A · Neutral base color | B · Teal base color |
| --- | --- |
| A gray swatch supplies the starting color of the sphere. | A teal swatch changes the pigment under the same lamp. |

Compare the flat swatch with the bright highlight and shaded edge of each sphere. The swatch shows the chosen pigment before lighting and tone mapping.

`./capture --play 96` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/surfaces.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#albedo-base-color) · [↑ All options](#on-this-page)

<a name="item-99"></a>

## Roughness Maps

**In short** — Mark which patches give a sharp reflection and which spread it out, like greasy fingerprints on glass.

![Roughness Maps. A, left — The vertical light strip stays sharp on dark glass. B, right — Ridges of the fingerprint spread the reflected light into alternating bands.](../../comparisons/099.png)

<!-- capture 099 -->
**Gameplay**

| A · Uniform polished glass | B · Fingerprint roughness map |
| --- | --- |
| The vertical light strip stays sharp on dark glass. | Ridges of the fingerprint spread the reflected light into alternating bands. |

Trace the bright strip through the middle of the print and compare it with the roughness map. Each pixel reads the roughness texture before calculating how much of a rectangular light reaches the viewer.

`./capture --play 99` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/surfaces.gd)
<!-- /capture -->

**Related choices**

- [Metallic / Roughness Workflow](../../wiki/surfaces/finish.md#item-95) — Describes a surface by how metallic and how rough it is. Metal can tint a reflection, and roughness spreads it out.
- [Specular Highlights](../../wiki/lighting/mirrors.md#item-77) — Create bright glints where a light reflects toward your eye.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#roughness-maps) · [↑ All options](#on-this-page)

<a name="item-19"></a>

## Image-Based Lighting (IBL)

**In short** — Uses a picture of the surroundings to light objects and give them matching reflections.

![Image-Based Lighting (IBL). A, left — The lamp makes a small highlight on copper and lights one side of the chalk. B, right — The panorama adds reflections to the copper and fills the shaded chalk with light.](../../comparisons/019.png)

<!-- capture 019 -->
**Gameplay**

| A · Lamp alone | B · Lamp and panorama |
| --- | --- |
| The lamp makes a small highlight on copper and lights one side of the chalk. | The panorama adds reflections to the copper and fills the shaded chalk with light. |

Compare the windows reflected in the copper with the broad change on the chalk. Both samples use the same lamp and the chalk has its glossy reflection disabled.

`./capture --play 19` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/surfaces.gd)
<!-- /capture -->

**Related choices**

- [Reflection Probes](../../wiki/lighting/mirrors.md#item-68) — Supply nearby objects with a stored view of their surroundings, useful for shiny metal.
- [HDRI Environment Lighting](../../wiki/surfaces/finish.md#item-20) — Uses a panorama that preserves differences in brightness even where the picture looks white. A bright window can still cast strong light into a room.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#image-based-lighting-ibl) · [↑ All options](#on-this-page)

<a name="item-20"></a>

## HDRI Environment Lighting

**In short** — Uses a panorama that preserves differences in brightness even where the picture looks white. A bright window can still cast strong light into a room.

![HDRI Environment Lighting. A, left — The panorama stores the white windows at a light value of one. B, right — The same white patches store thirteen times as much light.](../../comparisons/020.png)

<!-- capture 020 -->
**Gameplay**

| A · Window light capped at 1 | B · Window light reaches 13 |
| --- | --- |
| The panorama stores the white windows at a light value of one. | The same white patches store thirteen times as much light. |

Find the marked patches at the top, then compare the copper highlight and the chalk beside it. The small previews clip at white while the lighting uses floating point values at fixed exposure.

`./capture --play 20` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/surfaces.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#hdri-environment-lighting) · [↑ All options](#on-this-page)

<a name="item-271"></a>

## Diffuse reflection

**In short** — Scatters light in many directions, so the broad patch of color on a matte surface stays visible as you move.

[![Diffuse reflection. A, left — The matte sample stays dark while a highlight slides across the glossy sample. B, right — Both samples scatter the lamp across a broad area and the glossy one keeps its moving highlight.](../../comparisons/previews/271.png)](../../comparisons/271.gif)

<!-- capture 271 -->
**Gameplay** · [Watch the GIF](../../comparisons/271.gif)

| A · Direct diffuse light off | B · Direct diffuse light on |
| --- | --- |
| The matte sample stays dark while a highlight slides across the glossy sample. | Both samples scatter the lamp across a broad area and the glossy one keeps its moving highlight. |

Compare the broad teal patch with the small white highlight as the camera moves. The shader switches only direct Lambert reflection. Both views retain the same weak fill and glossy reflection settings.

`./capture --play 271` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/surfaces.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-272"></a>

## Lambert shading

**In short** — Brightens a matte surface when it faces a light and dims it as it turns away.

[![Lambert shading. A, left — The card keeps its brightness as it turns away from the lamp. B, right — The card receives less light as the surface normal turns away.](../../comparisons/previews/272.png)](../../comparisons/272.gif)

<!-- capture 272 -->
**Gameplay** · [Watch the GIF](../../comparisons/272.gif)

| A · Constant brightness | B · Lambert shading |
| --- | --- |
| The card keeps its brightness as it turns away from the lamp. | The card receives less light as the surface normal turns away. |

Follow the mint arrow and compare the light fraction at 0°, 25°, 50° and 75°. Godot lights the card with its Lambert material. The percentage comes from the angle between the light and the surface normal.

`./capture --play 272` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/surfaces.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-273"></a>

## Blinn–Phong shading

**In short** — Adds a shiny spot where the surface faces halfway between the light and the viewer. A higher shininess setting makes the spot smaller.

[![Blinn–Phong shading. A, left — The ball brightens on the side facing the moving lamp. B, right — A white glint follows the lamp and shrinks.](../../comparisons/previews/273.png)](../../comparisons/273.gif)

<!-- capture 273 -->
**Gameplay** · [Watch the GIF](../../comparisons/273.gif)

| A · Matte plastic | B · Blinn–Phong highlight |
| --- | --- |
| The ball brightens on the side facing the moving lamp. | A white glint follows the lamp and shrinks. |

Watch the glint narrow as shininess climbs from 12 to 112. The shader raises the alignment between the surface normal and the halfway direction to the displayed power.

`./capture --play 273` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/trace.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-120"></a>

## GGX / Microfacet BRDF

**In short** — Models a surface as many tiny mirrors. GGX describes their tilts, which control the shape of the shine.

![GGX / Microfacet BRDF. A, left — The compact reflection fades quickly away from its center. B, right — The bright core has a longer tail of faint reflected light.](../../comparisons/120.png)

<!-- capture 120 -->
**Gameplay**

| A · Blinn distribution | B · GGX distribution |
| --- | --- |
| The compact reflection fades quickly away from its center. | The bright core has a longer tail of faint reflected light. |

Compare the dim light around the highlight and the right end of each mirror tilt curve. The surface and chart read the same table of mirror tilts while roughness and lamp power stay fixed.

`./capture --play 120` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/surfaces.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#ggx-microfacet-brdf) · [↑ All options](#on-this-page)

<a name="item-119"></a>

## Multi-Scatter Energy Compensation

**In short** — Estimates the extra light that bounces between tiny bumps before reaching your eye. This keeps rough metal from looking too dark.

![Multi-Scatter Energy Compensation. A, left — The roughest ball loses most of its reflected light. B, right — Compensation brightens the rough ball most.](../../comparisons/119.png)

<!-- capture 119 -->
**Gameplay**

| A · Single reflection | B · Multiple scattering |
| --- | --- |
| The roughest ball loses most of its reflected light. | Compensation brightens the rough ball most. |

Follow the balls from smooth to rough and look for the mint share of the white-room readings. For an ideal metal, the shader integrates an extra scattering term using the light lost at each angle.

`./capture --play 119` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/texture.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#multi-scatter-energy-compensation) · [↑ All options](#on-this-page)

<a name="item-275"></a>

## Linear lighting and sRGB

**In short** — Converts sRGB colors into values proportional to light before mixing them, then converts the result back for display. This keeps blends from looking too dark.

![Linear lighting and sRGB. A, left — The midpoint is darker than the reference. B, right — Both gray patches match at 188.](../../comparisons/275.png)

<!-- capture 275 -->
**Gameplay**

| A · Mix display values | B · Mix light before display |
| --- | --- |
| The midpoint is darker than the reference. | Both gray patches match at 188. |

Look for a seam between the two solid patches below each ramp. The reference converts the checker’s average light to a display value before the picture is resized.

`./capture --play 275` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/texture.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

## Further reading

[PBR basics](https://learnopengl.com/PBR/Theory) · [Detailed material models](https://google.github.io/filament/Filament.md.html) · [DDGI](https://research.nvidia.com/publication/2019-05_dynamic-diffuse-global-illumination-ray-traced-irradiance-fields) · [Lumen](https://dev.epicgames.com/documentation/en-us/unreal-engine/lumen-technical-details-in-unreal-engine) · [ReSTIR](https://developer.nvidia.com/blog/rendering-millions-of-dynamics-lights-in-realtime/) · [MegaLights](https://dev.epicgames.com/documentation/en-us/unreal-engine/megalights-in-unreal-engine) · [Light and color](https://learnopengl.com/Advanced-Lighting/Gamma-Correction) · [SDFGI](https://docs.godotengine.org/en/stable/tutorials/3d/global_illumination/using_sdfgi.html) · [Soft shadows](https://developer.nvidia.com/gpugems/gpugems3/part-ii-light-and-shadows/chapter-8-summed-area-variance-shadow-maps)

---

[Materials and textures](README.md) · [A–Z](../../INDEX.md) · [Give flat stone a rough surface →](depth.md)

[Home](../../README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Light and shadow

Rooms look flat, objects float or mirrors lose reflections. Pick the closest match below.

| I want to… | Try first | Format | Options |
| --- | --- | --- | --- |
| [Give a flat scene depth](lamps.md) | [Flat outdoor light](lamps.md#item-22) | Still | 9 |
| [Draw attention to a character](direction.md) | [A character blends into the background](direction.md#item-31) | Still | 9 |
| [Brighten dark rooms naturally](bounce.md) | [Shadows are pitch black](bounce.md#item-1) | Still | 10 |
| [Compare ways to bounce light](indirect.md) | [Bounced light vanishes at the edge](indirect.md#item-11) | Motion | 11 |
| [Keep many lamps running smoothly](many.md) | [Too many lamps affect one spot](many.md#item-34) | Still | 6 |
| [Make objects feel grounded](contact.md) | [Feet look like they float](contact.md#item-282) | Motion | 13 |
| [Fix stair-stepped or floating shadows](shadows.md) | [Missing cast shadows](shadows.md#item-43) | Still | 9 |
| [Decide what can cast a shadow](blockers.md) | [Ground a moving character](blockers.md#item-52) | Motion | 6 |
| [Make water, glass and metal reflect the world](mirrors.md) | [Reflections disappear near the edge](mirrors.md#item-66) | Motion | 13 |
| [See what tracing rays can add](rays.md) | [Follow a ray to its first hit](rays.md#item-80) | Still | 10 |
| [Clean up speckles in traced light](noise.md) | [Speckles cover the image](noise.md#item-89) | Still | 6 |

## Which way does sunlight fall?

[Directional Light](../../wiki/lighting/lamps.md#item-22) — Sends parallel light across the whole world, like a distant sun.

![Directional Light. A, left — Soft ambient light reaches both posts. B, right — Both posts cast long parallel shadows across the dock.](../../comparisons/022.png)

<!-- capture 022 -->
**Gameplay**

| A · Ambient light alone | B · Directional sunlight |
| --- | --- |
| Soft ambient light reaches both posts. | Both posts cast long parallel shadows across the dock. |

Trace each shadow from the base of its post toward the far edge of the dock. The overhead camera keeps parallel lines parallel on screen.

`./capture --play 22` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)
<!-- /capture -->

## All options

**[Give a flat scene depth](lamps.md)**

[Directional Light](lamps.md#item-22) · [Point / Spot / Rect / Area Lights](lamps.md#item-23) · [Direct lighting](lamps.md#item-270) · [Sky Light](lamps.md#item-15) · [Physical Sun & Sky](lamps.md#item-21) · [Kelvin Color Temperature](lamps.md#item-41) · [Physically Based Light Units (Lux, Lumens, Candela)](lamps.md#item-40) · [Inverse-square falloff](lamps.md#item-274) · [Time-of-Day Lighting](lamps.md#item-42)

**[Draw attention to a character](direction.md)**

[Practical Lights](direction.md#item-28) · [Motivated Lighting](direction.md#item-29) · [Three-Point Lighting](direction.md#item-30) · [Rim Light](direction.md#item-31) · [Bounce Card / Fill Light](direction.md#item-32) · [Emissive Lighting](direction.md#item-27) · [Light Functions / Gobos / Cookies](direction.md#item-26) · [IES Light Profiles](direction.md#item-25) · [Light linking / lighting channels](direction.md#item-283)

**[Brighten dark rooms naturally](bounce.md)**

[Global Illumination (GI)](bounce.md#item-1) · [Color Bleeding](bounce.md#item-14) · [Multi-Bounce Indirect Light](bounce.md#item-13) · [Real-time GI](bounce.md#item-2) · [Baked GI](bounce.md#item-3) · [Lightmaps](bounce.md#item-4) · [Light Probes](bounce.md#item-5) · [Irradiance Volumes](bounce.md#item-6) · [Skylight Occlusion](bounce.md#item-16) · [Light Leaking Prevention](bounce.md#item-39)

**[Compare ways to bounce light](indirect.md)**

[Screen-Space GI (SSGI)](indirect.md#item-11) · [Lumen-style Hybrid GI](indirect.md#item-12) · [DDGI (Dynamic Diffuse Global Illumination)](indirect.md#item-7) · [Radiance Cache](indirect.md#item-8) · [Surfel GI](indirect.md#item-9) · [Voxel GI (VXGI)](indirect.md#item-10) · [Light propagation volumes (LPV)](indirect.md#item-278) · [Signed distance field GI (SDFGI)](indirect.md#item-279) · [Spherical Harmonics (SH) Lighting](indirect.md#item-18) · [Bent Normals](indirect.md#item-17) · [Light Portals](indirect.md#item-33)

**[Keep many lamps running smoothly](many.md)**

[LTC Area Lights](many.md#item-24) · [Clustered Forward / Deferred Lighting](many.md#item-34) · [Tiled Lighting](many.md#item-35) · [Many-Light Sampling](many.md#item-36) · [ReSTIR](many.md#item-37) · [MegaLights-style Stochastic Lighting](many.md#item-38)

**[Make objects feel grounded](contact.md)**

[Blob shadows](contact.md#item-282) · [Contact Shadows](contact.md#item-49) · [Ambient Occlusion (AO)](contact.md#item-56) · [SSAO](contact.md#item-57) · [HBAO+](contact.md#item-58) · [GTAO](contact.md#item-59) · [Ray-Traced AO (RTAO)](contact.md#item-60) · [Distance Field AO](contact.md#item-61) · [Baked AO](contact.md#item-62) · [Specular Occlusion](contact.md#item-63) · [Micro-Shadowing](contact.md#item-64) · [Horizon-Based Occlusion](contact.md#item-65) · [Screen-space directional occlusion (SSDO)](contact.md#item-284)

**[Fix stair-stepped or floating shadows](shadows.md)**

[Shadow Maps](shadows.md#item-43) · [Shadow Bias / Slope Bias](shadows.md#item-55) · [PCF Soft Shadows](shadows.md#item-47) · [PCSS (Percentage-Closer Soft Shadows)](shadows.md#item-48) · [Cascaded Shadow Maps (CSM)](shadows.md#item-44) · [Cascade Blending](shadows.md#item-45) · [Virtual Shadow Maps](shadows.md#item-46) · [Variance shadow maps](shadows.md#item-281) · [Shadow map caching](shadows.md#item-280)

**[Decide what can cast a shadow](blockers.md)**

[Screen-Space Shadows](blockers.md#item-50) · [Distance Field Shadows](blockers.md#item-51) · [Capsule Shadows](blockers.md#item-52) · [Ray-Traced Shadows](blockers.md#item-53) · [Cloud Shadows](blockers.md#item-54) · [Cloud Shadow Projection](blockers.md#item-176)

**[Make water, glass and metal reflect the world](mirrors.md)**

[Screen-Space Reflections (SSR)](mirrors.md#item-66) · [Reflection Probes](mirrors.md#item-68) · [Reflection Captures](mirrors.md#item-69) · [Box-Projected / Parallax-Corrected Cubemaps](mirrors.md#item-70) · [Planar Reflections](mirrors.md#item-71) · [Ray-Traced Reflections](mirrors.md#item-72) · [Hybrid Reflections (SSR + RT Fallback)](mirrors.md#item-73) · [Hi-Z SSR](mirrors.md#item-67) · [Stochastic SSR](mirrors.md#item-74) · [Glossy Reflections](mirrors.md#item-75) · [Fresnel](mirrors.md#item-76) · [Specular Highlights](mirrors.md#item-77) · [Specular Anti-Aliasing](mirrors.md#item-78)

**[See what tracing rays can add](rays.md)**

[Hardware Ray Tracing](rays.md#item-79) · [Ray Queries / Inline Ray Tracing](rays.md#item-80) · [BVH (Bounding Volume Hierarchy)](rays.md#item-81) · [TLAS / BLAS](rays.md#item-82) · [RT Global Illumination (RTGI)](rays.md#item-83) · [RT Reflections](rays.md#item-84) · [RT Shadows](rays.md#item-85) · [RT Translucency](rays.md#item-86) · [RT Caustics](rays.md#item-87) · [Path Tracing](rays.md#item-88)

**[Clean up speckles in traced light](noise.md)**

[Denoising](noise.md#item-89) · [SVGF / Temporal Denoiser](noise.md#item-90) · [NRD (NVIDIA Real-Time Denoisers)](noise.md#item-91) · [Ray Reconstruction (DLSS RR)](noise.md#item-292) · [Importance Sampling](noise.md#item-92) · [Blue Noise Sampling](noise.md#item-93)

[Home](../../README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

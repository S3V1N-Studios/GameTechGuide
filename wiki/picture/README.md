[Home](../../README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Picture quality and camera

Edges shimmer, the image looks washed out or the camera feels wrong. Pick the closest match below.

| I want to… | Try first | Format | Options |
| --- | --- | --- | --- |
| [Smooth jagged and shimmering edges](jaggies.md) | [Jagged edges while standing still](jaggies.md#item-218) | Still | 6 |
| [Draw fewer pixels and keep the picture sharp](upscaling.md) | [Lower the drawing resolution](upscaling.md#item-325) | Still | 12 |
| [Stop trails behind moving objects](ghosting.md) | [Ghost trails follow a moving object](ghosting.md#item-221) | Motion | 6 |
| [See inside a dark room and out the window](brightness.md) | [Bright stripes turn solid white](brightness.md#item-438) | Still | 9 |
| [Give the scene a consistent mood](color.md) | [White surfaces look tinted](color.md#item-463) | Still | 8 |
| [Control glow, focus and lens effects](lens.md) | [Lamps lack a halo](lens.md#item-447) | Still | 7 |
| [Choose what the player can see](framing.md) | [Near objects look too large](framing.md#item-242) | Still | 7 |
| [Make a moving camera comfortable](motion.md) | [A following camera feels stiff](motion.md#item-518) | Motion | 8 |

## Does smoothing a rail also fix the painted stripes?

[MSAA](../../wiki/picture/jaggies.md#item-218) — Multisample anti-aliasing checks several spots in each pixel along triangle edges. It does less for shimmering textures.

![MSAA. A, left — The diagonal steel edge has hard steps. B, right — Four coverage samples soften the steel edge.](../../comparisons/218.png)

<!-- capture 218 -->
**Gameplay**

| A · One sample | B · 4× MSAA |
| --- | --- |
| The diagonal steel edge has hard steps. | Four coverage samples soften the steel edge. |

Compare the enlarged black rail and then the painted stripes on the sign. MSAA checks triangle coverage and leaves most texture aliasing alone.

`./capture --play 218` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/lens.gd)
<!-- /capture -->

## All options

**[Smooth jagged and shimmering edges](jaggies.md)**

[MSAA](jaggies.md#item-218) · [FXAA](jaggies.md#item-219) · [SMAA](jaggies.md#item-220) · [TAA (Temporal Anti-Aliasing)](jaggies.md#item-213) · [Supersampling (SSAA)](jaggies.md#item-285) · [DLAA (Deep Learning Anti-Aliasing)](jaggies.md#item-291)

**[Draw fewer pixels and keep the picture sharp](upscaling.md)**

[Resolution scaling](upscaling.md#item-325) · [Dynamic Resolution](upscaling.md#item-224) · [Spatial upscaling](upscaling.md#item-286) · [Temporal upscaling](upscaling.md#item-287) · [Temporal upscaling with FSR 2](upscaling.md#item-214) · [DLSS Super Resolution](upscaling.md#item-215) · [FSR](upscaling.md#item-216) · [XeSS](upscaling.md#item-217) · [NVIDIA Image Scaling (NIS)](upscaling.md#item-289) · [MetalFX upscaling](upscaling.md#item-290) · [Checkerboard rendering](upscaling.md#item-288) · [Contrast Adaptive Sharpening (CAS)](upscaling.md#item-297)

**[Stop trails behind moving objects](ghosting.md)**

[Temporal Reprojection](ghosting.md#item-221) · [Jitter](ghosting.md#item-222) · [Motion Vectors](ghosting.md#item-223) · [Disocclusion detection](ghosting.md#item-294) · [History rejection and clamping](ghosting.md#item-295) · [Reactive masks](ghosting.md#item-296)

**[See inside a dark room and out the window](brightness.md)**

[HDR Rendering](brightness.md#item-437) · [Tone Mapping](brightness.md#item-438) · [ACES](brightness.md#item-439) · [Filmic Tone Curve](brightness.md#item-440) · [AgX](brightness.md#item-441) · [Auto-Exposure / Eye Adaptation](brightness.md#item-444) · [EV100 Exposure](brightness.md#item-445) · [Local Exposure](brightness.md#item-446) · [HDR display output (HDR10, scRGB)](brightness.md#item-298)

**[Give the scene a consistent mood](color.md)**

[White Balance](color.md#item-463) · [Color Grading](color.md#item-442) · [LUTs](color.md#item-443) · [Dithering for color banding](color.md#item-269) · [Vignette](color.md#item-455) · [Film Grain](color.md#item-456) · [Chromatic Aberration](color.md#item-454) · [Sharpening](color.md#item-458)

**[Control glow, focus and lens effects](lens.md)**

[Bloom](lens.md#item-447) · [Lens Flare](lens.md#item-448) · [Anamorphic Flare](lens.md#item-449) · [Depth of Field (DoF)](lens.md#item-450) · [Bokeh](lens.md#item-451) · [Rack Focus / Focus Pull](lens.md#item-467) · [Lens Distortion](lens.md#item-457)

**[Choose what the player can see](framing.md)**

[Perspective projection and field of view (FOV)](framing.md#item-242) · [Focal Length / Sensor Size](framing.md#item-461) · [Physical Camera (Aperture, Shutter, ISO)](framing.md#item-459) · [Cine Camera](framing.md#item-460) · [Forced Perspective](framing.md#item-464) · [Isometric Perspective](framing.md#item-465) · [Orthographic Projection](framing.md#item-466)

**[Make a moving camera comfortable](motion.md)**

[Camera Lag / Smoothing](motion.md#item-518) · [Camera Look-Ahead](motion.md#item-519) · [Camera collision / spring arm](motion.md#item-357) · [Camera Shake](motion.md#item-462) · [Screen Shake](motion.md#item-517) · [Motion Blur](motion.md#item-452) · [Per-Object Motion Blur](motion.md#item-453) · [Reduced motion and flash controls](motion.md#item-408)

[Home](../../README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

[Home](../../README.md) · [Picture quality and camera](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Choose what the player can see

**Try this.** Place two identical crates at different distances. Compare how large each appears and how much space the player sees on both sides.

## On this page

**Try first** · [Near objects look too large](#item-242) — Perspective projection and field of view (FOV)

**If the problem persists** · [Change how much the lens sees](#item-461) — Focal Length / Sensor Size

**Go deeper** · [Keep distant objects the same size](#item-466) — Orthographic Projection

[Perspective projection and field of view (FOV)](#item-242) · [Focal Length / Sensor Size](#item-461) · [Physical Camera (Aperture, Shutter, ISO)](#item-459) · [Cine Camera](#item-460) · [Forced Perspective](#item-464) · [Isometric Perspective](#item-465) · [Orthographic Projection](#item-466)

<a name="item-242"></a>

## Perspective projection and field of view (FOV)

**In short** — Perspective makes distant objects look smaller. A wider field of view fits more of the scene into the same picture.

![Perspective projection and field of view (FOV). A, left — The tower and dock fill more of the frame. B, right — The wider angle reveals more shoreline and shrinks the tower.](../../comparisons/242.png)

<!-- capture 242 -->
**Gameplay**

| A · 36° vertical FOV | B · 78° vertical FOV |
| --- | --- |
| The tower and dock fill more of the frame. | The wider angle reveals more shoreline and shrinks the tower. |

Compare the outer houses while the camera stays in one place. A wider field of view can stretch objects near the edges.

`./capture --play 242` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/lens.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-461"></a>

## Focal Length / Sensor Size

**In short** — A longer lens narrows the view from the same spot. A larger sensor captures more of the scene through the same lens.

![Focal Length / Sensor Size. A, left — The shorter lens includes more of the harbor. B, right — The longer lens narrows the view from the same spot.](../../comparisons/461.png)

<!-- capture 461 -->
**Gameplay**

| A · 21 mm lens | B · 50 mm lens |
| --- | --- |
| The shorter lens includes more of the harbor. | The longer lens narrows the view from the same spot. |

Compare the vertical angles and how much shoreline fits in the frame. The camera computes its vertical angle from a fixed 24 mm sensor height and each focal length.

`./capture --play 461` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/lens.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#focal-length-sensor-size) · [↑ All options](#on-this-page)

<a name="item-459"></a>

## Physical Camera (Aperture, Shutter, ISO)

**In short** — The lens opening affects focus blur and shutter time affects motion blur. Both settings affect brightness, as does ISO.

![Physical Camera (Aperture, Shutter, ISO). A, left — The small opening keeps more of the pier in focus. B, right — The wider opening softens the sign behind the eyes.](../../comparisons/459.png)

<!-- capture 459 -->
**Gameplay**

| A · Small aperture at f/22 | B · Wide aperture at f/1.4 |
| --- | --- |
| The small opening keeps more of the pier in focus. | The wider opening softens the sign behind the eyes. |

Compare the sign while the focus target, shutter time and ISO stay fixed. The aperture test holds brightness fixed and play mode isolates ISO with Up or shutter time with Space.

`./capture --play 459` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/optics.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#physical-camera-aperture-shutter-iso) · [↑ All options](#on-this-page)

<a name="item-460"></a>

## Cine Camera

**In short** — A virtual movie camera with controls for lenses, framing and focus.

![Cine Camera. A, left — The wide lens focuses 13 meters away toward the harbor. B, right — The longer lens focuses on the courier four meters away.](../../comparisons/460.png)

<!-- capture 460 -->
**Gameplay**

| A · 28 mm wide shot | B · 60 mm courier close-up |
| --- | --- |
| The wide lens focuses 13 meters away toward the harbor. | The longer lens focuses on the courier four meters away. |

Compare the focus brackets around the door and the courier’s eyes. This shot changes both focal length and focus distance with a 24 mm sensor height and f/1.4 aperture.

`./capture --play 460` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/lens.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#cine-camera) · [↑ All options](#on-this-page)

<a name="item-464"></a>

## Forced Perspective

**In short** — Uses distance and alignment to fool the eye about size. From the right spot, a nearby miniature can look like a full-sized tower across the water.

[![Forced Perspective. A, left — A small tower looks shorter than its neighbor. B, right — The same model appears full-sized from the marked camera position.](../../comparisons/previews/464.png)](../../comparisons/464.gif)

<!-- capture 464 -->
**Gameplay** · [Watch the GIF](../../comparisons/464.gif)

| A · Miniature on the far shore | B · Miniature near the camera |
| --- | --- |
| A small tower looks shorter than its neighbor. | The same model appears full-sized from the marked camera position. |

Watch the left tower separate from the shore when the camera moves sideways. The illusion depends on alignment and breaks from another viewpoint.

`./capture --play 464` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/lens.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#forced-perspective) · [↑ All options](#on-this-page)

<a name="item-465"></a>

## Isometric Perspective

**In short** — Equal steps along a model’s width, height and depth look equally long on screen. Parallel edges stay parallel.

![Isometric Perspective. A, left — Distant grid squares shrink in perspective. B, right — The three equal cube edges project to equal lengths.](../../comparisons/465.png)

<!-- capture 465 -->
**Gameplay**

| A · Perspective grid | B · Isometric grid |
| --- | --- |
| Distant grid squares shrink in perspective. | The three equal cube edges project to equal lengths. |

Compare the pixel lengths beside X, Y and Z and the floor squares. The isometric view uses an orthographic camera looking equally along all three axes.

`./capture --play 465` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/lens.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#isometric-perspective) · [↑ All options](#on-this-page)

<a name="item-466"></a>

## Orthographic Projection

**In short** — Keeps objects of equal size looking equally large at any distance, which makes maps and building layouts easier to compare.

![Orthographic Projection. A, left — The far post appears shorter than the near one. B, right — Both endpoint posts keep equal screen height.](../../comparisons/466.png)

<!-- capture 466 -->
**Gameplay**

| A · Perspective posts | B · Orthographic posts |
| --- | --- |
| The far post appears shorter than the near one. | Both endpoint posts keep equal screen height. |

Compare the gold rulers next to the first and last posts. Parallel projection removes the usual size cue for distance.

`./capture --play 466` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/lens.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#orthographic-projection) · [↑ All options](#on-this-page)

## Further reading

[Drawing triangles](https://learnopengl.com/Getting-Started/Hello-Triangle) · [Depth precision](https://developer.nvidia.com/blog/visualizing-depth-precision/) · [Deferred shading](https://learnopengl.com/Advanced-Lighting/Deferred-Shading) · [Forward+](https://gpuopen.com/learn/forwardplus11-directx-11-sdk-sample/) · [Visibility buffers](https://jcgt.org/published/0002/02/04/) · [Exposure, glow and tone mapping](https://docs.godotengine.org/en/stable/tutorials/3d/environment_and_post_processing.html)

---

[← Control glow, focus and lens effects](lens.md) · [Picture quality and camera](README.md) · [A–Z](../../INDEX.md) · [Make a moving camera comfortable →](motion.md)

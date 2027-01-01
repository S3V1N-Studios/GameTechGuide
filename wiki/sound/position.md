[Home](../../README.md) · [Audio and music](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Tell where a sound comes from

**Try this.** Close your eyes and follow a moving sound. Turn away, walk farther and step behind a wall. Compare headphones and speakers.

## On this page

**Try first** · [A sound has no direction](#item-566) — Spatial Audio

**If the problem persists** · [A wall fails to muffle it](#item-568) — Occlusion / Obstruction

**Go deeper** · [Add cues for headphones](#item-567) — HRTF

[Spatial Audio](#item-566) · [HRTF](#item-567) · [Distance attenuation](#item-412) · [Directional sound cones](#item-413) · [Occlusion / Obstruction](#item-568) · [Low-pass filtering](#item-414) · [Reverb Zones](#item-569) · [Convolution Reverb](#item-570) · [Ambisonics](#item-571) · [Doppler Effect](#item-576)

<a name="item-566"></a>

## Spatial Audio

**In short** — Makes a sound seem to come from a place in the game, like a bell moving from your left to your right.

[![Spatial Audio. A, left — Both ears receive the same bell level. B, right — The stronger side follows the moving bell.](../../comparisons/previews/566.png)](../../comparisons/566.gif)

<!-- capture 566 -->
**Listening test** · [Watch the GIF](../../comparisons/566.gif) · [Hear A · WAV](../../comparisons/audio/566-a.wav) · [Hear B · WAV](../../comparisons/audio/566-b.wav)

| A · Bell sounds centered | B · Stereo panning |
| --- | --- |
| Both ears receive the same bell level. | The stronger side follows the moving bell. |

Use headphones and compare the left and right meters as the bell travels overhead. This stereo panning example only changes the balance between the two ears.

`./capture --play 566` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/sound.gd)
<!-- /capture -->

**Related choices**

- [HRTF](../../wiki/sound/position.md#item-567) — A head-related transfer function mimics how your head and ears shape sound, helping you locate it over headphones.
- [Occlusion / Obstruction](../../wiki/sound/position.md#item-568) — Muffle or quiet a sound when a wall or obstacle blocks its path.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=audio#spatial-audio) · [↑ All options](#on-this-page)

<a name="item-567"></a>

## HRTF

**In short** — A head-related transfer function mimics how your head and ears shape sound, helping you locate it over headphones.

[![HRTF. A, left — Both knocks use the same stereo balance and tone. B, right — The two angles have different filtering and a delay at the far ear.](../../comparisons/previews/567.png)](../../comparisons/567.gif)

<!-- capture 567 -->
**Listening test** · [Watch the GIF](../../comparisons/567.gif) · [Hear A · WAV](../../comparisons/audio/567-a.wav) · [Hear B · WAV](../../comparisons/audio/567-b.wav)

| A · Fixed leftward stereo pan | B · Synthetic ear filters |
| --- | --- |
| Both knocks use the same stereo balance and tone. | The two angles have different filtering and a delay at the far ear. |

Use headphones and guess which knock came from behind before the positions appear. The knocks have matched average power and use approximate ear filters, so the sense of direction can vary by listener.

`./capture --play 567` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/ears.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=audio#hrtf) · [↑ All options](#on-this-page)

<a name="item-412"></a>

## Distance attenuation

**In short** — Makes a sound quieter as you move away from it.

[![Distance attenuation. A, left — The horn keeps the same level throughout the walk. B, right — The horn grows louder on approach and fades as the courier leaves.](../../comparisons/previews/412.png)](../../comparisons/412.gif)

<!-- capture 412 -->
**Listening test** · [Watch the GIF](../../comparisons/412.gif) · [Hear A · WAV](../../comparisons/audio/412-a.wav) · [Hear B · WAV](../../comparisons/audio/412-b.wav)

| A · Steady horn level | B · Quieter at a distance |
| --- | --- |
| The horn keeps the same level throughout the walk. | The horn grows louder on approach and fades as the courier leaves. |

Compare the far and near readings as the courier passes the horn. The mixer divides the steady signal by distance beyond one metre.

`./capture --play 412` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/sound.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-413"></a>

## Directional sound cones

**In short** — Make a speaker or horn sound louder in front than behind it.

[![Directional sound cones. A, left — The horn sounds equally loud in front and behind. B, right — The rear signal is weaker than the signal inside the cone.](../../comparisons/previews/413.png)](../../comparisons/413.gif)

<!-- capture 413 -->
**Listening test** · [Watch the GIF](../../comparisons/413.gif) · [Hear A · WAV](../../comparisons/audio/413-a.wav) · [Hear B · WAV](../../comparisons/audio/413-b.wav)

| A · All directions | B · Front cone |
| --- | --- |
| The horn sounds equally loud in front and behind. | The rear signal is weaker than the signal inside the cone. |

Compare the rear and front readings at the same distance on either side of the horn. The gain follows the angle from the horn opening while distance attenuation stays off.

`./capture --play 413` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/sound.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-568"></a>

## Occlusion / Obstruction

**In short** — Muffle or quiet a sound when a wall or obstacle blocks its path.

[![Occlusion / Obstruction. A, left — The bell stays bright even when the wall blocks the path. B, right — The high band drops while the line to the bell crosses the wall.](../../comparisons/previews/568.png)](../../comparisons/568.gif)

<!-- capture 568 -->
**Listening test** · [Watch the GIF](../../comparisons/568.gif) · [Hear A · WAV](../../comparisons/audio/568-a.wav) · [Hear B · WAV](../../comparisons/audio/568-b.wav)

| A · Clear through the wall | B · Wall muffles the bell |
| --- | --- |
| The bell stays bright even when the wall blocks the path. | The high band drops while the line to the bell crosses the wall. |

Watch the high meter recover as the courier clears the post. A blocked line switches on a low-pass filter in this simplified model.

`./capture --play 568` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/sound.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=audio#occlusion-obstruction) · [↑ All options](#on-this-page)

<a name="item-414"></a>

## Low-pass filtering

**In short** — Lets low tones through while softening higher ones, taking the sharp edge off a click.

[![Low-pass filtering. A, left — The bright click and its bass pulse both come through. B, right — The bright edge fades while the bass pulse remains.](../../comparisons/previews/414.png)](../../comparisons/414.gif)

<!-- capture 414 -->
**Listening test** · [Watch the GIF](../../comparisons/414.gif) · [Hear A · WAV](../../comparisons/audio/414-a.wav) · [Hear B · WAV](../../comparisons/audio/414-b.wav)

| A · Bright clicks | B · Low-pass filter |
| --- | --- |
| The bright click and its bass pulse both come through. | The bright edge fades while the bass pulse remains. |

Compare the high band at each click and listen for the softer edge. The clips have equal average signal power, though perceived loudness can differ.

`./capture --play 414` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/sound.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-569"></a>

## Reverb Zones

**In short** — Change how sounds linger depending on the space, like a tiled tunnel versus a bedroom.

[![Reverb Zones. A, left — Both taps fade quickly. B, right — The tap inside the tunnel leaves a trail of reflections.](../../comparisons/previews/569.png)](../../comparisons/569.gif)

<!-- capture 569 -->
**Listening test** · [Watch the GIF](../../comparisons/569.gif) · [Hear A · WAV](../../comparisons/audio/569-a.wav) · [Hear B · WAV](../../comparisons/audio/569-b.wav)

| A · Dry taps throughout | B · Reverb in the tunnel |
| --- | --- |
| Both taps fade quickly. | The tap inside the tunnel leaves a trail of reflections. |

Follow the decay after the second tap, just beyond the tunnel entrance. Six short feedback delays simulate reflections inside the marked zone.

`./capture --play 569` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/sound.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=audio#reverb-zones) · [↑ All options](#on-this-page)

<a name="item-570"></a>

## Convolution Reverb

**In short** — Applies a space’s pattern of reflections to a new sound. The pattern can come from a real room or be created to simulate one.

[![Convolution Reverb. A, left — The clap dies out quickly. B, right — Convolution adds a fading stereo tail to the same clap.](../../comparisons/previews/570.png)](../../comparisons/570.gif)

<!-- capture 570 -->
**Listening test** · [Watch the GIF](../../comparisons/570.gif) · [Hear A · WAV](../../comparisons/audio/570-a.wav) · [Hear B · WAV](../../comparisons/audio/570-b.wav)

| A · Dry clap | B · Clap with hall response |
| --- | --- |
| The clap dies out quickly. | Convolution adds a fading stereo tail to the same clap. |

Listen to the first clap through its decay, then hear the impulse response alone in both clips at 2.5 seconds. The hall response is a synthetic set of delayed reflections, so it represents an imaginary space.

`./capture --play 570` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/ears.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=audio#convolution-reverb) · [↑ All options](#on-this-page)

<a name="item-571"></a>

## Ambisonics

**In short** — Stores sound from all around a listener so the game can change what reaches each ear as the player turns.

[![Ambisonics. A, left — The water stays centered and the motor stays on the right. B, right — The water shifts left and the motor moves to the center as you turn east.](../../comparisons/previews/571.png)](../../comparisons/571.gif)

<!-- capture 571 -->
**Listening test** · [Watch the GIF](../../comparisons/571.gif) · [Hear A · WAV](../../comparisons/audio/571-a.wav) · [Hear B · WAV](../../comparisons/audio/571-b.wav)

| A · Fixed stereo decode | B · Turn the sound field |
| --- | --- |
| The water stays centered and the motor stays on the right. | The water shifts left and the motor moves to the center as you turn east. |

Follow the blue water and gold motor dots while the camera turns a quarter turn. A horizontal first-order Ambisonic field feeds two virtual microphones for stereo listening.

`./capture --play 571` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/ears.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=audio#ambisonics) · [↑ All options](#on-this-page)

<a name="item-576"></a>

## Doppler Effect

**In short** — Makes a passing sound seem higher in pitch as it approaches and lower as it moves away.

[![Doppler Effect. A, left — The passing vehicle holds one continuous pitch. B, right — The pitch is higher on approach and lower after the pass.](../../comparisons/previews/576.png)](../../comparisons/576.gif)

<!-- capture 576 -->
**Listening test** · [Watch the GIF](../../comparisons/576.gif) · [Hear A · WAV](../../comparisons/audio/576-a.wav) · [Hear B · WAV](../../comparisons/audio/576-b.wav)

| A · Constant pitch | B · Doppler shift |
| --- | --- |
| The passing vehicle holds one continuous pitch. | The pitch is higher on approach and lower after the pass. |

Follow the pitch line across the marked instant of closest approach. The model exaggerates the pass to 90 metres per second and changes pitch using radial speed.

`./capture --play 576` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/sound.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=audio#doppler-effect) · [↑ All options](#on-this-page)

## Further reading

[Positional sound and acoustics](https://valvesoftware.github.io/steam-audio/) · [Sound effects and mixing](https://docs.godotengine.org/en/stable/tutorials/audio/audio_effects.html) · [Managing simultaneous sounds](https://dev.epicgames.com/documentation/en-us/unreal-engine/audio-engine-overview-in-unreal-engine)

---

[Audio and music](README.md) · [A–Z](../../INDEX.md) · [Make the world sound alive →](life.md)

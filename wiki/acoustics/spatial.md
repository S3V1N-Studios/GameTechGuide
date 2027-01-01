[Home](../../README.md) · [First-person audio](README.md) · [A–Z](../../INDEX.md) · [Benchmark setup](../../game/README.md#first-person-audio-benchmark)

# Locate sounds around your head

Put on headphones at low volume. Can you tell a tap in front from one behind you? Try again with another ear profile. Speaker playback can change these cues.

Start with [simple panning](../sound/position.md#item-566) or [synthetic ear filters](../sound/position.md#item-567). The measured filters here use Bill Gardner and Keith Martin’s [KEMAR measurements](https://sound.media.mit.edu/resources/KEMAR.html), copyright 1994 MIT Media Laboratory.

## On this page

[Measured binaural HRTF](#item-642) · [Vertical sound localization](#item-643) · [Personalized HRTF profiles](#item-644) · [Near-field spatial audio](#item-645) · [First-person and third-person sound perspectives](#item-646) · [Extended sound sources](#item-647) · [Head-orientation tracking](#item-648) · [Surround and spatial output modes](#item-649)

**Listen at a fixed volume.** Each pair lasts four seconds. The still sets the scene. The moving cursor follows the two channel traces. Pick **Hear A** or **Hear B** for sound, or hold Tab for B during [live playback](../../game/README.md#first-person-audio-benchmark).

<a name="item-642"></a>

## Measured binaural HRTF

**In short** — A head-related transfer function describes how sound from a given direction changes on the way to each ear.

[![Measured binaural HRTF. A, left — The two left taps have the same pan, followed by two right taps. B, right — The ear filters change between the front and back on each side.](../../comparisons/previews/642.png)](../../comparisons/642.gif)

<!-- capture 642 -->
**Listening test** · [Watch the GIF](../../comparisons/642.gif) · [Hear A · WAV](../../comparisons/audio/642-a.wav) · [Hear B · WAV](../../comparisons/audio/642-b.wav) · [Measurements (TSV)](../../comparisons/measurements/642.tsv)

| A · Level panning | B · Measured ear filters |
| --- | --- |
| The two left taps have the same pan, followed by two right taps. | The ear filters change between the front and back on each side. |

Wear headphones and compare the first and second taps on the left, then the pair on the right. The stereo filters use Bill Gardner and Keith Martin’s MIT KEMAR measurements. The gap measures the largest difference in peak arrival between the left and right filters, in microseconds. The direction you hear depends on how well these ears match yours.

| Measurement | A | B |
| --- | ---: | ---: |
| Ear peak gap (µs) | 0 | 479.167 |
| Loudness (LUFS) | -22.3 | -22.3 |
| True peak (dBTP) | -5.6 | -3 |

`./capture --play 642` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/spatial.cpp) · [↑ All options](#on-this-page)

<a name="item-643"></a>

## Vertical sound localization

**In short** — The outer ear emphasizes different frequencies as a sound moves up and down.

[![Vertical sound localization. A, left — All four stone taps stay at ear height. B, right — The taps alternate between 40 degrees below and 60 degrees above.](../../comparisons/previews/643.png)](../../comparisons/643.gif)

<!-- capture 643 -->
**Listening test** · [Watch the GIF](../../comparisons/643.gif) · [Hear A · WAV](../../comparisons/audio/643-a.wav) · [Hear B · WAV](../../comparisons/audio/643-b.wav) · [Measurements (TSV)](../../comparisons/measurements/643.tsv)

| A · Level with the ears | B · Below and above |
| --- | --- |
| All four stone taps stay at ear height. | The taps alternate between 40 degrees below and 60 degrees above. |

Listen for a change in color as the stone drops and rises directly ahead. The KEMAR measurements keep the horizontal angle fixed. Tap difference compares the left channel’s first two waveforms by dividing the root mean square of their difference by that of the first tap. It can exceed 100% and says nothing about listener accuracy.

| Measurement | A | B |
| --- | ---: | ---: |
| Max elevation (deg) | 0 | 60 |
| Tap difference (%) | 0 | 162.145 |
| Loudness (LUFS) | -20 | -20 |
| True peak (dBTP) | -6.5 | -4.3 |

`./capture --play 643` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/spatial.cpp) · [↑ All options](#on-this-page)

<a name="item-644"></a>

## Personalized HRTF profiles

**In short** — A listener can choose a set of ear responses to suit their own head and ears.

[![Personalized HRTF profiles. A, left — The stone hits use the reference head. B, right — The same hits pass through a second profile.](../../comparisons/previews/644.png)](../../comparisons/644.gif)

<!-- capture 644 -->
**Listening test** · [Watch the GIF](../../comparisons/644.gif) · [Hear A · WAV](../../comparisons/audio/644-a.wav) · [Hear B · WAV](../../comparisons/audio/644-b.wav) · [Measurements (TSV)](../../comparisons/measurements/644.tsv)

| A · Standard ear profile | B · Selected ear profile |
| --- | --- |
| The stone hits use the reference head. | The same hits pass through a second profile. |

Compare the taps from front left, rear left, front right and rear right on headphones. The recording uses MIT KEMAR on both sides, with B’s filters shortened to 88% of their original duration to approximate a smaller head. The runner also accepts a personal SOFA file. The change in filter length cannot establish which profile fits you.

| Measurement | A | B |
| --- | ---: | ---: |
| Head time scale (%) | 100 | 88 |
| Max filter length (samples) | 558 | 492 |
| Loudness (LUFS) | -22.3 | -22.3 |
| True peak (dBTP) | -3 | -3.7 |

`./capture --play 644` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/spatial.cpp) · [↑ All options](#on-this-page)

<a name="item-645"></a>

## Near-field spatial audio

**In short** — For a very close sound, the distance to one ear can be much shorter than the distance to the other.

[![Near-field spatial audio. A, left — The flutter reaches both ears with equal strength. B, right — The nearest ear gets a stronger rush as the wings pass.](../../comparisons/previews/645.png)](../../comparisons/645.gif)

<!-- capture 645 -->
**Listening test** · [Watch the GIF](../../comparisons/645.gif) · [Hear A · WAV](../../comparisons/audio/645-a.wav) · [Hear B · WAV](../../comparisons/audio/645-b.wav) · [Measurements (TSV)](../../comparisons/measurements/645.tsv)

| A · Shared spreading distance | B · Distance to each ear |
| --- | --- |
| The flutter reaches both ears with equal strength. | The nearest ear gets a stronger rush as the wings pass. |

Listen for a close pass on your right at one second and on your left at three. The insect passes 16 cm from the head center. A uses a plane wave for timing and one spreading distance, while B calculates separate spherical paths to ears 17.5 cm apart. Ear contrast measures the greatest gain difference due to distance.

| Measurement | A | B |
| --- | ---: | ---: |
| Min spread radius (cm) | 16 | 7.25 |
| Peak ear contrast (dB) | 0 | 10.665 |
| Loudness (LUFS) | -25 | -25 |
| True peak (dBTP) | -6.5 | -3 |

`./capture --play 645` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/spatial.cpp) · [↑ All options](#on-this-page)

<a name="item-646"></a>

## First-person and third-person sound perspectives

**In short** — A first-person mix can add close hand and body sounds that another player would barely hear.

[![First-person and third-person sound perspectives. A, left — The observer hears four impacts from six meters away. B, right — The player also hears the swing and a thump in the grip.](../../comparisons/previews/646.png)](../../comparisons/646.gif)

<!-- capture 646 -->
**Listening test** · [Watch the GIF](../../comparisons/646.gif) · [Hear A · WAV](../../comparisons/audio/646-a.wav) · [Hear B · WAV](../../comparisons/audio/646-b.wav) · [Measurements (TSV)](../../comparisons/measurements/646.tsv)

| A · Nearby observer | B · Holding the hammer |
| --- | --- |
| The observer hears four impacts from six meters away. | The player also hears the swing and a thump in the grip. |

Listen just before each strike for the sleeve passing your ear. Each listener hears the same impacts through KEMAR filters. The tool is 72 cm from the player and both perspectives include a wall reflection. Travel time covers the direct path at 343 meters per second.

| Measurement | A | B |
| --- | ---: | ---: |
| Local hand layers | 0 | 2 |
| Impact travel (ms) | 17.493 | 2.099 |
| Loudness (LUFS) | -28.2 | -24.2 |
| True peak (dBTP) | -7.1 | -3 |

`./capture --play 646` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/spatial.cpp) · [↑ All options](#on-this-page)

<a name="item-647"></a>

## Extended sound sources

**In short** — A large sound source can occupy many positions at once, like water falling along a cliff.

[![Extended sound sources. A, left — The waterfall stays in the middle. B, right — Water spreads across the listener’s field of hearing.](../../comparisons/previews/647.png)](../../comparisons/647.gif)

<!-- capture 647 -->
**Listening test** · [Watch the GIF](../../comparisons/647.gif) · [Hear A · WAV](../../comparisons/audio/647-a.wav) · [Hear B · WAV](../../comparisons/audio/647-b.wav) · [Measurements (TSV)](../../comparisons/measurements/647.tsv)

| A · Water at one point | B · Water across a ledge |
| --- | --- |
| The waterfall stays in the middle. | Water spreads across the listener’s field of hearing. |

Compare the width of the rushing water on headphones. The same nine independent streams sit at one point or span a twelve-meter ledge two meters ahead. The percentage measures absolute correlation between the channels at zero delay. A wide source can have a lower value.

| Measurement | A | B |
| --- | ---: | ---: |
| Emitter span (m) | 0 | 12 |
| Channel correlation (%) | 100 | 56.193 |
| Loudness (LUFS) | -20 | -20 |
| True peak (dBTP) | -10.1 | -9.5 |

`./capture --play 647` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/spatial.cpp) · [↑ All options](#on-this-page)

<a name="item-648"></a>

## Head-orientation tracking

**In short** — As you turn your head, spatial audio updates the direction of a stationary source relative to your ears.

[![Head-orientation tracking. A, left — The waterwheel stays centered throughout the turn. B, right — The waterwheel moves to the right ear and then the left.](../../comparisons/previews/648.png)](../../comparisons/648.gif)

<!-- capture 648 -->
**Listening test** · [Watch the GIF](../../comparisons/648.gif) · [Hear A · WAV](../../comparisons/audio/648-a.wav) · [Hear B · WAV](../../comparisons/audio/648-b.wav) · [Measurements (TSV)](../../comparisons/measurements/648.tsv)

| A · Fixed ear filters | B · Follow the head turn |
| --- | --- |
| The waterwheel stays centered throughout the turn. | The waterwheel moves to the right ear and then the left. |

Listen for the strongest change of side between one and three seconds. A scripted listener turns 100 degrees left and then 100 degrees right. B blends measured ear filters at 50 updates per second to keep the wheel fixed in the world. The pose follows the script without a tracking sensor.

| Measurement | A | B |
| --- | ---: | ---: |
| Yaw range (deg) | 0 | 200 |
| Pose update rate (Hz) | 0 | 50 |
| Loudness (LUFS) | -20 | -20 |
| True peak (dBTP) | -9.5 | -7 |

`./capture --play 648` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/spatial.cpp) · [↑ All options](#on-this-page)

<a name="item-649"></a>

## Surround and spatial output modes

**In short** — Surround sound routes audio to separate speakers, and a headphone renderer can reproduce cues from their directions.

[![Surround and spatial output modes. A, left — The rear taps share the left and right stereo channels with the front taps. B, right — A virtual loudspeaker at each position supplies the front and rear cues.](../../comparisons/previews/649.png)](../../comparisons/649.gif)

<!-- capture 649 -->
**Listening test** · [Watch the GIF](../../comparisons/649.gif) · [Hear A · WAV](../../comparisons/audio/649-a.wav) · [Hear B · WAV](../../comparisons/audio/649-b.wav) · [Hear B · discrete 5.1](../../comparisons/audio/649-surround.wav) · [Measurements (TSV)](../../comparisons/measurements/649.tsv)

| A · Stereo fold-down | B · 5.1 over headphones |
| --- | --- |
| The rear taps share the left and right stereo channels with the front taps. | A virtual loudspeaker at each position supplies the front and rear cues. |

Follow the taps from front left across the center to the right, then behind you, before a low thump. The sequence uses five directional channels and a dedicated bass channel. A mixes them into stereo and B renders five virtual speakers through KEMAR filters with the same bass feed. The separate six-channel WAV carries the original 5.1 mix.

| Measurement | A | B |
| --- | ---: | ---: |
| Speaker layout | 2 | 6 |
| Speaker filters | 0 | 5 |
| Loudness (LUFS) | -22.5 | -22.5 |
| True peak (dBTP) | -5 | -3 |

`./capture --play 649` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/spatial.cpp) · [↑ All options](#on-this-page)

## Further reading

[HRTF data and interpolation](https://valvesoftware.github.io/steam-audio/doc/capi/guide.html) · [How the results are measured](../../game/README.md#first-person-audio-benchmark)

[Home](../../README.md) · [First-person audio](README.md) · [A–Z](../../INDEX.md) · [Benchmark setup](../../game/README.md#first-person-audio-benchmark)

# Make building and breaking sound physical

Switch tools, hit the same block again, then keep hitting until it breaks. Listen for the little chips that land after the first crack.

The sounds use synthesized resonances, noisy contacts and simple physics. The material values are illustrative. A solid voxel can have a different sound from a hollow assembly made of the same material.

## On this page

[Material-pair collision sounds](#item-650) · [Impact energy scaling](#item-651) · [Progressive destruction audio](#item-652) · [Procedural fracture sounds](#item-653) · [Object-size resonance](#item-654) · [Hollow versus solid resonance](#item-655) · [Debris impact simulation](#item-656) · [Sliding, scraping and rolling](#item-657) · [Construction and placement feedback](#item-658) · [Structural stress sounds](#item-659)

**Listen at a fixed volume.** Each pair lasts four seconds. The still sets the scene. The moving cursor follows the two channel traces. Pick **Hear A** or **Hear B** for sound, or hold Tab for B during [live playback](../../game/README.md#first-person-audio-benchmark).

<a name="item-650"></a>

## Material-pair collision sounds

**In short** — Uses the material of each object in a collision to shape the sound they make together.

[![Material-pair collision sounds. A, left — Both blows on each surface sound like a wooden mallet. B, right — The second blow on each surface has a steel ring.](../../comparisons/previews/650.png)](../../comparisons/650.gif)

<!-- capture 650 -->
**Listening test** · [Watch the GIF](../../comparisons/650.gif) · [Hear A · WAV](../../comparisons/audio/650-a.wav) · [Hear B · WAV](../../comparisons/audio/650-b.wav) · [Measurements (TSV)](../../comparisons/measurements/650.tsv)

| A · Surface alone | B · Tool and surface |
| --- | --- |
| Both blows on each surface sound like a wooden mallet. | The second blow on each surface has a steel ring. |

Listen to two blows on rock to the left, then two on glass to the right. The tools alternate between wood and steel. A always uses the wood response. B combines both objects’ resonances and sets the brightness of the initial strike from their hardness.

| Measurement | A | B |
| --- | ---: | ---: |
| Distinct pairs | 2 | 4 |
| Loudness (LUFS) | -22.4 | -22.4 |
| True peak (dBTP) | -3 | -4.1 |

`./capture --play 650` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/impacts.cpp) · [↑ All options](#on-this-page)

<a name="item-651"></a>

## Impact energy scaling

**In short** — Uses an object’s mass and speed to control how forceful an impact sounds.

[![Impact energy scaling. A, left — Four hammer blows have the same strength. B, right — The first blow is light and the last lands hard.](../../comparisons/previews/651.png)](../../comparisons/651.gif)

<!-- capture 651 -->
**Listening test** · [Watch the GIF](../../comparisons/651.gif) · [Hear A · WAV](../../comparisons/audio/651-a.wav) · [Hear B · WAV](../../comparisons/audio/651-b.wav) · [Measurements (TSV)](../../comparisons/measurements/651.tsv)

| A · Fixed hit level | B · Level follows energy |
| --- | --- |
| Four hammer blows have the same strength. | The first blow is light and the last lands hard. |

Keep the volume fixed and compare the first and fourth hits on wood. Mass and speed increase together. B scales amplitude with the square root of kinetic energy. The level span compares signal energy over the first 800 ms of the first and last hits.

| Measurement | A | B |
| --- | ---: | ---: |
| Hit level span (dB) | 0 | 15.937 |
| Loudness (LUFS) | -29.7 | -24.2 |
| True peak (dBTP) | -12 | -3 |

`./capture --play 651` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/impacts.cpp) · [↑ All options](#on-this-page)

<a name="item-652"></a>

## Progressive destruction audio

**In short** — Lets a player hear how close a block is to breaking.

[![Progressive destruction audio. A, left — Five similar knocks precede the final break. B, right — The wood sounds duller and cracks grow louder before it gives way.](../../comparisons/previews/652.png)](../../comparisons/652.gif)

<!-- capture 652 -->
**Listening test** · [Watch the GIF](../../comparisons/652.gif) · [Hear A · WAV](../../comparisons/audio/652-a.wav) · [Hear B · WAV](../../comparisons/audio/652-b.wav) · [Measurements (TSV)](../../comparisons/measurements/652.tsv)

| A · Intact until failure | B · Cracking timber |
| --- | --- |
| Five similar knocks precede the final break. | The wood sounds duller and cracks grow louder before it gives way. |

Listen for a splintering sound just after blows two through five. Each strike adds a fixed amount of damage. B lowers the timber’s stiffness, damps its ringing and adds crack sounds after damage exceeds 20%. Both beams break on hit six.

| Measurement | A | B |
| --- | ---: | ---: |
| Pre-break cracks | 0 | 4 |
| Loudness (LUFS) | -23.7 | -24.1 |
| True peak (dBTP) | -3 | -4.1 |

`./capture --play 652` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/impacts.cpp) · [↑ All options](#on-this-page)

<a name="item-653"></a>

## Procedural fracture sounds

**In short** — Builds a new break sound from a spreading crack and the fragments it releases.

[![Procedural fracture sounds. A, left — The same cascade of glass repeats three times. B, right — The bursts of breaking glass and falling shards change on each strike.](../../comparisons/previews/653.png)](../../comparisons/653.gif)

<!-- capture 653 -->
**Listening test** · [Watch the GIF](../../comparisons/653.gif) · [Hear A · WAV](../../comparisons/audio/653-a.wav) · [Hear B · WAV](../../comparisons/audio/653-b.wav) · [Measurements (TSV)](../../comparisons/measurements/653.tsv)

| A · Repeat one shatter | B · New cracks each time |
| --- | --- |
| The same cascade of glass repeats three times. | The bursts of breaking glass and falling shards change on each strike. |

Compare the spacing and pitch of the small tinkling sounds after each break. A crack travels across a pane seven cells wide and four high. B changes the starting point and travel times between cells by seed. The count compares the actual synthesized shatter waveforms.

| Measurement | A | B |
| --- | ---: | ---: |
| Distinct shatters | 1 | 3 |
| Loudness (LUFS) | -20.1 | -20.1 |
| True peak (dBTP) | -3 | -3.1 |

`./capture --play 653` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/impacts.cpp) · [↑ All options](#on-this-page)

<a name="item-654"></a>

## Object-size resonance

**In short** — Changes the pitch and duration of a knock with the size of the object.

[![Object-size resonance. A, left — Each block rings at the same pitch. B, right — The knocks deepen and linger as the blocks grow.](../../comparisons/previews/654.png)](../../comparisons/654.gif)

<!-- capture 654 -->
**Listening test** · [Watch the GIF](../../comparisons/654.gif) · [Hear A · WAV](../../comparisons/audio/654-a.wav) · [Hear B · WAV](../../comparisons/audio/654-b.wav) · [Measurements (TSV)](../../comparisons/measurements/654.tsv)

| A · One reference block | B · Small to large blocks |
| --- | --- |
| Each block rings at the same pitch. | The knocks deepen and linger as the blocks grow. |

Follow the low wooden tone under each of the four initial taps. The model scales resonant frequencies inversely with length and decay time with its square root. Last body mode gives the lowest modeled block frequency on the fourth hit.

| Measurement | A | B |
| --- | ---: | ---: |
| Last body mode (Hz) | 173 | 92.021 |
| Loudness (LUFS) | -21.9 | -21.9 |
| True peak (dBTP) | -3.8 | -3 |

`./capture --play 654` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/impacts.cpp) · [↑ All options](#on-this-page)

<a name="item-655"></a>

## Hollow versus solid resonance

**In short** — Models how a thin shell and the air inside it ring after an impact.

[![Hollow versus solid resonance. A, left — The three knocks die away quickly. B, right — A low hollow tone follows each knock.](../../comparisons/previews/655.png)](../../comparisons/655.gif)

<!-- capture 655 -->
**Listening test** · [Watch the GIF](../../comparisons/655.gif) · [Hear A · WAV](../../comparisons/audio/655-a.wav) · [Hear B · WAV](../../comparisons/audio/655-b.wav) · [Measurements (TSV)](../../comparisons/measurements/655.tsv)

| A · Solid wood | B · Enclosed air cavity |
| --- | --- |
| The three knocks die away quickly. | A low hollow tone follows each knock. |

Listen between taps for a lingering sound inside the box. The box spans ten cells on each axis. B removes the interior and uses the resulting air volume to model a vibrating panel and three cavity resonances. The percentage measures how much of the first hit’s signal energy remains after 100 ms.

| Measurement | A | B |
| --- | ---: | ---: |
| Interior air (cells) | 0 | 512 |
| After 100 ms (%) | 0.173 | 16.982 |
| Loudness (LUFS) | -24 | -24 |
| True peak (dBTP) | -3 | -5.4 |

`./capture --play 655` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/impacts.cpp) · [↑ All options](#on-this-page)

<a name="item-656"></a>

## Debris impact simulation

**In short** — Plays a sound when a falling piece of debris hits the ground, with quieter taps as it settles.

[![Debris impact simulation. A, left — Each break ends with one short burst. B, right — Loose fragments hit the ground and bounce across the stereo field.](../../comparisons/previews/656.png)](../../comparisons/656.gif)

<!-- capture 656 -->
**Listening test** · [Watch the GIF](../../comparisons/656.gif) · [Hear A · WAV](../../comparisons/audio/656-a.wav) · [Hear B · WAV](../../comparisons/audio/656-b.wav) · [Measurements (TSV)](../../comparisons/measurements/656.tsv)

| A · Break alone | B · Break and bouncing chips |
| --- | --- |
| Each break ends with one short burst. | Loose fragments hit the ground and bounce across the stereo field. |

After each of the two breaks, listen for a scatter of smaller impacts. Eleven fragments per break follow ballistic arcs with different launch velocities and rebound speeds. The count includes secondary contacts above the settling threshold within 1.72 seconds of each break.

| Measurement | A | B |
| --- | ---: | ---: |
| Debris contacts | 0 | 59 |
| Last bounce (µs) | 0 | 1,527,117.848 |
| Loudness (LUFS) | -21.5 | -25.1 |
| True peak (dBTP) | -3 | -3 |

`./capture --play 656` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/impacts.cpp) · [↑ All options](#on-this-page)

<a name="item-657"></a>

## Sliding, scraping and rolling

**In short** — Uses speed, friction and distance traveled to shape a continuous movement sound.

[![Sliding, scraping and rolling. A, left — The same steady rubbing follows three contact taps. B, right — A slide swells, a scrape rasps and a rolling object slows over seams.](../../comparisons/previews/657.png)](../../comparisons/657.gif)

<!-- capture 657 -->
**Listening test** · [Watch the GIF](../../comparisons/657.gif) · [Hear A · WAV](../../comparisons/audio/657-a.wav) · [Hear B · WAV](../../comparisons/audio/657-b.wav) · [Measurements (TSV)](../../comparisons/measurements/657.tsv)

| A · Uniform rubbing | B · Changing contact |
| --- | --- |
| The same steady rubbing follows three contact taps. | A slide swells, a scrape rasps and a rolling object slows over seams. |

Follow the three movements from left to right and listen to the widening gaps in the last roll. B samples surface roughness at changing speeds. A spring releases when a scraping tip slips, and the rolling object hits seams spaced 9.2 cm apart.

| Measurement | A | B |
| --- | ---: | ---: |
| Stick-slip events | 0 | 60 |
| Seam crossings | 0 | 11 |
| Loudness (LUFS) | -20.5 | -20 |
| True peak (dBTP) | -3.2 | -3.2 |

`./capture --play 657` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/impacts.cpp) · [↑ All options](#on-this-page)

<a name="item-658"></a>

## Construction and placement feedback

**In short** — Confirms that a newly placed block has settled or fastened into position.

[![Construction and placement feedback. A, left — Wood, stone and steel each land once. B, right — The edges settle and each piece locks into place differently.](../../comparisons/previews/658.png)](../../comparisons/658.gif)

<!-- capture 658 -->
**Listening test** · [Watch the GIF](../../comparisons/658.gif) · [Hear A · WAV](../../comparisons/audio/658-a.wav) · [Hear B · WAV](../../comparisons/audio/658-b.wav) · [Measurements (TSV)](../../comparisons/measurements/658.tsv)

| A · Initial contact only | B · Seat and fasten |
| --- | --- |
| Wood, stone and steel each land once. | The edges settle and each piece locks into place differently. |

Listen for hammer blows after the wood, a gritty crunch under the stone and a double click on the steel. B adds a scripted sequence of two settling contacts per block and material-specific fastening sounds. The count includes each group of mortar grains as one cue.

| Measurement | A | B |
| --- | ---: | ---: |
| Extra cues | 0 | 11 |
| Loudness (LUFS) | -22.2 | -21.6 |
| True peak (dBTP) | -3 | -3 |

`./capture --play 658` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/impacts.cpp) · [↑ All options](#on-this-page)

<a name="item-659"></a>

## Structural stress sounds

**In short** — Uses increasing structural load to warn the player before a support fails.

[![Structural stress sounds. A, left — Weights land on a beam until it breaks. B, right — The loaded beam starts creaking and splintering before the collapse.](../../comparisons/previews/659.png)](../../comparisons/659.gif)

<!-- capture 659 -->
**Listening test** · [Watch the GIF](../../comparisons/659.gif) · [Hear A · WAV](../../comparisons/audio/659-a.wav) · [Hear B · WAV](../../comparisons/audio/659-b.wav) · [Measurements (TSV)](../../comparisons/measurements/659.tsv)

| A · No warning | B · Creaks under load |
| --- | --- |
| Weights land on a beam until it breaks. | The loaded beam starts creaking and splintering before the collapse. |

Listen to the left for the first creak at about one second. Weights load a beam fixed at one end. B triggers warnings as the bending moment rises, and both beams fail at the same threshold. Warning lead measures the time from the first creak trigger to the break.

| Measurement | A | B |
| --- | ---: | ---: |
| Warning lead (µs) | 0 | 1,803,000 |
| Creaks | 0 | 5 |
| Loudness (LUFS) | -24.6 | -23.9 |
| True peak (dBTP) | -3 | -3 |

`./capture --play 659` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/impacts.cpp) · [↑ All options](#on-this-page)

## Further reading

[Material and size in Teardown](https://www.tonalitet.com/project/teardown/) · [How the results are measured](../../game/README.md#first-person-audio-benchmark)

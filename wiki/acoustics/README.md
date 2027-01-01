[Home](../../README.md) · [A–Z](../../INDEX.md) · [Audio basics](../sound/README.md) · [Voxel graphics](../voxel/README.md)

# First-person voxel audio

**Can you hear the water through the rock?** At one second a pick breaks the wall. At three seconds the hole closes. Compare the rush of water between those two hits. Keep the volume low and steady.

[![Dynamic acoustic geometry. A, left — The water stays muffled after the wall breaks. B, right — The rush becomes clear while the hole is open and fades behind the repair.](../../comparisons/previews/625.png)](../../comparisons/625.gif)

<!-- capture 625 -->
**Listening test** · [Watch the GIF](../../comparisons/625.gif) · [Hear A · WAV](../../comparisons/audio/625-a.wav) · [Hear B · WAV](../../comparisons/audio/625-b.wav) · [Measurements (TSV)](../../comparisons/measurements/625.tsv)

| A · Frozen sound paths | B · Recheck after edits |
| --- | --- |
| The water stays muffled after the wall breaks. | The rush becomes clear while the hole is open and fades behind the repair. |

Listen between the chisel at one second and the thud at three. Both walls change twice. B repeats a search through connected air after each edit, then blends between filtered and clear water.

| Measurement | A | B |
| --- | ---: | ---: |
| Searches | 1 | 3 |
| Loudness (LUFS) | -33.6 | -20 |
| True peak (dBTP) | -11.3 | -8.5 |

`./capture --play 625` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

## Choose a listening test

Each four-second comparison includes two stereo recordings, the channel traces and a table of measurements. The GIFs are silent. The [first-person tour](#walk-the-audio-route) has both soundtracks built in.

| I want to… | Try first | Tests |
| --- | --- | ---: |
| [Follow sound through a changing world](paths.md) | [Hear through an opening](paths.md#item-625) | 10 |
| [Hear the size and shape of a space](echoes.md) | [Trace reflected sound](echoes.md#item-634) | 8 |
| [Locate sounds around your head](spatial.md) | [Hear above and below](spatial.md#item-643) | 8 |
| [Make building and breaking sound physical](impacts.md) | [Hear a block weaken](impacts.md#item-652) | 10 |
| [Hear weight and movement in first person](motion.md) | [Layer a footfall](motion.md#item-660) | 6 |
| [Build a responsive outdoor soundscape](nature.md) | [Hear rain on each surface](nature.md#item-668) | 6 |
| [Keep important cues clear under load](mix.md) | [Skip unchanged chunks](mix.md#item-676) | 8 |

## Walk the audio route

[Watch the 40-second first-person tour](../../comparisons/measurements/acoustics/route.mp4) · [Listen to A](../../comparisons/measurements/acoustics/a.wav) · [Listen to B](../../comparisons/measurements/acoustics/b.wav) · [Run a new seed](../../game/README.md#first-person-audio-benchmark)

The video opens with B. Select the other audio track in your player to hear A. Both follow the same camera through the same edits. A plays the baseline effects with clear paths. B uses the enhanced effects and checks how much material lies between each sound and the listener. Pick an individual test to isolate one change.

| Time | Stop | Listen for |
| --- | --- | --- |
| 0 s | Forest | [Changes in the surrounding habitat](nature.md#item-666) |
| 4 s | Cabin | [Droplets striking different surfaces](nature.md#item-668) |
| 8 s | Mine | [The steel ring of the second blow](impacts.md#item-650) |
| 12 s | Tunnel | [Water through a hole](paths.md#item-625) that opens at 13 s and closes at 15 s |
| 16 s | Ridge | [A distant reply from the cliffs](echoes.md#item-640) |
| 20 s | Village | [The warning on a collision course](mix.md#item-672) |
| 24 s | Lake | [A dive below the surface](nature.md#item-671) |
| 28 s | Bridge | [Loose chips](impacts.md#item-656) when the bridge breaks at 29 s and returns at 31 s |
| 32 s | Storm | [The gust and thunder after the flash](nature.md#item-667) |
| 36 s | Tower | [Taps above and below ear level](spatial.md#item-643) through the floor |

## What can we skip without changing the sound?

The [timed run](../../comparisons/measurements/acoustics/summary.tsv) uses **the enhanced soundtrack on both sides**. The first mixer processes all 64 sources. The second skips distant sources once they have faded to zero, keeping their playback clocks aligned. Every left and right sample must match before a result is accepted.

Two laps on an Intel Core Ultra 5 245KF produced 4,800 paired blocks at 48 kHz, seed 73. Each block contains 800 stereo frames and represents 16.67 ms of playback. The mixer ran offline, outside the audio device.

| Measurement | All sources | Skip inaudible sources |
| --- | ---: | ---: |
| Average sources mixed | 64 | 18.77 |
| Median time per block | 186.046 µs | 49.616 µs |
| 99th percentile | 1,305.021 µs | 172.233 µs |
| Maximum | 11.855 ms | 8.065 ms |
| Blocks over 16.67 ms | 0 | 0 |

[Every mixer block](../../comparisons/measurements/acoustics/blocks.tsv) · [32 to 512 sources](../../comparisons/measurements/acoustics/capacity.tsv) · [Loudness and peaks](../../comparisons/measurements/acoustics/levels.tsv)

**How does the mixer scale?** The village test holds the camera path and seed fixed. Each row covers 220 paired blocks after 20 warm-up blocks. These times are for the village alone. A busy machine can push individual blocks well above the median.

| Sources | All, median | Skip silent, median | All, 99th percentile | Skip silent, 99th percentile |
| ---: | ---: | ---: | ---: | ---: |
| 32 | 91.841 µs | 30.090 µs | 132.681 µs | 65.825 µs |
| 64 | 184.144 µs | 49.053 µs | 1,320.648 µs | 272.419 µs |
| 128 | 374.759 µs | 104.857 µs | 2,151.296 µs | 350.994 µs |
| 256 | 754.696 µs | 225.093 µs | 5,329.449 µs | 513.229 µs |
| 512 | 1,563.448 µs | 466.701 µs | 5,801.420 µs | 1,511.845 µs |

For more ways to reduce work, try [updating only edited chunks](mix.md#item-676) first. [Distant sound simplification](mix.md#item-674) and [grouping debris](mix.md#item-677) change what you hear. [A worker thread](mix.md#item-675) shortened the mixer's own job here, but the time from request to output increased. [Tracing every voice](mix.md#item-678) also costs time.

**What happened to frame time?** A separate test drew the route offscreen on a GeForce RTX 4060 Ti at 576 × 324. Putting the optimized mixer on the rendering thread changed median time per step from 0.046 to 0.101 ms, including the GPU wait. This deliberately serial test excludes display and input. The [frame summary](../../comparisons/measurements/acoustics/frames-summary.tsv) includes throughput, 1% low and GPU times. [Inspect each frame](../../comparisons/measurements/acoustics/frames.tsv).

**Which buffer was more reliable?** An isolated PipeWire loop sent four seconds through a software output and back. A 128-frame buffer returned in 2.67 ms at the median, with 25 of 1,500 blocks missing. A 512-frame buffer took 10.67 ms, with 3 of 375 missing. Only returned blocks contribute to latency. Scheduling, other work and the device can affect the result. [Loopback summary](../../comparisons/measurements/acoustics/loopback-summary.tsv) · [Raw callbacks](../../comparisons/measurements/acoustics/loopback.tsv)

## All 56 comparisons

**[Follow sound through a changing world](paths.md)**

[Voxel sound propagation](paths.md#item-624) · [Dynamic acoustic geometry](paths.md#item-625) · [Material-based sound transmission](paths.md#item-626) · [Wall thickness attenuation](paths.md#item-627) · [Sound diffraction](paths.md#item-628) · [Partial occlusion](paths.md#item-629) · [Portal-based directional audio](paths.md#item-630) · [Multiple propagation paths](paths.md#item-631) · [Acoustic path smoothing](paths.md#item-632) · [Speed-of-sound simulation](paths.md#item-633)

**[Hear the size and shape of a space](echoes.md)**

[Ray-traced audio reflections](echoes.md#item-634) · [Dynamic room-size detection](echoes.md#item-635) · [Material-based absorption](echoes.md#item-636) · [Directional early reflections](echoes.md#item-637) · [Dynamic reverberation decay](echoes.md#item-638) · [Connected-room reverberation](echoes.md#item-639) · [Outdoor canyon echoes](echoes.md#item-640) · [Air absorption](echoes.md#item-641)

**[Locate sounds around your head](spatial.md)**

[Measured binaural HRTF](spatial.md#item-642) · [Vertical sound localization](spatial.md#item-643) · [Personalized HRTF profiles](spatial.md#item-644) · [Near-field spatial audio](spatial.md#item-645) · [First-person and third-person sound perspectives](spatial.md#item-646) · [Extended sound sources](spatial.md#item-647) · [Head-orientation tracking](spatial.md#item-648) · [Surround and spatial output modes](spatial.md#item-649)

**[Make building and breaking sound physical](impacts.md)**

[Material-pair collision sounds](impacts.md#item-650) · [Impact energy scaling](impacts.md#item-651) · [Progressive destruction audio](impacts.md#item-652) · [Procedural fracture sounds](impacts.md#item-653) · [Object-size resonance](impacts.md#item-654) · [Hollow versus solid resonance](impacts.md#item-655) · [Debris impact simulation](impacts.md#item-656) · [Sliding, scraping and rolling](impacts.md#item-657) · [Construction and placement feedback](impacts.md#item-658) · [Structural stress sounds](impacts.md#item-659)

**[Hear weight and movement in first person](motion.md)**

[Layered procedural footsteps](motion.md#item-660) · [Wetness-dependent footsteps](motion.md#item-661) · [Gait-dependent movement audio](motion.md#item-662) · [Weight and equipment Foley](motion.md#item-663) · [Dynamic breathing and exertion](motion.md#item-664) · [Physics-based landing sounds](motion.md#item-665)

**[Build a responsive outdoor soundscape](nature.md)**

[Procedural biome soundscapes](nature.md#item-666) · [Weather-responsive acoustics](nature.md#item-667) · [Material-specific rainfall](nature.md#item-668) · [Wind interaction with geometry](nature.md#item-669) · [Dynamic wildlife sound systems](nature.md#item-670) · [Underwater acoustics](nature.md#item-671)

**[Keep important cues clear under load](mix.md)**

[Context-aware sound prioritization](mix.md#item-672) · [Frequency-selective ducking](mix.md#item-673) · [Audio level of detail](mix.md#item-674) · [Asynchronous acoustic simulation](mix.md#item-675) · [Incremental acoustic chunk updates](mix.md#item-676) · [Audio emitter clustering](mix.md#item-677) · [Real audio performance profiling](mix.md#item-678) · [Hearing accessibility and output calibration](mix.md#item-679)

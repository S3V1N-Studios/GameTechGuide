[Home](../../README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Audio and music

[Explore 56 more first-person voxel sound tests](../acoustics/README.md) or [try the audio benchmark](../../game/README.md#first-person-audio-benchmark).

Sounds feel flat, footsteps repeat or dialogue gets buried. Pick the closest match below.

| I want to… | Try first | Format | Options |
| --- | --- | --- | --- |
| [Tell where a sound comes from](position.md) | [A sound has no direction](position.md#item-566) | Listen | 10 |
| [Make the world sound alive](life.md) | [Footsteps ignore the ground](life.md#item-575) | Listen | 8 |
| [Keep dialogue clear and music responsive](mix.md) | [Speech drowned out by background noise](mix.md#item-581) | Listen | 7 |
| [Avoid missing sounds and late effects](playback.md) | [Too many sounds play at once](playback.md#item-419) | Listen | 5 |

## Can you hear the warning over the surf?

[Sidechain Ducking](../../wiki/sound/mix.md#item-581) — Uses one sound to turn another down automatically, like lowering the wind while someone speaks and bringing it back afterward.

[![Sidechain Ducking. A, left — Wind and surf compete with the spoken warning. B, right — The background falls during the warning and recovers afterward.](../../comparisons/previews/581.png)](../../comparisons/581.gif)

<!-- capture 581 -->
**Listening test** · [Watch the GIF](../../comparisons/581.gif) · [Hear A · WAV](../../comparisons/audio/581-a.wav) · [Hear B · WAV](../../comparisons/audio/581-b.wav)

| A · Steady background | B · Speech ducks the background |
| --- | --- |
| Wind and surf compete with the spoken warning. | The background falls during the warning and recovers afterward. |

Follow the background trace through “Watch the gate!” and the pause after the last word. The level of the synthesized voice drives the reduction and a slow release brings the background back.

`./capture --play 581` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/sound.gd)
<!-- /capture -->

## All options

**[Tell where a sound comes from](position.md)**

[Spatial Audio](position.md#item-566) · [HRTF](position.md#item-567) · [Distance attenuation](position.md#item-412) · [Directional sound cones](position.md#item-413) · [Occlusion / Obstruction](position.md#item-568) · [Low-pass filtering](position.md#item-414) · [Reverb Zones](position.md#item-569) · [Convolution Reverb](position.md#item-570) · [Ambisonics](position.md#item-571) · [Doppler Effect](position.md#item-576)

**[Make the world sound alive](life.md)**

[Ambient Soundscapes](life.md#item-577) · [Room Tone & Walla](life.md#item-583) · [Foley Sound Effects](life.md#item-578) · [Footstep Surface Detection](life.md#item-575) · [Sound variations / round robin](life.md#item-418) · [Procedural Audio](life.md#item-572) · [Diegetic vs Non-Diegetic Sound](life.md#item-579) · [Sub-Bass / LFE Impact](life.md#item-582)

**[Keep dialogue clear and music responsive](mix.md)**

[Audio buses / submixes](mix.md#item-415) · [Dynamic range compression / night mode](mix.md#item-416) · [Limiter](mix.md#item-417) · [Dynamic Mixing](mix.md#item-574) · [Sidechain Ducking](mix.md#item-581) · [Adaptive Music](mix.md#item-573) · [Sound Bridge (Audio Pre-Lap)](mix.md#item-580)

**[Avoid missing sounds and late effects](playback.md)**

[Voice limiting and prioritization](playback.md#item-419) · [Voice virtualization](playback.md#item-420) · [Audio streaming](playback.md#item-421) · [Audio event middleware (FMOD Studio, Wwise)](playback.md#item-422) · [Audio buffer size](playback.md#item-423)

[Home](../../README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

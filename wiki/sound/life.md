[Home](../../README.md) · [Audio and music](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Make the world sound alive

**Try this.** Cross wood, grass and stone at different speeds. Listen for obvious repetition and make sure the room still feels occupied between events.

## On this page

**Try first** · [Footsteps ignore the ground](#item-575) — Footstep Surface Detection

**If the problem persists** · [Repeated hits sound identical](#item-418) — Sound variations / round robin

**Go deeper** · [Make a sound from changing inputs](#item-572) — Procedural Audio

[Ambient Soundscapes](#item-577) · [Room Tone & Walla](#item-583) · [Foley Sound Effects](#item-578) · [Footstep Surface Detection](#item-575) · [Sound variations / round robin](#item-418) · [Procedural Audio](#item-572) · [Diegetic vs Non-Diegetic Sound](#item-579) · [Sub-Bass / LFE Impact](#item-582)

<a name="item-577"></a>

## Ambient Soundscapes

**In short** — Combine background sounds like wind and surf to make a place feel alive even when the player stands still.

[![Ambient Soundscapes. A, left — The pier falls silent while the courier stands still. B, right — Wind and rolling surf continue during the pause.](../../comparisons/previews/577.png)](../../comparisons/577.gif)

<!-- capture 577 -->
**Listening test** · [Watch the GIF](../../comparisons/577.gif) · [Hear A · WAV](../../comparisons/audio/577-a.wav) · [Hear B · WAV](../../comparisons/audio/577-b.wav)

| A · Footsteps alone | B · Wind and surf |
| --- | --- |
| The pier falls silent while the courier stands still. | Wind and rolling surf continue during the pause. |

Compare the background meter between the last step and the restart. Two filtered noise layers simulate the wind and the waves.

`./capture --play 577` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/sound.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=audio#ambient-soundscapes) · [↑ All options](#on-this-page)

<a name="item-583"></a>

## Room Tone & Walla

**In short** — Room tone is the quiet background sound of a space. Walla is the murmur of a crowd whose words are hard to make out.

[![Room Tone & Walla. A, left — The sound cuts to silence between character calls. B, right — A quiet hum fills the first gap and a crowd fills the next one.](../../comparisons/previews/583.png)](../../comparisons/583.gif)

<!-- capture 583 -->
**Listening test** · [Watch the GIF](../../comparisons/583.gif) · [Hear A · WAV](../../comparisons/audio/583-a.wav) · [Hear B · WAV](../../comparisons/audio/583-b.wav)

| A · Silent gaps between calls | B · Room tone and crowd murmur |
| --- | --- |
| The sound cuts to silence between character calls. | A quiet hum fills the first gap and a crowd fills the next one. |

Listen between the call and reply in the empty lobby, then compare the gap at rush hour. Synthesized character syllables and overlapping vowel sounds stand in for recorded dialogue and crowd voices.

`./capture --play 583` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/ears.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=audio#room-tone-and-walla) · [↑ All options](#on-this-page)

<a name="item-578"></a>

## Foley Sound Effects

**In short** — Recreate everyday sounds in time with on-screen movements, like a buckle rattling with each step. Artists often perform these sounds with real props.

[![Foley Sound Effects. A, left — Each landing produces a boot thud. B, right — The same thud also shakes a metal buckle.](../../comparisons/previews/578.png)](../../comparisons/578.gif)

<!-- capture 578 -->
**Listening test** · [Watch the GIF](../../comparisons/578.gif) · [Hear A · WAV](../../comparisons/audio/578-a.wav) · [Hear B · WAV](../../comparisons/audio/578-b.wav)

| A · Footsteps alone | B · Footsteps and gear |
| --- | --- |
| Each landing produces a boot thud. | The same thud also shakes a metal buckle. |

Listen for a short rattle just after each footfall and watch the buckle inset. This Foley demonstration models the prop with three metallic strikes synthesized in code.

`./capture --play 578` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/sound.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=audio#foley-sound-effects) · [↑ All options](#on-this-page)

<a name="item-575"></a>

## Footstep Surface Detection

**In short** — Checks the material under each foot as it lands to choose a sound, such as a thud on wood or a click on stone.

[![Footstep Surface Detection. A, left — The same wooden thud plays on both sides of the seam. B, right — A bright stone click replaces the thud at the first stone landing.](../../comparisons/previews/575.png)](../../comparisons/575.gif)

<!-- capture 575 -->
**Listening test** · [Watch the GIF](../../comparisons/575.gif) · [Hear A · WAV](../../comparisons/audio/575-a.wav) · [Hear B · WAV](../../comparisons/audio/575-b.wav)

| A · One footstep everywhere | B · Footsteps by surface |
| --- | --- |
| The same wooden thud plays on both sides of the seam. | A bright stone click replaces the thud at the first stone landing. |

Watch the contact mark below the boot as the courier crosses from wood to stone. The landing position selects between two synthesized footstep clips.

`./capture --play 575` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/sound.gd)
<!-- /capture -->

**Related choices**

- [Sound variations / round robin](../../wiki/sound/life.md#item-418) — Rotates through several versions of a sound in a set order so each footstep can sound a little different.
- [Foley Sound Effects](../../wiki/sound/life.md#item-578) — Recreate everyday sounds in time with on-screen movements, like a buckle rattling with each step. Artists often perform these sounds with real props.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=audio#footstep-surface-detection) · [↑ All options](#on-this-page)

<a name="item-418"></a>

## Sound variations / round robin

**In short** — Rotates through several versions of a sound in a set order so each footstep can sound a little different.

[![Sound variations / round robin. A, left — Every landing replays the first footstep. B, right — The same walk cycles through a tap, a scuff and a heel strike.](../../comparisons/previews/418.png)](../../comparisons/418.gif)

<!-- capture 418 -->
**Listening test** · [Watch the GIF](../../comparisons/418.gif) · [Hear A · WAV](../../comparisons/audio/418-a.wav) · [Hear B · WAV](../../comparisons/audio/418-b.wav)

| A · One repeated step | B · Three steps in rotation |
| --- | --- |
| Every landing replays the first footstep. | The same walk cycles through a tap, a scuff and a heel strike. |

Watch the highlighted waveform change at each landing. These are three individually synthesized clips played in a fixed order.

`./capture --play 418` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/sound.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-572"></a>

## Procedural Audio

**In short** — Uses rules to create or change sounds during play, like raising an engine’s pitch as you press the accelerator.

[![Procedural Audio. A, left — The engine runs at one pitch as the vehicle accelerates. B, right — Engine pitch climbs with throttle and drops as the driver eases off.](../../comparisons/previews/572.png)](../../comparisons/572.gif)

<!-- capture 572 -->
**Listening test** · [Watch the GIF](../../comparisons/572.gif) · [Hear A · WAV](../../comparisons/audio/572-a.wav) · [Hear B · WAV](../../comparisons/audio/572-b.wav)

| A · Fixed engine pitch | B · Engine follows throttle |
| --- | --- |
| The engine runs at one pitch as the vehicle accelerates. | Engine pitch climbs with throttle and drops as the driver eases off. |

Compare the throttle trace with the pitch trace over the same drive. This simple motor model ties the sound frequency and vehicle speed directly to one throttle control.

`./capture --play 572` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/sound.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=audio#procedural-audio) · [↑ All options](#on-this-page)

<a name="item-579"></a>

## Diegetic vs Non-Diegetic Sound

**In short** — Diegetic sound comes from inside the game world, like an alert on a radio. Non-diegetic sound goes straight to the player, like a warning from the interface.

[![Diegetic vs Non-Diegetic Sound. A, left — The radio fades with distance and sounds muffled through the door. B, right — The same alert reaches the player directly at a steady level.](../../comparisons/previews/579.png)](../../comparisons/579.gif)

<!-- capture 579 -->
**Listening test** · [Watch the GIF](../../comparisons/579.gif) · [Hear A · WAV](../../comparisons/audio/579-a.wav) · [Hear B · WAV](../../comparisons/audio/579-b.wav)

| A · Radio in the room | B · Alert for the player |
| --- | --- |
| The radio fades with distance and sounds muffled through the door. | The same alert reaches the player directly at a steady level. |

Listen to the repeated alert before and after the courier crosses the door. A distance gain and a low-pass filter stand in for the room acoustics.

`./capture --play 579` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/ears.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=audio#diegetic-vs-non-diegetic-sound) · [↑ All options](#on-this-page)

<a name="item-582"></a>

## Sub-Bass / LFE Impact

**In short** — Sub-bass is very low sound that gives a hit a deep thump. LFE is a separate channel for low-frequency effects in a surround mix.

[![Sub-Bass / LFE Impact. A, left — The hit has a short, sharp crack. B, right — The same hit carries a longer low thump.](../../comparisons/previews/582.png)](../../comparisons/582.gif)

<!-- capture 582 -->
**Listening test** · [Watch the GIF](../../comparisons/582.gif) · [Hear A · WAV](../../comparisons/audio/582-a.wav) · [Hear B · WAV](../../comparisons/audio/582-b.wav)

| A · Sharp impact | B · Impact with sub-bass |
| --- | --- |
| The hit has a short, sharp crack. | The same hit carries a longer low thump. |

Compare the low band after each hit, especially on speakers that reproduce bass. The example mixes 48 Hz into both stereo channels and uses no separate LFE channel.

`./capture --play 582` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/sound.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=audio#sub-bass-lfe-impact) · [↑ All options](#on-this-page)

## Further reading

[Positional sound and acoustics](https://valvesoftware.github.io/steam-audio/) · [Sound effects and mixing](https://docs.godotengine.org/en/stable/tutorials/audio/audio_effects.html) · [Managing simultaneous sounds](https://dev.epicgames.com/documentation/en-us/unreal-engine/audio-engine-overview-in-unreal-engine)

---

[← Tell where a sound comes from](position.md) · [Audio and music](README.md) · [A–Z](../../INDEX.md) · [Keep dialogue clear and music responsive →](mix.md)

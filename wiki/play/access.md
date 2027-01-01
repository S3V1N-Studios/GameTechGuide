[Home](../../README.md) · [Controls, game feel and accessibility](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Make the game easier to see, hear and operate

**Try this.** Try a session muted and with a smaller picture. Check that warnings have a second cue, text still fits and settings survive a restart.

## On this page

**Try first** · [Large text gets cut off](#item-404) — UI scaling and text reflow

**If the problem persists** · [Important colors look alike](#item-405) — Color-independent cues

**Go deeper** · [Read menu options aloud](#item-409) — Menu narration / text-to-speech

[UI scaling and text reflow](#item-404) · [Color-independent cues](#item-405) · [Subtitles and closed captions](#item-406) · [Visual sound indicators](#item-407) · [Menu narration / text-to-speech](#item-409) · [Assist mode](#item-410) · [Checkpointing and autosave](#item-411)

<a name="item-404"></a>

## UI scaling and text reflow

**In short** — Enlarge words and controls while rearranging the layout to fit the screen.

![UI scaling and text reflow. A, left — The delivery instructions fit on one line. B, right — Larger letters wrap onto two complete lines.](../../comparisons/404.png)

<!-- capture 404 -->
**Gameplay**

| A · Small single line | B · Large wrapped text |
| --- | --- |
| The delivery instructions fit on one line. | Larger letters wrap onto two complete lines. |

Check that both versions end with the words “comes in.” The box keeps the same width and allows enough height for the wrapped text.

`./capture --play 404` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/pixels.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-405"></a>

## Color-independent cues

**In short** — Pair color with icons, shapes or patterns so players can tell teams and warnings apart without relying on color alone.

![Color-independent cues. A, left — Color distinguishes pickups from hazards. B, right — A star means collect and an X means avoid.](../../comparisons/405.png)

<!-- capture 405 -->
**Gameplay**

| A · Color alone | B · Color and symbols |
| --- | --- |
| Color distinguishes pickups from hazards. | A star means collect and an X means avoid. |

Use the key at the top to identify the hazards in the grayscale row. The lower row converts the gem colors to shades of gray for a contrast check.

`./capture --play 405` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/pixels.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-406"></a>

## Subtitles and closed captions

**In short** — Subtitles show spoken words. Players can turn on closed captions to see dialogue, speaker names and sound cues such as a ringing bell.

[![Subtitles and closed captions. A, left — The ferry bell rings and a guard calls out. B, right — A caption names the bell and quotes the guard.](../../comparisons/previews/406.png)](../../comparisons/406.gif)

<!-- capture 406 -->
**Listening test** · [Watch the GIF](../../comparisons/406.gif) · [Hear A · WAV](../../comparisons/audio/406-a.wav) · [Hear B · WAV](../../comparisons/audio/406-b.wav)

| A · Bell and voice only | B · Sound and speech captions |
| --- | --- |
| The ferry bell rings and a guard calls out. | A caption names the bell and quotes the guard. |

Watch the swinging bell and then the guard as the warning appears. Both audio tracks contain the same bell and synthesized speech and the GIF is silent.

`./capture --play 406` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/pixels.gd)
<!-- /capture -->

**Related choices**

- [Visual sound indicators](../../wiki/play/access.md#item-407) — Show where important noises come from, useful when a player can’t hear them.
- [Menu narration / text-to-speech](../../wiki/play/access.md#item-409) — Reads the selected option, its value and its purpose aloud as the player moves through menus.

[↑ All options](#on-this-page)

<a name="item-407"></a>

## Visual sound indicators

**In short** — Show where important noises come from, useful when a player can’t hear them.

[![Visual sound indicators. A, left — The ferry crosses the view as the camera turns. B, right — A gold arrow follows the ringing bell from right to left.](../../comparisons/previews/407.png)](../../comparisons/407.gif)

<!-- capture 407 -->
**Listening test** · [Watch the GIF](../../comparisons/407.gif) · [Hear A · WAV](../../comparisons/audio/407-a.wav) · [Hear B · WAV](../../comparisons/audio/407-b.wav)

| A · Ferry bell alone | B · Arrow toward the bell |
| --- | --- |
| The ferry crosses the view as the camera turns. | A gold arrow follows the ringing bell from right to left. |

Watch where the arrow points as the ferry passes behind the courier. The two identical audio tracks keep the bell centered to isolate the visual cue.

`./capture --play 407` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/pixels.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-409"></a>

## Menu narration / text-to-speech

**In short** — Reads the selected option, its value and its purpose aloud as the player moves through menus.

[![Menu narration / text-to-speech. A, left — Moving the highlight changes the visible help in silence. B, right — A voice reads the selected option, its value and its help.](../../comparisons/previews/409.png)](../../comparisons/409.gif)

<!-- capture 409 -->
**Listening test** · [Watch the GIF](../../comparisons/409.gif) · [Hear A · WAV](../../comparisons/audio/409-a.wav) · [Hear B · WAV](../../comparisons/audio/409-b.wav)

| A · Silent menu selection | B · Narrate the current option |
| --- | --- |
| Moving the highlight changes the visible help in silence. | A voice reads the selected option, its value and its help. |

Play the audio and follow the transcript as focus moves from Captions to Hints to Rumble. The demo uses offline eSpeak NG clips, and pressing Space in play mode enables speech as you navigate with the arrow keys.

`./capture --play 409` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/strategy.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-410"></a>

## Assist mode

**In short** — Lets players change specific challenges like timing windows, game speed or damage taken.

[![Assist mode. A, left — The late jump misses and the courier falls. B, right — Selecting seven extra ticks lets the same press count.](../../comparisons/previews/410.png)](../../comparisons/410.gif)

<!-- capture 410 -->
**Gameplay** · [Watch the GIF](../../comparisons/410.gif)

| A · Timing assist off | B · Timing assist selected |
| --- | --- |
| The late jump misses and the courier falls. | Selecting seven extra ticks lets the same press count. |

Watch the switch before the courier reaches the edge and the jump four ticks after leaving it. This assist enables the coyote time in example 520 for seven ticks, about 117 ms at this game’s update rate.

`./capture --play 410` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-411"></a>

## Checkpointing and autosave

**In short** — A checkpoint sets where you restart after a mistake. Autosave records progress automatically so you can resume after leaving the game.

[![Checkpointing and autosave. A, left — The courier reappears at the gold start flag after falling. B, right — Touching the mint flag changes where the courier reappears.](../../comparisons/previews/411.png)](../../comparisons/411.gif)

<!-- capture 411 -->
**Gameplay** · [Watch the GIF](../../comparisons/411.gif)

| A · Restart at the beginning | B · Restart at the flag |
| --- | --- |
| The courier reappears at the gold start flag after falling. | Touching the mint flag changes where the courier reappears. |

Compare the two flags after the same fall. This checkpoint lasts for the current run, while autosave requires saving progress and restoring it on reload.

`./capture --play 411` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

## Further reading

[Game Accessibility Guidelines](https://gameaccessibilityguidelines.com/basic/) · [Visual comfort](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/117)

---

[← Show players what to do](interface.md) · [Controls, game feel and accessibility](README.md) · [A–Z](../../INDEX.md) · [Balance challenge and choice →](challenge.md)

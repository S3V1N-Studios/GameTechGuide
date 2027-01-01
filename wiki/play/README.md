[Home](../../README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Controls, game feel and accessibility

Jumps feel unfair, menus are hard to read or players miss cues. Pick the closest match below.

| I want to… | Try first | Format | Options |
| --- | --- | --- | --- |
| [Make buttons and aiming feel right](input.md) | [Missed jump just after the edge](input.md#item-520) | Motion | 10 |
| [Make hits, dodges and warnings feel fair](combat.md) | [An attack gives too little warning](combat.md#item-532) | Motion | 6 |
| [Show players what to do](interface.md) | [The player misses an action](interface.md#item-402) | Motion | 5 |
| [Make the game easier to see, hear and operate](access.md) | [Large text gets cut off](access.md#item-404) | Still | 7 |
| [Balance challenge and choice](challenge.md) | [Give the player another way past a pursuer](challenge.md#item-540) | Motion | 5 |

## How late is too late to jump?

[Coyote Time](../../wiki/play/input.md#item-520) — Lets a jump still count just after you’ve run off a ledge.

[![Coyote Time. A, left — The courier walks off the edge and misses a jump pressed four ticks later. B, right — The same jump clears the gap and lands on the far side.](../../comparisons/previews/520.png)](../../comparisons/520.gif)

<!-- capture 520 -->
**Gameplay** · [Watch the GIF](../../comparisons/520.gif)

| A · Too late to jump | B · Seven ticks of grace |
| --- | --- |
| The courier walks off the edge and misses a jump pressed four ticks later. | The same jump clears the gap and lands on the far side. |

Watch for the gold jump mark just beyond the lip and compare the landings. The game accepts jumps for seven ticks after leaving the ground, about 117 ms at 60 ticks per second.

`./capture --play 520` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)
<!-- /capture -->

## All options

**[Make buttons and aiming feel right](input.md)**

[Responsive Controls](input.md#item-525) · [Coyote Time](input.md#item-520) · [Input Buffering](input.md#item-521) · [Animation Canceling](input.md#item-522) · [Input mapping and rebinding](input.md#item-396) · [Stick dead zones](input.md#item-397) · [Sensitivity and response curves](input.md#item-398) · [Gyro aiming](input.md#item-399) · [Aim slowdown and magnetism](input.md#item-400) · [Hold / toggle options](input.md#item-401)

**[Make hits, dodges and warnings feel fair](combat.md)**

[Telegraphing & Anticipation Cues](combat.md#item-532) · [Hitboxes & Hurtboxes](combat.md#item-533) · [I-Frames (Invincibility Frames)](combat.md#item-534) · [Parry & Stagger Window](combat.md#item-535) · [Camera Lock-On & Soft Targeting](combat.md#item-536) · [Stealth Vision Cones & Light Gems](combat.md#item-541)

**[Show players what to do](interface.md)**

[Context-sensitive prompts](interface.md#item-402) · [Input glyph switching](interface.md#item-403) · [Diegetic UI (In-World HUD)](interface.md#item-530) · [Spatial UI / World-Space Markers](interface.md#item-531) · [Photo Mode & Free Cam](interface.md#item-543)

**[Make the game easier to see, hear and operate](access.md)**

[UI scaling and text reflow](access.md#item-404) · [Color-independent cues](access.md#item-405) · [Subtitles and closed captions](access.md#item-406) · [Visual sound indicators](access.md#item-407) · [Menu narration / text-to-speech](access.md#item-409) · [Assist mode](access.md#item-410) · [Checkpointing and autosave](access.md#item-411)

**[Balance challenge and choice](challenge.md)**

[Emergent Gameplay / Systemic Physics](challenge.md#item-538) · [Dynamic Difficulty Adjustment (DDA)](challenge.md#item-539) · [Environmental Hazards & Interactive Props](challenge.md#item-540) · [Traversal & Parkour Flow](challenge.md#item-542) · [AI director](challenge.md#item-383)

[Home](../../README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

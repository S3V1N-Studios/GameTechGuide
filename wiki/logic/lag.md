[Home](../../README.md) · [Enemies and online play](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Hide network delay and correct mistakes

**Try this.** Play a quick turn and stop with added network delay in a test build. Watch your own character separately from the other player.

## On this page

**Try first** · [Remote movement jumps around](#item-429) — Snapshot interpolation

**If the problem persists** · [Local movement feels delayed](#item-427) — Client-side prediction

**Go deeper** · [Replay after late input](#item-432) — Rollback netcode (GGPO)

[Client-side prediction](#item-427) · [Server reconciliation](#item-428) · [Snapshot interpolation](#item-429) · [Extrapolation](#item-430) · [Lag compensation / server rewind](#item-431) · [Rollback netcode (GGPO)](#item-432)

<a name="item-427"></a>

## Client-side prediction

**In short** — Moves your character immediately using your own controls while the server’s answer is still traveling.

[![Client-side prediction. A, left — The player waits 14 ticks for the first move. B, right — The player moves on the key press.](../../comparisons/previews/427.png)](../../comparisons/427.gif)

<!-- capture 427 -->
**Gameplay** · [Watch the GIF](../../comparisons/427.gif)

| A · Wait for the server | B · Predict the local move |
| --- | --- |
| The player waits 14 ticks for the first move. | The player moves on the key press. |

Watch the gold flash and compare the player with the mint line marking the latest server reply. The client and server use the same movement rule. The local link holds each reply for 14 ticks.

`./capture --play 427` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)
<!-- /capture -->

**Related choices**

- [Server reconciliation](../../wiki/logic/lag.md#item-428) — Corrects a prediction using the server’s answer, then reapplies any newer inputs.
- [Snapshot interpolation](../../wiki/logic/lag.md#item-429) — Smooths other players’ movement by showing a point between two received updates, at the cost of a little delay.
- [Rollback netcode (GGPO)](../../wiki/logic/lag.md#item-432) — Predicts missing inputs, then rewinds and quickly replays the game if the real inputs differ.

[↑ All options](#on-this-page)

<a name="item-428"></a>

## Server reconciliation

**In short** — Corrects a prediction using the server’s answer, then reapplies any newer inputs.

[![Server reconciliation. A, left — The prediction passes through the red barrier. B, right — The player snaps back and stays on the near side.](../../comparisons/previews/428.png)](../../comparisons/428.gif)

<!-- capture 428 -->
**Gameplay** · [Watch the GIF](../../comparisons/428.gif)

| A · Keep the local prediction | B · Correct and replay inputs |
| --- | --- |
| The prediction passes through the red barrier. | The player snaps back and stays on the near side. |

Watch the gold arrows turn mint as the player reverses after the first wall correction. Each local reply includes the last processed input. A collision also tells the client where the barrier is.

`./capture --play 428` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-429"></a>

## Snapshot interpolation

**In short** — Smooths other players’ movement by showing a point between two received updates, at the cost of a little delay.

[![Snapshot interpolation. A, left — The remote courier jumps from dot to dot. B, right — The courier glides one sample interval behind.](../../comparisons/previews/429.png)](../../comparisons/429.gif)

<!-- capture 429 -->
**Gameplay** · [Watch the GIF](../../comparisons/429.gif)

| A · Hold the newest sample | B · Interpolate between samples |
| --- | --- |
| The remote courier jumps from dot to dot. | The courier glides one sample interval behind. |

Follow the white pointer beneath the blue courier between mint sample dots. The local client displays the remote courier 20 ticks behind so it can blend two known positions.

`./capture --play 429` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-430"></a>

## Extrapolation

**In short** — Guesses where another player will be based on recent motion. A sudden turn can make the guess wrong.

[![Extrapolation. A, left — The blue courier waits near the stop. B, right — The blue courier overshoots before the next update.](../../comparisons/previews/430.png)](../../comparisons/430.gif)

<!-- capture 430 -->
**Gameplay** · [Watch the GIF](../../comparisons/430.gif)

| A · Hold the last position | B · Guess from recent motion |
| --- | --- |
| The blue courier waits near the stop. | The blue courier overshoots before the next update. |

Compare the blue courier with the red stop line during the pause. The client estimates speed from the two latest local messages and projects the position until another arrives.

`./capture --play 430` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-431"></a>

## Lag compensation / server rewind

**In short** — Lets the server check a past scene when judging a shot so it can account for what the shooter saw.

[![Lag compensation / server rewind. A, left — The moving target has left the shot line and the shot misses. B, right — The stored position lies on the shot line and the shot hits.](../../comparisons/previews/431.png)](../../comparisons/431.gif)

<!-- capture 431 -->
**Gameplay** · [Watch the GIF](../../comparisons/431.gif)

| A · Check on arrival | B · Rewind to the shot |
| --- | --- |
| The moving target has left the shot line and the shot misses. | The stored position lies on the shot line and the shot hits. |

Compare the gold shot circle with the red arrival square and see where the mint arrow points. The local server keeps past target positions so it can check a delayed shot against the position the shooter saw.

`./capture --play 431` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-432"></a>

## Rollback netcode (GGPO)

**In short** — Predicts missing inputs, then rewinds and quickly replays the game if the real inputs differ.

[![Rollback netcode (GGPO). A, left — The guessed straight path separates from the blue ring. B, right — Restoring tick 44 and replaying the turn brings the paths together.](../../comparisons/previews/432.png)](../../comparisons/432.gif)

<!-- capture 432 -->
**Gameplay** · [Watch the GIF](../../comparisons/432.gif)

| A · Keep the wrong guess | B · Rollback and replay |
| --- | --- |
| The guessed straight path separates from the blue ring. | Restoring tick 44 and replaying the turn brings the paths together. |

Watch the gold courier rejoin the blue ring when the late turn arrives. This independent rollback implementation runs two local peers and uses no GGPO library.

`./capture --play 432` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

## Further reading

[Client prediction](https://www.gabrielgambetta.com/client-side-prediction-server-reconciliation.html) · [Interpolation](https://www.gabrielgambetta.com/entity-interpolation.html) · [Lag compensation](https://www.gabrielgambetta.com/lag-compensation.html) · [Rollback networking](https://www.ggpo.net/)

---

[← Keep players in agreement](network.md) · [Enemies and online play](README.md) · [A–Z](../../INDEX.md)

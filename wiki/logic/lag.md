[Home](../../README.md) · [Enemies and online play](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Hide network delay and correct mistakes

**Try this.** Play a quick turn and stop with added network delay in a test build. Watch your own character separately from the other player.

## On this page

[Client-side prediction](#item-427) · [Server reconciliation](#item-428) · [Snapshot interpolation](#item-429) · [Extrapolation](#item-430) · [Lag compensation / server rewind](#item-431) · [Rollback netcode (GGPO)](#item-432)

<a name="item-427"></a>

## Client-side prediction

**In short** — Moves your character immediately using your own controls while the server’s answer is still traveling.

![Client-side prediction GIF. Without on the left, with on the right.](../../comparisons/427.gif)

<!-- capture 427 -->
**Game capture** · [Replay 427](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)

Local simulation. Gold shows the client. Blue tracks the latest delivered server position one lane over.
<!-- /capture -->

Compare [Server reconciliation](../../wiki/logic/lag.md#item-428) · [Snapshot interpolation](../../wiki/logic/lag.md#item-429) · [Rollback netcode (GGPO)](../../wiki/logic/lag.md#item-432) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-428"></a>

## Server reconciliation

**In short** — Corrects a prediction using the server’s answer, then reapplies any newer inputs.

![Server reconciliation GIF. Without on the left, with on the right.](../../comparisons/428.gif)

<!-- capture 428 -->
**Game capture** · [Replay 428](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)

Local simulation. Gold shows the client. Blue tracks the latest delivered server position one lane over.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-429"></a>

## Snapshot interpolation

**In short** — Smooths other players’ movement by showing a point between two received updates, at the cost of a little delay.

![Snapshot interpolation GIF. Without on the left, with on the right.](../../comparisons/429.gif)

<!-- capture 429 -->
**Game capture** · [Replay 429](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)

Local simulation. Gold shows the client. Blue tracks the latest delivered server position one lane over.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-430"></a>

## Extrapolation

**In short** — Guesses where another player will be based on recent motion. A sudden turn can make the guess wrong.

![Extrapolation GIF. Without on the left, with on the right.](../../comparisons/430.gif)

<!-- capture 430 -->
**Game capture** · [Replay 430](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)

Local simulation. Gold shows the client. Blue tracks the latest delivered server position one lane over.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-431"></a>

## Lag compensation / server rewind

**In short** — Lets the server check a past scene when judging a shot so it can account for what the shooter saw.

![Lag compensation / server rewind GIF. Without on the left, with on the right.](../../comparisons/431.gif)

<!-- capture 431 -->
**Game capture** · [Replay 431](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)

A local server checks the courier’s position on arrival or rewinds to the tick when the shot was fired.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-432"></a>

## Rollback netcode (GGPO)

**In short** — Predicts missing inputs, then rewinds and quickly replays the game if the real inputs differ.

![Rollback netcode (GGPO) GIF. Without on the left, with on the right.](../../comparisons/432.gif)

<!-- capture 432 -->
**Game capture** · [Replay 432](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)

Local rollback example. Late directional inputs correct the stored state, then recent ticks are simulated again.
<!-- /capture -->

[↑ Top](#on-this-page)

## Further reading

[Client prediction](https://www.gabrielgambetta.com/client-side-prediction-server-reconciliation.html) · [Interpolation](https://www.gabrielgambetta.com/entity-interpolation.html) · [Lag compensation](https://www.gabrielgambetta.com/lag-compensation.html) · [Rollback networking](https://www.ggpo.net/)

---

[← Keep players in agreement](network.md) · [Enemies and online play](README.md) · [A–Z](../../INDEX.md)

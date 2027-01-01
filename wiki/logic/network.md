[Home](../../README.md) · [Enemies and online play](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Keep players in agreement

**Try this.** Open one door while two players watch. Check that both see the same result and that a late arrival also sees the correct state.

## On this page

[Server authority](#item-424) · [Tick rate](#item-425) · [State replication](#item-426) · [Deterministic lockstep](#item-433) · [Delta compression](#item-434) · [Interest management](#item-435) · [Matchmaking](#item-436)

<a name="item-424"></a>

## Server authority

**In short** — Makes one machine responsible for deciding what happened so players can agree on scores, hits and positions.

![Server authority GIF. Without on the left, with on the right.](../../comparisons/424.gif)

<!-- capture 424 -->
**Game capture** · [Replay 424](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)

Local simulation. Gold shows the client. Blue tracks the latest delivered server position one lane over.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-425"></a>

## Tick rate

**In short** — How often the game or server advances its simulation. The screen can draw more or fewer times than this.

![Tick rate GIF. Without on the left, with on the right.](../../comparisons/425.gif)

<!-- capture 425 -->
**Game capture** · [Replay 425](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)

Local simulation. Gold shows the client. Blue tracks the latest delivered server position one lane over.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-426"></a>

## State replication

**In short** — Sends important changes like a door opening from one machine to the others.

![State replication GIF. Without on the left, with on the right.](../../comparisons/426.gif)

<!-- capture 426 -->
**Game capture** · [Replay 426](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)

Local simulation. Gold shows the client. Blue tracks the latest delivered server position one lane over.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-433"></a>

## Deterministic lockstep

**In short** — Sends player commands and has each machine run the same simulation. Everyone must agree on the result.

![Deterministic lockstep GIF. Without on the left, with on the right.](../../comparisons/433.gif)

<!-- capture 433 -->
**Game capture** · [Replay 433](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)

Two local peers advance independently or wait for the same input tick.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-434"></a>

## Delta compression

**In short** — Sends what changed since a known earlier update, like one player’s position instead of the whole match.

![Delta compression GIF. Without on the left, with on the right.](../../comparisons/434.gif)

<!-- capture 434 -->
**Game capture** · [Replay 434](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)

Compare bytes written for eight 32-bit values with sending only changed fields and their indices.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-435"></a>

## Interest management

**In short** — Sends each player only the updates they need, like events near them in a large world.

![Interest management GIF. Without on the left, with on the right.](../../comparisons/435.gif)

<!-- capture 435 -->
**Game capture** · [Replay 435](../../game/README.md#play-a-comparison) · [Scene code](../../game/swarm.gd)

Watch the live counter while the same turret fires. Counts describe this scene, not a measured speedup.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-436"></a>

## Matchmaking

**In short** — Groups players using factors like skill, connection quality, party size and time spent waiting.

![Matchmaking. Without — First available players. With — Group by skill and connection.](../../comparisons/436.png)

<!-- capture 436 -->
*Illustration* · [Contribute footage for 436](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

## Further reading

[Client prediction](https://www.gabrielgambetta.com/client-side-prediction-server-reconciliation.html) · [Interpolation](https://www.gabrielgambetta.com/entity-interpolation.html) · [Lag compensation](https://www.gabrielgambetta.com/lag-compensation.html) · [Rollback networking](https://www.ggpo.net/)

---

[← Give enemies believable decisions](decisions.md) · [Enemies and online play](README.md) · [A–Z](../../INDEX.md) · [Hide network delay and correct mistakes →](lag.md)

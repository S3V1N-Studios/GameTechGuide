[Home](../../README.md) · [Enemies and online play](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Keep players in agreement

**Try this.** Open one door while two players watch. Check that both see the same result and that a late arrival also sees the correct state.

## On this page

[Server authority](#item-424) · [Tick rate](#item-425) · [State replication](#item-426) · [Deterministic lockstep](#item-433) · [Delta compression](#item-434) · [Interest management](#item-435) · [Matchmaking](#item-436)

<a name="item-424"></a>

## Server authority

**In short** — Makes one machine responsible for deciding what happened so players can agree on scores, hits and positions.

![Server authority. Without — Players disagree on score. With — One shared result.](../../comparisons/424.png)

<!-- capture 424 -->
*Illustration* · [Play example 424](../../game/README.md#play-a-comparison)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-425"></a>

## Tick rate

**In short** — How often the game or server advances its simulation. The screen can draw more or fewer times than this.

![Tick rate. Without — Long gaps between updates. With — More simulation updates.](../../comparisons/425.png)

<!-- capture 425 -->
*Illustration* · [Play example 425](../../game/README.md#play-a-comparison)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-426"></a>

## State replication

**In short** — Sends important changes like a door opening from one machine to the others.

![State replication. Without — Only one player sees it open. With — The other player sees it too.](../../comparisons/426.png)

<!-- capture 426 -->
*Illustration* · [Play example 426](../../game/README.md#play-a-comparison)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-433"></a>

## Deterministic lockstep

**In short** — Sends player commands and has each machine run the same simulation. Everyone must agree on the result.

![Deterministic lockstep. Without — Send the whole state. With — Repeat the same commands.](../../comparisons/433.png)

<!-- capture 433 -->
*Illustration* · [Play example 433](../../game/README.md#play-a-comparison)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-434"></a>

## Delta compression

**In short** — Sends what changed since a known earlier update, like one player’s position instead of the whole match.

![Delta compression. Without — Send every property. With — Send only the changed value.](../../comparisons/434.png)

<!-- capture 434 -->
*Illustration* · [Play example 434](../../game/README.md#play-a-comparison)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-435"></a>

## Interest management

**In short** — Sends each player only the updates they need, like events near them in a large world.

![Interest management. Without — Send every player location. With — Send nearby changes.](../../comparisons/435.png)

<!-- capture 435 -->
*Illustration* · [Play example 435](../../game/README.md#play-a-comparison)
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

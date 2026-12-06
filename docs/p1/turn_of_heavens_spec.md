# P1-B Turn of the Heavens: build spec (Mana)

Checked 2026-12-04 against the Tuufless page (steps 11–15), diagrams `utopian_sky_06..10`, and cactbot `futures_rewritten.ts`. 9CD6 is the fire clone ("Lightning Safe") and 9CD7 is the lightning clone ("Fire Safe"): the circles that match the clone's colour are the large ones. Burnt Strike Lightning is "line → out" and Burnt Strike Fire is "line → knockback".

Positions use the same convention as P1-A: angle **clockwise from North**, `r` from the boss, 1 diagram px ≈ 0.172 sim units, North = +x, East = +y.

## Timeline (sequence t = cactbot − 50.0)

| t | cactbot | Event | Sim action |
|---|---|---|---|
| 0.5 | — | start | bots go to the CB clock spots (same as P1-A) |
| 1.0 | ~51.0 | clone **Cyclonic Break** castbar (4.9 s) | boss placeholder glows red/blue (rolled) |
| 6.6 | 56.6 | CB 1 | 8 protean cones; North clone appears and glows red/blue (TotH colour) |
| 6.7 | — | — | bots go to the colour's rotated spots |
| 8.6 | 58.6 | CB 2 + Sinsmoke / Sinsmite | |
| 8.7 | — | — | bots back to the clock spots |
| 10.6 | 60.6 | CB 3 | bots rotate CW 22.5° |
| 10.8 | — | Burnt Strike (lightning) castbar, 4 s (estimated) | East clone appears |
| 12.6 | 62.6 | CB 4 | |
| 12.7 | — | — | bots go North (tanks + healers) / South (DPS) at r 28 |
| 13.8 | 63.8 | **Turn of the Heavens**: 8 circles shown | 2 random Prey, each tethered to the East clone (user request 2026-12-04; the clone stays until Sinsmoke) |
| 14.8 | 64.8 | **Burnt Strike (lightning)** | E–W line, width 21.5 |
| 16.5 | 66.5 | **Burnout** | E–W line, width 43 |
| 16.6 | — | — | groups (with Prey swaps) go to their spot on the safe side |
| 16.8 | — | Burnt Strike (fire) castbar, 4 s (estimated) | North clone casts |
| 20.8 | 70.8 | **Burnt Strike (fire)** | N–S line, width 21.5 |
| 20.9 | — | — | bots move in, next to the line (6 from centre) |
| 22.8 | 72.8 | **Blastburn** | push 30 away from the N–S line (ignores knockback immunity) |
| 24.0 | — | circles resolve (time estimated) | small r 10.7 / large r 21.5 |
| 25.4 | 75.4 | **Floating Fetters** on the 2 Prey | rooted |
| 28.6 | 78.6 | **Sinsmoke** | stack r 13 on each Prey, must hit 4 |
| 31.0 | 81.0 | Burnished Glory castbar (5 s) | boss reappears |
| 36.0 | 86.0 | Burnished Glory | raid-wide (castbar only) |

## Randomness
- CB colour: red (pairs) or blue (spread), same as P1-A.
- TotH colour (North clone): red or blue. The large circles are that colour. The safe side is the other half.
- 2 Prey targets out of 8.
- Circle layout: diagram 07 shows red at N, NW, W, SW and blue at NE, E, SE, S (circle centres at r 32). **User decision 2026-12-04: mirror it 50/50** (red at N, NE, E, SE and blue at NW, W, SW, S).

## Positions
- **Lightning dodge** (user decision: final groups by role, the Prey swaps cross after Burnout): North group at (r 28, 0°), South group at (r 28, 180°).
- **Groups:** North = MT, ST, H1, H2; South = D1–D4.
  - Group with 2 Prey: priority `North: H1 H2 MT ST D1 D2 D3 D4 :South`. The Prey nearer North in the list stays North and the other goes South.
  - Group with 0 Prey: its MT or D1 swaps in to fill the gap.
  - Result: both Prey North → the later Prey goes South and D1 comes North. Both Prey South → the earlier Prey goes North and MT goes South. Confirmed by the user 2026-12-04.
- **Fire stack** (safe side `s` = +1 East / −1 West): North group at (x 13, y 17·s), South group at (x −13, y 17·s).
- **Move in:** same x, y = 6·s. Blastburn pushes them to y ≈ 36·s → r ≈ 38.4.
- If you don't move in: 17 + 30 = 47, outside the death wall (43) → fail.

## AoEs
| Spell | Shape | Size | Fail |
|---|---|---|---|
| Cyclonic Break 1–4, Sinsmoke / Sinsmite | as P1-A | | |
| Burnt Strike (lightning) | line E→W through the centre | width 21.5, length 92 | `[0, 0]` |
| Burnout | line E→W | width 43, length 92 | `[0, 0]` |
| Burnt Strike (fire) | line N→S | width 21.5, length 92 | `[0, 0]` |
| Blastburn | knockback 30 away from the N–S line | | death wall |
| Turn of the Heavens circles | 4 red + 4 blue at r 32 | large 21.5, small 10.7 | `[0, 0, "Brightfire"]` |
| Sinsmoke (Prey stacks) | circle on each Prey | r 13 | `[4, 4]` |

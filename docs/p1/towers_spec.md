# P1-D Towers: build spec (Mana)

Checked 2026-12-04 against the Tuufless page (steps 27–30), diagrams `towers_01..04` (incl. 03a/03b), and the cactbot timeline (Powder Mark Trail 129.9, Burnt Strike 141.3, Blastburn/Burnout 143.1, Explosion 145.1, enrage castbar 150.5 → 160.2).

Positions: North = +x, East = +y, 1 diagram px ≈ 0.172 sim units. `side` = +1 towers East / −1 towers West.

## Timeline (sequence t = cactbot − 122.0)

| t | cactbot | Event | Sim action |
|---|---|---|---|
| 0.5 | — | after Burnished Glory | party gathers South of the boss (−6, 0); ST North (7, 0) |
| 4.9 | 126.9 | Powder Mark Trail castbar (3 s, estimated) | |
| 7.9 | 129.9 | **Powder Mark Trail** on ST | r 4 `[1, 1]` |
| 12.0 | ~134 | towers spawn (time estimated) | 3 towers + pip labels; everyone to their tower, tanks to the far side (y 14) |
| 14.3 | 136.3 | Burnt Strike castbar (5 s, estimated) | boss glows red/blue |
| 14.6 | — | — | blue: tanks to the edge. Red: everyone waits 13 from the N–S line |
| 19.3 | 141.3 | **Burnt Strike** | N–S line, width 21.5 |
| 19.4 | — | — | red: move in to 3 from the line |
| 21.1 | 143.1 | **Burnout** (blue) / **Blastburn** (red) | Burnout: N–S line width 43. Blastburn: pushed 30 away from the line, ignores knockback immunity |
| 22.6 | ~144.6 | **Burn Mark** (ST's Powder Mark Trail; time estimated) | r 21.5 on ST + the closest player, who must be MT |
| 23.1 | 145.1 | **Explosion** (towers) | each tower r 7.7 `[pips, pips]` |
| 28.5 | 150.5 | Burnished Glory (enrage) castbar 9.7 s | |
| 38.2 | 160.2 | enrage | end of P1 |

## Randomness
- Towers on the West or East edge.
- Pips: **1–3 per tower** (any order of 1/2/3, or 2/2/2). User decision 2026-12-04.
- Boss colour: red = knockback, blue = out.

## Positions
- Towers (West side, mirrored for East): North (20.5, −27.9), Center (0, −34.7), South (−20.3, −27.9). Radius 7.7.
- Casters: H1 North, H2 Center, D4 South. Fillers D1 → D2 → D3 fill the missing pips North → South.
- Soakers spread along x inside the tower (0 / ±1.5 / −2.5, 0, +2.5).
- Tanks on the opposite edge: MT (15, 33), ST (−15, 33) (y mirrored by side). Burn Mark circles don't overlap (30 apart > 21.5).
- Red: wait at |y| 13 (outside the 21.5 line), move in to |y| 3, then Blastburn pushes you to |y| 33, inside the tower / at the tanks' edge.

# P2 Mirror Mirror: build spec (Mana)

Checked 2026-12-04 against the Tuufless P2 page (steps 12–15), diagrams `mirror_mirror_01..04b`, the cactbot timeline and triggers:
- 9D0B Scythe Kick (boss) and 9D0C/9D0D Reflected Scythe Kick (blue/red mirror).
- 9D0E House of Light: mirror proteans.
- 9D1C Banish III = partners; 9D1D = spread.

**Scale:** death wall 47.3; 1 diagram px ≈ 0.189 sim units. North = +x, East = +y; angles clockwise from North.

## Timeline (t = cactbot − 284.0; follows Diamond Dust's handoff)

| t | cactbot | Event | Sim action |
|---|---|---|---|
| 0.5 | — | — | everyone near the centre |
| 6.0 | — | Mirror, Mirror castbar (3 s, ⚠️ estimated) | |
| 9.0 | 293.0 | **Mirror, Mirror** | 1 blue + 2 red mirrors (reds 90° apart) on the edge, r 47 |
| 9.5 | — | — | melee drag the boss to r 19 opposite the blue mirror; ranged to the blue mirror |
| 16.1 | — | Scythe Kick castbar (7 s, ⚠️ estimated) | |
| 23.1 | 307.1 | **Scythe Kick** from the boss + blue mirror copy | donut 9.5–47 `[0, 0]` on each + 30° House of Light cones at the 4 closest to each `[1, 1]` |
| 23.5 | — | Reflected Scythe Kick castbar (9.7 s) | |
| 23.6 | — | — | boss to the nearest red mirror (tie: clockwise), melee with it; ranged to the other red mirror |
| 33.2 | 317.2 | **Reflected Scythe Kick** from both red mirrors | same donut + cones |
| 33.4 | — | Orbs above the boss | 1 = pairs, 4 = spread; bots move to the Banish spots |
| 39.3 | 323.3 | **Banish III** | spread r 11 `[1, 1]` or pairs r 13 on T/H or DPS `[2, 2]` |
| 42.4 | 326.4 | Boss returns to the centre | mirrors vanish |
| 43.0 | — | handoff | (Light Rampant next, at cactbot 332.7) |

## Positions
- **Fan at the boss:** tanks at the sides, DPS between, 6 from the boss centre, at −100/−33/+33/+100° from "outward" (MT, D1, D2, ST).
- **Fan at a mirror:** 6.5 from the mirror, at −75/−30/+30/+75° from "inward": ranged H1, D3, D4, H2 (left/right facing in); melee ST, D2, D1, MT (left/right boss-relative = facing out, so MT is on the ranged group's H2 side). Fixed 2026-12-09: melee were flipped.
- **Banish:** read from diagrams 04a/04b with the melee red mirror as the reference. The layout is mirrored when the ranged red mirror is CCW of the melee one. In that case everyone keeps the side they stood on at the red mirror (user 2026-12-09), so MT/ST, D1/D2, H1/H2, D3/D4 take each other's mirrored spots. Tanks stay at the edge and healers come toward the centre. Pairs are MT+D1, ST+D2, H1+D3, H2+D4.

## Sizes (⚠️ from diagrams / reused)
- Scythe Kick donut outer radius 47: in diagram 02 the boss and mirror donuts only overlap in the middle.
- Banish radii reused from the sim's Light Rampant (spread 11, pairs 13).

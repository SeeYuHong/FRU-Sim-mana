# P1-A Cyclonic Break + Utopian Sky: build spec (Mana)

Verified 2026-12-04 against the Tuufless page (steps 1–10) and diagrams `cyclonic_break_01..05` (+03a/03b), `utopian_sky_01..05` (+05a), and cactbot `futures_rewritten.ts` (CB fire = pairs, lightning = spread; Utopian Sky 9CDA = stack, 9CDB = spread). All ⚠️ items resolved with the user 2026-12-04.

Positions are angles **clockwise from North** and radius `r` from the boss (sim units, 1 diagram px ≈ 0.172). Code converts with `Vector2(r·cos θ, r·sin θ)` (North = +x, East = +y).

## Timeline (sequence t = cactbot − 4.5)

| t | cactbot | Event | Sim action |
|---|---|---|---|
| 0.5 | 5.0 | start | bots to CB clock spots |
| 2.7 | 7.2 | **Cyclonic Break** cast (6.7 s, estimated) | boss glows red/blue (rolled) |
| 10.1 | 14.6 | CB 1 | 8 protean cones at players' positions |
| 10.2 | — | — | bots move to the colour's rotated spots |
| 12.1 | 16.6 | CB 2 + Sinsmoke (pairs) / Sinsmite (spread) | cones at CB 1 positions + pair stacks / spreads |
| 12.2 | — | — | bots back to clock spots |
| 14.1 | 18.6 | CB 3 | cones at CB 2 positions |
| 14.2 | — | — | bots rotate CW 22.5° |
| 16.1 | 20.6 | CB 4 | cones at CB 3 positions |
| 16.9 | 21.4 | Powder Mark Trail cast (3 s, estimated) | cast bar |
| 19.9 | 24.4 | Powder Mark Trail on MT | small tankbuster on MT + debuff (15 s ≈ until Burn Mark) |
| 24.0 | 28.5 | boss jumps to centre | bots to Utopian Sky spots |
| 26.7 | 31.2 | **Utopian Sky** cast (4 s, estimated) | boss glows red/blue (rolled again) |
| 30.7 | 35.2 | Utopian Sky; boss untargetable | boss hides; 8 clones appear at the edge |
| 36.1 | 40.6 | **Burn Mark** (Powder Mark Trail explodes) | circles on MT + the player closest to MT |
| 37.0 | — | 3 clones raise gunblades (time estimated) | only the player's own clone shows its raise |
| 38.5 | — | info sharing 1 | bots next to a raised clone move in |
| 40.0 | — | info sharing 2 | bots opposite a moved-in bot move in |
| 41.5 | — | go to safe sectors | groups to their safe sector, spread or stack |
| 45.0 | 49.5 | Blasting Zone castbar | clone cast bar |
| 45.9 | 50.4 | **Sinbound Fire III / Thunder III** | stacks / spreads |
| 46.0 | 50.5 | **Blasting Zone** | 3 wide lines from the raised clones |
| 48.0 | — | end | |

CB cast, PMT cast and clone-raise times aren't in cactbot. They're estimates to tune after testing.

## Randomness
- Cyclonic Break colour: red (pairs) or blue (spread).
- Utopian Sky colour: red (stack) or blue (spread), independent of CB.
- Safe axis: one of N–S, NE–SW, E–W, SE–NW. On each of the other 3 axes, one random end's clone raises its gunblade. This always leaves exactly 2 opposite safe sectors (guide step 9, cactbot "Conceal Safe").

## Cyclonic Break positions (steps 1–5)
Clock spots, r = 14: MT 0°, D4 45°, H2 90°, D2 135°, ST 180°, D1 225°, H1 270°, D3 315°.

After CB 1 (dodge + resolve):
- **Blue (spread):** everyone +22.5° (CW). MT, D1, D2 at r = 17.7; H1, H2, ST, D3, D4 pull back to r = 26.
- **Red (pairs):** tanks + healers −22.5°, DPS +22.5° → pairs at r = 19: MT+D3 337.5°, H2+D4 67.5°, ST+D2 157.5°, H1+D1 247.5°.
After CB 2: back to clock spots (r = 14). After CB 3: everyone +22.5° at r = 17 (diagram 05).

AoEs:
| Spell | Shape | Size | Fail |
|---|---|---|---|
| Cyclonic Break 1–4 | 8 cones from the boss, each at a player's position from the previous hit (CB 1: current positions) | 22° wide, length 50 | `[0, 0, "Cyclonic Break"]` |
| Sinsmite (blue) | circle on every player | r 12 | `[1, 1, "Sinsmite"]` |
| Sinsmoke (red) | circle on MT, ST, H1, H2 (user decision) | r 12 | `[2, 2, "Sinsmoke"]` |
| Powder Mark Trail | circle on MT | r 4 | `[1, 1, "Powder Mark Trail"]` |

## Utopian Sky positions (steps 6–10)
Step 6, r = 40 (edge): MT 0°, ST 45°, H2 90°, D2 135°, D4 180°, D1 225°, H1 270°, D3 300° (away from MT, still sees NW clone). Each player "owns" the clone in their direction (D3 owns NW).

- **Burn Mark** (step 7): circle r 21.5 on MT and on the player closest to MT (should be ST). `[1, 1, "Burn Mark"]` + blacklist non-tanks on the second circle.
- **Info sharing:** owner of a raised clone moves in to r = 15. Then anyone whose opposite moved in also moves in. The 2 still outside mark the safe sectors.
- **Safe sectors** (step 10): Group 1 = MT, H1, D1, D3 takes the safe sector among N/NW/W/SW. Group 2 = ST, H2, D2, D4 takes the one among S/SE/E/NE. With sector angle θ:
  - **Blue (spread):** tank (r 40, θ); healer (r 29, θ); lower DPS (D1/D2) (r 40, θ + 16°); higher DPS (D3/D4) (r 40, θ − 16°). "3.5 tick marks" ≈ 16°.
  - **Red (stack):** all four at (r 32, θ).

AoEs:
| Spell | Shape | Size | Fail |
|---|---|---|---|
| Sinbound Thunder III (blue) | circle on every player | r 8.3 | `[1, 1, "Sinbound Thunder III"]` |
| Sinbound Fire III (red) | 2 stacks, on 1 random player per group (user decision) | r 6 | `[4, 4, "Sinbound Fire III"]` |
| Blasting Zone | 3 lines along the raised clones' axes, through the centre | width 35, length 90 | `[0, 0, "Blasting Zone"]` |

## Visuals
- Boss: the existing `FatebreakerPlaceholder` (glow red/blue).
- 8 Utopian Sky clones: more `FatebreakerPlaceholder`s at r ≈ 45 (just outside the death wall). Raised gunblade = clone glows yellow. **User decision 2026-12-04: only the player's own clone shows its raise** (realistic). The player reads the rest from the bots moving in. In Spectate, the player's clone is still the one shown.
- Powder Mark Trail debuff: placeholder icon.

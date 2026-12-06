# P1-C Fall of Faith: build spec (Mana)

Verified 2026-12-04 against the Tuufless page text (steps 16–26) and diagrams `fall_of_faith_01..10.jpg`. ⚠️ = needs a user answer before coding.

## Timeline

Sequence time `t` = cactbot time − 89.0 (sequence starts ~2.7 s before the cast).

| t | cactbot | Event | Sim action |
|---|---|---|---|
| 0.5 | 89.5 | conga | bots walk to the conga line |
| 2.7 | 91.7 | **Fall of Faith** cast starts (9.7 s, cactbot: "cast time is 9.7s") | cast bar |
| 2.7 | — | Tether 1: **boss**, red or blue, on a random player | boss glow + tether, bot moves |
| 5.2 | — | Tether 2: clone appears **NW**, glows, tethers | clone + tether, bot moves |
| 7.7 | — | Tether 3: clone appears **N** | clone + tether, bot moves |
| 10.2 | — | Tether 4: clone appears **NE** | clone + tether; untethered bots split W/E |
| 12.4 | 101.4 | cast ends | — |
| 13.2 | 102.2 | Floating Fetters 1 (tether-1 player rooted) | debuff + root |
| 16.2 | 105.2 | Floating Fetters 2 | debuff + root |
| 16.5 | 105.5 | **Resolve tether 1** (Sinblaze/Sinsmite) | AoEs + fail check; then T1 ↔ T3 swap |
| 16.8 | 105.8 | West swap | T3 in, T1 out, West sets up for tether 3 |
| 18.5 | 107.5 | Floating Fetters 3 | debuff + root |
| 19.4 | 108.4 | **Resolve tether 2** | AoEs; then T2 ↔ T4 swap |
| 19.7 | 108.7 | East swap | T4 in, T2 out, East sets up for tether 4 |
| 20.9 | 109.9 | Floating Fetters 4 | debuff + root |
| 21.8 | 110.8 | **Resolve tether 3** | AoEs |
| 24.3 | 113.3 | **Resolve tether 4** | AoEs |
| 32.3 | 121.3 | Burnished Glory (raidwide) | cast bar, end of sequence |

Tether appearance times aren't in cactbot. **User decision 2026-12-04:** space them evenly (cast start, then every 2.5 s). Tweak after testing.

## Randomness (rolled in `start_sequence`)
- 4 distinct tether targets out of 8.
- Each tether's element: fire (red, tether id 00F9) or lightning (blue/purple, 011F). **User decision 2026-12-04: always 2 fire + 2 lightning**, in random order.
- Later debug toggles: force the player to be tethered N-th, force elements.

## Positions (North = +x, East = +y, boss at origin; 1 diagram px ≈ 0.172 sim units)

**Conga line** (step 16), south of the boss, x = −11.7, spaced 5.5:
`H1 (−11.7,−19.3)  H2 (−11.7,−13.8)  MT (−11.7,−8.3)  ST (−11.7,−2.8)  D1 (−11.7,2.8)  D2 (−11.7,8.3)  D3 (−11.7,13.8)  D4 (−11.7,19.3)`

**Tethered spots** (steps 17–20):
| Tether | Spot | Coord |
|---|---|---|
| 1 | just West of boss (W inner) | (0, −13.6) |
| 2 | just East of boss (E inner) | (0, 13.6) |
| 3 | West, past tether 1 (W outer) | (0, −20.0) |
| 4 | East, past tether 2 (E outer) | (0, 20.0) |

**Untethered four** (step 21): sort them by conga order (West→East). The first two join West, the last two join East. In each group the joiner earlier in `H1 H2 MT ST D1 D2 D3 D4` is the "North" one.

**Per-resolution spots** (group side s = −1 West / +1 East, inner tethered player at (0, 13.6·s)):
- **Lightning** (step 23, diagram 07): tethered player rooted at inner. The other three spread: North joiner (6, 13.6·s), South joiner (−6, 13.6·s), the outer tethered player (tether 3/4) stays at (0, 20·s).
- **Fire** (step 25, diagram 09): the other three stack toward the edge at (0, 22.7·s).
- After tether 1 resolves: T1 and T3 swap (T3 → inner (0,−13.6), T1 → outer (0,−20)). After tether 2: T2 and T4 swap on the East side.
- For tethers 3/4 the same rules apply with the swapped players: the old inner player (T1/T2) now takes the outer spot.

Diagram 10 labels the East side D2 inner / D3 outer after the swap, which contradicts the text. Following the text (swap) and the lock-on marker position (inner).

## AoEs
| Spell | Element | Shape | Hits | fail_conditions |
|---|---|---|---|---|
| Sinsmite (9CDC) | lightning | 3 cones from the tethered player toward the 3 closest players, ~60° (default, tune after testing), length 50 | 1 each | `[1, 1, "Sinsmite"]` |
| Sinblaze (9CCE) | fire | 1 cone from the tethered player toward the closest player, ~75° (default, tune after testing), length 50, shared | 3 | `[3, 3, "Sinblaze"]` |
| Burnished Glory | — | raidwide | — | cast bar only |

Colours: fire `Color(1, 0.3, 0.1, 0.5)`, lightning `Color(0.55, 0.35, 1, 0.5)`. Lifetime 0.5 s. Cone apex is 1.5 units in front of the rooted player (toward the target) so the rooted player isn't counted as a hit. Targets are picked from live positions at the resolve (3 closest / 1 closest), like the real fight.

## Visuals needed
- Fatebreaker (boss) + 3 clones (NW, N, NE at the arena edge, radius ~40) that glow red/blue. **No P1 art exists in v1.8. User decision 2026-12-04: simple placeholders**: plain round floor + death wall (radius 43), coloured capsules with name labels for boss and clones, glowing red/blue.
- Tethers via `TetherController.spawn_tether(source, target, color)`.
- Floating Fetters debuff icon: none exists; placeholder icon or reuse an existing one.

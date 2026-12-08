# P2 Diamond Dust: build spec (Mana)

Checked 2026-12-04 against the Tuufless P2 page (steps 1–11), diagrams `diamond_dust_00..08b`, the cactbot timeline (P2 section) and cactbot triggers:
- 9D0A Axe Kick = be out; 9D0B Scythe Kick = be in.
- Headmarker 0159 = Frigid Stone droppers.
- Heavenly Strike knockback from the centre.
- The add that casts Sinbound Holy (9D10) also casts Twin Silence/Stillness.

User decisions (2026-12-04):
- Real ice sliding.
- P2 is chained like P1, with checkpoints.
- Diamond Dust starts at Mirror Image; Quadruple Slap is skipped.

**Scale:** the P2 death wall is 43 × 1.1 = **47.3**. 1 diagram px ≈ 0.189 sim units. North = +x, East = +y; angles are clockwise from North.

Built in two slices:
- **Slice 1:** steps 1–8, up to the stars and the 3rd icicle wave.
- **Slice 2:** Sinbound Holy, ice floor, gaze, Twin Silence/Stillness, Hallowed Ray.

## Slice 1 timeline (t = cactbot − 226.0)

| t | cactbot | Event | Sim action |
|---|---|---|---|
| 0.5 | — | start | bots to the P1 spread spots (r 20) |
| 0.3 | ~226.3 | Mirror Image castbar (2.5 s, estimated) | |
| 2.8 | 228.8 | Mirror Image | Oracle's Reflection appears at the centre |
| 4.9 | 230.9 | Diamond Dust castbar (5 s) | |
| 9.9 | 235.9 | Diamond Dust | raid-wide (visual) |
| 12.6 | ~238.6 | Axe/Scythe Kick castbar (6 s, estimated) + spoken tell | battle-talk box "Oracle's Reflection: Cleave!" (Axe) / "Reap!" (Scythe) for 4 s; wave 1 icicle telegraph (the "1" circles) |
| 13.5 | — | Frigid Stone markers (time estimated) | on T/H or DPS (random) |
| 13.7 / 14.6 | — | icicle telegraphs appear one wave at a time (user report 2026-12-08; spacing estimated) | wave 2, then wave 3 |
| 13.6 | — | — | bots (rotated 45° CW if needed) to the kick spots |
| 18.6 | 244.6 | **Axe Kick** circle r 37.8 / **Scythe Kick** donut, safe inside r 9.5 | `[0, 0]` |
| 18.7 | — | — | Axe: baiters move in. Scythe: droppers move out to r 19.5 |
| 19.5 | 245.5 | **The House of Light**: cones at the 4 closest | 30°, `[1, 1]` |
| 21.2 | 247.2 | **Frigid Stone** drops | r 11.7 on each dropper `[1, 1]`; star telegraphs appear there |
| 21.3 | — | — | everyone stacks with their group, r 7 toward the knockback end |
| 21.6 | 247.6 | **Icicle Impact** wave 1 | 2 circles r 23.6 at the axis ends (r 35.4), `[0, 0]` |
| 22.4 | 248.4 | Reflection moves to a random 8-way spot at r 20.4 | |
| 25.5 | 251.5 | **Heavenly Strike** | knockback 35 from the centre |
| 25.6 | 251.6 | Icicle Impact wave 2 | 4 circles at ±45° from the axis, checked at the end of their life |
| 28.6 | ~254.6 | **Frigid Needle** | each star = 4 lines (0/45/90/135°) through the drop spot, width 6.6 |
| 29.5 | 255.5 | Icicle Impact wave 3 | 2 circles on the perpendicular axis |

## Randomness
- Kick: Axe (out) or Scythe (in).
- Icicle axis: N–S, NE–SW, E–W or NW–SE.
- Droppers: tanks + healers, or DPS.
- Reflection's final spot: one of 8 (used in slice 2).

## Positions
- **Spread (P1):** MT 0°, D4 45°, H2 90°, D2 135°, ST 180°, D1 225°, H1 270°, D3 315°, at r 20.
- **Rotation:** droppers must be 45° off the icicle axis. The whole party rotates 45° CW when (T/H drop) == (axis is cardinal).
- **Axe kick spots:** baiters at r 41, droppers at r 44.6 (furthest). After the kick, baiters run in to r 3; droppers drop at the edge.
- **Scythe kick spots:** baiters at r 2, droppers at r 6. After the kick, droppers run out to r 19.5 to drop.
- **Knockback groups:** W to NE = MT, H1, D1, D3; SW to E = ST, H2, D2, D4. Each group stacks at r 7 toward its end of the icicle axis, then is knocked back to r ≈ 42.

## Slice 2 timeline (built)

| t | cactbot | Event | Sim action |
|---|---|---|---|
| 26.0 | — | Sinbound Holy castbar | stack markers on H1 + H2 |
| 27.0 | — | — | each group tightens up on its healer at its knockback end (r 42) |
| 29.5 / 30.9 / 32.5 / 34.1 | 255.5 / 256.9 / 258.5 / 260.1 | **Sinbound Holy** hits | stack r 6 `[4, 4]` per healer + puddle r 12 for 6 s; live puddles must be empty at each hit |
| 29.6 / 31.0 / 32.6 | — | — | groups step 22° along the edge (dir per case) |
| 34.2 | — | — | groups walk to their case end spot |
| 33.0 | — | Shining Armor castbar | |
| 36.5 | — | — | bots face outward |
| 37.9 | 263.9 | **Shining Armor** gaze + **Frost Armor** | gaze from the centre (±45°); puddles checked; floor turns to ice; bots slide to the front (opposite the Reflection, r 42) |
| 41.5 | — | Twin castbar | Stillness: bots slide behind the Reflection (r 34) first |
| 44.5 | 270.5 | Twin hit 1 | Silence = back cone, Stillness = front cone (90°) `[0, 0]` |
| 44.6 | — | — | slide to the other side |
| 46.6 | 272.6 | Twin hit 2 | the other cone |
| 47.0 | — | — | ice off; everyone gathers at r 12 opposite the Reflection |
| 52.3 / 57.3 | 283.3 | **Hallowed Ray** | line stack from the centre through a random player, width 7 `[8, 8]` |
| 58.0 | — | handoff | |

Holy cases (rel = Reflection − group-1 end): 0/180 → both 180° CW; 90/270 → both 90° CW; 135/315 → both 135° CW; 45/225 → the group the Reflection is 45° CW of goes CCW, the other CW, both end at Reflection − 135.

## Slice 2 notes
- **Sinbound Holy:** a 4-player stack on each healer, 4 hits (255.5, 256.9, 258.5, 260.1). Each hit leaves a puddle. The groups rotate CW around the edge (the 4 cases on the page), ending in front of and behind the Reflection.
- **263.9 Shining Armor + Frost Armor:** gaze (look away from the centre) and the floor turns to ice.
- **270.5 / 272.6 Twin Silence/Stillness:** cones from the Reflection. Silence = back first, then front; Stillness = front first, then back.
- **283.3 Hallowed Ray:** line stack from the centre.
- Ice (user 2026-12-04): each press = one fixed slide (built as 76 sim units ≈ 80% of the arena diameter in 1.2 s = front spot (r 42) ↔ behind spot (r 34); user 2026-12-09 after trying 68 (too far) and 48 (too short)). Twin cones (user 2026-12-09, Tuufless diagram): back = 90° wedge behind the Reflection, front = the other 270° (built from three 90° cones). ⚠️ Puddle size (≈ r 13 from the diagram).

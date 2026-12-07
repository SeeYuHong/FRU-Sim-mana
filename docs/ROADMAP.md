# Roadmap

Claude Code: update this at the end of each session (move items, add dates, record decisions).

## Decisions so far
- P1-A (2026-12-04): Utopian Sky shows only the player's own clone raise; Sinbound Fire III stacks on 1 random player per group; Cyclonic Break red pair markers on MT/ST/H1/H2.
- P1-B (2026-12-04): Turn of the Heavens circle layout mirrored 50/50 (red west/east); Prey swap = later Prey leaves a 2-Prey North group (D1 comes North), earlier Prey leaves a 2-Prey South group (MT goes South); lightning dodge by final role groups (T+H North, DPS South).
- Full P1 (2026-12-04): P1 plays back to back in one scene; each P1 dropdown entry is a checkpoint (start there, run to the enrage). TotH Prey get a tether from the East (lightning) clone instead of a stack marker. Tower pips 1–3 each.
- No debug toggles for P1 mechanics (user, 2026-12-04). Keep the P1 cogwheel menu empty unless a real strat option is needed.
- P1 art (2026-12-04): simple placeholders (plain round floor, coloured capsules with labels). Fall of Faith tethers: always 2 fire + 2 lightning; appear evenly through the cast.
- Strat: **Tuufless Mana** (https://ffxiv.tuufless.com/mana/fru/). Only build the Mana variant, but keep a `Strat` enum for extensibility.
- Role mapping: D1=M1, D2=M2, D3=R1, D4=R2 (confirmed 2026-12-04).
- P1 split into 4 selectable sequences: A Cyclonic Break + Utopian Sky, B Turn of the Heavens, C Fall of Faith, D Towers. Build order: **C → A → B → D**.
- **2026-12-04: base = v1.8.0 recovered with GDRE** (Godot 4.7.0), in `Desktop\FFXIV_SIM\FRU\FRU-Sim-v1.8`, local git repo, no remote. The v1.7 GitHub checkout in `FRU\test\FRU-Sim` stays as commented reference code.
- Existing Mana support (check in v1.8's encounter menus): Light Rampant, Apocalypse, Darklit. Missing: Ultimate Relativity, Crystallize Time, P5, Diamond Dust, all of P1.

## Status
- [x] Recover v1.8 with GDRE: 1780 files, 0 failed conversions, 0 undecompiled scripts (2026-12-04)
- [x] Put the recovered project under git, `assets/` ignored, handover docs copied (2026-12-04; no commits: user works locally only)
- [x] Re-survey the code on v1.8 and correct `CLAUDE.md` (2026-12-04)
- [x] Godot 4.7 installed at `Desktop\FFXIV_SIM\`; headless import + boot OK (2026-12-04)
- [x] User smoke-tested the project in the 4.7 editor: OK (2026-12-04)
- [x] Fall of Faith section verified against Tuufless text + diagrams; spec in `docs/p1/fall_of_faith_spec.md` (2026-12-04)
- [ ] Verify the other P1 sections (CB/Utopian Sky, Turn of the Heavens, Towers) when building them
- [x] P1 scene scaffold (2026-12-04): `scenes/fru/p1/p1_fof_main.tscn` (uid://nlchlthxoyxf), generated from the Apoc main by `tools/build_p1_scene.py`. Placeholder floor (radius 43) + `FatebreakerPlaceholder` capsules (boss + CloneNW/N/NE). Sequence index **6 = "P1 Fall of Faith"**; saved key `p1_fof_strat`. Simple `p1_enc_menu.gd` (no options yet).
- [x] **P1-C Fall of Faith: done** (2026-12-04)
  - [x] Slice 1, skeleton timeline: cast bars, 2+2 tether roll, clone glows + tethers, fetters/resolve stubs (prints). User-tested OK (2026-12-04).
  - [x] Slice 2, bots (2026-12-04): `scenes/fru/p1/position_coords/fall_of_faith_pos.gd` + movement in the sequence (conga 0.5 s, tether spots on tether, W/E split at tether 4, swaps at 16.8/19.7 s). Verified with 3 headless runs (`-- --fof-debug` prints positions at each resolve). User-tested OK (2026-12-04).
  - [x] Slice 3 (2026-12-04): Sinsmite = 60° cones at the 3 closest players `[1,1]`; Sinblaze = 75° cone at the closest player `[3,3]`; cones start 1.5 in front of the rooted player. Floating Fetters: debuff (placeholder icon = P2 chains_locked) + `freeze_player()` until the resolve. Burnished Glory: visual raidwide. Headless: 6 spectate pulls → 0 fails; idle player → fails as expected. User-tested OK (2026-12-04).
  - Known: one headless run printed an engine `Initializing already initialized RID` error (no script backtrace); probably headless-only. Watch for it in the editor.
  - Slice 4 (debug toggles) dropped: user doesn't want them (2026-12-04).
- [x] **P1-A Cyclonic Break + Utopian Sky: done** (user-tested OK 2026-12-04)
  - [x] Spec verified against Tuufless + cactbot: `docs/p1/cyclonic_utopian_spec.md` (2026-12-04)
  - [x] Built in one go (2026-12-04): `scenes/fru/p1/p1_cbus_main.tscn` (uid://b3svsbhibtihg, sequence index **7**, saved key `p1_cbus_strat`), `cyclonic_utopian_seq.gd`, `cyclonic_utopian_pos.gd`. Bots, CB cones (round 1 = 1 hit each, rounds 2–4 = 0), Sinsmoke/Sinsmite, Powder Mark Trail, Burn Mark (2nd target must be ST), clone raise (own clone only), info sharing, safe sectors, Sinbound Fire/Thunder III, Blasting Zone. Headless: 6 spectate pulls (all colour combos, all 4 safe axes) → 0 fails; idle player → fails.
  - Estimated timings to tune after testing: CB cast 6.7 s, PMT cast 3 s, Utopian Sky cast 4 s, clone raise at 37.0 s, info-share steps 38.5 / 40.0 / 41.5 s.
- [ ] P1-B Turn of the Heavens
  - [x] Spec verified against Tuufless steps 11–15, diagrams `utopian_sky_06..10`, and cactbot: `docs/p1/turn_of_heavens_spec.md` (2026-12-04)
  - [x] Built in one go (2026-12-04): `scenes/fru/p1/p1_toth_main.tscn` (uid://c01tloq1ct10o, sequence index **8**, saved key `p1_toth_strat`), `turn_of_heavens_seq.gd`, `turn_of_heavens_pos.gd`. CB repeat (as P1-A), North clone colour, 8 circles, Burnt Strike lightning + Burnout, Prey + group swap, Burnt Strike fire, Blastburn (slide 30, ignores knockback immunity), Brightfire circles, Floating Fetters + Sinsmoke stacks, Burnished Glory. Headless: 8 spectate pulls (both colours, both layouts, both swap cases) → 0 fails; idle player → 13 fails. Prey now tethered from the East clone (user request 2026-12-04).
  - Estimated timings to tune: CB cast 4.9 s, Burnt Strike casts 4 s, circles resolve at 24.0 (not in cactbot).
- [x] Sequence dropdown shows mechanics in fight order (2026-12-04); `sequence_select_button.gd` now saves the item id, so saved indices are unchanged.
- [x] P1-D Towers built (2026-12-04): `towers_seq.gd`, `towers_pos.gd`, spec `docs/p1/towers_spec.md`, sequence id **9**, key `p1_towers_strat`. Headless: spectate pulls (both sides, both colours, several pip splits) → 0 fails; idle → fails. User-tested OK (2026-12-04).
- [x] **Full P1 back to back** (2026-12-04): `scenes/fru/p1/p1_main.tscn` (uid://cf1ctw5ndpkho) with `P1Chain`; ids 6–9 are checkpoints. Old per-mechanic scenes removed. Headless: 2 full runs from the start + runs from each checkpoint → 0 fails. **Waiting for user test.**
- [ ] **All missing mechanics, all phases** (user 2026-12-04), in fight order, each phase chained with checkpoints like P1:
  - P2: Diamond Dust, Mirror Mirror, Endless Ice Age (missing); Light Rampant has Mana already (fold into the P2 chain later).
  - P3: Mana ("Poni Kone") for Ultimate Relativity (now NA/EU/Grey). Apocalypse has Mana.
  - P4: Mana for Crystallize Time (now NA/MUR). Darklit has Mana; Akh Morn 7:1 exists.
  - P5: Fulgent Blade / Paradise Regained / Polarizing Strikes exist with one strat each: compare with Mana.
- [ ] **P2 Diamond Dust** (spec `docs/p2/diamond_dust_spec.md`)
  - [x] Slice 1 (2026-12-04): Mirror Image → kicks, House of Light, Frigid Stone, 3 icicle waves, Heavenly Strike, Frigid Needle. `scenes/fru/p2/p2_main.tscn` (uid://4p6r7onjjm07, built from the LR main; real Shiva model + Reflection placeholder), sequence id **10** "P2 Diamond Dust", `diamond_dust_seq.gd`, `diamond_dust_pos.gd`, key `p2_dd_mana_strat`. Headless: 9 spectate pulls (Axe/Scythe, both axis types, both dropper groups, rotated or not) → 0 fails; idle → 7 fails. **Waiting for user test.**
  - [x] Slice 2 (2026-12-04): Sinbound Holy (4 stacks on the healers, puddles r 12 re-checked at each hit and at the gaze; groups walk the edge in 22° steps per Tuufless cases 1–4), Shining Armor gaze, ice floor (`FruGlobal.ice_floor`: one 68-unit slide per key press), Twin Silence/Stillness 90° cones from the Reflection, Hallowed Ray line stack `[8, 8]`. Timeline now 59 s, handoff at 58.0. Headless: 11 spectate pulls covering all 4 holy cases + Silence and Stillness → 0 fails; idle → 14 fails. **Waiting for user test.**
  - ⚠️ Unconfirmed sizes: puddle r 12, Twin cone lengths (front 70 / back 30), Hallowed Ray width 7.
- [ ] **P2 Mirror Mirror** (spec `docs/p2/mirror_mirror_spec.md`), sequence id **11**, checkpoint 1 of `P2Chain`, `mirror_mirror_seq.gd` + `mirror_mirror_pos.gd`, key `p2_mm_strat`, mirrors = placeholders `BlueMirror` / `RedMirrorA/B`, boss = the real Shiva (tweened; orbs via `play_orb_anim`).
  - [x] Built in one slice (2026-12-04): mirrors, boss drag, Scythe Kick + blue copy, red copies, Banish III spread/pairs. Headless: 7 spectate pulls → 0 fails (incl. DD→MM chained); idle → fails. **Waiting for user test.**
  - ⚠️ Estimated: Mirror, Mirror and Scythe Kick cast times; donut outer 47.
- [ ] **P2 Light Rampant folded into the P2 chain** (2026-12-05): the original sequence runs as section 3 after Mirror Mirror (MM hands off at 40.7 = cactbot 324.7, so the LR cast lands on 327.7). Dropdown "P2 Light Rampant" (id 0, now loads `p2_main`, checkpoint 2). Strat forced to Mana (`force_strat`); the old NA/EU/ELE options and the force-puddles toggle are no longer in the menu. Handoff at LR 46.0. Headless: 4 MM→LR pulls → 0 fails. **Waiting for user test.**
  - Fix (2026-12-07, accuracy review against Tuufless `lr_44_east.jpg`): when both puddles are on T/H, the original Mana code moved D1 into the North lineup (D1 → NW tower, MT/ST shifted). Mana counts tethered players clockwise from H1, so now D4 joins North (NE) and D1 stays last (SE). Checked all 28 puddle pairs against the diagram → 0 mismatches. `--p2-debug` now also prints the LR lineup.
  - Fix (2026-12-07): `force_strat = 3` was written **before** `script =` in `p2_main.tscn`, so Godot dropped it and the chained LR had been running the **NA** strat (strat 0) since the fold. The builder now writes `props` after the node's own lines. Lesson: in a `.tscn`, script properties must come after `script =`.
- [ ] **P3 Ultimate Relativity: Mana ("Poni Kone")** (2026-12-05): 4th option "Mana (Poni Kone)" (`p3_ur_strat` = 3) in the UR cogwheel menu. Mana is the Grey-9 hourglass layout (Tuufless draws it with the single yellow tether as North; short Fires on the empty spots, mid on purple with T/H West / DPS East, long on yellow), so it reuses the `_g9` positions. Differences in code: pair priority (user-confirmed 2026-12-05: D1 > D2 > D3 > D4 take the left short Fire hourglass, MT > ST > H1 > H2 the left long Fire hourglass; Tuufless itself assigns by marker order) and the Blizzard player stacks in the middle instead of going out. Headless args `--ur-debug`, `--ur-strat=<n>`, `--ur-nospectate`. Headless: 6 Mana pulls (both ice cases, several rotations) → 0 fails. **Waiting for user test.**
- `tools/build_p1_scene.py` → `tools/build_phase_scene.py <p1|p2>`; chain script is now generic `scenes/fru/common/section_chain.gd` (exports `checkpoint_by_seq_id`, `start_arg`).

## Known issues in the recovered project
- 4 asset references point to missing files: `assets/common/target_rings/target_semi.glb` and 3 DSR files (`coinSilver.obj`, `defam_marker.png`, `fire_01.png`). Probably unused or DSR-only; check if the editor reports them.
- No P1 art anywhere (no Fatebreaker model, no P1 arena).

## Open questions for the user

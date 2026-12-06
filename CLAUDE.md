# FRU-Sim: adding P1 Fatebreaker (Mana strats)

This is a fork of **WCGH/FRU-Sim**, a solo/offline FFXIV *Futures Rewritten (Ultimate)* simulator built in **Godot + GDScript** (GPL-3.0). The goal of this fork is to add **P1 Fatebreaker** mechanics using the **Tuufless "Mana" strats**, then possibly more missing mechanics (Diamond Dust, Mana for Crystallize Time / Ultimate Relativity).

The user plays FFXIV, knows the fight and tests every change in the Godot editor. You write the code. Keep explanations short and game-focused. The user is not necessarily a Godot expert.

## Read first

- `docs/ROADMAP.md`: what's done, what's next, open questions. **Update it at the end of every session.**
- `docs/p1/mana_p1_strat.md`: the Mana P1 strat, with items marked ⚠️ that still need checking.
- `docs/p1/p1_timeline_cactbot.txt`: exact P1 cast timings.
- `docs/SETUP.md`: how this project was set up (GDRE recovery, Godot version).
- Skill `add-fru-mechanic` (`.claude/skills/add-fru-mechanic/SKILL.md`): the step-by-step workflow for building a mechanic. Use it whenever you add or extend a mechanic.

## Project base (settled 2026-12-04)

- This folder (`Desktop\FFXIV_SIM\FRU\FRU-Sim-v1.8`) is **v1.8.0 recovered from the release `.pck` with GDRE v2.7.4**. Engine **Godot 4.7.0** (`config/features` = 4.7). Use the 4.7 standard editor. Never let an editor convert the project to another version.
- Scripts are **decompiled**: comments and GPL headers are gone and there are runs of blank lines at the top of files. For commented reference code, read the **v1.7 GitHub source** at `Desktop\FFXIV_SIM\FRU\test\FRU-Sim` (Godot 4.3, different layout, no assets). Logic is mostly the same; paths differ (see below).
- `assets/` (215 MB, game-ripped) is local only and gitignored, as are `.godot/`, `.autoconverted/` (GDRE's original bytecode) and `gdre_export.log`. **Never commit `assets/`.**
- **There is no P1 in v1.8.** The release ships no P1 scenes and no P1 assets (no Fatebreaker model, no P1 arena). The v1.7 source has an unfinished `scenes/p1/` template, but its `res://assets/p1/...` files exist nowhere. P1 has to use placeholder or borrowed art (see ROADMAP open questions).

## Architecture (v1.8)

**Multi-encounter app.** v1.8 hosts FRU and the start of a DSR sim (`scenes/dsr/`), with `Global.Encounter {FRU, DSR, DMU}`. Main scene = `scenes/fru/fru_main.tscn` (`run/main_scene` is a UID). `fru_main.gd` calls `Global.set_encounter(FRU)`, reads `FruSavedVariables.get_data("settings","selected_seq")` and loads a phase scene from `seq_scene_paths` (**UIDs**, not paths):
`0` LR, `1` UR, `2` Apoc, `3` Darklit, `4` CT, `5` P5 (Pandora), `6` P1 Fall of Faith, `7` P1 Cyclonic Break + Utopian Sky, `8` P1 Turn of the Heavens, `9` P1 Towers, `10` P2 Diamond Dust, `11` P2 Mirror Mirror. **6–9 all load `scenes/fru/p1/p1_main.tscn`; 10, 11 and 0 (Light Rampant, shown as "P2 Light Rampant") load `scenes/fru/p2/p2_main.tscn`**: each phase plays back to back and the selected entry is the checkpoint it starts from (see below). The dropdown is `scenes/ui/sequence_select_button.tscn` (OptionButton, 12 items, listed in **fight order**: P1 CB+US, P1 TotH, P1 FoF, P1 Towers, P2 Diamond Dust, P2 Mirror Mirror, P2 Light Rampant, UR, Apoc, Darklit, CT, Pandora). Each item's **id** is the `seq_scene_paths` index; `sequence_select_button.gd` saves/loads by id (`get_item_id` / `get_item_index`), so insert new items at their fight position with the next free id. On change it saves via `GameEvents.emit_encounter_variable_saved` and reloads `Global.main_uid`. **Only append new indices (6, 7, …). Never renumber**: saved configs store the index.

**Resource references use UIDs.** Scenes and scripts have `.uid` sidecar files and `ExtResource` entries carry `uid="uid://…"`. When adding a new `.tscn`/`.gd`, let the Godot editor generate the UID (open the project once after adding files), or have the user create the scene in the editor. Don't invent UIDs by hand.

**`.tscn` format (4.7).** Every `[node]` line has a `unique_id=<int>`. Hand-editing is still possible for small additions (copy the pattern, choose a new random id not used in the file), but prefer telling the user to do structural edits in the editor.

**Autoloads:** `Global` (shared constants: `ROLE_KEYS`, `DPS_ROLE_KEYS`, `TANK_ROLE_KEYS`, `HEALER_ROLE_KEYS`, `main_uid`, encounter switch), `FruGlobal` (FRU per-session debug flags like `p3_apoc_force_swap`, `p4_ct_hide_bots`, plus waymark presets), `DsrGlobal`, `SavedVariables` (app-wide settings: role, screen, camera; `get_encounter_data(section,key)` routes to the active encounter), `FruSavedVariables` (FRU strat keys in `save_data["settings"]`, saved to `user://fru_config.cfg`; **add new P1 keys here**), `DsrSavedVariables`, `GameEvents` (`emit_variable_saved` for app settings, `emit_encounter_variable_saved` for encounter settings), `GlobalRes`.

**Phase scene** (e.g. `scenes/fru/p3/p3_apoc_main.tscn`): root `Node3D` with a script extending `Sequence` (`scenes/common/sequence.gd`). `Sequence._ready()` restores window state, then `start_new_sequence()` → `PartyController.instantiate_party(role)` → `EncounterController.start_encounter(party)`, which calls `start_sequence(party)` on the first child of `EncounterController`. `Sequence` needs `%PartyController`, `%EncounterController`, `%PauseMenu` (unique names). Standard children: `ControlMenu`, `EncounterMenu`, `PauseMenu`, `CastBar`, `CloneCastBar`, `ActionBar`, `FailList`, `PartyList`, … Copy an existing main scene's structure.

**Strat settings = per-phase EncounterMenu** (replaces v1.7's loose strat OptionButtons). A `CanvasLayer` with a script like `scenes/fru/p3/p3_apoc_enc_menu.gd`, opened by the cogwheel `EncounterConfigButton`. Layout: `StratMarginContainer/LeftButtonsVBox/Opt<N>Container` rows (InfoIcon + Label + OptionButton/CheckButton), plus a `MitCheckMarginContainer` page. `_ready()` reads `FruSavedVariables.save_data["settings"][key]` / `FruGlobal` flags; handlers call `GameEvents.emit_encounter_variable_saved("settings", key, index)` or set `FruGlobal.<flag>`.

**Sequence script** (e.g. `scenes/fru/p3/sequences/apoc_seq.gd`). One script per mechanic:
- Constants for AoE radius, lifetime and colour, plus `enum Strat {…, MANA}`.
- `start_sequence(new_party)`: preloads AoEs and lock-on markers, reads the strat from `FruSavedVariables.save_data["settings"]["<key>"]` (validate, fall back to default), assigns roles and randomness, then `<anim>.play("<name>")`.
- **Timeline = an `AnimationPlayer` with a method-call track.** Each key calls a function at a timestamp (`tracks/0/type = "method"`, `"times": PackedFloat32Array(...)`, `"values": [{"args": [], "method": &"func_name"}, …]`). Comment each function with `## <time>`.
- Bot positions live in a position file (e.g. `scenes/fru/p3/position_coords/apoc_pc_pos.gd`, `class_name ApocPos`) as `Vector2` constants per strat.

**Coordinates.** Logic uses `Vector2(x, y)` = world `Vector3(x, _, z)` (`v2(vec3)`). **North = +x, East = +y**. Boss at the origin. Distances are sim units; calibrate against existing constants and the arena `DeathWall` before inventing sizes. Waymark presets in `FruGlobal.waymarks` (A at (22,0) on "Inner") are a useful scale reference.

**Shared APIs** (v1.8):
- `PlayableCharacter`: `move_to(Vector2)` (player ignores it unless Spectate), `knockback(distance, source: Vector2, time=0.5)`, `slide(target, time=0.3)`, `kb_slide(target, time=0.3)`, `add_debuff(icon_scene, duration=0.0, stackable=false, name="") -> Signal`, `remove_debuff(name)`, `has_debuff(name)`, `get_debuff_stacks(name)`, `get_role()`, `is_player()`, `look_at_direction(v3)`.
- `GroundAoeController` (`%GroundAoEController`): `preload_aoe([...])` first, then `spawn_circle`, `spawn_donut`, `spawn_line`, `spawn_cone`, `spawn_wide_cone`, `spawn_tower`, `spawn_lr_tower`, `spawn_pr_tower`, `spawn_twister`, `spawn_ascalon_cone`. **`fail_conditions = [min_hit, max_hit, spell_name, whitelist?, blacklist?]`**.
- `LockonController`: `pre_load([ids])`, `add_marker(id, target) -> Node3D`, `remove_marker(id, target)`. IDs: `PS_CROSS/CIRCLE/SQUARE/TRIANGLE, DEFAM, DIVEBOMB, DOOM, LC_1..3, LR_ORB, SPREAD_MARKER, GAZE, STACK_MARKER, CD_COG, SPREAD_MARKER_APOC` (all have UIDs in v1.8).
- **Tethers:** `TetherController` (`scenes/common/controllers/tether_controller.gd`) **works in v1.8**: `preload_resources()`, `spawn_tether(source, target, color, dynamic_color, min_length, size) -> Tether`, `remove_tether(source)`, `remove_all_tethers()`. Used by `ult_relativity_seq.gd`. Chains: `lr_chains_controller.gd`, `darklit_seq.gd` (`spawn_chain_from_key`). Use `TetherController` for Fall of Faith.
- `CastBar.cast(name, seconds)`, `CloneCastBar`, `FailList.add_fail(text)`.

**Paths moved v1.7 → v1.8:** `scenes/pN/…` → `scenes/fru/pN/…`; `scenes/menus/main.gd` → `scenes/fru/fru_main.gd`; `SavedVariables` strat keys → `FruSavedVariables`; `Global` debug flags → `FruGlobal`; hourglass → `scenes/fru/hourglass/`; debuff icons → `scenes/ui/auras/debuff_icons/fru/pN/`; player models renamed (`gnb_miq`, `whm_aur`, …). Removed: `scenes/templates/`, `scenes/menus/main_menu*`, `options_menu`, P1, the v1.7 `*_select_button.gd` strat buttons, many lockon/target-marker scenes.

## Conventions

- Follow the existing style: static typing where the file uses it, tabs, `%UniqueName` node refs. New files get the GPL header copied from a v1.7 source file (the decompiled files lost theirs).
- One mechanic = one sequence script + one position file + one AnimationPlayer animation. Strat differences go into position tables and small `if strat == Strat.MANA` branches, like `apoc_seq.gd`.
- Only add the Mana strat unless the user asks for others, but keep a `Strat` enum.
- Make each change small and testable. Hand-edit `.tscn` only for simple additions; otherwise tell the user exactly what to do in the editor.
- **Don't commit.** The user works locally only (no git identity, no remote). The git repo exists just so `git diff`/`git status` show what changed; leave changes uncommitted unless the user asks.

## Checking your work

You can't see the game. Before handing over to the user:
1. Make sure scripts parse with the **4.7** console exe `C:/Users/user/Desktop/FFXIV_SIM/Godot_v4.7-stable_win64_console.exe` (not on PATH). Use `--headless --path . --import` after adding files (and to register new `class_name`s), then boot with `--headless --path . --quit-after 600` and look for `SCRIPT ERROR` / `Parse Error`. **Don't use `--check-only -s <file>`**: it doesn't load autoloads, so every script that uses `Global`/`GameEvents`/`FruSavedVariables` fails with false "Identifier not found" errors. The known harmless boot error is `global_res.gd` → `Unrecognized UID uid://bul486qjg22n4`. The boot only loads the last-selected sequence; to check another scene, temporarily pass it as the main scene (`--headless --path . res://path/to/scene.tscn --quit-after 600`). (The 4.3 exe in the same folder is for the v1.7 reference only.) Headless runs at ~160 frames/s, so `--quit-after` N frames ≈ N/160 s of sequence time (use ~7000 to cover a 35 s sequence).
   **P1 = one scene, `scenes/fru/p1/p1_main.tscn`.** `EncounterController/P1Chain` (generic `scenes/fru/common/section_chain.gd`, exports `checkpoint_by_seq_id` + `start_arg`) holds 4 section nodes in play order (CyclonicUtopianSeq, TurnOfHeavensSeq, FallOfFaithSeq, TowersSeq), each with its own AnimationPlayer. The chain starts the checkpoint from `selected_seq` (`CHECKPOINT_BY_SEQ_ID`); each section's `handoff` key (timed to the cactbot gap) emits `section_done` and the chain starts the next one. Sections must show/hide their own boss/clones at start and clean up in `handoff`.
   P1 debug args (after `--`): `--p1-debug` prints each section's fail list (cumulative) and auto-enables Spectate; `--p1-nospectate` keeps the player idle; `--p1-start=<0..3>` overrides the checkpoint (0 CB+US, 1 TotH, 2 FoF, 3 Towers). `--fof-debug` additionally prints Fall of Faith positions. Example: `<console exe> --headless --path . res://scenes/fru/p1/p1_main.tscn --quit-after 7500 -- --p1-debug --p1-start=3`. A full run from 0 needs `--quit-after 30000`.
   **P3 UR** (`scenes/fru/p3/p3_ur_main.tscn`, not chained yet): `--ur-debug` (spectate + print roles and fails), `--ur-strat=<n>` (3 = Mana), `--ur-nospectate`; needs `--quit-after 10500`.
   **P2** works the same: `p2_main.tscn` (built from the LR main, keeps the real Shiva model; death wall 47.3), `P2Chain`, args `--p2-debug` / `--p2-nospectate` / `--p2-start=<n>` (0 DD, 1 Mirror Mirror, 2 Light Rampant; MM + LR need `--quit-after 16500`; starting at 2 does not auto-spectate, so start at 1 to check LR). Light Rampant is the original author's `light_ramp_seq.gd` kept with its own animation: the builder's `keep_node` section moves an existing sequence node under the chain, sets `props` (`force_strat = 3` = Mana) and appends a method track with its handoff key. The standalone `p2_lr_main.tscn` is now only the builder source; full Diamond Dust (59 s) needs `--quit-after 10800`; `--p2-debug` also prints everyone's angle/radius at each Sinbound Holy hit. Ice floor: `FruGlobal.ice_floor` makes `player_movement_controller` turn each key press into one fixed slide (`ICE_SLIDE_DISTANCE` 68 in `ICE_SLIDE_TIME` 1.2 s); sections must reset it (handoff + `_exit_tree`).
   Rebuild a phase scene with `python -I tools/build_phase_scene.py . <p1|p2>` (text-level clone of the Apoc main scene; strips phase nodes, adds P1Chain + one sequence node and AnimationPlayer method track per section from the `sections` list, prunes unused resources). Timeline keys live in the builder's `sections` list, so edit them there and rebuild. Generate fresh UIDs with a tiny `extends SceneTree` script printing `ResourceUID.id_to_text(ResourceUID.create_id())`.
2. Re-read the timeline against `docs/p1/p1_timeline_cactbot.txt`.
3. Give the user a short **test plan**: which sequence and role to pick, what should happen at each step, and which strat branches to check.

When the user reports a bug, ask for: the role played, what the bots or AoEs did vs what should happen, and any red errors from Godot's Output/Debugger panel.

## Sources of truth

- Strat: https://ffxiv.tuufless.com/mana/fru/01_fatebreaker/ (overview at `/mana/fru/`). Diagrams under `https://ffxiv.tuufless.com/images/ultimates/fru_mana/01/`. Download and view them with Read when positions are unclear.
- Timings: cactbot `ui/raidboss/data/07-dt/ultimate/futures_rewritten.txt` (P1 part copied in `docs/`). Mechanic logic and debuff names: cactbot `futures_rewritten.ts`.
- Anything still unclear (AoE sizes, exact spots): ask the user, and record the answer in `docs/p1/mana_p1_strat.md`.

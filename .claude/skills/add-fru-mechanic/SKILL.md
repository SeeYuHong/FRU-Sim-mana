---
name: add-fru-mechanic
description: Workflow for adding a new FRU mechanic (or a new strat for an existing one) to the FRU-Sim Godot project, from strat research through sequence script, timeline, menu wiring and a user test plan. Use whenever building or extending a mechanic, e.g. "add Fall of Faith", "add Mana to Crystallize Time".
---

# Add an FRU mechanic to the sim

Follow these steps in order. Use the task list so the user can see progress. Read `CLAUDE.md` first for architecture and APIs.

## 0. Preconditions
- `assets/` exists and the project opens in the right Godot version (see `docs/SETUP.md`). If not, stop and fix that with the user first.
- Read `docs/ROADMAP.md` to see where things stand.

## 1. Survey a reference mechanic (first time, or after a project upgrade)
Pick the closest existing mechanic as the template:
- Tethers/chains → `scenes/fru/p4/sequences/darklit_seq.gd`, `scenes/common/controllers/tether_controller.gd` (works in v1.8), `scenes/common/controllers/lr_chains_controller.gd`
- Rotations, light patterns, priority swaps, Mana branches → `scenes/fru/p3/sequences/apoc_seq.gd` + `scenes/fru/p3/position_coords/apoc_pc_pos.gd` + `scenes/fru/p3/p3_apoc_main.tscn` + `scenes/fru/p3/p3_apoc_enc_menu.gd`
- Towers, knockbacks → `scenes/fru/p2/sequences/light_ramp_seq.gd`, `scenes/fru/p5/`
Read its sequence script, position file and main scene (node tree + the AnimationPlayer method track). Note any API differences from `CLAUDE.md` and fix `CLAUDE.md`.

## 2. Pin down the mechanic (no code yet)
Write or extend a spec in `docs/p1/` (or `docs/<phase>/`) with:
- **Timeline:** every cast and hit with its timestamp, taken from the cactbot timeline. Re-base it so the sequence starts about 2–3 s before the first cast, like the existing sequences.
- **Randomness:** everything that varies per pull (colours, tether order and targets, Prey targets, tower pip counts, clone positions…). Each needs to be randomised in `start_sequence`, and ideally forceable with a debug toggle later.
- **Per-role resolution** for every variant: where each role stands at each step and who swaps by which priority, quoting the Tuufless page. Look at the diagrams (download them and view with Read) for exact spots.
- **AoEs:** shape, size, colour, lifetime, how many players each should hit, and the spell name to show in the fail list.
- Mark anything unsure with ⚠️ and **ask the user before coding it**. Batch the questions into one message with concrete options.

## 3. Build in thin vertical slices
Order of work, with each slice testable on its own:
1. **Scene:** create or extend the phase main scene by copying an existing main's structure (all standard nodes including `ControlMenu`, `EncounterMenu`, `PauseMenu`). Prefer having the user duplicate an existing main scene in the editor so UIDs and `unique_id`s are generated correctly. Add the sequence `Node` + `AnimationPlayer` under `EncounterController`.
2. **Wiring:** add the scene UID to `seq_scene_paths` in `scenes/fru/fru_main.gd` and an item to `scenes/ui/sequence_select_button.tscn` (check for other copies of the dropdown), **appending a new index only**. Add a `FruSavedVariables` default key for the strat (`"p1_<mech>_strat": 0`) and an `Opt<N>Container` row in the phase EncounterMenu if there is more than one strat.
3. **Skeleton timeline:** method track with every timestamp calling a stub that only does `cast_bar.cast(...)` or a `print`. Ask the user to run it to confirm the timing feels right.
4. **Bots:** position file (`class_name <Mech>Pos`) with `Vector2` spots per strat, and bot movement at each step. Call `move_to` on every party member, the player included: the player's character ignores it unless Spectate mode is on, and then it auto-pilots. That makes Spectate a free "watch the correct solution" mode, so test it.
5. **AoEs and fail checks:** spawn the AoEs with correct `fail_conditions` so mistakes show in the FailList.
6. **Variants:** randomisation, swaps and priorities. Then optional debug toggles (force colour or tether) in `FruGlobal` + a CheckButton row in the EncounterMenu.

After each slice: parse-check (see `CLAUDE.md` → Checking your work) and give the user a **test plan**: sequence to pick, role(s) to play, what they should see, and which variants to roll for.

## 4. Handle bug reports
- Reproduce mentally from the report: which variant, role and step. Find the function for that timestamp.
- Common causes: wrong sign (remember North = +x, East = +y), rotation applied twice, priority list off by one, a bot reading a stale position, AoE lifetime ending before the hit check.
- Fix, parse-check, and give a focused re-test plan.

## 5. Wrap up
- Update `docs/ROADMAP.md` (done / next / open questions) and the strat notes with any confirmed answers.
- If the mechanic is complete and the user wants to, help them write a PR description for upstream (WCGH/FRU-Sim). Code only, never `assets/`.

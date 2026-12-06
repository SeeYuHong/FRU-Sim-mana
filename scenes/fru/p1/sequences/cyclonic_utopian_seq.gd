# Copyright 2025 by William Craycroft
# All rights reserved.
# This file is released under "GNU General Public License 3.0".
# Please see the LICENSE file that should have been included as part of this package.

# P1 Cyclonic Break + Utopian Sky (Mana). Spec: docs/p1/cyclonic_utopian_spec.md
# Sequence time = cactbot time - 4.5.
#
# Cyclonic Break: 4 rounds of 8 protean cones; each round is aimed where players
# stood at the previous round. Round 2 also resolves pairs (red) or spreads (blue).
# Utopian Sky: 3 of the 8 clones raise their gunblade (one per axis, leaving one
# axis = 2 opposite sectors safe). The player only sees their own clone; bots
# share the info by moving in. Groups then spread (blue) or stack (red) in their
# safe sector before Sinbound Fire/Thunder III + Blasting Zone.

extends Node

signal section_done

enum Strat {MANA}

const FIRE_COLOR: = Color(1.0, 0.3, 0.1)
const LIGHTNING_COLOR: = Color(0.55, 0.35, 1.0)
const RAISED_COLOR: = Color(1.0, 0.85, 0.2)

const CYCLONIC_CAST: = 6.7
const POWDER_MARK_CAST: = 3.0
const UTOPIAN_CAST: = 4.0
const BLASTING_CAST: = 0.9

const CB_ANGLE: = 22.0
const CB_LENGTH: = 50.0
const CB_COLOR: = Color(1.0, 0.45, 0.45, 0.45)
const AOE_LIFETIME: = 0.5
const SINSMITE_RADIUS: = 12.0
const SINSMOKE_RADIUS: = 12.0
const POWDER_MARK_RADIUS: = 4.0
const BURN_MARK_RADIUS: = 21.5
const BURN_MARK_COLOR: = Color(1.0, 0.5, 0.2, 0.4)
const SINBOUND_THUNDER_RADIUS: = 8.3
const SINBOUND_FIRE_RADIUS: = 6.0
const BLASTING_WIDTH: = 35.0
const BLASTING_LENGTH: = 92.0
const BLASTING_COLOR: = Color(1.0, 0.35, 0.35, 0.45)
const CLONE_RADIUS: = 46.0

const AXES: = [0, 45, 90, 135]
const CLONE_NODE_BY_DIR: = {0: "CloneN", 45: "CloneNE", 90: "CloneE", 135: "CloneSE",
	180: "CloneS", 225: "CloneSW", 270: "CloneW", 315: "CloneNW"}

@onready var cbus_anim: AnimationPlayer = %CbusAnim
@onready var cast_bar: CastBar = %CastBar
@onready var ground_aoe_controller: GroundAoeController = %GroundAoEController
@onready var lockon_controller: LockonController = %LockonController
@onready var fail_list: FailList = %FailList
@onready var boss_model: FatebreakerPlaceholder = %BossModel

var party: Dictionary
var strat: Strat = Strat.MANA
var cb_red: bool             # Cyclonic Break: red = pairs, blue = spread
var us_red: bool             # Utopian Sky: red = stack, blue = spread
var safe_axis: int           # 0/45/90/135: the axis with no Blasting Zone
var raised_dirs: Array[int] = []
var moved_in: Array[String] = []
var cb_baits: Array[Vector2] = []   # where the next cleave round is aimed
var fire_targets: Array[String] = []
var clones: Dictionary = {}         # dir -> FatebreakerPlaceholder


func start_sequence(new_party: Dictionary) -> void:
	assert(new_party != null, "Error. Where the party at?")
	party = new_party
	ground_aoe_controller.preload_aoe(["cone", "circle", "line"])
	lockon_controller.pre_load([LockonController.STACK_MARKER, LockonController.SPREAD_MARKER])
	var saved_strat = FruSavedVariables.save_data["settings"].get("p1_cbus_strat", 0)
	if saved_strat is not int or saved_strat >= Strat.size() or saved_strat < 0:
		GameEvents.emit_encounter_variable_saved("settings", "p1_cbus_strat", 0)
		saved_strat = Strat.MANA
	strat = saved_strat
	for dir: int in CLONE_NODE_BY_DIR:
		clones[dir] = get_node("%" + CLONE_NODE_BY_DIR[dir])
		clones[dir].hide()
	boss_model.show()
	roll()
	var args: = OS.get_cmdline_user_args()
	if args.has("--p1-debug") and not args.has("--p1-nospectate"):
		Global.spectate_mode = true
		GameEvents.emit_spectate_mode_changed()
	cbus_anim.play("cyclonic_utopian")


func roll() -> void:
	cb_red = randi() % 2 == 0
	us_red = randi() % 2 == 0
	safe_axis = AXES.pick_random()
	raised_dirs.clear()
	for axis: int in AXES:
		if axis != safe_axis:
			raised_dirs.append(axis if randi() % 2 == 0 else axis + 180)
	print("CB: %s | US: %s | safe axis %d | raised %s" % [
		"red pairs" if cb_red else "blue spread", "red stack" if us_red else "blue spread",
		safe_axis, raised_dirs])


# ---------------------------------------------------------------- Cyclonic Break

## 0.5
func move_to_clock() -> void:
	for key: String in party:
		move_char(key, CyclonicUtopianPos.clock(key))


## 2.7 (cactbot 7.2, cast time estimated)
func cast_cyclonic_break() -> void:
	cast_bar.cast("Cyclonic Break", CYCLONIC_CAST)
	boss_model.glow(FIRE_COLOR if cb_red else LIGHTNING_COLOR)


## 10.1 (cactbot 14.6): aimed at current positions.
func cyclonic_1() -> void:
	cb_baits = current_positions()
	fire_cyclonic([1, 1, "Cyclonic Break"])   # each cone hits its own target only
	if cb_red:
		for key: String in CyclonicUtopianPos.SUPPORTS:
			lockon_controller.add_marker(LockonController.STACK_MARKER, party[key])
	else:
		for key: String in party:
			lockon_controller.add_marker(LockonController.SPREAD_MARKER, party[key])


## 10.2
func move_after_1() -> void:
	for key: String in party:
		if cb_red:
			move_char(key, CyclonicUtopianPos.cb_pair(key))
		else:
			move_char(key, CyclonicUtopianPos.cb_spread(key))


## 12.1 (cactbot 16.6): cleave round 2 + Sinsmoke (pairs) / Sinsmite (spread).
func cyclonic_2() -> void:
	fire_cyclonic()
	if cb_red:
		for key: String in CyclonicUtopianPos.SUPPORTS:
			ground_aoe_controller.spawn_circle(char_pos(key), SINSMOKE_RADIUS, AOE_LIFETIME,
				FIRE_COLOR, [2, 2, "Sinsmoke"])
			lockon_controller.remove_marker(LockonController.STACK_MARKER, party[key])
	else:
		for key: String in party:
			ground_aoe_controller.spawn_circle(char_pos(key), SINSMITE_RADIUS, AOE_LIFETIME,
				LIGHTNING_COLOR, [1, 1, "Sinsmite"])
			lockon_controller.remove_marker(LockonController.SPREAD_MARKER, party[key])
	boss_model.clear_glow()


## 12.2
func move_after_2() -> void:
	move_to_clock()


## 14.1 (cactbot 18.6)
func cyclonic_3() -> void:
	fire_cyclonic()


## 14.2
func move_after_3() -> void:
	for key: String in party:
		move_char(key, CyclonicUtopianPos.cb4(key))


## 16.1 (cactbot 20.6)
func cyclonic_4() -> void:
	fire_cyclonic()


# Fires 8 cones at the stored baits, then stores current positions for the next round.
# Rounds 2-4 are aimed at old positions and must hit nobody.
func fire_cyclonic(fail_conditions: Array = [0, 0, "Cyclonic Break"]) -> void:
	for bait: Vector2 in cb_baits:
		ground_aoe_controller.spawn_cone(Vector2.ZERO, CB_ANGLE, CB_LENGTH, bait,
			AOE_LIFETIME, CB_COLOR, fail_conditions)
	cb_baits = current_positions()


## 16.9
func cast_powder_mark() -> void:
	cast_bar.cast("Powder Mark Trail", POWDER_MARK_CAST)


## 19.9 (cactbot 24.4): tankbuster on the MT.
func powder_mark_hit() -> void:
	ground_aoe_controller.spawn_circle(char_pos("t1"), POWDER_MARK_RADIUS, AOE_LIFETIME,
		FIRE_COLOR, [1, 1, "Powder Mark Trail"])


# ------------------------------------------------------------------ Utopian Sky

## 24.0 (cactbot 28.5)
func move_to_utopian() -> void:
	for key: String in party:
		move_char(key, CyclonicUtopianPos.utopian(key))


## 26.7 (cast time estimated)
func cast_utopian_sky() -> void:
	cast_bar.cast("Utopian Sky", UTOPIAN_CAST)
	boss_model.glow(FIRE_COLOR if us_red else LIGHTNING_COLOR)


## 30.7 (cactbot 35.2): boss leaves; the player's own clone appears.
func utopian_sky() -> void:
	boss_model.hide()
	clones[own_clone_dir()].show()


## 36.1 (cactbot 40.6): Powder Mark Trail explodes on MT + the closest player.
func burn_mark() -> void:
	ground_aoe_controller.spawn_circle(char_pos("t1"), BURN_MARK_RADIUS, AOE_LIFETIME,
		BURN_MARK_COLOR, [1, 1, "Burn Mark"])
	var closest: = closest_key("t1")
	ground_aoe_controller.spawn_circle(char_pos(closest), BURN_MARK_RADIUS, AOE_LIFETIME,
		BURN_MARK_COLOR, [1, 1, "Burn Mark"])
	if closest != "t2":
		fail_list.add_fail("%s took the second Burn Mark (should be ST)." % party[closest].name)


## 37.0 (time estimated): only the player's own clone shows whether it raised.
func raise_gunblades() -> void:
	var dir: = own_clone_dir()
	if dir in raised_dirs:
		clones[dir].glow(RAISED_COLOR)


## 38.5: owners of a raised clone move in.
func info_share_1() -> void:
	moved_in.clear()
	for key: String in party:
		if CyclonicUtopianPos.US_CLONE_DIR[key] in raised_dirs:
			moved_in.append(key)
			move_char(key, CyclonicUtopianPos.moved_in(key))


## 40.0: anyone whose opposite moved in also moves in.
func info_share_2() -> void:
	var opposite_dirs: Array[int] = []
	for key: String in moved_in:
		opposite_dirs.append((CyclonicUtopianPos.US_CLONE_DIR[key] + 180) % 360)
	for key: String in party:
		if key not in moved_in and CyclonicUtopianPos.US_CLONE_DIR[key] in opposite_dirs:
			move_char(key, CyclonicUtopianPos.moved_in(key))


## 41.5: groups to their safe sector, spread (blue) or stack (red).
func move_to_safe() -> void:
	var sectors: = safe_sectors()
	for key: String in party:
		var sector: float = sectors[0] if key in CyclonicUtopianPos.GROUP_1.values() else sectors[1]
		move_char(key, CyclonicUtopianPos.safe_spot(key, sector, not us_red))
	if us_red:
		fire_targets = [
			CyclonicUtopianPos.GROUP_1.values().pick_random(),
			CyclonicUtopianPos.GROUP_2.values().pick_random(),
		]
		for key: String in fire_targets:
			lockon_controller.add_marker(LockonController.STACK_MARKER, party[key])
	else:
		for key: String in party:
			lockon_controller.add_marker(LockonController.SPREAD_MARKER, party[key])


## 45.0
func cast_blasting_zone() -> void:
	cast_bar.cast("Blasting Zone", BLASTING_CAST)
	for dir: int in raised_dirs:
		clones[dir].show()
		clones[dir].glow(RAISED_COLOR)


## 45.9 (cactbot 50.4): Sinbound Fire III (stacks) / Thunder III (spread).
func sinbound() -> void:
	if us_red:
		for key: String in fire_targets:
			ground_aoe_controller.spawn_circle(char_pos(key), SINBOUND_FIRE_RADIUS, AOE_LIFETIME,
				FIRE_COLOR, [4, 4, "Sinbound Fire III"])
			lockon_controller.remove_marker(LockonController.STACK_MARKER, party[key])
	else:
		for key: String in party:
			ground_aoe_controller.spawn_circle(char_pos(key), SINBOUND_THUNDER_RADIUS, AOE_LIFETIME,
				LIGHTNING_COLOR, [1, 1, "Sinbound Thunder III"])
			lockon_controller.remove_marker(LockonController.SPREAD_MARKER, party[key])
	boss_model.clear_glow()


## 46.0 (cactbot 50.5): a wide line from each raised clone through the centre.
func blasting_zone() -> void:
	for dir: int in raised_dirs:
		var start: = CyclonicUtopianPos.polar(dir, CLONE_RADIUS)
		ground_aoe_controller.spawn_line(start, BLASTING_WIDTH, BLASTING_LENGTH, -start,
			AOE_LIFETIME, BLASTING_COLOR, [0, 0, "Blasting Zone"])
	log_fails()


## 46.2: tidy up and hand over to Turn of the Heavens (full P1 run).
func handoff() -> void:
	for dir: int in clones:
		clones[dir].clear_glow()
		clones[dir].hide()
	boss_model.clear_glow()
	boss_model.show()
	section_done.emit()


# ---------------------------------------------------------------------- Helpers

# [group 1 sector, group 2 sector]: the safe axis' two ends, split N/NW/W/SW vs the rest.
func safe_sectors() -> Array[float]:
	var a: = float(safe_axis)
	var b: = float(safe_axis + 180)
	if int(a) in CyclonicUtopianPos.GROUP_1_DIRS:
		return [a, b]
	return [b, a]


func own_clone_dir() -> int:
	for key: String in party:
		var pc: PlayableCharacter = party[key]
		if pc.is_player():
			return CyclonicUtopianPos.US_CLONE_DIR[key]
	return 0


func closest_key(source_key: String) -> String:
	var source: = char_pos(source_key)
	var best: = ""
	var best_d: = INF
	for key: String in party:
		if key == source_key:
			continue
		var d: = char_pos(key).distance_squared_to(source)
		if d < best_d:
			best_d = d
			best = key
	return best


func current_positions() -> Array[Vector2]:
	var out: Array[Vector2] = []
	for key: String in party:
		out.append(char_pos(key))
	return out


func char_pos(key: String) -> Vector2:
	var pc: PlayableCharacter = party[key]
	return Vector2(pc.global_position.x, pc.global_position.z)


func move_char(key: String, pos: Vector2) -> void:
	var pc: PlayableCharacter = party[key]
	pc.move_to(pos)


# Run with `-- --p1-debug` to print the fail list at the end (auto-spectates
# unless `--p1-nospectate`).
func log_fails() -> void:
	if not OS.get_cmdline_user_args().has("--p1-debug"):
		return
	await get_tree().create_timer(0.3).timeout
	var texts: Array[String] = []
	for label in fail_list.v_box_container.get_children():
		texts.append(label.text)
	print("FAILS (%d): %s" % [texts.size(), texts])

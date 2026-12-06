# Copyright 2025 by William Craycroft
# All rights reserved.
# This file is released under "GNU General Public License 3.0".
# Please see the LICENSE file that should have been included as part of this package.

# P1 Turn of the Heavens (Mana). Spec: docs/p1/turn_of_heavens_spec.md
# Sequence time = cactbot time - 50.0.
#
# A second Cyclonic Break (same as P1-A) while a North clone glows red/blue.
# 8 circles appear (4 red, 4 blue); the clone's colour will be the large ones.
# Burnt Strike (lightning) E->W + Burnout: dodge North (T+H) / South (DPS).
# 2 Prey: groups adjust so each has one. Burnt Strike (fire) N->S, then Blastburn
# pushes everyone away from the line: move in first so you land at the edge on
# the small-circle side. Circles resolve, then the Prey take Sinsmoke stacks.

extends Node

signal section_done

enum Strat {MANA}

const FIRE_COLOR: = Color(1.0, 0.3, 0.1)
const LIGHTNING_COLOR: = Color(0.55, 0.35, 1.0)
const RED_CIRCLE: = Color(1.0, 0.2, 0.2, 0.3)
const BLUE_CIRCLE: = Color(0.3, 0.3, 1.0, 0.3)
const FLOATING_FETTERS_ICON = preload("uid://b2812k8oyvm7s")
const FETTERS_DEBUFF: = "floating_fetters"
const PREY_TETHER_COLOR: = Color(1.0, 0.25, 0.2)
const TETHER_SIZE: = 0.25

const CYCLONIC_CAST: = 4.9
const BURNT_STRIKE_CAST: = 4.0
const BURNISHED_GLORY_CAST: = 5.0

const CB_ANGLE: = 22.0
const CB_LENGTH: = 50.0
const CB_COLOR: = Color(1.0, 0.45, 0.45, 0.45)
const AOE_LIFETIME: = 0.5
const SINSMITE_RADIUS: = 12.0
const SINSMOKE_RADIUS: = 12.0

const CLONE_RADIUS: = 46.0
const LINE_LENGTH: = 92.0
const BURNT_STRIKE_WIDTH: = 21.5
const BURNOUT_WIDTH: = 43.0
const BLASTBURN_DISTANCE: = 30.0
const BLASTBURN_TIME: = 0.5
const SMALL_CIRCLE: = 10.7
const LARGE_CIRCLE: = 21.5
const PREY_STACK_RADIUS: = 13.0

@onready var toth_anim: AnimationPlayer = %TothAnim
@onready var cast_bar: CastBar = %CastBar
@onready var ground_aoe_controller: GroundAoeController = %GroundAoEController
@onready var lockon_controller: LockonController = %LockonController
@onready var tether_controller: TetherController = %TetherController
@onready var fail_list: FailList = %FailList
@onready var boss_model: FatebreakerPlaceholder = %BossModel
@onready var clone_n: FatebreakerPlaceholder = %CloneN
@onready var clone_e: FatebreakerPlaceholder = %CloneE

var party: Dictionary
var strat: Strat = Strat.MANA
var cb_red: bool             # Cyclonic Break: red = pairs, blue = spread
var toth_red: bool           # North clone colour = the large circles
var red_west: bool           # circle layout: red half on the west (diagram) or east
var safe_side: int           # +1 East / -1 West: the small-circle side
var prey: Array[String] = []
var north_group: Array[String] = []
var cb_baits: Array[Vector2] = []
var prey_tethers: Array[Tether] = []


func start_sequence(new_party: Dictionary) -> void:
	assert(new_party != null, "Error. Where the party at?")
	party = new_party
	ground_aoe_controller.preload_aoe(["cone", "circle", "line"])
	lockon_controller.pre_load([LockonController.STACK_MARKER, LockonController.SPREAD_MARKER])
	tether_controller.preload_resources()
	var saved_strat = FruSavedVariables.save_data["settings"].get("p1_toth_strat", 0)
	if saved_strat is not int or saved_strat >= Strat.size() or saved_strat < 0:
		GameEvents.emit_encounter_variable_saved("settings", "p1_toth_strat", 0)
		saved_strat = Strat.MANA
	strat = saved_strat
	boss_model.show()
	clone_n.hide()
	clone_e.hide()
	roll()
	var args: = OS.get_cmdline_user_args()
	if args.has("--p1-debug") and not args.has("--p1-nospectate"):
		Global.spectate_mode = true
		GameEvents.emit_spectate_mode_changed()
	toth_anim.play("turn_of_heavens")


func roll() -> void:
	cb_red = randi() % 2 == 0
	toth_red = randi() % 2 == 0
	red_west = randi() % 2 == 0
	# Large circles' half is unsafe: red large + red west -> go East, etc.
	var large_west: = red_west == toth_red
	safe_side = 1 if large_west else -1
	var keys: Array = party.keys()
	keys.shuffle()
	prey = [keys[0], keys[1]]
	north_group.assign(TurnOfHeavensPos.NORTH_GROUP)
	var prey_north: = prey.filter(func(k): return k in north_group)
	var by_priority: = prey.duplicate()
	by_priority.sort_custom(func(a, b):
		return TurnOfHeavensPos.PRIORITY.find(a) < TurnOfHeavensPos.PRIORITY.find(b))
	if prey_north.size() == 2:
		north_group.erase(by_priority[1])
		north_group.append("m1")
	elif prey_north.size() == 0:
		north_group.erase("t1")
		north_group.append(by_priority[0])
	print("CB: %s | TotH: %s large | red %s | safe %s | prey %s | north %s" % [
		"red pairs" if cb_red else "blue spread", "red" if toth_red else "blue",
		"west" if red_west else "east", "East" if safe_side == 1 else "West", prey, north_group])


# ---------------------------------------------------------------- Cyclonic Break

## 0.5
func move_to_clock() -> void:
	for key: String in party:
		move_char(key, CyclonicUtopianPos.clock(key))


## 1.0 (castbar ends cactbot 55.9, cast time estimated)
func cast_cyclonic_break() -> void:
	cast_bar.cast("Cyclonic Break", CYCLONIC_CAST)
	boss_model.glow(FIRE_COLOR if cb_red else LIGHTNING_COLOR)


## 6.6 (cactbot 56.6): aimed at current positions. The North clone appears.
func cyclonic_1() -> void:
	cb_baits = current_positions()
	fire_cyclonic([1, 1, "Cyclonic Break"])
	if cb_red:
		for key: String in CyclonicUtopianPos.SUPPORTS:
			lockon_controller.add_marker(LockonController.STACK_MARKER, party[key])
	else:
		for key: String in party:
			lockon_controller.add_marker(LockonController.SPREAD_MARKER, party[key])
	clone_n.show()
	clone_n.glow(FIRE_COLOR if toth_red else LIGHTNING_COLOR)


## 6.7
func move_after_1() -> void:
	for key: String in party:
		if cb_red:
			move_char(key, CyclonicUtopianPos.cb_pair(key))
		else:
			move_char(key, CyclonicUtopianPos.cb_spread(key))


## 8.6 (cactbot 58.6): round 2 + Sinsmoke (pairs) / Sinsmite (spread).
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


## 8.7
func move_after_2() -> void:
	move_to_clock()


## 10.6 (cactbot 60.6)
func cyclonic_3() -> void:
	fire_cyclonic()


## 10.7
func move_after_3() -> void:
	for key: String in party:
		move_char(key, CyclonicUtopianPos.cb4(key))


## 12.6 (cactbot 62.6)
func cyclonic_4() -> void:
	fire_cyclonic()


func fire_cyclonic(fail_conditions: Array = [0, 0, "Cyclonic Break"]) -> void:
	for bait: Vector2 in cb_baits:
		ground_aoe_controller.spawn_cone(Vector2.ZERO, CB_ANGLE, CB_LENGTH, bait,
			AOE_LIFETIME, CB_COLOR, fail_conditions)
	cb_baits = current_positions()


# ------------------------------------------------------------ Turn of the Heavens

## 10.8 (hit at cactbot 64.8, cast time estimated): East clone.
func cast_burnt_strike_lightning() -> void:
	cast_bar.cast("Burnt Strike", BURNT_STRIKE_CAST)
	clone_e.show()
	clone_e.glow(LIGHTNING_COLOR)


## 12.7: dodge the E-W line by role (Prey swaps cross after Burnout).
func move_to_dodge() -> void:
	for key: String in party:
		move_char(key, TurnOfHeavensPos.dodge(key in TurnOfHeavensPos.NORTH_GROUP, key))


## 13.8 (cactbot 63.8): circles appear (same size for now) + 2 Prey, tethered to the East clone.
func turn_of_the_heavens() -> void:
	for dir: int in range(0, 360, 45):
		ground_aoe_controller.spawn_circle(TurnOfHeavensPos.circle(dir), SMALL_CIRCLE,
			24.0 - 13.8, RED_CIRCLE if is_red(dir) else BLUE_CIRCLE)
	for key: String in prey:
		prey_tethers.append(tether_controller.spawn_tether(clone_e, party[key],
			PREY_TETHER_COLOR, Color.BLACK, 0.0, TETHER_SIZE))


## 14.8 (cactbot 64.8)
func burnt_strike_lightning() -> void:
	spawn_ew_line(BURNT_STRIKE_WIDTH, "Burnt Strike")


## 16.5 (cactbot 66.5)
func burnout() -> void:
	spawn_ew_line(BURNOUT_WIDTH, "Burnout")
	clone_e.clear_glow()


## 16.6: final groups, beside the N-S line on the safe side.
func move_to_stack() -> void:
	for key: String in party:
		move_char(key, TurnOfHeavensPos.stack(key in north_group, safe_side, key))


## 16.8 (hit at cactbot 70.8, cast time estimated): North clone.
func cast_burnt_strike_fire() -> void:
	cast_bar.cast("Burnt Strike", BURNT_STRIKE_CAST)


## 20.8 (cactbot 70.8)
func burnt_strike_fire() -> void:
	var start: = Vector2(CLONE_RADIUS, 0)
	ground_aoe_controller.spawn_line(start, BURNT_STRIKE_WIDTH, LINE_LENGTH, -start,
		AOE_LIFETIME, FIRE_COLOR, [0, 0, "Burnt Strike"])
	clone_n.clear_glow()
	clone_n.hide()


## 20.9: move in next to the line so Blastburn pushes you to the edge.
func move_in() -> void:
	for key: String in party:
		move_char(key, TurnOfHeavensPos.moved_in(key in north_group, safe_side, key))


## 22.8 (cactbot 72.8): push away from the N-S line. Knockback immunity doesn't work.
func blastburn() -> void:
	for key: String in party:
		var pos: = char_pos(key)
		var side: int = safe_side if is_zero_approx(pos.y) else int(signf(pos.y))
		var dest: = pos + Vector2(0, BLASTBURN_DISTANCE * side)
		move_char(key, dest)
		var pc: PlayableCharacter = party[key]
		pc.slide(dest, BLASTBURN_TIME)


## 24.0 (time estimated): circles resolve; the North clone's colour is large.
func brightfire() -> void:
	for dir: int in range(0, 360, 45):
		var red: = is_red(dir)
		var radius: = LARGE_CIRCLE if red == toth_red else SMALL_CIRCLE
		ground_aoe_controller.spawn_circle(TurnOfHeavensPos.circle(dir), radius, AOE_LIFETIME,
			FIRE_COLOR if red else LIGHTNING_COLOR, [0, 0, "Brightfire"])


## 25.4 (cactbot 75.4): Prey targets are rooted.
func floating_fetters() -> void:
	for key: String in prey:
		var pc: PlayableCharacter = party[key]
		pc.add_debuff(FLOATING_FETTERS_ICON, 28.6 - 25.4, false, FETTERS_DEBUFF)
		if pc is Player:
			(pc as Player).freeze_player()


## 28.6 (cactbot 78.6): a 4-player stack on each Prey.
func sinsmoke() -> void:
	for key: String in prey:
		ground_aoe_controller.spawn_circle(char_pos(key), PREY_STACK_RADIUS, AOE_LIFETIME,
			FIRE_COLOR, [4, 4, "Sinsmoke"])
		var pc: PlayableCharacter = party[key]
		pc.remove_debuff(FETTERS_DEBUFF)
		if pc is Player:
			(pc as Player).unfreeze_player()
	clear_prey_tethers()
	clone_e.hide()


## 31.0 (cactbot 81.0)
func cast_burnished_glory() -> void:
	cast_bar.cast("Burnished Glory", BURNISHED_GLORY_CAST)
	boss_model.glow(FIRE_COLOR)


## 36.0 (cactbot 86.0): raid-wide.
func burnished_glory() -> void:
	boss_model.clear_glow()
	log_fails()


## 39.0 (cactbot 89.0): hand over to Fall of Faith (full P1 run).
func handoff() -> void:
	clear_prey_tethers()
	for clone: FatebreakerPlaceholder in [clone_n, clone_e]:
		clone.clear_glow()
		clone.hide()
	section_done.emit()


func clear_prey_tethers() -> void:
	for tether: Tether in prey_tethers:
		if is_instance_valid(tether):
			tether.queue_free()
	prey_tethers.clear()


# ---------------------------------------------------------------------- Helpers

func is_red(dir: int) -> bool:
	return dir in (TurnOfHeavensPos.RED_WEST if red_west else TurnOfHeavensPos.RED_EAST)


func spawn_ew_line(width: float, spell: String) -> void:
	var start: = Vector2(0, CLONE_RADIUS)
	ground_aoe_controller.spawn_line(start, width, LINE_LENGTH, -start,
		AOE_LIFETIME, LIGHTNING_COLOR, [0, 0, spell])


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

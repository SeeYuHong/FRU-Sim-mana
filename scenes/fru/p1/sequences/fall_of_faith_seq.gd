# Copyright 2025 by William Craycroft
# All rights reserved.
# This file is released under "GNU General Public License 3.0".
# Please see the LICENSE file that should have been included as part of this package.

# P1 Fall of Faith (Mana strat). Spec: docs/p1/fall_of_faith_spec.md
# Sequence time = cactbot time - 89.0.
# Done: cast bars, tether rolls, clone glows + tethers, bot movement (slice 2),
# AoEs + fail checks and Floating Fetters root (slice 3).
#
# Bots (and the player in Spectate mode) follow the Mana resolution:
#   conga West->East: H1 H2 MT ST D1 D2 D3 D4
#   tether 1 -> W inner, 2 -> E inner, 3 -> W outer, 4 -> E outer
#   untethered four: two West-most join West, two East-most join East
#   lightning: rooted player inner, joiners N/S (priority order), outer player stays out
#   fire: the other three stack toward the edge
#   after tether 1 resolves, T1/T3 swap; after tether 2, T2/T4 swap.

extends Node

signal section_done

enum Strat {MANA}
enum Element {FIRE, LIGHTNING}

const FIRE_COLOR: = Color(1.0, 0.3, 0.1)
const LIGHTNING_COLOR: = Color(0.55, 0.35, 1.0)
const TETHER_SIZE: = 0.25
const FALL_OF_FAITH_CAST: = 9.7
const BURNISHED_GLORY_CAST: = 5.0

const FLOATING_FETTERS_ICON = preload("uid://b2812k8oyvm7s")
const FETTERS_DEBUFF: = "floating_fetters"
# Prey (status 41B) goes on each tethered player with the tether and comes off
# when it resolves (user's ACT log 2026-12-09).
const PREY_ICON = preload("res://scenes/ui/auras/debuff_icons/fru/p1/prey.tscn")
const PREY_DEBUFF: = "prey"
# Tether spawn / resolve times (from the timeline) for the Prey timer.
const TETHER_TIMES: = [[2.7, 16.5], [5.2, 19.4], [7.7, 21.8], [10.2, 24.3]]

# Sinsmite (lightning): cones at the 3 players closest to the tethered player.
const SINSMITE_ANGLE: = 60.0
const SINSMITE_TARGETS: = 3
const SINSMITE_COLOR: = Color(0.55, 0.35, 1.0, 0.5)
# Sinblaze (fire): one cone at the closest player, shared by 3.
const SINBLAZE_ANGLE: = 75.0
const SINBLAZE_SHARE: = 3
const SINBLAZE_COLOR: = Color(1.0, 0.3, 0.1, 0.5)
const CLEAVE_LENGTH: = 50.0
const CLEAVE_LIFETIME: = 0.5
# Cones start this far in front of the tethered player so the rooted player
# standing at the apex isn't counted as a hit.
const CLEAVE_ORIGIN_OFFSET: = 1.5

const GLORY_RADIUS: = 45.0
const GLORY_LIFETIME: = 0.5
const GLORY_COLOR: = Color(1.0, 0.85, 0.4, 0.35)
# Where each tethered player goes when tethered (steps 17-20).
# Random reaction times (seconds, min/max) before bots move, so they don't snap
# into place the instant a tether appears (slowed down, user 2026-12-09). Bots
# still arrive before the cleave that needs them (tightest: sides after tether 4,
# ~0.6 s spare before resolve 1). Floating Fetters only roots the real player, so
# in Spectate the player's own delay is capped at PLAYER_MAX_REACTION to reach
# the inner spot before being rooted.
const TETHER_REACTION: = Vector2(1.0, 2.0)   # tethered player heads to their side
const SETUP_REACTION: = Vector2(1.2, 2.8)    # sides form after tether 4
const SWAP_REACTION: = Vector2(0.8, 2.0)     # inner/outer swap after a resolve
const PLAYER_MAX_REACTION: = 0.5
const TETHER_SPOTS: = [
	Vector2(0, -FallOfFaithPos.INNER), Vector2(0, FallOfFaithPos.INNER),
	Vector2(0, -FallOfFaithPos.OUTER), Vector2(0, FallOfFaithPos.OUTER),
]

@onready var fof_anim: AnimationPlayer = %FofAnim
@onready var cast_bar: CastBar = %CastBar
@onready var ground_aoe_controller: GroundAoeController = %GroundAoEController
@onready var tether_controller: TetherController = %TetherController
@onready var boss_model: FatebreakerPlaceholder = %BossModel
@onready var clone_nw: FatebreakerPlaceholder = %FofCloneNW
@onready var clone_n: FatebreakerPlaceholder = %FofCloneN
@onready var clone_ne: FatebreakerPlaceholder = %FofCloneNE

var party: Dictionary
var strat: Strat = Strat.MANA
# Rolled per pull: tether_keys[i] = role key of the (i+1)th tethered player,
# tether_elements[i] = its Element. Always 2 fire + 2 lightning (user decision).
var tether_keys: Array[String] = []
var tether_elements: Array[Element] = []
var tether_sources: Array[FatebreakerPlaceholder] = []
var tethers: Array[Tether] = []
# Untethered players joining each side, in priority order (index 0 = North).
var west_joiners: Array[String] = []
var east_joiners: Array[String] = []
# Per-character move counter, so a newer move cancels a pending delayed one.
var move_gen: Dictionary = {}


func start_sequence(new_party: Dictionary) -> void:
	assert(new_party != null, "Error. Where the party at?")
	party = new_party
	tether_controller.preload_resources()
	ground_aoe_controller.preload_aoe(["cone", "circle"])
	var saved_strat = FruSavedVariables.save_data["settings"].get("p1_fof_strat", 0)
	if saved_strat is not int or saved_strat >= Strat.size() or saved_strat < 0:
		GameEvents.emit_encounter_variable_saved("settings", "p1_fof_strat", 0)
		saved_strat = Strat.MANA
	strat = saved_strat
	roll_tethers()
	# Debug runs (`-- --fof-debug`) auto-spectate unless `--fof-nospectate`.
	var args: = OS.get_cmdline_user_args()
	if (args.has("--fof-debug") or args.has("--p1-debug")) and not (args.has("--fof-nospectate") or args.has("--p1-nospectate")):
		Global.spectate_mode = true
		GameEvents.emit_spectate_mode_changed()
	tether_sources = [boss_model, clone_nw, clone_n, clone_ne]
	boss_model.show()
	for clone: FatebreakerPlaceholder in [clone_nw, clone_n, clone_ne]:
		clone.hide()
	fof_anim.play("fall_of_faith")


func roll_tethers() -> void:
	var keys: Array = Global.ROLE_KEYS.duplicate()
	keys.shuffle()
	tether_keys.assign(keys.slice(0, 4))
	var elements: Array = [Element.FIRE, Element.FIRE, Element.LIGHTNING, Element.LIGHTNING]
	elements.shuffle()
	tether_elements.assign(elements)
	print("Fall of Faith tethers: ", tether_keys, " ", tether_elements.map(element_name))


## 0.5
func move_to_conga() -> void:
	for key: String in party:
		move_char(key, FallOfFaithPos.conga(key))


## 2.7 (cactbot 91.7)
func cast_fall_of_faith() -> void:
	cast_bar.cast("Fall of Faith", FALL_OF_FAITH_CAST)
	spawn_tether(0)


## 5.2
func tether_2() -> void:
	spawn_tether(1)


## 7.7
func tether_3() -> void:
	spawn_tether(2)


## 10.2
func tether_4() -> void:
	log_positions("before tether 4")
	spawn_tether(3)
	assign_joiners()
	# Each side sets up for its first resolution (West: tether 1, East: tether 2).
	setup_side(FallOfFaithPos.WEST, 0, 2, west_joiners, SETUP_REACTION)
	setup_side(FallOfFaithPos.EAST, 1, 3, east_joiners, SETUP_REACTION)


## 13.2 / 16.2 / 18.5 / 20.9 (cactbot 102.2 / 105.2 / 107.5 / 109.9)
func fetters_1() -> void:
	apply_fetters(0)


func fetters_2() -> void:
	apply_fetters(1)


func fetters_3() -> void:
	apply_fetters(2)


func fetters_4() -> void:
	apply_fetters(3)


## 16.5 / 19.4 / 21.8 / 24.3 (cactbot 105.5 / 108.4 / 110.8 / 113.3)
func resolve_1() -> void:
	resolve_tether(0)


func resolve_2() -> void:
	resolve_tether(1)


func resolve_3() -> void:
	resolve_tether(2)


func resolve_4() -> void:
	resolve_tether(3)


## 16.8 (just after tether 1 resolves)
func swap_west() -> void:
	# T3 moves in to be resolved, T1 moves out.
	setup_side(FallOfFaithPos.WEST, 2, 0, west_joiners, SWAP_REACTION)


## 19.7 (just after tether 2 resolves)
func swap_east() -> void:
	setup_side(FallOfFaithPos.EAST, 3, 1, east_joiners, SWAP_REACTION)


## 27.3
func cast_burnished_glory() -> void:
	cast_bar.cast("Burnished Glory", BURNISHED_GLORY_CAST)


## 32.3 (cactbot 121.3)
func burnished_glory_hit() -> void:
	# Raidwide: visual only, nothing to fail.
	ground_aoe_controller.spawn_circle(Vector2.ZERO, GLORY_RADIUS, GLORY_LIFETIME, GLORY_COLOR)
	log_fails()


## 33.0: tidy up and hand over to Towers (full P1 run).
func handoff() -> void:
	for clone: FatebreakerPlaceholder in [clone_nw, clone_n, clone_ne]:
		clone.clear_glow()
		clone.hide()
	boss_model.clear_glow()
	for tether: Tether in tethers:
		if is_instance_valid(tether):
			tether.queue_free()
	tethers.clear()
	section_done.emit()


func spawn_tether(index: int) -> void:
	var source: FatebreakerPlaceholder = tether_sources[index]
	var color: = element_color(tether_elements[index])
	source.show()
	source.glow(color)
	var target: Node3D = party[tether_keys[index]]
	var tether: = tether_controller.spawn_tether(source, target, color, Color.BLACK, 0.0, TETHER_SIZE)
	tethers.append(tether)
	var pc: PlayableCharacter = party[tether_keys[index]]
	pc.add_debuff(PREY_ICON, TETHER_TIMES[index][1] - TETHER_TIMES[index][0], false, PREY_DEBUFF)
	move_char_late(tether_keys[index], TETHER_SPOTS[index], TETHER_REACTION)
	print("Tether %d: %s %s" % [index + 1, element_name(tether_elements[index]), tether_keys[index]])


func resolve_tether(index: int) -> void:
	log_positions("resolve %d" % (index + 1))
	var element: = tether_elements[index]
	if element == Element.FIRE:
		cast_sinblaze(index)
	else:
		cast_sinsmite(index)
	release_fetters(index)
	(party[tether_keys[index]] as PlayableCharacter).remove_debuff(PREY_DEBUFF)
	if is_instance_valid(tethers[index]):
		tethers[index].queue_free()
	tether_sources[index].clear_glow()
	if index > 0:
		tether_sources[index].hide()


# Lightning: a cone at each of the 3 players closest to the tethered player.
# Each cone must hit exactly 1 player.
func cast_sinsmite(index: int) -> void:
	var source_key: = tether_keys[index]
	var source_pos: = char_pos(source_key)
	for key: String in closest_keys(source_key, SINSMITE_TARGETS):
		spawn_cleave(source_pos, char_pos(key), SINSMITE_ANGLE, SINSMITE_COLOR, [1, 1, "Sinsmite"])


# Fire: one cone at the closest player, which 3 players must share.
func cast_sinblaze(index: int) -> void:
	var source_key: = tether_keys[index]
	var source_pos: = char_pos(source_key)
	var target_key: String = closest_keys(source_key, 1)[0]
	spawn_cleave(source_pos, char_pos(target_key), SINBLAZE_ANGLE, SINBLAZE_COLOR,
		[SINBLAZE_SHARE, SINBLAZE_SHARE, "Sinblaze"])


func spawn_cleave(source_pos: Vector2, target_pos: Vector2, angle: float, color: Color,
		fail_conditions: Array) -> void:
	var origin: = source_pos + source_pos.direction_to(target_pos) * CLEAVE_ORIGIN_OFFSET
	ground_aoe_controller.spawn_cone(origin, angle, CLEAVE_LENGTH, target_pos,
		CLEAVE_LIFETIME, color, fail_conditions)


# The `count` party members closest to `source_key` (excluding them), nearest first.
func closest_keys(source_key: String, count: int) -> Array[String]:
	var source_pos: = char_pos(source_key)
	var others: Array[String] = []
	for key: String in party:
		if key != source_key:
			others.append(key)
	others.sort_custom(func(a: String, b: String) -> bool:
		return char_pos(a).distance_squared_to(source_pos) < char_pos(b).distance_squared_to(source_pos))
	return others.slice(0, count)


# Floating Fetters roots the tethered player until their tether resolves.
func apply_fetters(index: int) -> void:
	var pc: PlayableCharacter = party[tether_keys[index]]
	var duration: = fetters_duration(index)
	pc.add_debuff(FLOATING_FETTERS_ICON, duration, false, FETTERS_DEBUFF)
	if pc is Player:
		(pc as Player).freeze_player()


func release_fetters(index: int) -> void:
	var pc: PlayableCharacter = party[tether_keys[index]]
	pc.remove_debuff(FETTERS_DEBUFF)
	if pc is Player:
		(pc as Player).unfreeze_player()


# Seconds from Floating Fetters to the tether's resolution (from the timeline).
func fetters_duration(index: int) -> float:
	var times: = [[13.2, 16.5], [16.2, 19.4], [18.5, 21.8], [20.9, 24.3]]
	return times[index][1] - times[index][0]


func char_pos(key: String) -> Vector2:
	var pc: PlayableCharacter = party[key]
	return Vector2(pc.global_position.x, pc.global_position.z)


# Splits the four untethered players: the two West-most (conga order) join West,
# the two East-most join East. Conga order equals the N/S priority order.
func assign_joiners() -> void:
	var untethered: Array[String] = []
	for key: String in FallOfFaithPos.CONGA_ORDER:
		if key not in tether_keys:
			untethered.append(key)
	west_joiners.assign(untethered.slice(0, 2))
	east_joiners.assign(untethered.slice(2, 4))
	print("West joiners: ", west_joiners, "  East joiners: ", east_joiners)


# Positions one side for the resolution of tether `active` (rooted at the inner
# spot). `other` is the side's other tethered player, `joiners` the two untethered.
func setup_side(side: int, active: int, other: int, joiners: Array[String],
		reaction: Vector2) -> void:
	move_char_late(tether_keys[active], FallOfFaithPos.inner(side), reaction)
	if tether_elements[active] == Element.LIGHTNING:
		move_char_late(joiners[0], FallOfFaithPos.spread_north(side), reaction)
		move_char_late(joiners[1], FallOfFaithPos.spread_south(side), reaction)
		move_char_late(tether_keys[other], FallOfFaithPos.outer(side), reaction)
	else:
		move_char_late(tether_keys[other], FallOfFaithPos.stack(side, 0), reaction)
		move_char_late(joiners[0], FallOfFaithPos.stack(side, 1), reaction)
		move_char_late(joiners[1], FallOfFaithPos.stack(side, 2), reaction)


# Run the game with `-- --fof-debug` to print every character's position.
func log_positions(label: String) -> void:
	if not OS.get_cmdline_user_args().has("--fof-debug"):
		return
	var parts: Array[String] = []
	for key: String in FallOfFaithPos.CONGA_ORDER:
		var pc: PlayableCharacter = party[key]
		parts.append("%s(%.1f,%.1f)" % [key, pc.global_position.x, pc.global_position.z])
	print("POS ", label, ": ", " ".join(parts))


func log_fails() -> void:
	if not OS.get_cmdline_user_args().has("--fof-debug") and not OS.get_cmdline_user_args().has("--p1-debug"):
		return
	var fail_list: FailList = get_tree().get_first_node_in_group("fail_list")
	var texts: Array[String] = []
	for label in fail_list.v_box_container.get_children():
		texts.append(label.text)
	print("FAILS (%d): %s" % [texts.size(), texts])


func move_char(key: String, pos: Vector2) -> void:
	move_gen[key] = move_gen.get(key, 0) + 1  # cancels any pending delayed move
	var pc: PlayableCharacter = party[key]
	pc.move_to(pos)


# Like move_char, but after a random human reaction time (each bot reacts on
# its own, so the side doesn't snap into place all at once).
func move_char_late(key: String, pos: Vector2, reaction: Vector2) -> void:
	move_gen[key] = move_gen.get(key, 0) + 1
	var gen: int = move_gen[key]
	var delay: = randf_range(reaction.x, reaction.y)
	if (party[key] as PlayableCharacter).is_player():
		delay = minf(delay, PLAYER_MAX_REACTION)
	# Bound method (not a lambda): the connection drops cleanly if the sequence is reset.
	get_tree().create_timer(delay, false).timeout.connect(delayed_move.bind(key, pos, gen))


func delayed_move(key: String, pos: Vector2, gen: int) -> void:
	if move_gen.get(key) == gen:
		var pc: PlayableCharacter = party[key]
		pc.move_to(pos)


func element_color(element: Element) -> Color:
	return FIRE_COLOR if element == Element.FIRE else LIGHTNING_COLOR


func element_name(element: Element) -> String:
	return "Fire" if element == Element.FIRE else "Lightning"

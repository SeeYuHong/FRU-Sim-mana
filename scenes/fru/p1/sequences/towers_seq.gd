# Copyright 2025 by William Craycroft
# All rights reserved.
# This file is released under "GNU General Public License 3.0".
# Please see the LICENSE file that should have been included as part of this package.

# P1 Towers (Mana). Spec: docs/p1/towers_spec.md
# Sequence time = cactbot time - 122.0 (right after Fall of Faith's Burnished Glory).
#
# Powder Mark Trail on the ST. 3 towers spawn on the West or East edge with
# 6 pips split 1-3 each. H1 / H2 / D4 take North / Center / South; D1 D2 D3
# fill the missing pips North -> South. Tanks go to the opposite edge.
# The boss glows: blue = Burnt Strike + Burnout (just stand in the towers);
# red = Burnt Strike + Blastburn (wait outside the line, move in, get pushed
# into the towers). Then the ST's Burn Mark and the towers resolve.

extends Node

signal section_done

enum Strat {MANA}

const FIRE_COLOR: = Color(1.0, 0.3, 0.1)
const LIGHTNING_COLOR: = Color(0.55, 0.35, 1.0)
const TOWER_COLOR: = Color(1.0, 0.85, 0.3)

const POWDER_MARK_CAST: = 3.0
const BURNT_STRIKE_CAST: = 5.0
const ENRAGE_CAST: = 9.7

const AOE_LIFETIME: = 0.5
const POWDER_MARK_RADIUS: = 4.0
const BURN_MARK_RADIUS: = 21.5
const BURN_MARK_COLOR: = Color(1.0, 0.5, 0.2, 0.4)
const LINE_START: = 46.0
const LINE_LENGTH: = 92.0
const BURNT_STRIKE_WIDTH: = 21.5
const BURNOUT_WIDTH: = 43.0
const BLASTBURN_DISTANCE: = 30.0
const BLASTBURN_TIME: = 0.5
const PIP_SPLITS: = [[1, 2, 3], [1, 3, 2], [2, 1, 3], [2, 3, 1], [3, 1, 2], [3, 2, 1], [2, 2, 2]]

@onready var towers_anim: AnimationPlayer = %TowersAnim
@onready var cast_bar: CastBar = %CastBar
@onready var ground_aoe_controller: GroundAoeController = %GroundAoEController
@onready var fail_list: FailList = %FailList
@onready var boss_model: FatebreakerPlaceholder = %BossModel

var party: Dictionary
var strat: Strat = Strat.MANA
var side: int                      # +1 towers East / -1 towers West
var pips: Array = []               # pips per tower, North -> South
var red: bool                      # boss glow: red = Blastburn, blue = Burnout
var tower_of: Dictionary = {}      # role key -> tower index
var spot_of: Dictionary = {}       # role key -> final spot
var pip_labels: Array[Label3D] = []


func start_sequence(new_party: Dictionary) -> void:
	assert(new_party != null, "Error. Where the party at?")
	party = new_party
	ground_aoe_controller.preload_aoe(["circle", "line"])
	var saved_strat = FruSavedVariables.save_data["settings"].get("p1_towers_strat", 0)
	if saved_strat is not int or saved_strat >= Strat.size() or saved_strat < 0:
		GameEvents.emit_encounter_variable_saved("settings", "p1_towers_strat", 0)
		saved_strat = Strat.MANA
	strat = saved_strat
	boss_model.show()
	roll()
	var args: = OS.get_cmdline_user_args()
	if args.has("--p1-debug") and not args.has("--p1-nospectate"):
		Global.spectate_mode = true
		GameEvents.emit_spectate_mode_changed()
	towers_anim.play("towers")


func roll() -> void:
	side = 1 if randi() % 2 == 0 else -1
	pips = PIP_SPLITS.pick_random()
	red = randi() % 2 == 0
	# Casters take one pip each; fillers fill the rest North -> South.
	var need: Array = pips.map(func(p): return p - 1)
	var members: = [[TowersPos.CASTERS[0]], [TowersPos.CASTERS[1]], [TowersPos.CASTERS[2]]]
	var tower: = 0
	for key: String in TowersPos.FILLERS:
		while need[tower] == 0:
			tower += 1
		need[tower] -= 1
		members[tower].append(key)
	tower_of.clear()
	spot_of.clear()
	for i: int in 3:
		for slot: int in members[i].size():
			var key: String = members[i][slot]
			tower_of[key] = i
			spot_of[key] = TowersPos.tower_spot(i, side, slot, members[i].size())
	for key: String in TowersPos.TANK_X:
		spot_of[key] = TowersPos.tank_spot(key, side, TowersPos.EDGE_Y)
	print("Towers: %s | pips %s | boss %s | %s" % ["East" if side == 1 else "West", pips,
		"red (knockback)" if red else "blue (out)", members])


## 0.5: gather South of the boss; ST stands North for Powder Mark Trail.
func move_to_gather() -> void:
	for key: String in party:
		move_char(key, TowersPos.gather(key))


## 4.9 (hit at cactbot 129.9)
func cast_powder_mark() -> void:
	cast_bar.cast("Powder Mark Trail", POWDER_MARK_CAST)


## 7.9 (cactbot 129.9): tankbuster on the ST.
func powder_mark_hit() -> void:
	ground_aoe_controller.spawn_circle(char_pos("t2"), POWDER_MARK_RADIUS, AOE_LIFETIME,
		FIRE_COLOR, [1, 1, "Powder Mark Trail"])


## 12.0 (time estimated): towers + pips. Everyone to their tower, tanks across.
func spawn_towers() -> void:
	for i: int in 3:
		var centre: = TowersPos.tower_centre(i, side)
		ground_aoe_controller.spawn_tower(centre, TowersPos.TOWER_RADIUS, 23.1 - 12.0, TOWER_COLOR)
		var label: = Label3D.new()
		label.text = "●".repeat(pips[i])
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.font_size = 160
		label.outline_size = 24
		label.modulate = TOWER_COLOR
		label.no_depth_test = true
		add_child(label)
		label.global_position = Vector3(centre.x, 4.0, centre.y)
		pip_labels.append(label)
	for key: String in party:
		if key in TowersPos.TANK_X:
			move_char(key, TowersPos.tank_spot(key, side, TowersPos.TANK_PRE_Y))
		else:
			move_char(key, spot_of[key])


## 14.3 (hit at cactbot 141.3, cast time estimated): the boss glows.
func cast_burnt_strike() -> void:
	cast_bar.cast("Burnt Strike", BURNT_STRIKE_CAST)
	boss_model.glow(FIRE_COLOR if red else LIGHTNING_COLOR)


## 14.6: blue = tanks to the edge; red = everyone waits just outside the line.
func move_for_strike() -> void:
	for key: String in party:
		if red:
			move_char(key, TowersPos.at_line_distance(spot_of[key], TowersPos.OUTSIDE_LINE_Y))
		elif key in TowersPos.TANK_X:
			move_char(key, spot_of[key])


## 19.3 (cactbot 141.3)
func burnt_strike() -> void:
	spawn_ns_line(BURNT_STRIKE_WIDTH, "Burnt Strike", FIRE_COLOR if red else LIGHTNING_COLOR)


## 19.4: red only, move in next to the line.
func move_in() -> void:
	if not red:
		return
	for key: String in party:
		move_char(key, TowersPos.at_line_distance(spot_of[key], TowersPos.MOVE_IN_Y))


## 21.1 (cactbot 143.1): Burnout (blue) or Blastburn (red, ignores knockback immunity).
func burnout_blastburn() -> void:
	boss_model.clear_glow()
	if not red:
		spawn_ns_line(BURNOUT_WIDTH, "Burnout", LIGHTNING_COLOR)
		return
	for key: String in party:
		var pos: = char_pos(key)
		var dir: = signf(pos.y)
		if is_zero_approx(dir):
			dir = signf(spot_of[key].y)
		var dest: = pos + Vector2(0, BLASTBURN_DISTANCE * dir)
		move_char(key, spot_of[key])
		var pc: PlayableCharacter = party[key]
		pc.slide(dest, BLASTBURN_TIME)


## 22.6 (time estimated): the ST's Powder Mark Trail explodes on ST + the closest player.
func burn_mark() -> void:
	ground_aoe_controller.spawn_circle(char_pos("t2"), BURN_MARK_RADIUS, AOE_LIFETIME,
		BURN_MARK_COLOR, [1, 1, "Burn Mark"])
	var closest: = closest_key("t2")
	ground_aoe_controller.spawn_circle(char_pos(closest), BURN_MARK_RADIUS, AOE_LIFETIME,
		BURN_MARK_COLOR, [1, 1, "Burn Mark"])
	if closest != "t1":
		fail_list.add_fail("%s took the second Burn Mark (should be MT)." % party[closest].name)


## 23.1 (cactbot 145.1): each tower needs exactly its pip count.
func explosion() -> void:
	for i: int in 3:
		ground_aoe_controller.spawn_circle(TowersPos.tower_centre(i, side), TowersPos.TOWER_RADIUS,
			AOE_LIFETIME, TOWER_COLOR, [pips[i], pips[i], "Explosion"])
	for label: Label3D in pip_labels:
		label.queue_free()
	pip_labels.clear()


## 28.5 (cactbot 150.5)
func cast_enrage() -> void:
	cast_bar.cast("Burnished Glory", ENRAGE_CAST)
	boss_model.glow(FIRE_COLOR)


## 38.2 (cactbot 160.2): end of P1.
func enrage() -> void:
	boss_model.clear_glow()
	log_fails()
	section_done.emit()


# ---------------------------------------------------------------------- Helpers

func spawn_ns_line(width: float, spell: String, color: Color) -> void:
	var start: = Vector2(LINE_START, 0)
	ground_aoe_controller.spawn_line(start, width, LINE_LENGTH, -start,
		AOE_LIFETIME, color, [0, 0, spell])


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


func char_pos(key: String) -> Vector2:
	var pc: PlayableCharacter = party[key]
	return Vector2(pc.global_position.x, pc.global_position.z)


func move_char(key: String, pos: Vector2) -> void:
	var pc: PlayableCharacter = party[key]
	pc.move_to(pos)


func log_fails() -> void:
	if not OS.get_cmdline_user_args().has("--p1-debug"):
		return
	await get_tree().create_timer(0.3).timeout
	var texts: Array[String] = []
	for label in fail_list.v_box_container.get_children():
		texts.append(label.text)
	print("FAILS (%d): %s" % [texts.size(), texts])

# Copyright 2025 by William Craycroft
# All rights reserved.
# This file is released under "GNU General Public License 3.0".
# Please see the LICENSE file that should have been included as part of this package.

# P2 Diamond Dust (Mana). Spec: docs/p2/diamond_dust_spec.md
# Sequence time = cactbot time - 226.0.
#
# Axe Kick (out) / Scythe Kick (in) from the Oracle's Reflection at the centre,
# House of Light cones on the 4 closest, Frigid Stone drops on T/H or DPS,
# 3 waves of icicles, Heavenly Strike knockback, Frigid Needle stars.
# Sinbound Holy: 4 stacks on each healer, each leaving a puddle; the groups walk
# the edge to end in front of / behind the Reflection (4 cases). Shining Armor
# (gaze: look away from the centre) + Frost Armor (ice: FruGlobal.ice_floor, one
# fixed slide per press). Twin Silence (back, then front) / Twin Stillness (front,
# then back) 90 degree cones from the Reflection. Hallowed Ray line stack.

extends Node

signal section_done

enum Strat {MANA}

const ICE_COLOR: = Color(0.45, 0.75, 1.0)
const KICK_COLOR: = Color(0.6, 0.85, 1.0, 0.45)
const ICICLE_TELL: = Color(0.85, 0.95, 1.0, 0.18)
const ICICLE_COLOR: = Color(0.6, 0.85, 1.0, 0.5)
const STONE_COLOR: = Color(1.0, 0.85, 0.3, 0.5)
const STAR_TELL: = Color(1.0, 0.85, 0.3, 0.2)
const STAR_COLOR: = Color(0.5, 0.95, 0.95, 0.5)
const HOUSE_COLOR: = Color(1.0, 0.95, 0.7, 0.45)

const MIRROR_IMAGE_CAST: = 2.5
const DIAMOND_DUST_CAST: = 5.0
const KICK_CAST: = 6.0

const AOE_LIFETIME: = 0.5
const AXE_RADIUS: = 37.8
const SCYTHE_INNER: = 9.5
const SCYTHE_OUTER: = 60.0
const HOUSE_ANGLE: = 30.0
const HOUSE_LENGTH: = 55.0
const STONE_RADIUS: = 11.7
const ICICLE_RADIUS: = 23.6
const KNOCKBACK: = 35.0
const KNOCKBACK_TIME: = 0.5
const STAR_WIDTH: = 6.6
const STAR_LENGTH: = 100.0
const REFLECTION_R: = 20.4

const SINBOUND_CAST: = 2.6
const SHINING_ARMOR_CAST: = 4.9
const TWIN_CAST: = 3.0
const HALLOWED_RAY_CAST: = 5.0
const HOLY_STACK_RADIUS: = 6.0
const HOLY_COLOR: = Color(1.0, 0.95, 0.6, 0.5)
const PUDDLE_RADIUS: = 12.0
const PUDDLE_LIFETIME: = 6.0
const PUDDLE_COLOR: = Color(1.0, 0.55, 0.6, 0.35)
const ICE_FLOOR_COLOR: = Color(0.6, 0.9, 1.0, 0.18)
# Twin cones (Tuufless diagram, user 2026-12-09): back = 90° wedge behind the
# Reflection out to the wall; front = the other 270° (whole arena but that wedge).
# Cones can't exceed 180°, so the front hit is three 90° cones (inward, left, right).
const TWIN_ANGLE: = 90.0
const TWIN_FRONT_LENGTH: = 70.0   # inward piece: across the arena
const TWIN_SIDE_LENGTH: = 50.0    # side pieces: out to the wall
const TWIN_BACK_LENGTH: = 30.0
const TWIN_COLOR: = Color(0.6, 0.85, 1.0, 0.5)
const RAY_WIDTH: = 7.0
const RAY_LENGTH: = 50.0
const RAY_COLOR: = Color(1.0, 0.95, 0.7, 0.5)
const GAZE_HALF_ANGLE: = 45.0

@onready var dd_anim: AnimationPlayer = %DiamondDustAnim
@onready var cast_bar: CastBar = %CastBar
@onready var ground_aoe_controller: GroundAoeController = %GroundAoEController
@onready var lockon_controller: LockonController = %LockonController
@onready var fail_list: FailList = %FailList
@onready var reflection: FatebreakerPlaceholder = %ReflectionModel

var party: Dictionary
var strat: Strat = Strat.MANA
var axe: bool                 # Axe Kick (out) / Scythe Kick (in)
var axis: int                 # icicle wave 1 axis: 0, 45, 90, 135
var th_drop: bool             # tanks + healers drop Frigid Stone (else DPS)
var rotated: bool             # party rotated 45 CW from the spread
var reflection_dir: int       # Reflection's spot after the knockback (slice 2)
var droppers: Array[String] = []
var drop_spots: Array[Vector2] = []
var silence: bool             # Twin Silence (back first) / Twin Stillness (front first)
var holy_start: Dictionary = {}     # group index -> edge angle it starts from
var holy_dir: Dictionary = {}       # group index -> +1 CW / -1 CCW
var holy_end: Dictionary = {}       # group index -> edge angle it ends at
var holy_case: = 0
var puddles: Array = []             # [centre: Vector2, expires: float (anim time)]
var ray_target: String


func start_sequence(new_party: Dictionary) -> void:
	assert(new_party != null, "Error. Where the party at?")
	party = new_party
	ground_aoe_controller.preload_aoe(["circle", "donut", "cone", "line"])
	lockon_controller.pre_load([LockonController.SPREAD_MARKER, LockonController.STACK_MARKER])
	var saved_strat = FruSavedVariables.save_data["settings"].get("p2_dd_mana_strat", 0)
	if saved_strat is not int or saved_strat >= Strat.size() or saved_strat < 0:
		GameEvents.emit_encounter_variable_saved("settings", "p2_dd_mana_strat", 0)
		saved_strat = Strat.MANA
	strat = saved_strat
	reflection.hide()
	FruGlobal.ice_floor = false
	roll()
	var args: = OS.get_cmdline_user_args()
	if args.has("--p2-debug") and not args.has("--p2-nospectate"):
		Global.spectate_mode = true
		GameEvents.emit_spectate_mode_changed()
	dd_anim.play("diamond_dust")


func roll() -> void:
	axe = randi() % 2 == 0
	axis = [0, 45, 90, 135].pick_random()
	th_drop = randi() % 2 == 0
	rotated = th_drop == (axis % 90 == 0)
	reflection_dir = [0, 45, 90, 135, 180, 225, 270, 315].pick_random()
	silence = randi() % 2 == 0
	ray_target = Global.ROLE_KEYS.pick_random()
	droppers.clear()
	for key: String in party:
		if (key in DiamondDustPos.SUPPORTS) == th_drop:
			droppers.append(key)
	plan_sinbound_holy()
	print("DD: %s | axis %d | droppers %s | rotated %s | reflection %d | holy case %d | %s | ray %s" % [
		"Axe (out)" if axe else "Scythe (in)", axis, "T/H" if th_drop else "DPS", rotated,
		reflection_dir, holy_case, "Silence" if silence else "Stillness", ray_target])


# Where each knockback group walks during Sinbound Holy (Tuufless cases 1-4).
func plan_sinbound_holy() -> void:
	var ends: = DiamondDustPos.group_ends(axis)
	for g: int in 2:
		holy_start[g] = ends[g]
	var rel: = int(fposmod(reflection_dir - ends[0], 360.0))
	match rel:
		0, 180:     # Case 1: Reflection on a group: both run 180 CW.
			holy_case = 1
			for g: int in 2:
				holy_dir[g] = 1
				holy_end[g] = ends[g] + 180.0
		90, 270:    # Case 2: 90 from both: both walk 90 CW.
			holy_case = 2
			for g: int in 2:
				holy_dir[g] = 1
				holy_end[g] = ends[g] + 90.0
		315, 135:   # Case 3: 45 CCW of a group: both walk 135 CW.
			holy_case = 3
			for g: int in 2:
				holy_dir[g] = 1
				holy_end[g] = ends[g] + 135.0
		_:          # Case 4: 45 CW of a group: that group goes CCW, the other CW; both meet at Reflection - 135.
			holy_case = 4
			var near: = 0 if rel == 45 else 1
			holy_dir[near] = -1
			holy_dir[1 - near] = 1
			for g: int in 2:
				holy_end[g] = reflection_dir - 135.0



## 0.3
func cast_mirror_image() -> void:
	cast_bar.cast("Mirror Image", MIRROR_IMAGE_CAST)


## 0.5: P1 spread positions.
func move_to_spread() -> void:
	for key: String in party:
		move_char(key, DiamondDustPos.spread(key, false))


## 2.8 (cactbot 228.8): the Oracle's Reflection appears at the centre.
func mirror_image() -> void:
	reflection.position = Vector3.ZERO
	reflection.show()


## 4.9
func cast_diamond_dust() -> void:
	cast_bar.cast("Diamond Dust", DIAMOND_DUST_CAST)


## 9.9 (cactbot 235.9): raid-wide, visual only.
func diamond_dust() -> void:
	ground_aoe_controller.spawn_circle(Vector2.ZERO, 47.0, AOE_LIFETIME, ICE_COLOR)


## 12.6: kick castbar + the Reflection's spoken tell ("Cleave!" = Axe Kick,
## "Reap!" = Scythe Kick) + the first icicle pair's telegraph.
func cast_kick() -> void:
	cast_bar.cast("Axe Kick" if axe else "Scythe Kick", KICK_CAST)
	reflection.glow(ICE_COLOR)
	BattleTalk.say(self, "Oracle's Reflection", "Cleave!" if axe else "Reap!", 4.0)
	for dir: int in wave_dirs(1):
		spawn_icicle_tell(dir, 21.6 - 12.6)


## 13.7 (time estimated): icicle telegraphs appear one wave at a time.
func icicle_tell_2() -> void:
	for dir: int in wave_dirs(2):
		spawn_icicle_tell(dir, 25.6 - 13.7)


## 14.6 (time estimated)
func icicle_tell_3() -> void:
	for dir: int in wave_dirs(3):
		spawn_icicle_tell(dir, 29.5 - 14.6)


## 13.5: Frigid Stone markers.
func frigid_stone_markers() -> void:
	for key: String in droppers:
		lockon_controller.add_marker(LockonController.SPREAD_MARKER, party[key])


## 13.6: rotate if needed, then go to the kick spots.
func move_to_kick() -> void:
	for key: String in party:
		var a: = DiamondDustPos.angle(key, rotated)
		var r: float
		if axe:
			r = DiamondDustPos.AXE_DROP_R if key in droppers else DiamondDustPos.AXE_BAIT_R
		else:
			r = DiamondDustPos.SCYTHE_DROP_R if key in droppers else DiamondDustPos.SCYTHE_BAIT_R
		move_char(key, DiamondDustPos.polar(a, r))


## 18.6 (cactbot 244.6)
func kick() -> void:
	if axe:
		ground_aoe_controller.spawn_circle(Vector2.ZERO, AXE_RADIUS, AOE_LIFETIME, KICK_COLOR,
			[0, 0, "Axe Kick"])
	else:
		ground_aoe_controller.spawn_donut(Vector2.ZERO, SCYTHE_INNER, SCYTHE_OUTER, AOE_LIFETIME,
			KICK_COLOR, [0, 0, "Scythe Kick"])
	reflection.clear_glow()


## 18.7: Axe = baiters run in, droppers stay out. Scythe = droppers run out.
func move_after_kick() -> void:
	for key: String in party:
		var a: = DiamondDustPos.angle(key, rotated)
		if axe and key not in droppers:
			move_char(key, DiamondDustPos.polar(a, DiamondDustPos.AXE_BAIT_IN_R))
		elif not axe and key in droppers:
			move_char(key, DiamondDustPos.polar(a, DiamondDustPos.SCYTHE_DROP_OUT_R))


## 19.5 (cactbot 245.5): cones from the centre at the 4 closest players.
func house_of_light() -> void:
	var keys: Array = party.keys()
	keys.sort_custom(func(a, b): return char_pos(a).length() < char_pos(b).length())
	for key: String in keys.slice(0, 4):
		ground_aoe_controller.spawn_cone(Vector2.ZERO, HOUSE_ANGLE, HOUSE_LENGTH, char_pos(key),
			AOE_LIFETIME, HOUSE_COLOR, [1, 1, "The House of Light"])


## 21.2 (cactbot 247.2): drops + star telegraphs where they landed.
func frigid_stone() -> void:
	drop_spots.clear()
	for key: String in droppers:
		var pos: = char_pos(key)
		drop_spots.append(pos)
		ground_aoe_controller.spawn_circle(pos, STONE_RADIUS, AOE_LIFETIME, STONE_COLOR,
			[1, 1, "Frigid Stone"])
		lockon_controller.remove_marker(LockonController.SPREAD_MARKER, party[key])
		for line_angle: float in [0.0, 45.0, 90.0, 135.0]:
			spawn_star_line(pos, line_angle, 28.6 - 21.2, STAR_TELL, [])


## 21.3: everyone stacks with their group toward its knockback end.
func move_to_stack() -> void:
	var ends: = DiamondDustPos.group_ends(axis)
	for key: String in party:
		var end: float = ends[0] if key in DiamondDustPos.GROUP_1 else ends[1]
		move_char(key, DiamondDustPos.stack(key, end))


## 21.6 (cactbot 247.6)
func icicle_1() -> void:
	fire_icicles(1)


## 22.4 (cactbot 248.4): the Reflection moves (its spot matters in slice 2).
func reflection_moves() -> void:
	var p: = DiamondDustPos.polar(reflection_dir, REFLECTION_R)
	reflection.position = Vector3(p.x, 0, p.y)


## 25.5 (cactbot 251.5): Heavenly Strike, knockback from the centre.
func heavenly_strike() -> void:
	for key: String in party:
		var pc: PlayableCharacter = party[key]
		var pos: = char_pos(key)
		move_char(key, pos + pos.normalized() * KNOCKBACK)
		pc.knockback(KNOCKBACK, Vector2.ZERO, KNOCKBACK_TIME)


## 25.6 (cactbot 251.6): checked when the circles fade, after the knockback lands.
func icicle_2() -> void:
	fire_icicles(2, true)


## 28.6 (cactbot ~254.6)
func frigid_needle() -> void:
	for pos: Vector2 in drop_spots:
		for line_angle: float in [0.0, 45.0, 90.0, 135.0]:
			spawn_star_line(pos, line_angle, AOE_LIFETIME, STAR_COLOR, [0, 0, "Frigid Needle"])


## 29.5 (cactbot 255.5)
func icicle_3() -> void:
	fire_icicles(3)


# ---------------------------------------------------------------- Sinbound Holy

## 26.0 (hit 1 at cactbot 255.5): stacks on both healers.
func cast_sinbound_holy() -> void:
	cast_bar.cast("Sinbound Holy", SINBOUND_CAST)
	reflection.glow(HOLY_COLOR)
	for key: String in ["h1", "h2"]:
		lockon_controller.add_marker(LockonController.STACK_MARKER, party[key])


## 29.5 / 30.9 / 32.5 / 34.1 (cactbot 255.5 / 256.9 / 258.5 / 260.1)
func holy_1() -> void:
	sinbound_holy(0)


func holy_2() -> void:
	sinbound_holy(1)


func holy_3() -> void:
	sinbound_holy(2)


func holy_4() -> void:
	sinbound_holy(3)
	for key: String in ["h1", "h2"]:
		lockon_controller.remove_marker(LockonController.STACK_MARKER, party[key])
	reflection.clear_glow()


## 27.0: after the knockback, tighten up on the healer at the group's start spot.
func move_holy_1() -> void:
	move_holy(0)


## 29.6 / 31.0 / 32.6: walk 22 degrees to the next drop spot. 34.2: walk to the end spot.
func move_holy_2() -> void:
	move_holy(1)


func move_holy_3() -> void:
	move_holy(2)


func move_holy_4() -> void:
	move_holy(3)


func move_holy_end() -> void:
	for key: String in party:
		var g: = group_of(key)
		move_char(key, DiamondDustPos.edge(key, holy_end[g]))


# A 4-player stack on each healer + a lingering puddle. Old puddles must be empty.
func sinbound_holy(hit: int) -> void:
	if OS.get_cmdline_user_args().has("--p2-debug"):
		var line: = "holy %d t=%.1f:" % [hit + 1, dd_anim.current_animation_position]
		for key: String in party:
			var p: = char_pos(key)
			line += " %s(%d,%.0f)" % [key, int(fposmod(rad_to_deg(atan2(p.y, p.x)), 360.0)), p.length()]
		print(line)
	check_puddles()
	for key: String in ["h1", "h2"]:
		var pos: = char_pos(key)
		ground_aoe_controller.spawn_circle(pos, HOLY_STACK_RADIUS, AOE_LIFETIME, HOLY_COLOR,
			[4, 4, "Sinbound Holy"])
		ground_aoe_controller.spawn_circle(pos, PUDDLE_RADIUS, PUDDLE_LIFETIME, PUDDLE_COLOR)
		puddles.append([pos, dd_anim.current_animation_position + PUDDLE_LIFETIME])


func move_holy(step: int) -> void:
	for key: String in party:
		var g: = group_of(key)
		var deg: float = holy_start[g] + holy_dir[g] * DiamondDustPos.PUDDLE_STEP * step
		move_char(key, DiamondDustPos.edge(key, deg))


# Nobody may stand in a puddle that is still on the floor.
func check_puddles() -> void:
	var now: = dd_anim.current_animation_position
	for puddle: Array in puddles:
		if puddle[1] > now:
			ground_aoe_controller.spawn_circle(puddle[0], PUDDLE_RADIUS, 0.05, Color.TRANSPARENT,
				[0, 0, "Sinbound Holy (puddle)"])


# ------------------------------------------------------- Shining / Frost Armor

## 33.0 (resolves at cactbot 263.9)
func cast_shining_armor() -> void:
	cast_bar.cast("Shining Armor", SHINING_ARMOR_CAST)


## 36.5: bots that have stopped face outward (away from the centre).
func face_outward() -> void:
	for key: String in party:
		var pc: PlayableCharacter = party[key]
		var pos: = char_pos(key)
		var out: = Vector3(pos.x * 3.0, 0, pos.y * 3.0)
		pc.set_look_direction(out)
		pc.look_at_direction(out)


## 37.9 (cactbot 263.9): gaze from the centre, puddles checked, floor turns to ice,
## everyone slides to the front (opposite the Reflection).
func shining_armor() -> void:
	check_puddles()
	for key: String in party:
		var pc: PlayableCharacter = party[key]
		if looking_at(pc, Vector2.ZERO):
			fail_list.add_fail("%s looked at the Usurper of Frost (Shining Armor)." % pc.name)
	ground_aoe_controller.spawn_circle(Vector2.ZERO, 47.0, 47.0 - 37.9, ICE_FLOOR_COLOR)
	FruGlobal.ice_floor = true
	for key: String in party:
		ice_slide(key, front_spot(key))


# ------------------------------------------------------ Twin Silence / Stillness

## 41.5 (first hit at cactbot 270.5)
func cast_twin() -> void:
	cast_bar.cast("Twin Silence" if silence else "Twin Stillness", TWIN_CAST)
	reflection.glow(TWIN_COLOR)
	BattleTalk.say(self, "Oracle's Reflection", "Twin Silence" if silence else "Twin Stillness", TWIN_CAST)


## 41.6: Stillness hits the front first, so slide behind the Reflection.
func twin_setup() -> void:
	if silence:
		return
	for key: String in party:
		ice_slide(key, behind_spot(key))


## 44.5 (cactbot 270.5): Silence = back cone, Stillness = front cone.
func twin_1() -> void:
	twin_cone(not silence)


## 44.6: slide to the other side for the second hit.
func twin_slide() -> void:
	for key: String in party:
		ice_slide(key, behind_spot(key) if silence else front_spot(key))


## 46.6 (cactbot 272.6)
func twin_2() -> void:
	twin_cone(silence)
	reflection.clear_glow()


## 47.0: ice melts; gather for Hallowed Ray.
func ice_off() -> void:
	FruGlobal.ice_floor = false
	var gather: = DiamondDustPos.polar(reflection_dir + 180.0, DiamondDustPos.RAY_GATHER_R)
	for key: String in party:
		move_char(key, gather + Vector2(0.8, 0).rotated(TAU / 8.0 * Global.ROLE_KEYS.find(key)))


func twin_cone(front: bool) -> void:
	var p: = DiamondDustPos.polar(reflection_dir, REFLECTION_R)
	var spell: = "Twin Silence" if silence else "Twin Stillness"
	if not front:
		spawn_twin_piece(p, p.normalized(), TWIN_BACK_LENGTH, spell)
		return
	var inward: = -p.normalized()
	spawn_twin_piece(p, inward, TWIN_FRONT_LENGTH, spell)
	spawn_twin_piece(p, inward.rotated(PI / 2.0), TWIN_SIDE_LENGTH, spell)
	spawn_twin_piece(p, inward.rotated(-PI / 2.0), TWIN_SIDE_LENGTH, spell)


func spawn_twin_piece(origin: Vector2, dir: Vector2, length: float, spell: String) -> void:
	ground_aoe_controller.spawn_cone(origin, TWIN_ANGLE, length, origin + dir * 10.0,
		AOE_LIFETIME, TWIN_COLOR, [0, 0, spell])


# ------------------------------------------------------------------ Hallowed Ray

## 52.3 (hit at cactbot 283.3)
func cast_hallowed_ray() -> void:
	cast_bar.cast("Hallowed Ray", HALLOWED_RAY_CAST)
	lockon_controller.add_marker(LockonController.STACK_MARKER, party[ray_target])


## 57.3 (cactbot 283.3): line stack from the centre through the target.
func hallowed_ray() -> void:
	ground_aoe_controller.spawn_line(Vector2.ZERO, RAY_WIDTH, RAY_LENGTH, char_pos(ray_target),
		AOE_LIFETIME, RAY_COLOR, [8, 8, "Hallowed Ray"])
	lockon_controller.remove_marker(LockonController.STACK_MARKER, party[ray_target])
	log_fails()


## 58.0: tidy up and hand over to the next P2 section.
func handoff() -> void:
	FruGlobal.ice_floor = false
	reflection.clear_glow()
	for key: String in party:
		var pc: PlayableCharacter = party[key]
		pc.set_look_direction(Vector3.ZERO)
	section_done.emit()


func _exit_tree() -> void:
	FruGlobal.ice_floor = false


# ---------------------------------------------------------------------- Helpers

func group_of(key: String) -> int:
	return 0 if key in DiamondDustPos.GROUP_1 else 1


func front_spot(key: String) -> Vector2:
	return DiamondDustPos.edge(key, reflection_dir + 180.0, DiamondDustPos.FRONT_R)


func behind_spot(key: String) -> Vector2:
	return DiamondDustPos.edge(key, reflection_dir, DiamondDustPos.BEHIND_R)


# Bots (and the player in Spectate) slide on the ice; the player slides with their own input.
func ice_slide(key: String, dest: Vector2) -> void:
	var pc: PlayableCharacter = party[key]
	if pc.is_player() and not Global.spectate_mode:
		return
	pc.move_to(dest)
	pc.slide(dest, FruGlobal.ICE_SLIDE_TIME)


# Same test as the UR gaze check: facing within 45 degrees of the source.
func looking_at(pc: PlayableCharacter, source: Vector2) -> bool:
	var pos: = Vector2(pc.global_position.x, pc.global_position.z)
	var facing: = fposmod(rad_to_deg(pc.get_model_rotation().y) + 180.0, 360.0)
	var to_source: = fposmod(rad_to_deg(pos.angle_to_point(source)) * -1.0 + 90.0, 360.0)
	var diff: = absf(fposmod(facing - to_source + 180.0, 360.0) - 180.0)
	return diff < GAZE_HALF_ANGLE


# Wave 1 = the axis ends, wave 2 = the 4 spots 45° off it, wave 3 = the perpendicular axis.
func wave_dirs(wave: int) -> Array[int]:
	match wave:
		1:
			return [axis, axis + 180]
		2:
			return [axis + 45, axis + 135, axis + 225, axis + 315]
		_:
			return [axis + 90, axis + 270]


func spawn_icicle_tell(dir: int, lifetime: float) -> void:
	ground_aoe_controller.spawn_circle(DiamondDustPos.polar(dir, DiamondDustPos.ICICLE_R),
		ICICLE_RADIUS, lifetime, ICICLE_TELL)


func fire_icicles(wave: int, check_at_end: bool = false) -> void:
	for dir: int in wave_dirs(wave):
		ground_aoe_controller.spawn_circle(DiamondDustPos.polar(dir, DiamondDustPos.ICICLE_R),
			ICICLE_RADIUS, AOE_LIFETIME, ICICLE_COLOR, [0, 0, "Icicle Impact"], check_at_end)


func spawn_star_line(centre: Vector2, line_angle: float, lifetime: float, color: Color,
		fail_conditions: Array) -> void:
	var dir: = DiamondDustPos.polar(line_angle, 1.0)
	var start: = centre - dir * STAR_LENGTH / 2.0
	ground_aoe_controller.spawn_line(start, STAR_WIDTH, STAR_LENGTH, centre + dir * STAR_LENGTH / 2.0,
		lifetime, color, fail_conditions)


func char_pos(key: String) -> Vector2:
	var pc: PlayableCharacter = party[key]
	return Vector2(pc.global_position.x, pc.global_position.z)


func move_char(key: String, pos: Vector2) -> void:
	var pc: PlayableCharacter = party[key]
	pc.move_to(pos)


# Run with `-- --p2-debug` to print the fail list (auto-spectates unless `--p2-nospectate`).
func log_fails() -> void:
	if not OS.get_cmdline_user_args().has("--p2-debug"):
		return
	await get_tree().create_timer(0.6).timeout
	var texts: Array[String] = []
	for label in fail_list.v_box_container.get_children():
		texts.append(label.text)
	print("FAILS (%d): %s" % [texts.size(), texts])

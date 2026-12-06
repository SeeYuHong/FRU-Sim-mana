# Copyright 2025 by William Craycroft
# All rights reserved.
# This file is released under "GNU General Public License 3.0".
# Please see the LICENSE file that should have been included as part of this package.

# P2 Mirror Mirror (Mana). Spec: docs/p2/mirror_mirror_spec.md
# Sequence time = cactbot time - 284.0.
#
# One blue and two red mirrors (90 apart) on the edge. Scythe Kick (donut) + House
# of Light cones on the 4 closest, copied at once by the blue mirror and ~10 s later
# by the red mirrors. Tanks/melee drag the boss opposite the blue mirror, healers/
# ranged go to the blue mirror; then melee take the boss to the nearest red mirror
# (tie: clockwise), healers/ranged to the other one. Banish III: 1 orb = pairs,
# 4 orbs = spread.

extends Node

signal section_done

enum Strat {MANA}

const BLUE: = Color(0.35, 0.6, 1.0)
const RED: = Color(1.0, 0.35, 0.4)
const KICK_COLOR: = Color(0.6, 0.85, 1.0, 0.45)
const HOUSE_COLOR: = Color(1.0, 0.95, 0.7, 0.45)
const BANISH_COLOR: = Color(0.94, 0.97, 1.0, 0.45)

const MIRROR_CAST: = 3.0
const KICK_CAST: = 7.0
const REFLECTED_CAST: = 9.7

const AOE_LIFETIME: = 0.5
const SCYTHE_INNER: = 9.5
const SCYTHE_OUTER: = 47.0
const HOUSE_ANGLE: = 30.0
const HOUSE_LENGTH: = 100.0
const SPREAD_RADIUS: = 11.0
const PAIRS_RADIUS: = 13.0
const BOSS_SPEED: = 10.0

@onready var mm_anim: AnimationPlayer = %MirrorMirrorAnim
@onready var cast_bar: CastBar = %CastBar
@onready var ground_aoe_controller: GroundAoeController = %GroundAoEController
@onready var fail_list: FailList = %FailList
@onready var shiva: Node3D = %Shiva
@onready var blue_mirror: FatebreakerPlaceholder = %BlueMirror
@onready var red_mirrors: Array = [%RedMirrorA, %RedMirrorB]

var party: Dictionary
var strat: Strat = Strat.MANA
var blue_dir: int               # blue mirror angle
var red_dirs: Array[int] = []   # [melee red mirror, ranged red mirror]
var red_sign: = 1.0             # +1: ranged red is 90 CW of the melee red
var spread: bool                # Banish III: 4 orbs = spread, 1 orb = pairs
var pair_targets: Array = []    # who the pair stacks target
var boss_tween: Tween


func start_sequence(new_party: Dictionary) -> void:
	party = new_party
	var saved_strat = FruSavedVariables.save_data["settings"].get("p2_mm_strat", 0)
	if saved_strat is not int or saved_strat >= Strat.size() or saved_strat < 0:
		GameEvents.emit_encounter_variable_saved("settings", "p2_mm_strat", 0)
		saved_strat = Strat.MANA
	strat = saved_strat
	boss().position = Vector3.ZERO
	shiva.visible = true
	roll()
	var args: = OS.get_cmdline_user_args()
	if args.has("--p2-debug") and not args.has("--p2-nospectate") and not Global.spectate_mode:
		Global.spectate_mode = true
		GameEvents.emit_spectate_mode_changed()
	mm_anim.play("mirror_mirror")


func roll() -> void:
	blue_dir = [0, 45, 90, 135, 180, 225, 270, 315].pick_random()
	var options: Array[int] = []
	for r: int in range(0, 360, 45):
		if r != blue_dir and (r + 90) % 360 != blue_dir:
			options.append(r)
	var r1: int = options.pick_random()
	var r2: = (r1 + 90) % 360
	# Melee take the boss (opposite blue) to the nearest red; tie -> clockwise.
	var boss_dir: = (blue_dir + 180) % 360
	var d1: = angle_dist(boss_dir, r1)
	var d2: = angle_dist(boss_dir, r2)
	var melee: int
	if is_equal_approx(d1, d2):
		melee = r1 if fposmod(r1 - boss_dir, 360.0) < 180.0 else r2
	else:
		melee = r1 if d1 < d2 else r2
	var ranged: = r2 if melee == r1 else r1
	red_dirs = [melee, ranged]
	red_sign = 1.0 if (melee + 90) % 360 == ranged else -1.0
	spread = randi() % 2 == 0
	pair_targets = (["t1", "t2", "h1", "h2"] if randi() % 2 == 0 else ["m1", "m2", "r1", "r2"])
	print("MM: blue %d | reds %d/%d -> melee red %d, ranged red %d | Banish %s" % [
		blue_dir, r1, r2, melee, ranged, "spread" if spread else "pairs"])


## 0.5: everyone near the centre.
func gather() -> void:
	for key: String in party:
		move_char(key, MirrorMirrorPos.polar(Global.ROLE_KEYS.find(key) * 45.0, 6.0))


## 6.0 (resolves at cactbot 293.0, cast time estimated)
func cast_mirror_mirror() -> void:
	cast_bar.cast("Mirror, Mirror", MIRROR_CAST)


## 9.0 (cactbot 293.0): the mirrors appear.
func mirrors_appear() -> void:
	place(blue_mirror, MirrorMirrorPos.mirror_pos(blue_dir), BLUE)
	for i: int in 2:
		place(red_mirrors[i], MirrorMirrorPos.mirror_pos(red_dirs[i]), RED)


## 9.5: melee drag the boss opposite the blue mirror, ranged go to the blue mirror.
func move_to_blue() -> void:
	var boss_pos: = MirrorMirrorPos.polar(blue_dir + 180.0, MirrorMirrorPos.BOSS_R)
	move_boss(boss_pos)
	for key: String in MirrorMirrorPos.MELEE:
		move_char(key, MirrorMirrorPos.boss_fan(key, boss_pos))
	for key: String in MirrorMirrorPos.RANGED:
		move_char(key, MirrorMirrorPos.mirror_fan(key, blue_dir))


## 16.1 (hit at cactbot 307.1, cast time estimated)
func cast_scythe_kick() -> void:
	cast_bar.cast("Scythe Kick", KICK_CAST)


## 23.1 (cactbot 307.1): boss + blue mirror copy resolve together.
func scythe_kick() -> void:
	kick_from(boss_v2(), "Scythe Kick")
	kick_from(MirrorMirrorPos.mirror_pos(blue_dir), "Reflected Scythe Kick (blue)")
	blue_mirror.clear_glow()


## 23.5 (hit at cactbot 317.2; 9.7 s cast)
func cast_reflected() -> void:
	cast_bar.cast("Reflected Scythe Kick", REFLECTED_CAST)


## 23.6: melee take the boss to the nearest red mirror, ranged to the other one.
func move_to_red() -> void:
	move_boss(MirrorMirrorPos.polar(red_dirs[0], MirrorMirrorPos.RED_BOSS_R))
	for key: String in MirrorMirrorPos.MELEE:
		move_char(key, MirrorMirrorPos.mirror_fan(key, red_dirs[0]))
	for key: String in MirrorMirrorPos.RANGED:
		move_char(key, MirrorMirrorPos.mirror_fan(key, red_dirs[1]))


## 33.2 (cactbot 317.2): both red mirrors copy the kick.
func reflected_kick() -> void:
	for i: int in 2:
		kick_from(MirrorMirrorPos.mirror_pos(red_dirs[i]), "Reflected Scythe Kick (red)")
		red_mirrors[i].clear_glow()


## 33.4: orbs above the boss (1 = pairs, 4 = spread); move to the Banish spots.
func show_orbs() -> void:
	shiva.play_orb_anim(4 if spread else 1)
	for key: String in party:
		move_char(key, MirrorMirrorPos.banish(key, spread, red_dirs[0], red_sign))


## 39.3 (cactbot 323.3)
func banish() -> void:
	if spread:
		for key: String in party:
			ground_aoe_controller.spawn_circle(char_pos(key), SPREAD_RADIUS, AOE_LIFETIME,
				BANISH_COLOR, [1, 1, "Banish III Divided (spread)"])
	else:
		for key: String in pair_targets:
			ground_aoe_controller.spawn_circle(char_pos(key), PAIRS_RADIUS, AOE_LIFETIME,
				BANISH_COLOR, [2, 2, "Banish III (pairs)"])
	shiva.hide_halo()


## 40.6 (cactbot 326.4, ~2 s early so Light Rampant starts on time): the boss
## teleports to the centre; mirrors vanish.
func boss_to_centre() -> void:
	if boss_tween:
		boss_tween.kill()
	boss().position = Vector3.ZERO
	blue_mirror.hide()
	for m: FatebreakerPlaceholder in red_mirrors:
		m.hide()
	for key: String in party:
		move_char(key, MirrorMirrorPos.polar(Global.ROLE_KEYS.find(key) * 45.0, 8.0))
	log_fails()


## 40.7 (= Light Rampant t 0, cactbot 324.7): hand over to the next P2 section.
func handoff() -> void:
	section_done.emit()


# ---------------------------------------------------------------------- Helpers

# Donut on `source` + House of Light cones at the 4 players closest to it.
func kick_from(source: Vector2, spell: String) -> void:
	ground_aoe_controller.spawn_donut(source, SCYTHE_INNER, SCYTHE_OUTER, AOE_LIFETIME, KICK_COLOR,
		[0, 0, spell])
	var keys: Array = party.keys()
	keys.sort_custom(func(a, b): return char_pos(a).distance_to(source) < char_pos(b).distance_to(source))
	for key: String in keys.slice(0, 4):
		ground_aoe_controller.spawn_cone(source, HOUSE_ANGLE, HOUSE_LENGTH, char_pos(key),
			AOE_LIFETIME, HOUSE_COLOR, [1, 1, "The House of Light"])


func place(mirror: FatebreakerPlaceholder, pos: Vector2, color: Color) -> void:
	mirror.position = Vector3(pos.x, 0, pos.y)
	mirror.show()
	mirror.glow(color)


func boss() -> Node3D:
	return shiva.get_parent()


func boss_v2() -> Vector2:
	return Vector2(boss().global_position.x, boss().global_position.z)


# The boss walks (pulled by the tank) to `dest`.
func move_boss(dest: Vector2) -> void:
	if boss_tween:
		boss_tween.kill()
	var target: = Vector3(dest.x, boss().position.y, dest.y)
	var time: = maxf(boss().position.distance_to(target) / BOSS_SPEED, 0.1)
	boss_tween = create_tween()
	boss_tween.tween_property(boss(), "position", target, time)


func angle_dist(a: float, b: float) -> float:
	return absf(fposmod(a - b + 180.0, 360.0) - 180.0)


func char_pos(key: String) -> Vector2:
	var pc: PlayableCharacter = party[key]
	return Vector2(pc.global_position.x, pc.global_position.z)


func move_char(key: String, pos: Vector2) -> void:
	var pc: PlayableCharacter = party[key]
	pc.move_to(pos)


# Run with `-- --p2-debug` to print the fail list (cumulative over the phase).
func log_fails() -> void:
	if not OS.get_cmdline_user_args().has("--p2-debug"):
		return
	await get_tree().create_timer(0.6).timeout
	var texts: Array[String] = []
	for label in fail_list.v_box_container.get_children():
		texts.append(label.text)
	print("FAILS (%d): %s" % [texts.size(), texts])

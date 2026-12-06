




extends Node

enum Intercards{NW, NE, SE, SW}
enum Strat{NA, MUR}


const AERO_ICON = preload("uid://dyog4h7k3ofek")
const WYRMCLAW_ICON = preload("uid://ccsxqffct15aq")
const DARK_BLIZZARD_ICON = preload("uid://drlxknw5uh8cg")
const WYRMFANG_ICON = preload("uid://cbivx02wiiumy")
const DARK_ERUPTION_ICON = preload("uid://coaqx2moxiana")
const UNHOLY_DARKNESS_ICON = preload("uid://bpo1f7kh47duk")
const DARK_WATER_ICON = preload("uid://n6aus2x35irp")
const QUIETUS_ICON = preload("uid://d2ounrwibbfkf")
const RETURN_ICON = preload("uid://dp5x6pf45ahah")
const RETURN_ICON_2 = preload("uid://bd2p04c05wc6x")
const STUN_ICON = preload("uid://ct2htn8kif2p6")
const MAGIC_VULN_ICON = preload("uid://pjetpadrwjjn")
const REWIND_MARKER = preload("uid://bbt3gcdnjyro5")
const CLEANSE_PUDDLE = preload("uid://cguyb2vl7cn35")


const AERO_RADIUS: = 27.2
const AERO_LIFETIME: = 0.2
const AERO_COLOR: = Color(0.612, 0.882, 0.776, 0.903)
const AERO_KNOCKBACK_DISTANCE: = 69.0
const AERO_KNOCKBACK_TIME: = 1.0
const FIRE_COLOR: = Color(0.564706, 0.933333, 0.564706, 0.3)
const UD_RADIUS: = 9.0
const UD_LIFETIME: = 0.3
const UD_COLOR: = Color.REBECCA_PURPLE
const HG_RADIUS: = 28.93
const HG_TELE_LIFETIME: = 1.3
const HG_TELE_COLOR: = Color(0.768, 0.579, 0.165, 0.4)
const HG_HIT_LIFETIME: = 0.2
const HG_HIT_COLOR: = Color(0.522, 0.217, 0.627, 0.297)
const ICE_RADIUS_INNER: = 7.0
const ICE_RADIUS_OUTTER: = 27.2
const ICE_LIFETIME: = 0.3
const ICE_COLOR: = Color.SKY_BLUE
const WATER_RADIUS: = 9.0
const WATER_LIFETIME: = 0.3
const WATER_COLOR: = Color(0.376, 0.667, 0.918, 0.86)
const ERUPTION_RADIUS: = 15.0
const ERUPTION_LIFETIME: = 0.3
const ERUPTION_COLOR: = Color(0.545098, 0, 0, 0.3)
const DRAGON_RADIUS: = 27.2
const DRAGON_LIFETIME: = 0.3
const DRAGON_COLOR: = Color(0.886, 0.871, 0.287, 0.5)
const WINGS_KNOCKBACK_TIME: = 1.0
const WINGS_KNOCKBACK_DISTANCE: = 47.0
const JUMP_DURATION: = 0.5
const JUMP_RADIUS: = 16.0
const JUMP_LIFETIME: = 0.3
const JUMP_COLOR: = Color.REBECCA_PURPLE
const STUN_DURATION: = 9.0
const REWIND_SLIDE_TIME: = 0.5
const WINGS_SLIDE_TIME: = 0.7
const MAGIC_VULN_DURATION: = 6.0
const REWIND_2_DURATION: = 7.0
const AKH_MORN_RADIUS: = 12.0
const AKH_MORN_LIFETIME: = 0.3
const AKH_MORN_LIGHT_COLOR: = Color.GOLD
const AKH_MORN_DARK_COLOR: = Color.DARK_VIOLET

const NA_WE_PRIO: = ["h2", "h1", "t2", "t1", "m1", "m2", "r1", "r2"]
const MUR_WE_PRIO: = ["h1", "r1", "m1", "t1", "t2", "m2", "r2", "h2"]
const DEBUFF_ASSIGNMENTS: = {
	"r_aero_sw": {AERO_ICON: 14, WYRMCLAW_ICON: 40, RETURN_ICON: 33}, 
	"r_aero_se": {AERO_ICON: 14, WYRMCLAW_ICON: 40, RETURN_ICON: 33}, 
	"r_ice_w": {DARK_BLIZZARD_ICON: 14, WYRMCLAW_ICON: 17, RETURN_ICON: 33}, 
	"r_ice_e": {DARK_BLIZZARD_ICON: 14, WYRMCLAW_ICON: 17, RETURN_ICON: 33}, 
	"b_erupt": {DARK_ERUPTION_ICON: 14, WYRMFANG_ICON: 40, RETURN_ICON: 33}, 
	"b_ice": {DARK_BLIZZARD_ICON: 14, WYRMFANG_ICON: 40, RETURN_ICON: 33}, 
	"b_ud": {UNHOLY_DARKNESS_ICON: 17, WYRMFANG_ICON: 40, RETURN_ICON: 33}, 
	"b_water": {DARK_WATER_ICON: 12, WYRMFANG_ICON: 40, RETURN_ICON: 33}
}
const QUIETUS_DURATION: = 31

const ASSIGNMENT_INDEX: = ["r_aero_sw", "r_ice_w", "b_erupt", 
	"b_ice", "b_ud", "b_water", "r_aero_se", "r_ice_e"]
const USURPER_POS: = {
	"e": Vector3(0, 0, 48.0), "e_rota": 180.0, 
	"w": Vector3(0, 0, -48.0), "w_rota": 0.0, 
	"n": Vector3(48.0, 0, 0), "n_rota": -90.0, 
	"s": Vector3(-48.0, 0, 0), "s_rota": 90.0, 
	"mid": Vector3(0, 0, 0), "mid_rota": -90.0, 
	"final": Vector3(0, 0, -6), "final_rota": -135.0
}
const ORACLE_POS: = {
	"s": Vector3(-9.86, 0, 0), "s_rota": -90.0, 
	"final": Vector3(0, 0, 6), "final_rota": -45.0
}

@onready var crystal_time_anim: AnimationPlayer = %CrystalTimeAnim
@onready var cast_bar: CastBar = %CastBar
@onready var clone_cast_bar: CloneCastBar = %CloneCastBar
@onready var ground_aoe_controller: GroundAoeController = %GroundAoEController
@onready var lockon_controller: LockonController = %LockonController
@onready var oracle: Oracle = %Oracle
@onready var usurper: Usurper = %Usurper
@onready var hitbox_ring: Node3D = %HitboxRing
@onready var ground_markers: Node3D = %GroundMarkers
@onready var fail_list: FailList = %FailList
@onready var dragon_e: CrystalizedDragon = %DragonE
@onready var dragon_w: CrystalizedDragon = %DragonW
@onready var exaline_ew: Exaline = %ExalineEW
@onready var exaline_ns: Exaline = %ExalineNS
@onready var line_scanner: LineScanner = %LineScanner
@onready var hide_bots_button: CheckButton = %HideBotsCheckButton
@onready var hourglasses: = {
	"n": %HourglassN, "nw": %HourglassNW, "ne": %HourglassNE, 
	"s": %HourglassS, "sw": %HourglassSW, "se": %HourglassSE, 
}

var party: Dictionary
var party_ct: = {
	"r_aero_sw": "", "r_aero_se": "", 
	"r_ice_w": "", "r_ice_e": "", 
	"b_erupt": "", "b_ice": "", "b_ud": "", "b_water": ""
	}
var soak_pos_dictionaries = [
	CTPos.POST_SOAK_TARGET_NW, CTPos.POST_SOAK_TARGET_NE, 
	CTPos.POST_SOAK_TARGET_SW, CTPos.POST_SOAK_TARGET_SE]
var arena_rotation: = [deg_to_rad(270.0), deg_to_rad(0.0), deg_to_rad(90.0), deg_to_rad(180.0)]
var quietus_keys: = []
var nw_tether: bool
var rewind_positions: Dictionary
var rewind_ground_markers: = []
var kb_targets: Dictionary
var jump_target: String
var exaline_spawns: Intercards
var east_exa: bool
var north_exa: bool
var active_tethers: = []
var scan_count: = 0
var ew_kb_targets: = []
var ns_kb_targets: = []
var puddles_positions: Dictionary
var strat: Strat
var aero_plant: bool

func start_sequence(new_party: Dictionary) -> void :
	assert (new_party != null, "Error. Where the party at?")
	ground_aoe_controller.preload_aoe(["line", "circle", "donut"])


	strat = FruSavedVariables.save_data["settings"]["p4_ct_strat"]
	if strat is not int or strat >= Strat.size() or strat < 0:

		GameEvents.emit_encounter_variable_saved("settings", "p4_ct_strat", 0)
		strat = Strat.NA

	aero_plant = FruSavedVariables.save_data["settings"]["p4_ct_aero_plant"]

	instantiate_party(new_party)
	on_toggle_bots_visible()

	dragon_e.collided_with_body.connect(on_dragon_collision)
	dragon_w.collided_with_body.connect(on_dragon_collision)
	line_scanner.scan_finished.connect(on_scan_finished)
	hide_bots_button.toggle_bots_visible.connect(on_toggle_bots_visible)

	crystal_time_anim.play("crystal_time")






func hands_in_cast() -> void :
	usurper.play_hands_in_cast()




func start_ct_cast() -> void :
	cast_bar.cast("Crystallize Time", 4.5)




func ct_cast_animation() -> void :
	usurper.play_hands_in_finish()
	oracle.play_ct_cast()





func assign_debuffs() -> void :

	for key in DEBUFF_ASSIGNMENTS:
		for debuff_icon in DEBUFF_ASSIGNMENTS[key]:
			if debuff_icon == WYRMCLAW_ICON or debuff_icon == WYRMFANG_ICON:
				get_char(key).add_debuff(debuff_icon, DEBUFF_ASSIGNMENTS[key][debuff_icon]).connect(on_wyrm_debuff_timeout)
			else:
				get_char(key).add_debuff(debuff_icon, DEBUFF_ASSIGNMENTS[key][debuff_icon])

	for i: int in quietus_keys.size():
		get_char(quietus_keys[i]).add_debuff(QUIETUS_ICON, QUIETUS_DURATION)

	for key in hourglasses:
		hourglasses[key].show_hourglass()





func show_tethers() -> void :
	clone_cast_bar.cast_clone("Speed", 5.3, 1)
	hourglasses["n"].show_yellow_tether()
	hourglasses["s"].show_yellow_tether()
	if nw_tether:
		hourglasses["nw"].show_purple_tether()
		hourglasses["se"].show_purple_tether()
	else:
		hourglasses["ne"].show_purple_tether()
		hourglasses["sw"].show_purple_tether()

	dragon_e.play_fade_in()
	dragon_w.play_fade_in()

	usurper.play_fade_out()
	hitbox_ring.visible = false



func move_pre_hg():
	if nw_tether:
		if aero_plant:
			move_party_ct(CTPos.PRE_HG_1_NW_AEROS_PLANT)
		else:
			move_party_ct(CTPos.PRE_HG_1_NW)
	else:
		if aero_plant:
			move_party_ct(CTPos.PRE_HG_1_NE_AEROS_PLANT)
		else:
			move_party_ct(CTPos.PRE_HG_1_NE)



func move_dragons():
	dragon_e.start_circle("e")
	dragon_w.start_circle("w")





func hg_1_telegraph():
	active_tethers = ["n", "s"]
	for tether_key in active_tethers:
		ground_aoe_controller.spawn_circle(v2(hourglasses[tether_key].global_position), 
		HG_RADIUS, HG_TELE_LIFETIME, HG_TELE_COLOR)

	for key in hourglasses:
		hourglasses[key].hide_tether()




func hg_1_hit():
	for tether_key in active_tethers:
		ground_aoe_controller.spawn_circle(v2(hourglasses[tether_key].global_position), 
			HG_RADIUS, HG_HIT_LIFETIME, HG_HIT_COLOR, [0, 0, "Maelstrom (Hourglass AoE)"])



func move_pre_aero():
	if aero_plant:

		var aero_target: Vector2
		var positions: = {}

		if nw_tether:
			positions["r_aero_sw"] = CTPos.AERO_SOURCE * CTPos.SW
			aero_target = v2(get_char("r_aero_se").global_position) + CTPos.AERO_TARGET_OFFSET * CTPos.SE
		else:
			positions["r_aero_se"] = CTPos.AERO_SOURCE * CTPos.SE
			aero_target = v2(get_char("r_aero_sw").global_position) + CTPos.AERO_TARGET_OFFSET * CTPos.SW
		positions["b_ice"] = aero_target + CTPos.RS1
		positions["b_ud"] = aero_target + CTPos.RS2
		positions["b_water"] = aero_target + CTPos.RS3
		move_party_ct(positions)
	else:
		if nw_tether:
			move_party_ct(CTPos.POST_HG_1_NW)
		else:
			move_party_ct(CTPos.POST_HG_1_NE)



func water_hit():
	var water_target: PlayableCharacter = get_char("b_water")
	ground_aoe_controller.spawn_circle(v2(water_target.global_position), WATER_RADIUS, 
		WATER_LIFETIME, WATER_COLOR, [4, 4, "Dark Water III"])






func fireworks():

	var aero_1_circle: CircleAoe = ground_aoe_controller.spawn_circle(v2(get_char("r_aero_sw").global_position), 
		AERO_RADIUS, AERO_LIFETIME, AERO_COLOR)
	var aero_2_circle: CircleAoe = ground_aoe_controller.spawn_circle(v2(get_char("r_aero_se").global_position), 
		AERO_RADIUS, AERO_LIFETIME, AERO_COLOR)
	aero_1_circle.collisions_checked.connect(on_aero_1_collisions)
	aero_2_circle.collisions_checked.connect(on_aero_2_collisions)

	ground_aoe_controller.spawn_donut(v2(get_char("r_ice_w").global_position), 
		ICE_RADIUS_INNER, ICE_RADIUS_OUTTER, ICE_LIFETIME, ICE_COLOR, [0, 0, "Dark Blizzard III"])
	ground_aoe_controller.spawn_donut(v2(get_char("r_ice_e").global_position), 
		ICE_RADIUS_INNER, ICE_RADIUS_OUTTER, ICE_LIFETIME, ICE_COLOR, [0, 0, "Dark Blizzard III"])
	ground_aoe_controller.spawn_donut(v2(get_char("b_ice").global_position), 
		ICE_RADIUS_INNER, ICE_RADIUS_OUTTER, ICE_LIFETIME, ICE_COLOR, [0, 0, "Dark Blizzard III"])

	ground_aoe_controller.spawn_circle(v2(get_char("b_erupt").global_position), ERUPTION_RADIUS, 
		ERUPTION_LIFETIME, ERUPTION_COLOR, [1, 1, "Dark Eruption", [get_char("b_erupt")]])

func on_aero_1_collisions(bodies: Array):
	for body in bodies:
		if body == get_char("r_aero_sw"):
			continue
		kb_targets[body] = (v2(get_char("r_aero_sw").global_position))

func on_aero_2_collisions(bodies: Array):
	for body in bodies:
		if body == get_char("r_aero_se"):
			continue
		kb_targets[body] = (v2(get_char("r_aero_se").global_position))



func move_puddle_dodge():
	move_party_ct(CTPos.PUDDLE_DODGE)





func aero_knockback():
	for pc: PlayableCharacter in kb_targets:
		pc.knockback(AERO_KNOCKBACK_DISTANCE, kb_targets[pc], AERO_KNOCKBACK_TIME)



func hg_2_tele():

	active_tethers = ["ne", "sw"] if nw_tether else ["nw", "se"]
	for tether_key in active_tethers:
		ground_aoe_controller.spawn_circle(v2(hourglasses[tether_key].global_position), 
		HG_RADIUS, HG_TELE_LIFETIME, HG_TELE_COLOR)



func move_post_aero():
	if nw_tether:
		move_party_ct(CTPos.POST_KB_NW)
	else:
		move_party_ct(CTPos.POST_KB_NE)











func hg_2_hit():
	for tether_key in active_tethers:
		ground_aoe_controller.spawn_circle(v2(hourglasses[tether_key].global_position), 
			HG_RADIUS, HG_HIT_LIFETIME, HG_HIT_COLOR, [0, 0, "Maelstrom (Hourglass AoE)"])



func move_post_hg_2():
	if nw_tether:
		move_party_ct(CTPos.POST_HG_2_NW)
	else:
		move_party_ct(CTPos.POST_HG_2_NE)




func ud_hit():
	ground_aoe_controller.spawn_circle(v2(get_char("b_ud").global_position), 
		UD_RADIUS, UD_LIFETIME, UD_COLOR, [5, 8, "Unholy Darkness (Group Stack)"])

	move_usurper_ew()


func move_usurper_ew():
	if east_exa:
		usurper.global_position = USURPER_POS["e"]
		usurper.rotation.y = deg_to_rad(USURPER_POS["e_rota"])
	else:
		usurper.global_position = USURPER_POS["w"]
		usurper.rotation.y = deg_to_rad(USURPER_POS["w_rota"])
	usurper.play_fade_in()




func ew_exa_spawn():
	if east_exa:
		exaline_ew.play_exaline("e")
	else:
		exaline_ew.play_exaline("w")




func move_post_ud():
	if east_exa:
		move_party_ct(CTPos.POST_UD_E)
	else:
		move_party_ct(CTPos.POST_UD_W)



func move_post_aero_soak():
	if east_exa:
		move_party_ct(CTPos.POST_EARLY_SOAK_E)
	else:
		move_party_ct(CTPos.POST_EARLY_SOAK_W)




func hg_3_telegraph():
	active_tethers = ["nw", "se"] if nw_tether else ["ne", "sw"]
	for tether_key in active_tethers:
		ground_aoe_controller.spawn_circle(v2(hourglasses[tether_key].global_position), 
		HG_RADIUS, HG_TELE_LIFETIME, HG_TELE_COLOR)




func hg_3_hit():
	for tether_key in active_tethers:
		ground_aoe_controller.spawn_circle(v2(hourglasses[tether_key].global_position), 
			HG_RADIUS, HG_HIT_LIFETIME, HG_HIT_COLOR, [0, 0, "Maelstrom (Hourglass AoE)"])




func move_post_hg_3():
	if east_exa:
		move_party_ct_and_soak(CTPos.POST_HG_3_E)
	else:
		move_party_ct_and_soak(CTPos.POST_HG_3_W)




func move_post_exa_2():
	if east_exa:
		move_party_ct_and_soak(CTPos.POST_EXA_2_E)
	else:
		move_party_ct_and_soak(CTPos.POST_EXA_2_W)



func hide_usurper():
	usurper.play_fade_out()




func move_usurper_ns():
	if north_exa:
		usurper.global_position = USURPER_POS["n"]
		usurper.rotation.y = deg_to_rad(USURPER_POS["n_rota"])
	else:
		usurper.global_position = USURPER_POS["s"]
		usurper.rotation.y = deg_to_rad(USURPER_POS["s_rota"])
	usurper.play_fade_in()




func ns_exa_spawn():
	if north_exa:
		exaline_ns.play_exaline("n")
	else:
		exaline_ns.play_exaline("s")




func move_post_exa_3():
	move_party_ct_and_soak(CTPos.POST_EXA_3_REF[exaline_spawns])




func move_post_exa_4():
	move_party_ct(CTPos.POST_EXA_4_REF[exaline_spawns])




func move_rewind():
	move_party(party, CTPos.REWIND_REF[exaline_spawns])





func snapshot_rewinds():
	for key in party_ct:
		var pos: Vector3 = get_char(key).global_position
		rewind_positions[key] = v2(pos)

		var new_marker = REWIND_MARKER.instantiate()
		ground_markers.add_child(new_marker)
		new_marker.set_key(key)
		new_marker.global_position = pos
		rewind_ground_markers.append(new_marker)

		get_char(key).add_debuff(RETURN_ICON_2, REWIND_2_DURATION)

	oracle.global_position = ORACLE_POS["s"]
	oracle.rotation.y = deg_to_rad(ORACLE_POS["s_rota"])
	oracle.play_show()






func clone_cast_spirit():
	clone_cast_bar.cast_clone("Spirit Taker", 2.7, 1)


	if east_exa:
		line_scanner.scan_line(v2(USURPER_POS["e"]), v2(USURPER_POS["w"]), 1.5)
	else:
		line_scanner.scan_line(v2(USURPER_POS["w"]), v2(USURPER_POS["e"]), 1.5)




func move_jump_spread():
	if exaline_spawns == Intercards.NW:
		for key: String in CTPos.JUMP_SPREAD_NW:
			party[key].move_to(CTPos.JUMP_SPREAD_NW[key])
	else:
		for key: String in CTPos.JUMP_SPREAD_NE:
			party[key].move_to(CTPos.JUMP_SPREAD_NE[key].rotated(arena_rotation[exaline_spawns]))








func tele_usurper_mid():
	usurper.global_position = USURPER_POS["mid"]
	usurper.rotation.y = deg_to_rad(USURPER_POS["mid_rota"])
	usurper.play_fade_in()



func scan_rewind_ns():

	if north_exa:
		line_scanner.scan_line(v2(USURPER_POS["n"]), v2(USURPER_POS["s"]), 1.5)
	else:
		line_scanner.scan_line(v2(USURPER_POS["s"]), v2(USURPER_POS["n"]), 1.5)

func on_scan_finished(areas: Array):
	if areas.size() < 4:
		print("Error: Not enough targets found in kb scan (Probably got knocked out of arena).")
		return

	if scan_count == 0:

		for i in 4:
			ew_kb_targets.append(areas[i].get_parent().get_key())
		scan_count = 1

	else:

		for i in 4:
			ns_kb_targets.append(areas[i].get_parent().get_key())




func wings_out_anim():
	usurper.play_wings_out_cast()




func clone_cast_wings():
	clone_cast_bar.cast_clone("Hallowed Wings", 5.0, 1)

	for marker in rewind_ground_markers:
		marker.visible = false




func usurper_jump():
	var target_pos: Vector3 = party[jump_target].global_position
	oracle.look_at(target_pos)
	oracle.rotation.y += deg_to_rad(180.0)
	var tween: Tween = get_tree().create_tween()
	tween.tween_property(oracle, "global_position", 
		Vector3(target_pos.x, 0, target_pos.z), JUMP_DURATION)\
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	oracle.play_flip_special()




func jump_hit():
	var pc: PlayableCharacter = party[jump_target]
	ground_aoe_controller.spawn_circle(v2(pc.global_position), JUMP_RADIUS, 
		JUMP_LIFETIME, JUMP_COLOR, [1, 1, "Spirit Taker (Oracle Jump)", [pc]])





func stun_players():
	for key in party_ct:
		var pc: PlayableCharacter = get_char(key)
		if pc.is_player():
			pc.freeze_player()
		pc.add_debuff(STUN_ICON, STUN_DURATION)







func slide_to_rewind():
	for key in party_ct:
		get_char(key).slide(rewind_positions[key], REWIND_SLIDE_TIME)

	move_usurper_ew()




func play_usurper_short():
	usurper.play_short_cast()




func knockback_1_hit():
	var kb_vector = Vector2(0.0, - WINGS_KNOCKBACK_DISTANCE) if east_exa else Vector2(0.0, WINGS_KNOCKBACK_DISTANCE)
	ct_knockback(kb_vector)

	if ew_kb_targets.size() < 4:
		print("Error: Not enough targets found in kb scan (Probably got knocked out of arena).")
		return
	var nearest = ew_kb_targets[0]
	if party_ct[nearest] != "t1" and party_ct[nearest] != "t2":
		fail_list.add_fail(str(get_char(nearest).get_name(), " was closest to Hallowed Wings (non-tank)"))

	for key in ew_kb_targets:
		get_char(key).add_debuff(MAGIC_VULN_ICON, MAGIC_VULN_DURATION)














func knockback_2_hit():
	var kb_vector = Vector2( - WINGS_KNOCKBACK_DISTANCE, 0.0) if north_exa else Vector2(WINGS_KNOCKBACK_DISTANCE, 0.0)
	ct_knockback(kb_vector)

	if ns_kb_targets.size() < 4:
		print("Error: Not enough targets found in kb scan (Probably got knocked out of arena).")
		return
	var nearest = ns_kb_targets[0]
	if party_ct[nearest] != "t1" and party_ct[nearest] != "t2":
		fail_list.add_fail(str(get_char(nearest).get_name(), " was closest to Hallowed Wings (non-tank)"))

	for key in ns_kb_targets:
		var pc: PlayableCharacter = get_char(key)
		if pc.has_debuff("magic_vuln"):
			fail_list.add_fail(str(pc.get_name(), " failed Hallowed Wings (2 stacks of Magic Vuln)"))
		else:
			pc.add_debuff(MAGIC_VULN_ICON, MAGIC_VULN_DURATION)


func ct_knockback(kb_vector: Vector2):
	for key in party_ct:
		var pc: PlayableCharacter = get_char(key)
		pc.kb_slide(v2(pc.global_position) + kb_vector, WINGS_SLIDE_TIME)



func unfreeze_player():
	get_tree().get_first_node_in_group("player").unfreeze_player()




func move_akh_morn():
	var am_strat = FruSavedVariables.save_data["settings"]["p4_ct_am_strat"]
	if am_strat == 0:
		move_party(party, CTPos.AKH_MORN)
	elif am_strat == 1:
		move_party(party, CTPos.AKH_MORN_7_1_T1)
	elif am_strat == 2:
		move_party(party, CTPos.AKH_MORN_7_1_T2)




func hide_bosses():
	hide_usurper()
	oracle.play_hide()
	for key in hourglasses:
		hourglasses[key].hide_hourglass()



func move_bosses_final():
	usurper.global_position = USURPER_POS["final"]
	usurper.rotation.y = deg_to_rad(USURPER_POS["final_rota"])
	usurper.play_fade_in()
	oracle.global_position = ORACLE_POS["final"]
	oracle.rotation.y = deg_to_rad(ORACLE_POS["final_rota"])
	oracle.play_show()



func cast_akh_morn():
	cast_bar.cast("Akh Morn", 3.5)




func akh_morn_hit():
	ground_aoe_controller.spawn_circle(v2(party["t1"].global_position), 
		AKH_MORN_RADIUS, AKH_MORN_LIFETIME, AKH_MORN_LIGHT_COLOR, [1, 7, "Akh Morn"])
	ground_aoe_controller.spawn_circle(v2(party["t2"].global_position), 
		AKH_MORN_RADIUS, AKH_MORN_LIFETIME, AKH_MORN_DARK_COLOR, [1, 7, "Akh Morn"])







func on_dragon_collision(pos: Vector3, body: PlayableCharacter) -> void :

	ground_aoe_controller.spawn_circle(v2(pos), DRAGON_RADIUS, DRAGON_LIFETIME, DRAGON_COLOR, [1, 1, "Dragon Soak", [body]])

	body.remove_debuff("wyrmclaw")

	var new_puddle: CleansePuddle = CLEANSE_PUDDLE.instantiate()
	ground_markers.add_child(new_puddle)
	new_puddle.global_position = pos
	new_puddle.on_puddle_collision.connect(on_puddle_collision)

	puddles_positions[get_ct_key(body)] = v2(pos)



func get_ct_key(body: PlayableCharacter) -> String:
	return party_ct.find_key(body.get_role())


func on_puddle_collision(body: PlayableCharacter) -> void :
	body.remove_debuff("wyrmfang")


	var ct_key = get_ct_key(body)
	if CTPos.POST_SOAK_TARGET_REF[exaline_spawns].has(ct_key):
		get_char(ct_key).move_to(CTPos.POST_SOAK_TARGET_REF[exaline_spawns][ct_key])


func on_wyrm_debuff_timeout(player_key: String) -> void :
	fail_list.add_fail(str(party[player_key].get_name(), " failed to cleanse their debuff."))





func instantiate_party(new_party: Dictionary) -> void :

	party = new_party

	na_mur_party_setup()

	nw_tether = randi() % 2 == 0

	var pool_party: = party_ct.keys()
	for i in 3:
		quietus_keys.append(pool_party.pop_at(randi_range(0, pool_party.size() - 1)))

	if FruGlobal.p4_ct_force_spirit:
		jump_target = get_tree().get_first_node_in_group("player").get_role()
	else:
		jump_target = NA_WE_PRIO.pick_random()

	exaline_spawns = randi_range(0, 3) as Intercards
	east_exa = (exaline_spawns == Intercards.NE or exaline_spawns == Intercards.SE)
	north_exa = (exaline_spawns == Intercards.NE or exaline_spawns == Intercards.NW)


func na_mur_party_setup() -> void :
	var we_prio
	if strat == Strat.NA:
		we_prio = NA_WE_PRIO
	elif strat == Strat.MUR:
		we_prio = MUR_WE_PRIO


	var shuffle_list: = party.keys()
	shuffle_list.shuffle()


	if FruGlobal.p4_ct_selected_debuff != 0:
		var player_role_key = get_tree().get_first_node_in_group("player").get_role()

		shuffle_list.erase(player_role_key)

		shuffle_list.insert(FruGlobal.p4_ct_selected_debuff - 1, player_role_key)


	if we_prio.find(shuffle_list[0]) > we_prio.find(shuffle_list[6]):
		var temp = shuffle_list[0]
		shuffle_list[0] = shuffle_list[6]
		shuffle_list[6] = temp

	if we_prio.find(shuffle_list[1]) > we_prio.find(shuffle_list[7]):
		var temp = shuffle_list[1]
		shuffle_list[1] = shuffle_list[7]
		shuffle_list[7] = temp

	for i in ASSIGNMENT_INDEX.size():
		party_ct[ASSIGNMENT_INDEX[i]] = shuffle_list[i]



func get_char(ct_key) -> PlayableCharacter:
	return party[party_ct[ct_key]]



func move_party(party_dict: Dictionary, pos: Dictionary) -> void :
	for key: String in pos:
		var pc: PlayableCharacter = party_dict[key]
		if pc.is_player() and !Global.spectate_mode:
			continue
		pc.move_to(pos[key])



func move_party_ct(pos: Dictionary) -> void :
	for key: String in pos:
		var pc: PlayableCharacter = get_char(key)


		pc.move_to(pos[key])



func move_party_ct_and_soak(pos: Dictionary) -> void :
	for key: String in pos:
		var pc: PlayableCharacter = get_char(key)
		if pc.is_player() and !Global.spectate_mode:
			continue

		if pos[key] is String:
			if puddles_positions.has(pos[key]):
				pc.move_to(puddles_positions[pos[key]])
			else:
				push_warning("Cannot find %s puddle to soak." % pos[key])
		else:
			pc.move_to(pos[key])



func _on_area_3d_area_entered(area: Area3D) -> void :
	if area is CircleAoe or area is DonutAoe:
		if area.spell_name == "" or area.spell_name == "Maelstrom (Hourglass AoE)":
			return
		fail_list.add_fail("Fragment of Fate was hit by %s." % area.spell_name)


func on_toggle_bots_visible() -> void :
	var bots_visible = !FruGlobal.p4_ct_hide_bots
	for key in party:
		var pc: PlayableCharacter = party[key]
		if pc.is_player():
			continue
		pc.visible = bots_visible


func v2(vec3: Vector3) -> Vector2:
	return Vector2(vec3.x, vec3.z)


func v3(vec2: Vector2) -> Vector3:
	return Vector3(vec2.x, 0, vec2.y)

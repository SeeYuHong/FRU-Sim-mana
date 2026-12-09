




extends Node

# Emitted by handoff() when Light Rampant runs inside the P2 chain (p2_main).
signal section_done

enum Strat{NA, EU, ELE, MANA}

# >= 0: ignore the saved strat (the P2 chain forces Mana).
@export var force_strat: = -1


const CHAINS_LOCKED = preload("uid://fqlyot7lxk76")
const CHAINS = preload("uid://j32rkij33yfn")
const LIGHTSTEEPED = preload("uid://dfl1fkdqwyuum")
const WEIGHT_OF_LIGHT = preload("uid://5g0r1wriog66")

const CHAINS_MAX_DIST: = 100.0
const CHAINS_MIN_DIST: = 65.0
const CHAINS_WIDTH: = 0.15
const LR_SOLO_TOWER_DURATION: = 8.0
const LIGHTSTEEPED_DURATION: = 36.0

const PUDDLE_COUNT: = 6
const PUDDLE_DROP_DELAY: = 1.6
const PUDDLE_DURATION: = 10.0
const PUDDLE_RADIUS: = 14.5
const PUDDLE_COLOR: = Color(1, 1, 0, 0.165)
const PUDDLE_TARGET_FAIL_COUNT: = 2

const ORB_AOE_RADIUS: = 10
const ORB_AOE_LIFETIME: = 0.5
const ORB_AOE_COLOR: = Color.ORANGE_RED

const LARGE_ORB_RADIUS: = 25.5
const LARGE_ORB_DURATION: = 0.1
const LARGE_ORB_COLOR: = Color(1, 0.643, 0.227, 0.13)

const SPREAD_AOE_RADIUS: = 11
const SPREAD_AOE_LIFETIME: = 0.3
const SPREAD_AOE_COLOR: = Color.ALICE_BLUE

const PAIRS_AOE_RADIUS: = 13
const PAIRS_AOE_LIFETIME: = 0.3
const PAIRS_AOE_COLOR: = Color.ALICE_BLUE

const PROTEAN_ANGLE: = 90
const PROTEAN_LENGTH: = 150
const PROTEAN_LIFETIME: = 0.3
const PROTEAN_COLOR: = Color(0.8, 0.647059, 0, 0.12)

@onready var light_ramp_anim: AnimationPlayer = %LightRampAnim
@onready var cast_bar: CastBar = %CastBar
@onready var ground_aoe_controller: GroundAoeController = %GroundAoEController
@onready var lockon_controller: LockonController = %LockonController
@onready var lr_chains_controller: LRChainsController = %LRChainsController
@onready var puddle_controller: PuddleController = %PuddleController
@onready var fail_list: FailList = %FailList
@onready var n_orb_list: = [ %LargeOrb1, %LargeOrb3, %LargeOrb5]
@onready var s_orb_list: = [ %LargeOrb2, %LargeOrb4, %LargeOrb6]
@onready var shiva: Node3D = %Shiva


var party: Dictionary
var lr_party: Dictionary
var support_keys: = ["t2", "t1", "h2", "h1"]
var dps_keys: = ["r1", "r2", "m1", "m2"]
var lr_north_lineup: = ["t2", "t1", "h2", "h1"]
var lr_south_lineup: = ["r1", "r2", "m1", "m2"]
var lr_south_lineup_ele: = ["m1", "m2", "r1", "r2"]
var orb_keys: = []
var spread_keys: = []
var na_we_spread_prio: = [4, 3, 5, 2, 6, 1, 7, 0]
var eu_ns_spread_prio: = [3, 2, 1, 0, 4, 5, 6, 7]
var ele_we_spread_prio: = [6, 3, 7, 2, 4, 1, 5, 0]

var lightsteeped_keys: = ["t2", "t1", "h2", "h1", "r1", "r2", "m1", "m2"]
var solo_tower_positions: = [Vector2(19, -32.8), Vector2(37.7, 0), Vector2(19, 32.8), 
	Vector2(-19, -32.8), Vector2(-37.7, 0), Vector2(-19, 32.8)]
var puddles: = []
var solo_towers: = []
var middle_tower: LRTower
var n_orb_pattern: bool
var halo_spread_pattern: bool
var strat: Strat


func start_sequence(new_party: Dictionary) -> void :
	assert (new_party != null, "Error. Where the party at?")
	ground_aoe_controller.preload_aoe(["lr_tower", "circle", "cone"])
	lockon_controller.pre_load([10, 11])
	lr_chains_controller.preload_resources()
	strat = FruSavedVariables.save_data["settings"]["p2_lr_strat"]
	if strat is not int or strat >= Strat.size() or strat < 0:
		push_warning("Invalid strat selected. Defaulting to NA.")
		GameEvents.emit_encounter_variable_saved("settings", "p2_lr_strat", 0)
		strat = Strat.NA
	if force_strat >= 0:
		strat = force_strat as Strat
	instantiate_party(new_party)
	light_ramp_anim.play("light_ramp")







func cast_lr() -> void :
	cast_bar.cast("Light Rampant", 5.0)

	shiva.play_hand_down_cast()


func move_pre_pos() -> void :
	if strat in [Strat.ELE, Strat.MANA]:
		move_party(party, LRPosNA.pre_pos_44_ele)
	else:
		move_party(party, LRPosNA.pre_pos_44)



func finish_shiva_cast() -> void :
	shiva.finish_cast_animation()





func assing_debuffs() -> void :

	party[lr_party[orb_keys[0]]].add_debuff(WEIGHT_OF_LIGHT, 16)
	party[lr_party[orb_keys[1]]].add_debuff(WEIGHT_OF_LIGHT, 16)
	lockon_controller.add_marker(10, party[lr_party[orb_keys[0]]])
	lockon_controller.add_marker(10, party[lr_party[orb_keys[1]]])

	for key in lr_north_lineup:
		party[key].add_debuff(CHAINS, 10)
	for key in lr_south_lineup:
		party[key].add_debuff(CHAINS, 10)

	lockon_controller.add_marker(11, party[spread_keys[0]])
	lockon_controller.add_marker(11, party[spread_keys[1]])
	party[spread_keys[0]].add_debuff(LIGHTSTEEPED, 36, true, "lightsteeped")
	party[spread_keys[1]].add_debuff(LIGHTSTEEPED, 36, true, "lightsteeped")

	for key in 4:
		party[lightsteeped_keys[key]].add_debuff(LIGHTSTEEPED, 36, true, "lightsteeped")

	spawn_chains()



func move_puddles_tower_lineup() -> void :
	if strat in [Strat.NA, Strat.ELE]:
		party[lr_party["n_puddle"]].move_to(LRPosNA.tower_lineup["n_puddle"])
		party[lr_party["s_puddle"]].move_to(LRPosNA.tower_lineup["s_puddle"])
	elif strat == Strat.ELE:
		party[lr_party["n_puddle"]].move_to(LRPosEU.tower_lineup["n_puddle"])
		party[lr_party["s_puddle"]].move_to(LRPosEU.tower_lineup["s_puddle"])
	elif strat == Strat.MANA:
		party[lr_party["n_puddle"]].move_to(LRPosJP.tower_lineup["n_puddle"])
		party[lr_party["s_puddle"]].move_to(LRPosJP.tower_lineup["s_puddle"])



func move_tower_lineup() -> void :
	if strat in [Strat.NA, Strat.ELE]:
		move_lr_party(LRPosNA.tower_lineup)
	elif strat == Strat.EU:
		move_lr_party(LRPosEU.tower_lineup)
	elif strat == Strat.MANA:
		move_lr_party(LRPosJP.tower_lineup)




func spawn_solo_towers() -> void :
	for tower_pos in solo_tower_positions:
		solo_towers.append(ground_aoe_controller.spawn_lr_tower(tower_pos, LR_SOLO_TOWER_DURATION))

	shiva.visible = false




func move_tower_soak():
	if strat in [Strat.NA, Strat.ELE]:
		move_lr_party(LRPosNA.tower_soak)
	elif strat == Strat.EU:
		move_lr_party(LRPosEU.tower_soak)
	elif strat == Strat.MANA:
		move_lr_party(LRPosJP.tower_soak)



func first_puddle_snapshot() -> void :

	lockon_controller.remove_marker(11, party[spread_keys[0]])
	lockon_controller.remove_marker(11, party[spread_keys[1]])

	puddles.append(puddle_controller.spawn_puddle(party[spread_keys[0]], PUDDLE_COUNT, 
		PUDDLE_DROP_DELAY, PUDDLE_DURATION, PUDDLE_RADIUS, PUDDLE_COLOR, PUDDLE_TARGET_FAIL_COUNT))
	puddles.append(puddle_controller.spawn_puddle(party[spread_keys[1]], PUDDLE_COUNT, 
		PUDDLE_DROP_DELAY, PUDDLE_DURATION, PUDDLE_RADIUS, PUDDLE_COLOR, PUDDLE_TARGET_FAIL_COUNT))

	drop_puddles()

	if strat in [Strat.NA, Strat.ELE]:
		move_lr_party(LRPosNA.puddle_dodge_1)
	elif strat == Strat.EU:
		move_lr_party(LRPosEU.puddle_dodge_1)
	elif strat == Strat.MANA:
		move_lr_party(LRPosJP.puddle_dodge_1)




func second_puddle_snapshot() -> void :
	drop_puddles()
	if strat in [Strat.NA, Strat.ELE]:
		move_lr_party(LRPosNA.puddle_dodge_2)
	elif strat == Strat.EU:
		move_lr_party(LRPosEU.puddle_dodge_2)
	elif strat == Strat.MANA:
		move_lr_party(LRPosJP.puddle_dodge_2)




func third_puddle_snapshot() -> void :
	drop_puddles()
	if strat in [Strat.NA, Strat.ELE]:
		move_lr_party(LRPosNA.puddle_dodge_3)
	elif strat == Strat.EU:
		move_lr_party(LRPosEU.puddle_dodge_3)
	elif strat == Strat.MANA:
		move_lr_party(LRPosJP.puddle_dodge_3)




func towers_snapshot() -> void :

	for tower: LRTower in solo_towers:
		if tower.soaked != LRTower.SoakState.SOAKED:
			if tower.soaked == LRTower.SoakState.OVER:
				fail_list.add_fail("Too many players soaked tower.")
			elif tower.soaked == LRTower.SoakState.UNDER:
				fail_list.add_fail("Not enough players soaked tower.")

		for pc: PlayableCharacter in tower.get_bodies():
			pc.add_debuff(LIGHTSTEEPED, LIGHTSTEEPED_DURATION, true, "lightsteeped")
		tower.queue_free()
	lr_chains_controller.activate_chains()





func move_post_tower() -> void :

	move_lr_party(LRPosNA.post_tower)




	first_orbs_spawn()


func first_orbs_spawn() -> void :

	n_orb_pattern = randi() % 2 == 0
	if n_orb_pattern:
		for orb: P2LargeOrb in n_orb_list:
			orb.play_orb_spawn()
	else:
		for orb: P2LargeOrb in s_orb_list:
			orb.play_orb_spawn()




func forth_puddle_snapshot() -> void :
	drop_puddles()
	if strat in [Strat.NA, Strat.ELE]:
		move_lr_party(LRPosNA.puddle_dodge_4)
	elif strat == Strat.EU:
		move_lr_party(LRPosEU.puddle_dodge_4)
	elif strat == Strat.MANA:
		move_lr_party(LRPosJP.puddle_dodge_4)





func fifth_puddle_snapshot() -> void :
	drop_puddles()
	if strat in [Strat.NA, Strat.ELE]:
		move_lr_party(LRPosNA.puddle_dodge_5)
	elif strat == Strat.EU:
		move_lr_party(LRPosEU.puddle_dodge_5)
	elif strat == Strat.MANA:
		move_lr_party(LRPosJP.puddle_dodge_5)
	first_orbs_telegraph()


func first_orbs_telegraph() -> void :
	if n_orb_pattern:
		for orb: P2LargeOrb in n_orb_list:
			orb.play_tele_spawn()
	else:
		for orb: P2LargeOrb in s_orb_list:
			orb.play_tele_spawn()




func second_orbs_spawn() -> void :
	if n_orb_pattern:
		for orb: P2LargeOrb in s_orb_list:
			orb.play_orb_spawn()
	else:
		for orb: P2LargeOrb in n_orb_list:
			orb.play_orb_spawn()



func move_to_intermediate_spot() -> void :
	if strat in [Strat.NA, Strat.ELE, Strat.MANA]:
		move_lr_party(LRPosNA.inter_dodge)
	elif strat == Strat.EU:
		move_lr_party(LRPosEU.inter_dodge)




func move_safe_spot_1() -> void :
	if strat in [Strat.NA, Strat.ELE, Strat.MANA]:
		if n_orb_pattern:
			move_lr_party(LRPosNA.north_orb_first_dodge)
		else:
			move_lr_party(LRPosNA.south_orb_first_dodge)
	else:
		if n_orb_pattern:
			move_lr_party(LRPosEU.north_orb_first_dodge)
		else:
			move_lr_party(LRPosEU.south_orb_first_dodge)






func group_soak_hit() -> void :

	for key in orb_keys:
		ground_aoe_controller.spawn_circle(v2(party[lr_party[key]].global_position), 
			ORB_AOE_RADIUS, ORB_AOE_LIFETIME, ORB_AOE_COLOR, [4, 4, "Powerful Light (LP Soaks)"])



		lockon_controller.remove_marker(10, party[lr_party[key]])
	for pc_key in party:
		party[pc_key].add_debuff(LIGHTSTEEPED, 35.0, true, "lightsteeped")
	second_orbs_telegraph()
	spawn_middle_tower()


func second_orbs_telegraph() -> void :
	if n_orb_pattern:
		for orb: P2LargeOrb in s_orb_list:
			orb.play_tele_spawn()
	else:
		for orb: P2LargeOrb in n_orb_list:
			orb.play_tele_spawn()



func spawn_middle_tower() -> void :
	middle_tower = ground_aoe_controller.spawn_lr_tower(Vector2(0, 0), 8)
	middle_tower.set_bodies_required(4)




func first_orbs_hit() -> void :
	var this_orb_list = n_orb_list if n_orb_pattern else s_orb_list
	for orb: P2LargeOrb in this_orb_list:
		ground_aoe_controller.spawn_circle(v2(orb.global_position), 
			LARGE_ORB_RADIUS, LARGE_ORB_DURATION, LARGE_ORB_COLOR, [0, 0, "Light Orb AoE"])
		orb.visible = false




func move_safe_spot_2() -> void :
	if strat in [Strat.NA, Strat.ELE, Strat.MANA]:
		if n_orb_pattern:
			move_lr_party(LRPosNA.north_orb_second_dodge)
		else:
			move_lr_party(LRPosNA.south_orb_second_dodge)
	elif strat == Strat.EU:
		if n_orb_pattern:
			move_lr_party(LRPosEU.north_orb_second_dodge)
		else:
			move_lr_party(LRPosEU.south_orb_second_dodge)

	lr_chains_controller.remove_all_chains()





func second_orbs_hit() -> void :
	var this_orb_list = s_orb_list if n_orb_pattern else n_orb_list
	for orb: P2LargeOrb in this_orb_list:
		ground_aoe_controller.spawn_circle(v2(orb.global_position), 
			LARGE_ORB_RADIUS, LARGE_ORB_DURATION, LARGE_ORB_COLOR, [0, 0, "Light Orb AoE"])
		orb.visible = false
	move_middle_safe_spot()

	shiva.visible = true


func move_middle_safe_spot() -> void :
	if strat in [Strat.NA, Strat.ELE, Strat.MANA]:
		if n_orb_pattern:
			move_lr_party(LRPosNA.n_pattern_middle_dodge)
		else:
			move_lr_party(LRPosNA.s_pattern_middle_dodge)
	elif strat == Strat.EU:
		if n_orb_pattern:
			move_lr_party(LRPosEU.n_pattern_middle_dodge)
		else:
			move_lr_party(LRPosEU.s_pattern_middle_dodge)

	for index in range(4, 8):
		party[lightsteeped_keys[index]].move_to(Vector2(0, 0))




func show_halo_orbs() -> void :

	halo_spread_pattern = randi() % 2 == 0
	if halo_spread_pattern:
		shiva.play_orb_anim(4)
	else:
		shiva.play_orb_anim(1)



func middle_tower_snapshot() -> void :

	if middle_tower.soaked != LRTower.SoakState.SOAKED:
		if middle_tower.soaked == LRTower.SoakState.OVER:
			fail_list.add_fail("Too many players soaked tower.")
		elif middle_tower.soaked == LRTower.SoakState.UNDER:
			fail_list.add_fail("Not enough players soaked tower.")

	for pc: PlayableCharacter in middle_tower.get_bodies():
		pc.add_debuff(LIGHTSTEEPED, LIGHTSTEEPED_DURATION, true, "lightsteeped")

	middle_tower.queue_free()




func move_spread_pairs() -> void :
	if halo_spread_pattern:
		if strat == Strat.MANA:
			move_party(party, LRPosJP.spread_clocks)
		else:
			move_party(party, LRPosNA.spread_clocks)
	else:
		if strat == Strat.MANA:
			move_party(party, LRPosJP.pairs)
		else:
			move_party(party, LRPosNA.pairs)




func spread_pairs_hit() -> void :
	if halo_spread_pattern:
		for pc_key in party:
			ground_aoe_controller.spawn_circle(v2(party[pc_key].global_position), SPREAD_AOE_RADIUS, 
				SPREAD_AOE_LIFETIME, SPREAD_AOE_COLOR, [1, 1, "Banish III Divided (Spread AoE)"])
	else:

		var keys = support_keys if randi() % 2 == 0 else dps_keys
		for key in keys:
			ground_aoe_controller.spawn_circle(v2(party[key].global_position), PAIRS_AOE_RADIUS, 
				PAIRS_AOE_LIFETIME, PAIRS_AOE_COLOR, [2, 2, "Banish III Shared (Pairs AoE)"])
	shiva.hide_halo()




func move_to_clock_pos() -> void :
	if strat == Strat.MANA:
		move_party(party, LRPosJP.spread_clocks)
	else:
		move_party(party, LRPosNA.spread_clocks)




func start_house_cast() -> void :
	cast_bar.cast("The House of Light", 4.5)




func protean_wave_hits() -> void :
	for pc_key in party:
		ground_aoe_controller.spawn_cone(Vector2(0, 0), PROTEAN_ANGLE, PROTEAN_LENGTH, 
			v2(party[pc_key].global_position), PROTEAN_LIFETIME, PROTEAN_COLOR, [1, 1, "House of Light (Protean)"])
		party[pc_key].add_debuff(LIGHTSTEEPED, 0.0, true, "lightsteeped")
		if party[pc_key].get_debuff_stacks("lightsteeped") > 4:
			fail_list.add_fail(str(party[pc_key].to_string(), " got too many stacks."))






func instantiate_party(new_party: Dictionary) -> void :

	party = new_party

	four_four_party_setup()

	lightsteeped_keys.shuffle()


func four_four_party_setup() -> void :
	var spread_prio
	if strat == Strat.NA:
		spread_prio = na_we_spread_prio
	elif strat == Strat.EU:
		spread_prio = eu_ns_spread_prio
	elif strat in [Strat.ELE, Strat.MANA]:
		spread_prio = ele_we_spread_prio
		lr_south_lineup = lr_south_lineup_ele


	var spread_keys_index: = []

	if FruGlobal.p2_force_puddles:
		var player: PlayableCharacter = get_tree().get_first_node_in_group("player")
		spread_keys_index.append(lightsteeped_keys.find(player.get_role()))
	# Forced tether: the player's index can never be picked as a puddle baiter.
	var excluded: = -1
	if FruGlobal.p2_force_tether and not FruGlobal.p2_force_puddles:
		var player: PlayableCharacter = get_tree().get_first_node_in_group("player")
		excluded = lightsteeped_keys.find(player.get_role())
	while spread_keys_index.size() < 2:
		var rand = randi_range(0, 7)
		if spread_keys_index.has(rand) or rand == excluded:
			continue
		spread_keys_index.append(rand)


	if spread_prio.find(spread_keys_index[0]) > spread_prio.find(spread_keys_index[1]):
		spread_keys_index.append(spread_keys_index.pop_at(0))


	for index in spread_keys_index:
		var lineup_key = lr_north_lineup.find(lightsteeped_keys[index])
		if lineup_key != -1:
			spread_keys.append(lr_north_lineup.pop_at(lineup_key))
		else:
			lineup_key = lr_south_lineup.find(lightsteeped_keys[index])
			assert (lineup_key != -1, "Error. Failed to find spread key in either N/S lineup.")
			spread_keys.append(lr_south_lineup.pop_at(lineup_key))











	if lr_north_lineup.size() > 3:
		lr_south_lineup.append(lr_north_lineup.pop_front())
	elif lr_south_lineup.size() > 3 and strat == Strat.MANA:
		# Mana counts tethered players clockwise from H1 (Tuufless lr_44_east):
		# D4 joins North as the 3rd tower (NE) and D1 stays last (SE).
		lr_north_lineup.push_front(lr_south_lineup.pop_back())
	elif lr_south_lineup.size() > 3:
		lr_north_lineup.append(lr_south_lineup.pop_front())

	lr_party = {
		"n0": lr_north_lineup[0], "n1": lr_north_lineup[1], "n2": lr_north_lineup[2], 
		"s0": lr_south_lineup[0], "s1": lr_south_lineup[1], "s2": lr_south_lineup[2], 
		"n_puddle": spread_keys[0], "s_puddle": spread_keys[1], 
	}

	if OS.get_cmdline_user_args().has("--p2-debug"):
		var player: PlayableCharacter = get_tree().get_first_node_in_group("player")
		print("LR: strat %d | player %s | puddles %s | %s" % [strat, player.get_role(), spread_keys, lr_party])

	var valid_orb_keys = ["n0", "n1", "n2", "s0", "s1", "s2"]
	var orb_index_1 = randi_range(0, 5)
	var orb_index_2 = orb_index_1 + ((randi_range(0, 1) * 2) - 1)

	if orb_index_2 > 5:
		orb_index_2 = 0
	elif orb_index_2 < 0:
		orb_index_2 = 5
	orb_keys = [valid_orb_keys[orb_index_1], valid_orb_keys[orb_index_2]]


func spawn_chains() -> void :
	spawn_chain_from_index("n0", "n1")
	spawn_chain_from_index("n1", "n2")
	spawn_chain_from_index("n2", "s0")
	spawn_chain_from_index("s0", "s1")
	spawn_chain_from_index("s1", "s2")
	spawn_chain_from_index("s2", "n0")


func spawn_chain_from_index(source_index: String, target_index: String) -> void :
	lr_chains_controller.spawn_chain(party[lr_party[source_index]], 
		party[lr_party[target_index]], CHAINS_MAX_DIST, CHAINS_MIN_DIST, CHAINS_WIDTH)


func drop_puddles() -> void :
	for puddle: Puddle in puddles:
		puddle.drop()



func move_party(party_dict: Dictionary, pos: Dictionary) -> void :
	for key: String in pos:
		var pc: PlayableCharacter = party_dict[key]
		pc.move_to(pos[key])

func move_lr_party(pos: Dictionary) -> void :
	for key: String in pos:
		var pc: PlayableCharacter = party[lr_party[key]]
		pc.move_to(pos[key])

func v2(v3: Vector3) -> Vector2:
	return Vector2(v3.x, v3.z)


# P2 chain: hand over to the next section (print the fail list with `-- --p2-debug`).
func handoff() -> void:
	if OS.get_cmdline_user_args().has("--p2-debug"):
		var texts: Array[String] = []
		for label in fail_list.v_box_container.get_children():
			texts.append(label.text)
		print("FAILS (%d): %s" % [texts.size(), texts])
	section_done.emit()

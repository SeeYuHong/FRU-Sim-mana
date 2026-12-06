




extends Node

const AKH_MORN_RADIUS: = 12.0
const AKH_MORN_LIFETIME: = 0.3
const AKH_MORN_LIGHT_COLOR: = Color.GOLD
const AKH_MORN_DARK_COLOR: = Color.DARK_VIOLET

const EXAWAVE_POS = [Vector2(0, 17), Vector2(0, -17), Vector2(17, 0), Vector2(-17, 0)]
const EXAWAVE_ROTA_DEG = [-90, 90, 180, 0]


@onready var p5_anim: AnimationPlayer = %P5FBAnim
@onready var cast_bar: CastBar = %CastBar
@onready var ground_aoe_controller: GroundAoeController = %GroundAoEController
@onready var oracle_boss: Node3D = %OracleBoss
@onready var pandora: Pandora = %Pandora
@onready var fail_list: FailList = %FailList
@onready var exawave_controller: ExawaveController = %ExawaveController
@onready var hide_bots_check_button: CheckButton = %HideBotsCheckButton
@onready var encounter_controller: EncounterController = %EncounterController

var party: Dictionary
var hide_bots: = false
var exawave_variables: Dictionary
var boss_angle: float



func start_sequence(new_party: Dictionary) -> void :
	assert (new_party != null, "Error. Where the party at?")
	ground_aoe_controller.preload_aoe(["circle"])
	party = new_party
	hide_bots_check_button.disabled = false
	hide_bots_check_button.toggle_bots_visible.connect(on_toggle_bots_visible)
	on_toggle_bots_visible()
	p5_anim.play("p5_fb_seq")






func oracle_swing():
	pandora.play_fulgent_hit()



func start_exalines():
	exawave_variables = exawave_controller.start_exawaves()



func move_exa_pre():
	for key in party:
		party[key].move_to(EXAWAVE_POS[exawave_variables["pos_index"]])




func move_exa_dodge(move_index: int):
	for key in party:
		var tar: Vector2
		if exawave_variables["east_first"]:
			tar = FBPos.EXA_DODGES[FBPos.EAST_DODGE_PATTERN[move_index]]
		else:
			tar = FBPos.EXA_DODGES[FBPos.WEST_DODGE_PATTERN[move_index]]
		tar = tar.rotated(-1 * exawave_variables["rota_y_rad"])
		tar = tar + EXAWAVE_POS[exawave_variables["pos_index"]]
		party[key].move_to(tar)




func cast_akh_morn():
	cast_bar.cast("Akh Morn", 7.5)
	boss_angle = v2(oracle_boss.global_position).angle_to_point(v2(party["t1"].global_position))
	var tween = get_tree().create_tween()
	tween.tween_property(oracle_boss, "rotation", Vector3(0, boss_angle, 0), 0.6)




func move_am():
	hide_bots_check_button.set_bots_visible()
	for key in party:
		var tar: Vector2 = FBPos.AKH_MORN_SOUTH[key]
		tar = tar.rotated(deg_to_rad(EXAWAVE_ROTA_DEG[exawave_variables["pos_index"]]))
		party[key].move_to(tar)



func akh_morn_anim():
	pandora.play_akh_morn_hit()



func akh_morn_hit():

	var shuffle_keys = party.keys()
	shuffle_keys.shuffle()
	var light_target_key: = ""
	var dark_target_key: = ""
	for key in shuffle_keys:
		if v2(party[key].global_position).rotated(-1 * boss_angle).y > 0:
			if dark_target_key == "":
				dark_target_key = key
				if light_target_key != "":
					break
		else:
			if light_target_key == "":
				light_target_key = key
				if dark_target_key != "":
					break

	if dark_target_key == "" or light_target_key == "":
		push_warning("Could not find valid Akh Morn targets.")
		light_target_key = shuffle_keys[0]
		dark_target_key = shuffle_keys[1]


	ground_aoe_controller.spawn_circle(v2(party[light_target_key].global_position), 
		AKH_MORN_RADIUS, AKH_MORN_LIFETIME, AKH_MORN_LIGHT_COLOR, [4, 4, "Akh Morn"])
	ground_aoe_controller.spawn_circle(v2(party[dark_target_key].global_position), 
		AKH_MORN_RADIUS, AKH_MORN_LIFETIME, AKH_MORN_DARK_COLOR, [4, 4, "Akh Morn"])





func play_pr_seq():
	var tween = get_tree().create_tween()
	tween.tween_property(oracle_boss, "rotation", Vector3(0, 0, 0), 0.6)
	encounter_controller.play_sequence_by_index(1)





func on_toggle_bots_visible():
	for key in party:
		if key != Global.player_role_key:
			party[key].visible = !FruGlobal.p5_ew_hide_bots


func v2(vec3: Vector3) -> Vector2:
	return Vector2(vec3.x, vec3.z)


func v3(vec2: Vector2) -> Vector3:
	return Vector3(vec2.x, 0, vec2.y)

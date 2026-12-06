




extends Node

const STRIKE_LIFETIME = 3.5
const ECHO_LIFETIME = 0.3
const STRIKE_WIDTH = 12
const STRIKE_LENGTH = 50
const DARK_COLOR: = Color.DARK_VIOLET
const LIGHT_COLOR: = Color.GOLD


@onready var p5_ps_anim: AnimationPlayer = %P5PSAnim
@onready var cast_bar: CastBar = %CastBar
@onready var ground_aoe_controller: GroundAoeController = %GroundAoEController
@onready var oracle_boss: Node3D = %OracleBoss
@onready var pandora: Pandora = %Pandora
@onready var fail_list: FailList = %FailList
@onready var hide_bots_check_button: CheckButton = %HideBotsCheckButton
@onready var encounter_controller: EncounterController = %EncounterController
@onready var light_wing_anim: AnimationPlayer = %LightWingAnim
@onready var dark_wing_anim: AnimationPlayer = %DarkWingAnim
@onready var light_wing_effect: Node3D = %LightWingEffect
@onready var dark_wing_effect: Node3D = %DarkWingEffect


var party: Dictionary
var dark_tar_pos: Vector2
var light_tar_pos: Vector2

func start_sequence(new_party: Dictionary) -> void :
	assert (new_party != null, "Error. Where the party at?")
	ground_aoe_controller.preload_aoe(["line"])
	party = new_party
	hide_bots_check_button.disabled = true
	hide_bots_check_button.set_bots_visible()

	p5_ps_anim.play("p5_ps_seq")







func move_pre_pos():
	move_party(PSPos.PRE_POS)




func cast_polarizing():
	cast_bar.cast("Polarizing Strikes", 6.7)




func move_hit_1_in():
	move_party(PSPos.HIT_1_IN)




func oracle_swing():
	pandora.play_polarizing_hit()




func strike_hit():

	var shuffle_keys = party.keys()
	shuffle_keys.shuffle()
	var light_target_key: = ""
	var dark_target_key: = ""
	for key in shuffle_keys:
		if v2(party[key].global_position).y > 0:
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

	dark_tar_pos = v2(party[dark_target_key].global_position)
	light_tar_pos = v2(party[light_target_key].global_position)


	ground_aoe_controller.spawn_line(Vector2(0, 0), STRIKE_WIDTH, STRIKE_LENGTH, dark_tar_pos, 
		STRIKE_LIFETIME, DARK_COLOR, [4, 4, "Path of Darkness"])
	ground_aoe_controller.spawn_line(Vector2(0, 0), STRIKE_WIDTH, STRIKE_LENGTH, light_tar_pos, 
		STRIKE_LIFETIME, LIGHT_COLOR, [4, 4, "Path of Light"])




func move_hit_1_out():
	move_party(PSPos.HIT_1_OUT)




func cast_paths():
	cast_bar.cast("Polarizing Paths", 2.4)




func echo_hit():
	ground_aoe_controller.spawn_line(Vector2(0, 0), STRIKE_WIDTH, STRIKE_LENGTH, dark_tar_pos, 
		ECHO_LIFETIME, DARK_COLOR, [0, 0, "Path of Darkness (Echo)"])
	ground_aoe_controller.spawn_line(Vector2(0, 0), STRIKE_WIDTH, STRIKE_LENGTH, light_tar_pos, 
		ECHO_LIFETIME, LIGHT_COLOR, [0, 0, "Path of Light (Echo)"])




func move_hit_2_in():
	move_party(PSPos.HIT_2_IN)











func move_hit_2_out():
	move_party(PSPos.HIT_2_OUT)










func move_hit_3_in():
	move_party(PSPos.HIT_3_IN)











func move_hit_3_out():
	move_party(PSPos.HIT_3_OUT)










func move_hit_4_in():
	move_party(PSPos.HIT_4_IN)











func move_hit_4_out():
	move_party(PSPos.HIT_4_OUT)








func v2(v3: Vector3) -> Vector2:
	return Vector2(v3.x, v3.z)



func move_party(pos: Dictionary) -> void :
	for key: String in pos:
		party[key].move_to(pos[key])

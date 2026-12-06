




extends Node



const CONFIG_FILE_PATH = "user://dsr_config.cfg"


enum strats{APD, LPDU, TWIN}
enum markers{APD, LPDU}

enum nidhogg{WEST, EAST, DEFAULT = -1}
enum in_line{RANDOM, ONE, TWO, THREE, DEFAULT = -1}
enum arrow{RANDOM, UP, CIRCLE, DOWN, DEFAULT = -1}

enum dooms{ANCHOR, STATIC, DEFAULT = -1}

enum first_vow{RANDOM, M1, M2, R1, R2, DEFAULT = -1}
enum wroth{STATIC, J_RELATIVE, DEFAULT = -1}
enum wb_1{HEALERS, RANGED, G1, DEFAULT = -1}
enum wb_2{FNOS, STATIC, DEFAULT = -1}
enum t_markers{AM, MANUAL, NONE, DEFAULT = -1}

var config_file: ConfigFile
var save_data: Dictionary = {
	"settings": {
		"selected_seq": 0, 




		"strat": strats.APD, 
		"markers": markers.APD, 




	}, 
	"p3": {
		"nidhogg": 0, 
		"in_line": 0, 
		"arrow": 0
	}, 
	"p5": {
		"lineup": ["r1", "m1", "t1", "h1", "h2", "t2", "m2", "r2"], 
		"dooms": 0
	}, 
	"p6": {
		"first_vow": 0, 
		"wroth": 0, 
		"wb_1": 0, 
		"wb_2": 0, 
		"t_markers": 0
	}, 






	"waymarks": {
		"active": "preset_1", 
		"custom_1": {
			"name": "Custom 1", 
			"wm_a": Waymarks.HIDE_VECTOR, "wm_b": Waymarks.HIDE_VECTOR, "wm_c": Waymarks.HIDE_VECTOR, "wm_d": Waymarks.HIDE_VECTOR, 
			"wm_1": Waymarks.HIDE_VECTOR, "wm_2": Waymarks.HIDE_VECTOR, "wm_3": Waymarks.HIDE_VECTOR, "wm_4": Waymarks.HIDE_VECTOR, 
		}, 
		"custom_2": {
			"name": "Custom 2", 
			"wm_a": Waymarks.HIDE_VECTOR, "wm_b": Waymarks.HIDE_VECTOR, "wm_c": Waymarks.HIDE_VECTOR, "wm_d": Waymarks.HIDE_VECTOR, 
			"wm_1": Waymarks.HIDE_VECTOR, "wm_2": Waymarks.HIDE_VECTOR, "wm_3": Waymarks.HIDE_VECTOR, "wm_4": Waymarks.HIDE_VECTOR, 
		}
	}
}

var defaults: = {
	strats.APD: {
		"p3": {
			"nidhogg": nidhogg.WEST, "in_line": in_line.RANDOM, "arrow": arrow.RANDOM}, 
		"p5": {
			"dooms": dooms.ANCHOR}, 
		"p6": {
			"first_vow": first_vow.RANDOM, "wroth": wroth.STATIC, 
			"wb_1": wb_1.HEALERS, "wb_2": wb_2.STATIC, "t_markers": t_markers.AM
		}
	}, 
	strats.LPDU: {
		"p3": {
			"nidhogg": nidhogg.EAST, "in_line": in_line.RANDOM, "arrow": arrow.RANDOM}, 
		"p5": {
			"dooms": dooms.ANCHOR}, 
		"p6": {
			"first_vow": first_vow.RANDOM, "wroth": wroth.STATIC, 
			"wb_1": wb_1.G1, "wb_2": wb_2.FNOS, "t_markers": t_markers.AM
		}
	}, 
	strats.TWIN: {
		"p3": {
			"nidhogg": nidhogg.EAST, "in_line": in_line.RANDOM, "arrow": arrow.RANDOM}, 
		"p5": {
			"dooms": dooms.STATIC}, 
		"p6": {
			"first_vow": first_vow.RANDOM, "wroth": wroth.J_RELATIVE, 
			"wb_1": wb_1.G1, "wb_2": wb_2.FNOS, "t_markers": t_markers.MANUAL}
	}
}




func _ready() -> void :
	GameEvents.dsr_variable_saved.connect(on_variable_saved)
	config_file = ConfigFile.new()
	load_save_file()
	set_defaults()

	save()


func get_data(category: String, key: String) -> Variant:
	if save_data[category][key] is int:
		if save_data[category][key] == -1:
			return defaults[save_data["settings"]["strat"]][category][key]
	return save_data[category][key]



func load_save_file() -> void :
	var _err: = config_file.load(CONFIG_FILE_PATH)
























	for section in config_file.get_sections():
		for key in config_file.get_section_keys(section):
			save_data[section][key] = config_file.get_value(section, key)


func save() -> void :
	var err: = config_file.save(CONFIG_FILE_PATH)
	if err != OK:
		print("Error saving config file: ", err)


func set_defaults() -> void :
	for section: String in save_data:
		for key: String in save_data[section]:
			config_file.set_value(section, key, save_data[section][key])


func on_variable_saved(section: String, key: String, value: Variant) -> void :
	save_data[section][key] = value
	config_file.set_value(section, key, value)
	save()






















func get_default(category: String, key: String) -> int:

	return defaults[save_data["settings"]["strat"]][category][key]

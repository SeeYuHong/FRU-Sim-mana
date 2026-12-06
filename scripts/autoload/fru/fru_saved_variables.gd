






extends Node



const CONFIG_FILE_PATH = "user://fru_config.cfg"

var config_file: ConfigFile
var save_data: Dictionary = {

	"settings": {
		"selected_seq": 0, 
		"p2_lr_strat": 0, 
		"p3_sa_strat": 0, 
		"p3_sa_swap": 0, 
		"p3_ur_strat": 0, 
		"p4_dd_strat": 0, 
		"p4_dd_am_strat": 0, 
		"p4_dd_dance_strat": 0, 
		"p4_ct_strat": 0, 
		"p4_ct_am_strat": 0, 
		"p4_ct_aero_plant": false, 
		"p1_fof_strat": 0, 
		"p1_cbus_strat": 0, 
		"p1_toth_strat": 0, 
		"p1_towers_strat": 0, 
		"p2_dd_mana_strat": 0, 
		"p2_mm_strat": 0, 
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


func _ready() -> void :
	GameEvents.fru_variable_saved.connect(on_variable_saved)

	config_file = ConfigFile.new()
	load_save_file()
	set_defaults()
	save()


func get_data(category: String, key: String) -> Variant:
	return save_data[category][key]


func has_data(category: String, key: String) -> bool:
	if save_data.has(category):
		return save_data[category].has(key)
	return false


func load_save_file() -> void :
	var _err: = config_file.load(CONFIG_FILE_PATH)

	for section in config_file.get_sections():
		for key in config_file.get_section_keys(section):
			if not save_data.has(section):
				save_data[section] = {}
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
	if not save_data.has(section):
		save_data[section] = {}
	save_data[section][key] = value
	config_file.set_value(section, key, value)
	save()

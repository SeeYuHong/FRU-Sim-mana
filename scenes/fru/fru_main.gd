






extends Node

const WINDOW_TITLE: = "FRU Sim"

var seq_scene_paths: = {
	0: "uid://4p6r7onjjm07", # was p2_lr_main: "uid://ds3wx4lmthkq0", 
	1: "uid://d3i10nfsr3ych", 
	2: "uid://050gfu5rnkwe", 
	3: "uid://72xsy2riqeef", 
	4: "uid://hg8cllrtgwu6", 
	5: "uid://dn43lysx7adqc", 
	6: "uid://cf1ctw5ndpkho", 
	7: "uid://cf1ctw5ndpkho",
	8: "uid://cf1ctw5ndpkho",
	9: "uid://cf1ctw5ndpkho",
	10: "uid://4p6r7onjjm07",
	11: "uid://4p6r7onjjm07"
}


func _ready() -> void :
	Global.set_encounter(Global.Encounter.FRU)
	get_window().set_title(WINDOW_TITLE)
	var selected_seq: int = FruSavedVariables.get_data("settings", "selected_seq")
	var loaded_scene = load(seq_scene_paths[selected_seq])
	await get_tree().process_frame
	get_tree().change_scene_to_packed(loaded_scene)

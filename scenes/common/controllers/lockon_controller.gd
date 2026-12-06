













extends Node
class_name LockonController

enum {PS_CROSS, PS_CIRCLE, PS_SQUARE, PS_TRIANGLE, 
	DEFAM, DIVEBOMB, DOOM, LC_1, LC_2, LC_3, LR_ORB, 
	SPREAD_MARKER, GAZE, STACK_MARKER, CD_COG, SPREAD_MARKER_APOC}

var res_paths: = {
	PS_CROSS: "uid://dctfiflorcw48", 
	PS_CIRCLE: "uid://bw07f2cpvri54", 
	PS_SQUARE: "uid://cw8bjk355jwpi", 
	PS_TRIANGLE: "uid://c3dyjnqrnqerx", 
	DEFAM: "uid://vwrrhcnicpnt", 
	DIVEBOMB: "uid://by718qkef1wkf", 
	DOOM: "uid://ci5mcbksuknt", 
	LC_1: "uid://d10jgdh6krdej", 
	LC_2: "uid://blfvw0lx5ewbv", 
	LC_3: "uid://cryha54258ujw", 
	LR_ORB: "uid://spagx0n2okdd", 
	SPREAD_MARKER: "uid://byalbsv700s12", 
	GAZE: "uid://ce1rukdbuak61", 
	STACK_MARKER: "uid://fsk7o8ky2v7e", 
	CD_COG: "uid://b8xivjyxyvvkd", 
	SPREAD_MARKER_APOC: "uid://dvbq0uw7rv0l8"
}
var meta_ids: = {
	PS_CROSS: 0, PS_CIRCLE: 1, PS_SQUARE: 2, PS_TRIANGLE: 3, 
	DEFAM: 4, DIVEBOMB: 5, DOOM: 6, LC_1: 7, LC_2: 8, LC_3: 9, 
	LR_ORB: 10, SPREAD_MARKER: 11, GAZE: 12, STACK_MARKER: 13, CD_COG: 14, 
	SPREAD_MARKER_APOC: 15
}

var lockon_node_path: = "Lockon"
var loaded_scenes: Dictionary


func pre_load(lockon_id_list: Array) -> void :
	for lockon_id: int in lockon_id_list:
		ResourceLoader.load_threaded_request(res_paths[lockon_id])



func add_marker(lockon_id: int, target: Node3D) -> Node3D:
	assert (target.get_node(lockon_node_path), "Error. Missing lockon node (invalid path?).")
	if !loaded_scenes.has(lockon_id):
		loaded_scenes[lockon_id] = ResourceLoader.load_threaded_get(res_paths[lockon_id])
	var new_marker: Node3D = loaded_scenes[lockon_id].instantiate()
	target.get_node(lockon_node_path).add_child(new_marker)
	return new_marker



func remove_marker(lockon_id: int, target: Node3D) -> bool:
	assert (target.get_node(lockon_node_path), "Error. Missing lockon node (invalid path?).")
	var lockon_nodes: = target.get_node(lockon_node_path).get_children()
	for node in lockon_nodes:
		assert (node.has_meta("id"), "Error. Missing lockon node meta data (id).")
		if node.get_meta("id") == meta_ids[lockon_id]:
			node.queue_free()
			return true
	return false

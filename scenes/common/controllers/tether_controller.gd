




extends Node
class_name TetherController

var tether_path: = "uid://jl8oj6r0qdvu"
var tether_scene: PackedScene
var active_tethers: Array


func preload_resources() -> void :
	ResourceLoader.load_threaded_request(tether_path, "PackedScene")



func spawn_tether(source: Node3D, target: Node3D, 
	color: Color = Color.BLACK, dynamic_color: Color = Color.BLACK, 
	min_length: float = 0.0, size: float = 0.1) -> Tether:
	if !tether_scene:
		tether_scene = ResourceLoader.load_threaded_get(tether_path)
	var new_tether: Tether = tether_scene.instantiate()
	new_tether.set_source(source)
	new_tether.set_target(target)
	new_tether.set_size(size)
	if color != Color.BLACK:
		new_tether.set_color(color)
	if dynamic_color != Color.BLACK:
		new_tether.set_dynamic_color(dynamic_color, min_length)
	new_tether.visible = true
	new_tether.active = true
	source.add_child(new_tether)
	active_tethers.append(new_tether)
	return new_tether




func remove_tether(source: Node3D) -> void :
	for tether: Tether in active_tethers:
		if tether.source == source:
			tether.queue_free()


func remove_all_tethers() -> void :
	for i in active_tethers.size():
		var tether: Tether = active_tethers.pop_back()
		tether.queue_free()

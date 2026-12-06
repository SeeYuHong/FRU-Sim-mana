




extends Node
class_name LRChainsController

const CHAIN_WIDTH: = 0.15

var chain_path: = "uid://d38ntec0j4qjk"
var chain_scene: PackedScene
var active_chains: Array
var fail_list: FailList

func preload_resources() -> void :
	ResourceLoader.load_threaded_request(chain_path, "PackedScene")
	fail_list = get_tree().get_first_node_in_group("fail_list")



func spawn_chain(source: Node3D, target: Node3D, max_length: float = 9999, 
	min_length: float = 0.0, size: float = CHAIN_WIDTH) -> LRChain:
	if !chain_scene:
		chain_scene = ResourceLoader.load_threaded_get(chain_path)
	var new_chain: LRChain = chain_scene.instantiate()
	new_chain.set_variables(source, target, max_length, min_length, size)
	new_chain.visible = true
	new_chain.active = true
	source.add_child(new_chain)
	active_chains.append(new_chain)
	new_chain.chain_stretched.connect(on_chain_stretched)
	return new_chain




func remove_chain(source: Node3D) -> void :
	for chain: LRChain in active_chains:
		if chain.source == source:
			chain.queue_free()


func remove_all_chains() -> void :
	for i in active_chains.size():
		var chain: LRChain = active_chains.pop_back()
		chain.queue_free()


func activate_chains() -> void :
	for chain: LRChain in active_chains:
		chain.set_chain_active(true)


func on_chain_stretched(_target, _source) -> void :
	if !fail_list:
		fail_list = get_tree().get_first_node_in_group("fail_list")
	fail_list.add_fail("Light Rampant Chain Broke.")
	remove_all_chains()

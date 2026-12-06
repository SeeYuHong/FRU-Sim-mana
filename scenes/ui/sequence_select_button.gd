




extends OptionButton

const POPUP_MAX_HEIGHT: = 300   # px, about 8 entries

@onready var main_sequence = $"../.."


func _ready() -> void :
	if main_sequence is not Sequence:
		main_sequence = $"../../.."
		assert (main_sequence is Sequence)

	# Items are listed in fight order; each item's id is the saved sequence index
	# (seq_scene_paths key), so the list can be reordered without breaking saves.
	var item_index: = get_item_index(SavedVariables.get_encounter_data("settings", "selected_seq"))
	selected = maxi(item_index, 0)

	# Cap the list height so it scrolls (mouse wheel / scrollbar) instead of
	# running off the screen as more mechanics are added.
	get_popup().max_size = Vector2i(4096, POPUP_MAX_HEIGHT)


func _on_item_selected(index: int) -> void :
	var seq_id: = get_item_id(index)
	var current_scene = SavedVariables.get_encounter_data("settings", "selected_seq")
	GameEvents.emit_encounter_variable_saved("settings", "selected_seq", seq_id)
	if seq_id != current_scene:
		main_sequence.save_variables()
		get_tree().change_scene_to_file(Global.main_uid)

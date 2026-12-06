




extends OptionButton


func _ready() -> void :
	selected = FruGlobal.p5_selected_seq


func _on_item_selected(index: int) -> void :
	FruGlobal.p5_selected_seq = index

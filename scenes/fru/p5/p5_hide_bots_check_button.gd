




extends CheckButton

signal toggle_bots_visible


func _ready() -> void :
	button_pressed = FruGlobal.p5_ew_hide_bots


func _on_pressed() -> void :
	FruGlobal.p5_ew_hide_bots = button_pressed
	toggle_bots_visible.emit()


func set_bots_visible() -> void :
	FruGlobal.p5_ew_hide_bots = false
	button_pressed = false
	toggle_bots_visible.emit()

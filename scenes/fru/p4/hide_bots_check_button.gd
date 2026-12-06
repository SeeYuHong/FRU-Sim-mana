




extends CheckButton

signal toggle_bots_visible


func _ready() -> void :
	if Global.encounter == Global.Encounter.FRU:
		button_pressed = FruGlobal.p4_ct_hide_bots
	else:
		button_pressed = Global.hide_bots


func _on_pressed() -> void :
	if Global.encounter == Global.Encounter.FRU:
		FruGlobal.p4_ct_hide_bots = button_pressed
	else:
		Global.hide_bots = button_pressed
	toggle_bots_visible.emit()

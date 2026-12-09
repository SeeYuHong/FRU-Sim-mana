# Copyright 2025 by William Craycroft
# All rights reserved.
# This file is released under "GNU General Public License 3.0".
# Please see the LICENSE file that should have been included as part of this package.

# P2 encounter (cogwheel) menu for the full P2 chain (p2_main.tscn).
# Options are built in code so the generated scene stays simple.
# - Light Rampant role: Random / Puddle bait (Lightsteeped) / Tether.
#   Session-only, like the original LR "force puddles" toggle.

extends CanvasLayer

const MENU_VBOX: = "EncounterMenuContainer/StratMarginContainer/LeftButtonsVBox"
const LR_ROLES: = ["Random", "Puddle bait", "Tether"]


func _ready() -> void:
	# Headless testing: `-- --lr-role=1` (puddle) / `--lr-role=2` (tether).
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--lr-role="):
			_on_lr_role_selected(int(arg.trim_prefix("--lr-role=")))
	var vbox: = get_node(MENU_VBOX) as VBoxContainer
	var row: = HBoxContainer.new()
	var label: = Label.new()
	label.text = "Light Rampant: you are"
	row.add_child(label)
	var option: = OptionButton.new()
	for text: String in LR_ROLES:
		option.add_item(text)
	option.selected = 1 if FruGlobal.p2_force_puddles else (2 if FruGlobal.p2_force_tether else 0)
	option.item_selected.connect(_on_lr_role_selected)
	row.add_child(option)
	vbox.add_child(row)
	# Keep the Close button row last.
	vbox.move_child(row, vbox.get_child_count() - 2)


func _on_lr_role_selected(index: int) -> void:
	FruGlobal.p2_force_puddles = index == 1
	FruGlobal.p2_force_tether = index == 2


func _on_encounter_config_button_pressed() -> void:
	self.visible = !self.visible


func _on_close_button_pressed() -> void:
	self.hide()

# Copyright 2025 by William Craycroft
# All rights reserved.
# This file is released under "GNU General Public License 3.0".
# Please see the LICENSE file that should have been included as part of this package.

# P1 encounter (cogwheel) menu. Only the Mana strat exists so far, so it has no
# options yet; debug toggles (force tether order/elements) go here later.

extends CanvasLayer


func _on_encounter_config_button_pressed() -> void:
	self.visible = !self.visible


func _on_close_button_pressed() -> void:
	self.hide()

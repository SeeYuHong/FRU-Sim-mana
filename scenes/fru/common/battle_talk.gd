# Copyright 2025 by William Craycroft
# All rights reserved.
# This file is released under "GNU General Public License 3.0".
# Please see the LICENSE file that should have been included as part of this package.

# Boss dialogue box ("battle talk") in the middle of the screen, built in code.
# Usage: BattleTalk.say(self, "Oracle's Reflection", "Cleave!")

class_name BattleTalk
extends CanvasLayer

const FONT_PATH: = "res://assets/common/fonts/eurostarregularextended.ttf"
# Trimmed off the bottom of the centring area: the box sits RAISE / 2 px above
# the screen centre, so it doesn't cover the player character.
const RAISE: = 200.0
const SPEAKER_SIZE: = 18
const TEXT_SIZE: = 30

static var current: BattleTalk


# Show `text` from `speaker` for `duration` seconds (replaces any line on screen).
static func say(host: Node, speaker: String, text: String, duration: float = 4.0) -> void:
	if is_instance_valid(current):
		current.queue_free()
	var talk: = BattleTalk.new()
	host.add_child(talk)
	talk.build(speaker, text)
	current = talk
	# Pause-aware: the line stays up while the game is paused.
	await host.get_tree().create_timer(duration, false).timeout
	if is_instance_valid(talk):
		talk.queue_free()


func build(speaker: String, text: String) -> void:
	layer = 5
	var font: Font = load(FONT_PATH) if ResourceLoader.exists(FONT_PATH) else null

	var style: = StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.06, 0.1, 0.8)
	style.border_color = Color(0.85, 0.75, 0.45, 0.9)
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.set_content_margin_all(14)
	style.content_margin_left = 28
	style.content_margin_right = 28

	# Full-screen CenterContainer keeps the box centred at any window size.
	var center: = CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.offset_bottom = -RAISE
	add_child(center)

	var panel: = PanelContainer.new()
	panel.add_theme_stylebox_override("panel", style)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(panel)

	var box: = VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(box)
	box.add_child(make_label(speaker, SPEAKER_SIZE, Color(0.95, 0.82, 0.5), font))
	box.add_child(make_label(text, TEXT_SIZE, Color.WHITE, font))


func make_label(text: String, size: int, color: Color, font: Font) -> Label:
	var label: = Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 4)
	if font:
		label.add_theme_font_override("font", font)
	return label

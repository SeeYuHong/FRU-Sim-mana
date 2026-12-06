# Copyright 2025 by William Craycroft
# All rights reserved.
# This file is released under "GNU General Public License 3.0".
# Please see the LICENSE file that should have been included as part of this package.

# Placeholder for Fatebreaker and his clones (no P1 model ships with the sim).
# A capsule with a floating name label that can glow fire red or lightning blue.

extends Node3D
class_name FatebreakerPlaceholder

const BASE_COLOR: = Color(0.35, 0.33, 0.3)
const GLOW_ENERGY: = 1.5

@export var label_text: = "Fatebreaker"

@onready var body: MeshInstance3D = $Body
@onready var label: Label3D = $Label

var material: StandardMaterial3D


func _ready() -> void:
	material = StandardMaterial3D.new()
	material.albedo_color = BASE_COLOR
	body.material_override = material
	label.text = label_text


func glow(color: Color) -> void:
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = GLOW_ENERGY


func clear_glow() -> void:
	material.albedo_color = BASE_COLOR
	material.emission_enabled = false

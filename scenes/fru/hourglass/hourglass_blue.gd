






extends Node3D

class_name HourglassBlue

@onready var animation_player: AnimationPlayer = $AnimationPlayer


func show_hourglass() -> void :
	animation_player.play("fade_in")


func hide_hourglass() -> void :
	animation_player.play("fade_out")


func show_purple_tether() -> void :
	animation_player.play("grow_in_purple_tether")


func show_yellow_tether() -> void :
	animation_player.play("grow_in_yellow_tether")


func hide_tether() -> void :
	animation_player.play("fade_out_tethers")






extends Node3D

@onready var baselight_anim: AnimationPlayer = %BaselightAnim


func play_fade_in():
	baselight_anim.play("fade_in")


func play_fade_out():
	baselight_anim.play("fade_out")

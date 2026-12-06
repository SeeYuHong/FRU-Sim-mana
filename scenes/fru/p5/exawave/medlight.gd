




extends Node3D

@onready var medlight_anim: AnimationPlayer = %MedlightAnim


func play_fade_in():
	medlight_anim.play("fade_in")


func play_fade_out():
	medlight_anim.play("fade_out")

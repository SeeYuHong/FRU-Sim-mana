




extends Node3D

@onready var box_highlight_anim: AnimationPlayer = %BoxHighlightAnim



func play_fade_in_out():
	box_highlight_anim.play("fade_in_out")

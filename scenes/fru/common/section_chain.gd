# Copyright 2025 by William Craycroft
# All rights reserved.
# This file is released under "GNU General Public License 3.0".
# Please see the LICENSE file that should have been included as part of this package.

# Plays a phase's sections back to back (children, in play order). Each dropdown
# entry of the phase is a checkpoint: the run starts at that section and plays
# on to the end of the phase. Each section emits `section_done` from its handoff
# key (timed to the cactbot gap before the next section).
# Headless testing: `-- <start_arg><index>` (e.g. `--p1-start=3`) overrides the checkpoint.

extends Node

# Sequence dropdown id (seq_scene_paths key) -> first section index.
@export var checkpoint_by_seq_id: Dictionary = {}
@export var start_arg: String = "--start="

var party: Dictionary
var sections: Array[Node] = []


func start_sequence(new_party: Dictionary) -> void:
	party = new_party
	sections.assign(get_children())
	for i: int in sections.size():
		sections[i].section_done.connect(_on_section_done.bind(i))
	var start: = start_index()
	print("Checkpoint: %s" % sections[start].name)
	sections[start].start_sequence(party)


func start_index() -> int:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with(start_arg):
			return clampi(int(arg.trim_prefix(start_arg)), 0, sections.size() - 1)
	var seq_id = FruSavedVariables.get_data("settings", "selected_seq")
	return checkpoint_by_seq_id.get(seq_id, 0)


func _on_section_done(index: int) -> void:
	if index + 1 < sections.size():
		sections[index + 1].start_sequence(party)
	else:
		print("Phase complete")

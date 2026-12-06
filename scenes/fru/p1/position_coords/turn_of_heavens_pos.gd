# Copyright 2025 by William Craycroft
# All rights reserved.
# This file is released under "GNU General Public License 3.0".
# Please see the LICENSE file that should have been included as part of this package.

# Turn of the Heavens bot positions (Mana). See docs/p1/turn_of_heavens_spec.md.
# Vector2(x, y): North = +x, East = +y. Cyclonic Break spots reuse CyclonicUtopianPos.

class_name TurnOfHeavensPos

const NORTH_GROUP: = ["t1", "t2", "h1", "h2"]
# Prey priority, North -> South.
const PRIORITY: = ["h1", "h2", "t1", "t2", "m1", "m2", "r1", "r2"]

# Lightning dodge (E-W line): groups stand due North / South.
const DODGE_R: = 28.0
# Fire stack, beside the N-S line on the safe side.
const STACK_X: = 13.0
const STACK_Y: = 17.0
const MOVE_IN_Y: = 6.0
const JITTER: = 0.8

# Turn of the Heavens circles (angle clockwise from N), centres at r 32.
const CIRCLE_R: = 32.0
const RED_WEST: = [0, 315, 270, 225]
const RED_EAST: = [0, 45, 90, 135]


static func slot_offset(key: String) -> Vector2:
	var slot: int = PRIORITY.find(key) % 4
	return Vector2(JITTER, 0).rotated(PI / 2.0 * slot)


static func dodge(north: bool, key: String) -> Vector2:
	return Vector2(DODGE_R if north else -DODGE_R, 0) + slot_offset(key)


# side: +1 East, -1 West.
static func stack(north: bool, side: int, key: String) -> Vector2:
	return Vector2(STACK_X if north else -STACK_X, STACK_Y * side) + slot_offset(key)


static func moved_in(north: bool, side: int, key: String) -> Vector2:
	return Vector2(STACK_X if north else -STACK_X, MOVE_IN_Y * side) + slot_offset(key)


static func circle(dir: int) -> Vector2:
	return CyclonicUtopianPos.polar(dir, CIRCLE_R)

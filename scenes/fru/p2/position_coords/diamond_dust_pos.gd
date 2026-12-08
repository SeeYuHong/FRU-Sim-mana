# Copyright 2025 by William Craycroft
# All rights reserved.
# This file is released under "GNU General Public License 3.0".
# Please see the LICENSE file that should have been included as part of this package.

# Diamond Dust bot positions (Mana). See docs/p2/diamond_dust_spec.md.
# Angles are degrees clockwise from North; Vector2(x, y): North = +x, East = +y.
# P2 death wall radius = 47.3; 1 diagram px ~ 0.189 sim units.

class_name DiamondDustPos

const SUPPORTS: = ["t1", "t2", "h1", "h2"]
const SPREAD_ANGLE: = {"t1": 0.0, "r2": 45.0, "h2": 90.0, "m2": 135.0,
	"t2": 180.0, "m1": 225.0, "h1": 270.0, "r1": 315.0}
const SPREAD_R: = 20.0

# Kick spots.
const AXE_BAIT_R: = 41.0
const AXE_DROP_R: = 44.6
const AXE_BAIT_IN_R: = 3.0
const SCYTHE_BAIT_R: = 2.0
const SCYTHE_DROP_R: = 6.0
const SCYTHE_DROP_OUT_R: = 19.5

# Knockback groups. Group 1 takes the axis end among W/NW/N/NE.
const GROUP_1: = ["t1", "h1", "m1", "r1"]
const GROUP_1_ENDS: = [270, 315, 0, 45]
const STACK_R: = 7.0
const STACK_JITTER: = 0.8

# Icicles: centres at r 35.4, radius 23.6.
const ICICLE_R: = 35.4

# Sinbound Holy: groups walk the edge, dropping a puddle every 22 degrees.
const EDGE_R: = 42.0
const PUDDLE_STEP: = 22.0
# Twin Silence/Stillness: front = opposite side of the Reflection, behind = just past it.
# FRONT_R + BEHIND_R = FruGlobal.ICE_SLIDE_DISTANCE, so one press goes front <-> behind.
const FRONT_R: = 42.0
const BEHIND_R: = 34.0
const RAY_GATHER_R: = 12.0


static func polar(angle_deg: float, radius: float) -> Vector2:
	var a: = deg_to_rad(angle_deg)
	return Vector2(radius * cos(a), radius * sin(a))


static func angle(key: String, rotated: bool) -> float:
	return SPREAD_ANGLE[key] + (45.0 if rotated else 0.0)


static func spread(key: String, rotated: bool) -> Vector2:
	return polar(angle(key, rotated), SPREAD_R)


# Group stack spot toward its knockback end (`end` = angle of that axis end).
static func stack(key: String, end: float) -> Vector2:
	var slot: = GROUP_1.find(key) if key in GROUP_1 else ["t2", "h2", "m2", "r2"].find(key)
	return polar(end, STACK_R) + Vector2(STACK_JITTER, 0).rotated(PI / 2.0 * slot)


static func group_slot(key: String) -> int:
	return GROUP_1.find(key) if key in GROUP_1 else ["t2", "h2", "m2", "r2"].find(key)


# A group member's spot at angle `deg` on the edge (small per-player offset).
static func edge(key: String, deg: float, radius: float = EDGE_R) -> Vector2:
	return polar(deg, radius) + Vector2(STACK_JITTER, 0).rotated(PI / 2.0 * group_slot(key))


# [group 1 end, group 2 end] for an axis (0, 45, 90 or 135).
static func group_ends(axis: int) -> Array[float]:
	var a: = float(axis)
	var b: = float((axis + 180) % 360)
	if axis in GROUP_1_ENDS:
		return [a, b]
	return [b, a]

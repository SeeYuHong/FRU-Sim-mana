# Copyright 2025 by William Craycroft
# All rights reserved.
# This file is released under "GNU General Public License 3.0".
# Please see the LICENSE file that should have been included as part of this package.

# Cyclonic Break + Utopian Sky bot positions (Mana). See docs/p1/cyclonic_utopian_spec.md.
# Angles are degrees clockwise from North; radius from the boss (origin).
# Vector2(x, y): North = +x, East = +y. 1 Tuufless diagram px ~ 0.172 sim units.

class_name CyclonicUtopianPos

const SUPPORTS: = ["t1", "t2", "h1", "h2"]

# ---- Cyclonic Break (steps 1-5) ----
const CLOCK_R: = 14.0
const CLOCK_ANGLE: = {"t1": 0.0, "r2": 45.0, "h2": 90.0, "m2": 135.0,
	"t2": 180.0, "m1": 225.0, "h1": 270.0, "r1": 315.0}
const ROTATE: = 22.5
# Blue (spread): everyone rotates CW; these three stay in, the rest pull back.
const SPREAD_IN: = ["t1", "m1", "m2"]
const SPREAD_IN_R: = 17.7
const SPREAD_OUT_R: = 26.0
# Red (pairs): supports rotate CCW, DPS CW, meeting in pairs.
const PAIR_SUPPORT_R: = 19.0
const PAIR_DPS_R: = 20.2
# Before the 4th cleave everyone rotates CW (diagram 05).
const CB4_R: = 17.0

# ---- Utopian Sky (steps 6-10) ----
const US_R: = 40.0
# Each role's spot, and the clone (direction) it watches. D3 stands at 300 but watches NW.
const US_ANGLE: = {"t1": 0.0, "t2": 45.0, "h2": 90.0, "m2": 135.0,
	"r2": 180.0, "m1": 225.0, "h1": 270.0, "r1": 300.0}
const US_CLONE_DIR: = {"t1": 0, "t2": 45, "h2": 90, "m2": 135,
	"r2": 180, "m1": 225, "h1": 270, "r1": 315}
const MOVE_IN_R: = 15.0
# Safe sector groups. Group 1 takes the safe direction among N/NW/W/SW.
const GROUP_1: = {"tank": "t1", "healer": "h1", "low_dps": "m1", "high_dps": "r1"}
const GROUP_2: = {"tank": "t2", "healer": "h2", "low_dps": "m2", "high_dps": "r2"}
const GROUP_1_DIRS: = [0, 315, 270, 225]
# Spread ("3.5 tick marks" between tank and DPS ~ 15 degrees).
const SPREAD_TANK_R: = 40.0
const SPREAD_HEALER_R: = 29.0
const SPREAD_DPS_R: = 40.0
const SPREAD_DPS_ANGLE: = 15.0
# Stack.
const STACK_R: = 32.0
const STACK_JITTER: = 0.8


static func polar(angle_deg: float, radius: float) -> Vector2:
	var a: = deg_to_rad(angle_deg)
	return Vector2(radius * cos(a), radius * sin(a))


static func clock(key: String) -> Vector2:
	return polar(CLOCK_ANGLE[key], CLOCK_R)


static func cb_spread(key: String) -> Vector2:
	var r: = SPREAD_IN_R if key in SPREAD_IN else SPREAD_OUT_R
	return polar(CLOCK_ANGLE[key] + ROTATE, r)


static func cb_pair(key: String) -> Vector2:
	if key in SUPPORTS:
		return polar(CLOCK_ANGLE[key] - ROTATE, PAIR_SUPPORT_R)
	return polar(CLOCK_ANGLE[key] + ROTATE, PAIR_DPS_R)


static func cb4(key: String) -> Vector2:
	return polar(CLOCK_ANGLE[key] + ROTATE, CB4_R)


static func utopian(key: String) -> Vector2:
	return polar(US_ANGLE[key], US_R)


static func moved_in(key: String) -> Vector2:
	return polar(US_ANGLE[key], MOVE_IN_R)


# Final spot in the group's safe sector at angle `sector`.
static func safe_spot(key: String, sector: float, spread: bool) -> Vector2:
	var group: Dictionary = GROUP_1 if key in GROUP_1.values() else GROUP_2
	if not spread:
		var slot: int = group.values().find(key)
		return polar(sector, STACK_R) + Vector2(STACK_JITTER, 0).rotated(PI / 2.0 * slot)
	if key == group["tank"]:
		return polar(sector, SPREAD_TANK_R)
	if key == group["healer"]:
		return polar(sector, SPREAD_HEALER_R)
	if key == group["low_dps"]:
		return polar(sector + SPREAD_DPS_ANGLE, SPREAD_DPS_R)
	return polar(sector - SPREAD_DPS_ANGLE, SPREAD_DPS_R)

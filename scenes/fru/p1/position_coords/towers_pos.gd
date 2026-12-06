# Copyright 2025 by William Craycroft
# All rights reserved.
# This file is released under "GNU General Public License 3.0".
# Please see the LICENSE file that should have been included as part of this package.

# P1 Towers bot positions (Mana). See docs/p1/towers_spec.md.
# Vector2(x, y): North = +x, East = +y. `side` = +1 towers East / -1 towers West.

class_name TowersPos

# Fixed casters (North, Center, South tower) and fillers in N -> S priority.
const CASTERS: = ["h1", "h2", "r2"]
const FILLERS: = ["m1", "m2", "r1"]

const TOWER_RADIUS: = 7.7
# Tower centres on the West side (diagram towers_01), mirrored for East.
const TOWER_CENTRES: = [Vector2(20.5, -27.9), Vector2(0.0, -34.7), Vector2(-20.3, -27.9)]
# Soakers spread along x inside the tower.
const SLOT_OFFSETS: = {1: [0.0], 2: [-1.5, 1.5], 3: [-2.5, 0.0, 2.5]}

# Tanks wait on the far side, then go to the edge for Burn Mark.
const TANK_X: = {"t1": 15.0, "t2": -15.0}
const TANK_PRE_Y: = 14.0
const EDGE_Y: = 33.0

# Burnt Strike (fire): wait outside the line, move in, get pushed 30 to the edge.
const OUTSIDE_LINE_Y: = 13.0
const MOVE_IN_Y: = 3.0

# Before the towers: everyone South of the boss, ST North for Powder Mark Trail.
const GATHER: = Vector2(-6.0, 0.0)
const ST_PMT: = Vector2(7.0, 0.0)


static func tower_centre(index: int, side: int) -> Vector2:
	var c: Vector2 = TOWER_CENTRES[index]
	return Vector2(c.x, -c.y * side)


# Soaker `slot` of `count` in tower `index`.
static func tower_spot(index: int, side: int, slot: int, count: int) -> Vector2:
	return tower_centre(index, side) + Vector2(SLOT_OFFSETS[count][slot], 0)


static func tank_spot(key: String, side: int, y: float) -> Vector2:
	return Vector2(TANK_X[key], -side * y)


# Same x as `spot`, at distance `y` from the N-S line on the spot's side.
static func at_line_distance(spot: Vector2, y: float) -> Vector2:
	return Vector2(spot.x, signf(spot.y) * y)


static func gather(key: String) -> Vector2:
	if key == "t2":
		return ST_PMT
	var slot: = Global.ROLE_KEYS.find(key)
	return GATHER + Vector2(0.8, 0).rotated(TAU / 8.0 * slot)

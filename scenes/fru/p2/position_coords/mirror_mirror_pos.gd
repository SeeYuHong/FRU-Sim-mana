# Copyright 2025 by William Craycroft
# All rights reserved.
# This file is released under "GNU General Public License 3.0".
# Please see the LICENSE file that should have been included as part of this package.

# Mirror Mirror bot positions (Mana). See docs/p2/mirror_mirror_spec.md.
# Angles are degrees clockwise from North; Vector2(x, y): North = +x, East = +y.
# P2 death wall radius = 47.3; 1 diagram px ~ 0.189 sim units.

class_name MirrorMirrorPos

const MELEE: = ["t1", "m1", "m2", "t2"]     # tanks at the sides, DPS in between
const RANGED: = ["h1", "r1", "r2", "h2"]

const MIRROR_R: = 47.0          # mirrors sit on the edge
const BOSS_R: = 19.0            # boss pulled opposite the blue mirror
const RED_BOSS_R: = 30.0        # boss pulled toward the melee red mirror

# Fan around the boss (degrees from "outward", the boss's direction from the centre).
const BOSS_FAN: = {"t1": -100.0, "m1": -33.0, "m2": 33.0, "t2": 100.0}
const BOSS_FAN_D: = 6.0
# Fan around a mirror (degrees from "inward", the mirror's direction to the centre).
# Tuufless step 13/14: healers/ranged split left/right mirror-relative facing in
# (H1 left); tanks/melee split left/right boss-relative, i.e. facing out at the red
# mirror (MT left), so the melee side is the mirror image of the ranged one.
const MIRROR_FAN: = {"t1": 75.0, "m1": 30.0, "m2": -30.0, "t2": -75.0,
	"h1": -75.0, "r1": -30.0, "r2": 30.0, "h2": 75.0}
const MIRROR_FAN_D: = 6.5

# Banish III, from diagrams 04a/04b with the melee red mirror at angle 0 and the
# ranged red mirror 90 CW of it: [angle offset, radius].
const SPREAD: = {"t1": [-23.7, 40.6], "m1": [-36.0, 21.6], "m2": [22.0, 23.2], "t2": [7.6, 42.3],
	"h1": [100.4, 14.9], "r1": [120.3, 37.9], "r2": [86.8, 42.6], "h2": [63.0, 33.4]}
const PAIRS: = {"t1": [-28.2, 38.1], "m1": [-28.2, 38.1], "t2": [9.0, 38.0], "m2": [9.0, 38.0],
	"h1": [98.4, 14.6], "r1": [98.4, 14.6], "h2": [62.0, 34.6], "r2": [62.0, 34.6]}
const PAIR_JITTER: = 0.8


static func polar(angle_deg: float, radius: float) -> Vector2:
	var a: = deg_to_rad(angle_deg)
	return Vector2(radius * cos(a), radius * sin(a))


static func mirror_pos(dir: float) -> Vector2:
	return polar(dir, MIRROR_R)


# Spot in the fan around the boss at `boss`.
static func boss_fan(key: String, boss: Vector2) -> Vector2:
	var out: = rad_to_deg(atan2(boss.y, boss.x))
	return boss + polar(out + BOSS_FAN[key], BOSS_FAN_D)


# Spot in the fan around the mirror at angle `dir`.
static func mirror_fan(key: String, dir: float) -> Vector2:
	return mirror_pos(dir) + polar(dir + 180.0 + MIRROR_FAN[key], MIRROR_FAN_D)


# Left/right partner, for the mirrored Banish layout.
const SIDE_SWAP: = {"t1": "t2", "t2": "t1", "m1": "m2", "m2": "m1",
	"h1": "h2", "h2": "h1", "r1": "r2", "r2": "r1"}


# Banish III spot. `melee_dir` = melee red mirror; `sign` = +1 if the ranged red
# mirror is 90 CW of it, -1 if 90 CCW (the layout is mirrored). In the mirrored
# layout everyone keeps the side they stood on at the red mirror (user 2026-12-09),
# so MT/ST, D1/D2, H1/H2, D3/D4 take each other's mirrored spots.
static func banish(key: String, spread: bool, melee_dir: float, sign: float) -> Vector2:
	var e: Array = (SPREAD if spread else PAIRS)[key if sign > 0.0 else SIDE_SWAP[key]]
	var pos: = polar(melee_dir + sign * float(e[0]), float(e[1]))
	if not spread and key in ["m1", "m2", "r1", "r2"]:
		pos += polar(melee_dir + sign * float(e[0]) + 90.0, PAIR_JITTER * 2.0)
	return pos

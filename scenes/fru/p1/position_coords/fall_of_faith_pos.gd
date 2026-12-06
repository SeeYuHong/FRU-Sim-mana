# Copyright 2025 by William Craycroft
# All rights reserved.
# This file is released under "GNU General Public License 3.0".
# Please see the LICENSE file that should have been included as part of this package.

# Fall of Faith bot positions (Mana). See docs/p1/fall_of_faith_spec.md.
# Vector2(x, y): North = +x, East = +y. Boss at the origin.
# Measured from the Tuufless diagrams: 1 diagram px ~ 0.172 sim units.

class_name FallOfFaithPos

const WEST: = -1
const EAST: = 1

# Step 16: conga line South of the boss, West -> East.
const CONGA_ORDER: = ["h1", "h2", "t1", "t2", "m1", "m2", "r1", "r2"]
const CONGA_X: = -11.7
const CONGA_Y_START: = -19.3
const CONGA_SPACING: = 5.5

# Distance from the boss (along the West/East axis) for each spot.
const INNER: = 13.6        # tether 1 (W) / tether 2 (E), and the active tether after the swap
const OUTER: = 20.0        # tether 3 (W) / tether 4 (E) while waiting; lightning outward spread
const STACK: = 22.7        # fire: the other three stack here, toward the edge
const SPREAD_NS: = 6.0     # lightning: North / South spread offset from the tethered player
const STACK_JITTER: = 0.8  # small offsets so stacked bots don't overlap exactly


static func conga(role_key: String) -> Vector2:
	var index: = CONGA_ORDER.find(role_key)
	assert(index != -1, "Unknown role key: %s" % role_key)
	return Vector2(CONGA_X, CONGA_Y_START + CONGA_SPACING * index)


static func inner(side: int) -> Vector2:
	return Vector2(0, INNER * side)


static func outer(side: int) -> Vector2:
	return Vector2(0, OUTER * side)


static func spread_north(side: int) -> Vector2:
	return Vector2(SPREAD_NS, INNER * side)


static func spread_south(side: int) -> Vector2:
	return Vector2(-SPREAD_NS, INNER * side)


# Stack slot 0..2 for fire: one at the stack point, two just North/South of it.
static func stack(side: int, slot: int) -> Vector2:
	var offsets: = [0.0, STACK_JITTER, -STACK_JITTER]
	return Vector2(offsets[slot], STACK * side)

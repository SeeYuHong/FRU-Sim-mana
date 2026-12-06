






extends Node

class_name CTPos


const N: = Vector2(1, 0)
const S: = Vector2(-1, 0)
const E: = Vector2(0, 1)
const W: = Vector2(0, -1)
const NE: = Vector2(1, 1)
const NW: = Vector2(1, -1)
const SE: = Vector2(-1, 1)
const SW: = Vector2(-1, -1)

const FIRST_HG_DODGE: = Vector2(36.3, 28.4)
const FIRST_HG_DODGE_AEROS_PLANT: = Vector2(34.3, 29.4)
const INTER_STACK: = Vector2(30.8, 30.8)

const AERO_SOURCE: = Vector2(39.6, 22.8)
const AERO_TARGET_OFFSET: = Vector2(-3.7, -2.5)
const EARLY_SOAK: = Vector2(24.2, 16.77)
const NS_EXA_DODGE: = Vector2(38.9, 4.0)
const POST_EXA: = Vector2(27.1, 19.1)


const G1_TANK_NE: = Vector2(22.7, 18.2)
const G1_PARTY_NE: = Vector2(20.5, 15.4)
const G2_TANK_NE: = Vector2(18.2, 22.7)
const G2_PARTY_NE: = Vector2(15.4, 20.5)

const G1_TANK_NW: = Vector2(18.2, -22.7)
const G1_PARTY_NW: = Vector2(15.4, -20.5)
const G2_TANK_NW: = Vector2(22.7, -18.2)
const G2_PARTY_NW: = Vector2(20.5, -15.4)

const G1_TANK_SE: = Vector2(-18.2, 22.7)
const G1_PARTY_SE: = Vector2(-15.4, 20.5)
const G2_TANK_SE: = Vector2(-22.7, 18.2)
const G2_PARTY_SE: = Vector2(-20.5, 15.4)

const G1_TANK_SW: = Vector2(-22.7, -18.2)
const G1_PARTY_SW: = Vector2(-20.5, -15.4)
const G2_TANK_SW: = Vector2(-18.2, -22.7)
const G2_PARTY_SW: = Vector2(-15.4, -20.5)






const T1_SPREAD_NE: = Vector2(37.3, 24.1)
const T2_SPREAD_NE: = Vector2(18, 40)
const H1_SPREAD_NE: = Vector2(14.1, 0)
const H2_SPREAD_NE: = Vector2(0, 14.1)
const M1_SPREAD_NE: = Vector2(0, -14)
const M2_SPREAD_NE: = Vector2(-14, 0)
const R1_SPREAD_NE: = Vector2(29, -29)
const R2_SPREAD_NE: = Vector2(-29, 29)

const T1_SPREAD_NW: = Vector2(18, -40)
const T2_SPREAD_NW: = Vector2(37.3, -24.1)
const H1_SPREAD_NW: = Vector2(0, -14.1)
const H2_SPREAD_NW: = Vector2(14.1, 0)
const M1_SPREAD_NW: = Vector2(-14, 0)
const M2_SPREAD_NW: = Vector2(0, 14)
const R1_SPREAD_NW: = Vector2(-29, -29)
const R2_SPREAD_NW: = Vector2(29, 29)


const AM_STACK_LEFT: = Vector2(8, 0)
const AM_STACK_RIGHT: = Vector2(-8, 0)

const AM_TANK: = Vector2(0, -22)
const MID: = Vector2(0, 0)


const RS1: = Vector2(0.3, 0.2)
const RS2: = Vector2(0.15, -0.28)
const RS3: = Vector2(-0.2, 0.1)


const PRE_HG_1_NW: = {
	"r_aero_sw": FIRST_HG_DODGE * SW, "r_aero_se": FIRST_HG_DODGE * SE, 
	"r_ice_w": Vector2(0, -30), "r_ice_e": Vector2(0, 30), 
	"b_erupt": FIRST_HG_DODGE * NW, "b_ice": FIRST_HG_DODGE * SE + RS1, 
	"b_ud": FIRST_HG_DODGE * SE + RS2, "b_water": FIRST_HG_DODGE * SE + RS3
}

const PRE_HG_1_NE: = {
	"r_aero_sw": FIRST_HG_DODGE * SW, "r_aero_se": FIRST_HG_DODGE * SE, 
	"r_ice_w": Vector2(0, -30), "r_ice_e": Vector2(0, 30), 
	"b_erupt": FIRST_HG_DODGE * NE, "b_ice": FIRST_HG_DODGE * SW + RS1, 
	"b_ud": FIRST_HG_DODGE * SW + RS2, "b_water": FIRST_HG_DODGE * SW + RS3
}


const PRE_HG_1_NW_AEROS_PLANT: = {
	"r_aero_sw": FIRST_HG_DODGE * SW, "r_aero_se": FIRST_HG_DODGE * SE, 
	"r_ice_w": Vector2(0, -30), "r_ice_e": Vector2(0, 30), 
	"b_erupt": FIRST_HG_DODGE * NW, "b_ice": FIRST_HG_DODGE_AEROS_PLANT * SE + RS1, 
	"b_ud": FIRST_HG_DODGE_AEROS_PLANT * SE + RS2, "b_water": FIRST_HG_DODGE_AEROS_PLANT * SE + RS3
}

const PRE_HG_1_NE_AEROS_PLANT: = {
	"r_aero_sw": FIRST_HG_DODGE * SW, "r_aero_se": FIRST_HG_DODGE * SE, 
	"r_ice_w": Vector2(0, -30), "r_ice_e": Vector2(0, 30), 
	"b_erupt": FIRST_HG_DODGE * NE, "b_ice": FIRST_HG_DODGE_AEROS_PLANT * SW + RS1, 
	"b_ud": FIRST_HG_DODGE_AEROS_PLANT * SW + RS2, "b_water": FIRST_HG_DODGE_AEROS_PLANT * SW + RS3
}


const POST_HG_1_NW: = {
	"r_aero_sw": AERO_SOURCE * SW, "r_aero_se": AERO_SOURCE * SE, 
	"b_ice": (AERO_SOURCE + AERO_TARGET_OFFSET) * SE + RS1, 
	"b_ud": (AERO_SOURCE + AERO_TARGET_OFFSET) * SE + RS2, 
	"b_water": (AERO_SOURCE + AERO_TARGET_OFFSET) * SE + RS3
}
const POST_HG_1_NE: = {
	"r_aero_sw": AERO_SOURCE * SW, "r_aero_se": AERO_SOURCE * SE, 
	"b_ice": (AERO_SOURCE + AERO_TARGET_OFFSET) * SW + RS1, 
	"b_ud": (AERO_SOURCE + AERO_TARGET_OFFSET) * SW + RS2, 
	"b_water": (AERO_SOURCE + AERO_TARGET_OFFSET) * SW + RS3
}


const PUDDLE_DODGE: = {
	"r_ice_w": Vector2(4, -36), "r_ice_e": Vector2(4, 36), 
}


const POST_KB_NW: = {
	"r_aero_sw": Vector2(-42.71, -16.77), "r_aero_se": Vector2(-42.71, 16.77), 
	"r_ice_w": INTER_STACK * NW, "r_ice_e": Vector2(-7.5, 45.3), 
	"b_erupt": INTER_STACK * NW + RS1, "b_ice": INTER_STACK * NW + RS2, 
	"b_ud": INTER_STACK * NW + RS3, "b_water": INTER_STACK * NW - RS1
}
const POST_KB_NE: = {
	"r_aero_sw": Vector2(-42.71, -16.77), "r_aero_se": Vector2(-42.71, 16.77), 
	"r_ice_w": Vector2(-7.5, -45.3), "r_ice_e": INTER_STACK * NE, 
	"b_erupt": INTER_STACK * NE + RS1, "b_ice": INTER_STACK * NE + RS2, 
	"b_ud": INTER_STACK * NE + RS3, "b_water": INTER_STACK * NE - RS1
}



const POST_HG_2_NW: = {
	"r_aero_sw": EARLY_SOAK * SW, "r_aero_se": EARLY_SOAK * SE, 
	"r_ice_e": INTER_STACK * NE
}

const POST_HG_2_NE: = {
	"r_aero_sw": EARLY_SOAK * SW, "r_aero_se": EARLY_SOAK * SE, 
	"r_ice_w": INTER_STACK * NW
}





const POST_UD_E: = {
	"r_ice_w": NS_EXA_DODGE * NW, "r_ice_e": NS_EXA_DODGE * NW + RS1, 
	"b_erupt": Vector2(43, -15.1), "b_ice": Vector2(43, -15.1), 
	"b_ud": NS_EXA_DODGE * NW + RS2, "b_water": NS_EXA_DODGE * NW + RS3
}
const POST_UD_W: = {
	"r_ice_w": NS_EXA_DODGE * NE, "r_ice_e": NS_EXA_DODGE * NE + RS1, 
	"b_erupt": NS_EXA_DODGE * NE + RS2, "b_ice": NS_EXA_DODGE * NE + RS3, 
	"b_ud": Vector2(43, 15.1), "b_water": Vector2(43, 15.1)
}


const POST_EARLY_SOAK_E: = {
	"r_aero_sw": NS_EXA_DODGE * SW, "r_aero_se": NS_EXA_DODGE * SW + RS1
}
const POST_EARLY_SOAK_W: = {
	"r_aero_sw": NS_EXA_DODGE * SE, "r_aero_se": NS_EXA_DODGE * SE + RS1
}





const POST_HG_3_E: = {
	"b_erupt": "r_ice_w", "b_ice": Vector2(-10, -29.6)
}
const POST_HG_3_W: = {
	"b_ud": "r_ice_e", "b_water": Vector2(-10, 29.6)
}




const POST_EXA_2_E: = {
	"r_aero_sw": Vector2(0, 20), "r_aero_se": Vector2(0, 20) + RS1, 
	"r_ice_w": Vector2(0, 20) + RS2, "r_ice_e": Vector2(0, 20) + RS3, 
	"b_ud": "r_ice_e", "b_water": "r_aero_se"
}
const POST_EXA_2_W: = {
	"r_aero_sw": Vector2(0, -20), "r_aero_se": Vector2(0, -20) + RS1, 
	"r_ice_w": Vector2(0, -20) + RS2, "r_ice_e": Vector2(0, -20) + RS3, 
	"b_erupt": "r_ice_w", "b_ice": "r_aero_sw"
}


const POST_EXA_3_REF: = [POST_EXA_3_NW, POST_EXA_3_NE, POST_EXA_3_SE, POST_EXA_3_SW]




const POST_EXA_3_NE: = {
	"r_aero_sw": Vector2(21.5, 12), "r_aero_se": Vector2(21.5, 12) + RS1, 
	"r_ice_w": Vector2(21.5, 12) + RS2, "r_ice_e": Vector2(21.5, 12) + RS3, 
	"b_erupt": Vector2(22.3, -11.4), "b_ice": "r_aero_sw", 
}
const POST_EXA_3_NW: = {
	"r_aero_sw": Vector2(21.5, -12), "r_aero_se": Vector2(21.5, -12) + RS1, 
	"r_ice_w": Vector2(21.5, -12) + RS2, "r_ice_e": Vector2(21.5, -12) + RS3, 
	"b_ud": Vector2(22.3, 11.4), "b_water": "r_aero_se"
}
const POST_EXA_3_SE: = {
	"r_aero_sw": Vector2(-21.5, 12), "r_aero_se": Vector2(-21.5, 12) + RS1, 
	"r_ice_w": Vector2(-21.5, 12) + RS2, "r_ice_e": Vector2(-21.5, 12) + RS3, 
	"b_erupt": Vector2(-22.3, -11.4), "b_ice": "r_aero_sw", 
}
const POST_EXA_3_SW: = {
	"r_aero_sw": Vector2(-21.5, -12), "r_aero_se": Vector2(-21.5, -12) + RS1, 
	"r_ice_w": Vector2(-21.5, -12) + RS2, "r_ice_e": Vector2(-21.5, -12) + RS3, 
	"b_ud": Vector2(-22.3, 17.4), "b_water": "r_aero_se"
}


const POST_EXA_4_REF: = [POST_EXA_4_NW, POST_EXA_4_NE, POST_EXA_4_SE, POST_EXA_4_SW]
const POST_EXA_4_NE: = {
	"r_aero_sw": POST_EXA * NE, "r_aero_se": POST_EXA * NE + RS1, 
	"r_ice_w": POST_EXA * NE + RS2, "r_ice_e": POST_EXA * NE + RS3, 
	"b_erupt": POST_EXA * NE - RS1, "b_ice": Vector2(-2, 2), 
	"b_ud": POST_EXA * NE - RS2
}
const POST_EXA_4_NW: = {
	"r_aero_sw": POST_EXA * NW, "r_aero_se": POST_EXA * NW + RS1, 
	"r_ice_w": POST_EXA * NW + RS2, "r_ice_e": POST_EXA * NW + RS3, 
	"b_erupt": POST_EXA * NW - RS1, 
	"b_ud": POST_EXA * NW - RS2, "b_water": Vector2(-2, -2)
}

const POST_EXA_4_SE: = {
	"r_aero_sw": POST_EXA * SE, "r_aero_se": POST_EXA * SE + RS1, 
	"r_ice_w": POST_EXA * SE + RS2, "r_ice_e": POST_EXA * SE + RS3, 
	"b_erupt": POST_EXA * SE - RS1, 
	"b_ud": POST_EXA * SE - RS2
}

const POST_EXA_4_SW: = {
	"r_aero_sw": POST_EXA * SW, "r_aero_se": POST_EXA * SW + RS1, 
	"r_ice_w": POST_EXA * SW + RS2, "r_ice_e": POST_EXA * SW + RS3, 
	"b_erupt": POST_EXA * SW - RS1, 
	"b_ud": POST_EXA * SW - RS2
}





const POST_SOAK_TARGET_REF = [POST_SOAK_TARGET_NW, POST_SOAK_TARGET_NE, POST_SOAK_TARGET_SE, POST_SOAK_TARGET_SW]
const POST_SOAK_TARGET_NE: = {
	"b_ud": Vector2(22.3, 12.4), 
	"b_ice": Vector2(-2, 2), 
	"b_water": Vector2(-2, 20)
}
const POST_SOAK_TARGET_NW: = {
	"b_erupt": Vector2(22.3, -12.4), 
	"b_ice": Vector2(-2, -20), 
	"b_water": Vector2(-2, -2)
}
const POST_SOAK_TARGET_SE: = {
	"b_ud": Vector2(-22.3, 11.4), 
	"b_ice": POST_EXA * SE - RS3, 
	"b_water": Vector2(-33, 0)
}
const POST_SOAK_TARGET_SW: = {
	"b_erupt": Vector2(-22.3, -12.4), 
	"b_water": POST_EXA * SW - RS3, 
	"b_ice": Vector2(-33, 0)
}

const REWIND_REF: = [REWIND_NW, REWIND_NE, REWIND_SE, REWIND_SW]
const REWIND_NE: = {
	"t1": G1_TANK_NE, "t2": G2_TANK_NE, 
	"m1": G1_PARTY_NE, "r1": G1_PARTY_NE + RS1, "h1": G1_PARTY_NE + RS2, 
	"m2": G2_PARTY_NE, "r2": G2_PARTY_NE + RS1, "h2": G2_PARTY_NE + RS2
}
const REWIND_SE: = {
	"t1": G1_TANK_SE, "t2": G2_TANK_SE, 
	"m1": G1_PARTY_SE, "m2": G2_PARTY_SE, 
	"r1": G1_PARTY_SE + RS1, "r2": G2_PARTY_SE + RS1, 
	"h1": G1_PARTY_SE + RS2, "h2": G2_PARTY_SE + RS2
}
const REWIND_NW: = {
	"t1": G1_TANK_NW, "t2": G2_TANK_NW, 
	"m1": G1_PARTY_NW, "m2": G2_PARTY_NW, 
	"r1": G1_PARTY_NW + RS1, "r2": G2_PARTY_NW + RS1, 
	"h1": G1_PARTY_NW + RS2, "h2": G2_PARTY_NW + RS2
}
const REWIND_SW: = {
	"t1": G1_TANK_SW, "t2": G2_TANK_SW, 
	"m1": G1_PARTY_SW, "m2": G2_PARTY_SW, 
	"r1": G1_PARTY_SW + RS1, "r2": G2_PARTY_SW + RS1, 
	"h1": G1_PARTY_SW + RS2, "h2": G2_PARTY_SW + RS2
}

const JUMP_SPREAD_NE: = {
	"t1": T1_SPREAD_NE, "t2": T2_SPREAD_NE, 
	"m1": M1_SPREAD_NE, "m2": M2_SPREAD_NE, 
	"r1": R1_SPREAD_NE, "r2": R2_SPREAD_NE, 
	"h1": H1_SPREAD_NE, "h2": H2_SPREAD_NE
}
const JUMP_SPREAD_NW: = {
	"t1": T1_SPREAD_NW, "t2": T2_SPREAD_NW, 
	"m1": M1_SPREAD_NW, "m2": M2_SPREAD_NW, 
	"r1": R1_SPREAD_NW, "r2": R2_SPREAD_NW, 
	"h1": H1_SPREAD_NW, "h2": H2_SPREAD_NW
}

const AKH_MORN: = {
	"t1": AM_STACK_LEFT, "t2": AM_STACK_RIGHT, 
	"m1": AM_STACK_LEFT + RS1, "m2": AM_STACK_RIGHT + RS1, 
	"r1": AM_STACK_LEFT + RS2, "r2": AM_STACK_RIGHT + RS2, 
	"h1": AM_STACK_LEFT + RS3, "h2": AM_STACK_RIGHT + RS3
}


const AKH_MORN_7_1_T1: = {
	"t1": AM_TANK, "t2": MID, "h1": MID + RS1, "h2": MID + RS2, 
	"m1": MID + RS3, "m2": MID - RS1, "r1": MID - RS2, "r2": MID - RS3
}

const AKH_MORN_7_1_T2: = {
	"t1": MID, "t2": AM_TANK, "h1": MID + RS1, "h2": MID + RS2, 
	"m1": MID + RS3, "m2": MID - RS1, "r1": MID - RS2, "r2": MID - RS3
}

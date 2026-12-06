






extends Node

class_name FBPos


const NE: = Vector2(1, 1)
const NW: = Vector2(1, -1)
const SE: = Vector2(-1, 1)
const SW: = Vector2(-1, -1)




const COS_NNE = 2.77
const SIN_NNE = 1.15

const EXA_DODGES = {
	"ene": Vector2(SIN_NNE, COS_NNE), "wsw": Vector2(SIN_NNE, COS_NNE) * SW, 
	"sse": Vector2(COS_NNE, SIN_NNE) * SE, "nnw": Vector2(COS_NNE, SIN_NNE) * NW, 
}


const EAST_DODGE_PATTERN = ["wsw", "ene", "sse", "nnw", "ene", "wsw"]
const WEST_DODGE_PATTERN = ["ene", "wsw", "sse", "nnw", "wsw", "ene"]



const AM_STACK_LEFT: = Vector2(-14.6, -9.6)
const AM_STACK_RIGHT: = Vector2(-14.6, 9.6)


const RS1: = Vector2(0.1, 0.2)
const RS2: = Vector2(0.15, -0.08)
const RS3: = Vector2(-0.2, 0.1)


const AKH_MORN_SOUTH: = {
	"t1": AM_STACK_LEFT, "t2": AM_STACK_RIGHT, 
	"m1": AM_STACK_LEFT + RS1, "m2": AM_STACK_RIGHT + RS1, 
	"r1": AM_STACK_LEFT + RS2, "r2": AM_STACK_RIGHT + RS2, 
	"h1": AM_STACK_LEFT + RS3, "h2": AM_STACK_RIGHT + RS3
}

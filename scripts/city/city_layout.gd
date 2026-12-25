extends RefCounted
const ROADS := [-240.0,-120.0,0.0,120.0,240.0]
const GARAGE := Vector3(-240,0,240)
const BANK := Vector3(0,0,240)
const OFFICE := Vector3(-120,0,240)
const RECYCLING := Vector3(240,0,-240)
const BINS := [Vector3(-233,0,180),Vector3(-233,0,60),Vector3(-113,0,60),Vector3(-113,0,-60),Vector3(7,0,-60),Vector3(127,0,-60)]
const RACE := [Vector3(-240,0,-120),Vector3(-240,0,-240),Vector3(0,0,-240),Vector3(240,0,-240),Vector3(240,0,0),Vector3(240,0,240),Vector3(0,0,240),Vector3(-240,0,240)]

static func on_road(at: Vector3) -> bool:
	if absf(at.x)>270 or absf(at.z)>270: return false
	for line in ROADS:
		if absf(at.x-line)<9 or absf(at.z-line)<9: return true
	return false

static func nearest_node(at: Vector3) -> Vector3:
	var x: float = ROADS[0]
	var z: float = ROADS[0]
	for line in ROADS:
		if absf(at.x-line)<absf(at.x-x): x = line
		if absf(at.z-line)<absf(at.z-z): z = line
	return Vector3(x,0,z)

static func route(from: Vector3, to: Vector3) -> Array[Vector3]:
	var a := nearest_node(from)
	var b := nearest_node(to)
	var result: Array[Vector3] = [from,a]
	var current := a
	while absf(current.x-b.x)>1:
		current.x += signf(b.x-current.x)*120
		result.append(current)
	while absf(current.z-b.z)>1:
		current.z += signf(b.z-current.z)*120
		result.append(current)
	result.append(to)
	return result

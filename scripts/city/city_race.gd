extends RefCounted
signal finished
const Layout = preload("res://scripts/city/city_layout.gd")
var phase := "idle"
var countdown := 3.0
var elapsed := 0.0
var next_gate := 0
var last_position := Vector3.ZERO
var id := ""
var result_paid := false

func start(race_id: String, at: Vector3) -> void:
	id = race_id
	phase = "countdown"
	countdown = 3.0
	elapsed = 0.0
	next_gate = 0
	result_paid = false
	last_position = at

func step(delta: float, at: Vector3) -> void:
	if phase in ["idle","finished"]: return
	if phase == "countdown":
		countdown = maxf(0,countdown-delta)
		last_position = at
		if countdown == 0: phase = "running"
		return
	var before := elapsed
	elapsed += delta
	var gate: Vector3 = Layout.RACE[next_gate]
	var start := Vector2(last_position.x,last_position.z)
	var end := Vector2(at.x,at.z)
	var target := Vector2(gate.x,gate.z)
	var closest := Geometry2D.get_closest_point_to_segment(target,start,end)
	var approach: Vector3 = gate-(Layout.RACE[next_gate-1] if next_gate>0 else Vector3(-240,0,230))
	var movement := at-last_position
	if closest.distance_to(target)<=12 and at.y<2 and at.y>-.2 and movement.dot(approach)>0:
		next_gate += 1
		if next_gate == Layout.RACE.size():
			var fraction := clampf(start.distance_to(closest)/maxf(.001,start.distance_to(end)),0,1)
			elapsed = before+delta*fraction
			phase = "finished"
			finished.emit()
	last_position = at

static func format_time(seconds: float) -> String:
	var ms := roundi(maxf(0,seconds)*1000)
	return "%02d:%02d.%03d" % [ms/60000,(ms/1000)%60,ms%1000]

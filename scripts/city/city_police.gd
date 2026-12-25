extends CharacterBody3D
const Layout = preload("res://scripts/city/city_layout.gd")
var city: Node3D
var path: Array[Vector3] = []
var refresh := 0.0
var patrol_index := 2
var contact := 0.0
var lights: MeshInstance3D
func _ready() -> void:
	position = Vector3(0,.04,-240)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.8,1.3,4)
	collision.shape = shape
	collision.position.y = .65
	add_child(collision)
	var car = preload("res://scripts/vehicles/placeholder_car.gd").new()
	add_child(car)
	car.position.y = -.105
	var state = preload("res://scripts/customization/vehicle_customization.gd").new()
	state.body_color = Color("e3e5dd")
	state.wheel_color = Color("27313d")
	state.film = 3
	state.film_intensity = .7
	car.apply_customization(state)
	var bar := BoxMesh.new()
	bar.size = Vector3(1,.16,.3)
	lights = MeshInstance3D.new()
	lights.mesh = bar
	lights.position.y = 1.53
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color("467be8")
	lights.material_override = material
	add_child(lights)
func _physics_process(delta: float) -> void:
	if city == null or city.suspended(): return
	var wanted: bool = city.profile.data.heat>0
	refresh -= delta
	if refresh<=0:
		refresh = 1.5
		var target: Vector3 = city.driver.position if wanted else Layout.RACE[patrol_index]
		path = Layout.route(position,target)
		if path.size()>0: path.pop_front()
	if not path.is_empty():
		var target := path[0]
		var direction := Vector3(target.x-position.x,0,target.z-position.z)
		if direction.length()<4:
			path.pop_front()
			if path.is_empty() and not wanted: patrol_index = (patrol_index+1)%Layout.RACE.size()
		else:
			direction = direction.normalized()
			rotation.y = atan2(-direction.x,-direction.z)
			velocity.x = direction.x*(22.0 if wanted else 10.0)
			velocity.z = direction.z*(22.0 if wanted else 10.0)
			velocity.y = -.5 if is_on_floor() else velocity.y-18*delta
			move_and_slide()
	var distance := position.distance_to(city.driver.position)
	contact = contact+delta if wanted and distance<8 and absf(city.driver.speed)<2 else 0
	if contact>4:
		contact = 0
		city.police_stop()
	var flashing := StandardMaterial3D.new() if lights.material_override == null else lights.material_override
	flashing.albedo_color = Color("e74e51") if wanted and fmod(Time.get_ticks_msec()/1000.0,.6)<.3 else Color("467be8")
	lights.material_override = flashing

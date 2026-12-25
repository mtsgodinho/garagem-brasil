extends Node3D
signal garage_requested
signal photo_requested
signal vitals_changed
const Layout = preload("res://scripts/city/city_layout.gd")
const Driver = preload("res://scripts/driving/vehicle_driver.gd")
const Jobs = preload("res://scripts/city/city_jobs.gd")
const Race = preload("res://scripts/city/city_race.gd")
var customization: Resource
var profile: RefCounted
var driver: CharacterBody3D
var camera: Camera3D
var world: WorldEnvironment
var district: Node3D
var jobs := Jobs.new()
var race := Race.new()
var hud: CanvasLayer
var police: CharacterBody3D
var paused := false
var photo_mode := false
var camera_mode := 0
var navigation := Layout.OFFICE
var navigation_label := "Central de trabalhos"
var beacon: MeshInstance3D
var gate_markers: Array[Node3D] = []
var heat_timer := 0.0
var passenger: Node3D
var cargo: Node3D
var cargo_box: MeshInstance3D
var cargo_trash: Node3D
var pickup_person: Node3D
var last_position := Vector3.ZERO
func _ready() -> void:
	name = "OpenCity"
	process_physics_priority = 20
	world = WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color("5988ad")
	sky_material.sky_horizon_color = Color("d8dbcc")
	sky_material.ground_bottom_color = Color("5f7456")
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("d6dfdf")
	environment.ambient_light_energy = .62
	environment.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	world.environment = environment
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48,-35,0)
	sun.light_color = Color("ffe9cd")
	sun.light_energy = 1.05
	sun.shadow_enabled = true
	sun.shadow_opacity = .65
	sun.directional_shadow_max_distance = 80
	add_child(sun)
	district = preload("res://scripts/city/city_world.gd").new()
	add_child(district)
	driver = Driver.new()
	driver.customization = customization
	driver.economy = profile
	driver.spawn_position = Vector3(-240,.04,230)
	driver.road_checker = Layout.on_road
	driver.vitals_changed.connect(func(): vitals_changed.emit())
	add_child(driver)
	last_position = driver.position
	camera = Camera3D.new()
	camera.current = true
	camera.fov = 64
	add_child(camera)
	jobs.profile = profile
	jobs.notice.connect(show_notice)
	jobs.changed.connect(refresh_props)
	race.finished.connect(finish_race)
	hud = preload("res://scripts/city/city_ui.gd").new()
	hud.city = self
	add_child(hud)
	police = preload("res://scripts/city/city_police.gd").new()
	police.city = self
	add_child(police)
	beacon = MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = .15
	mesh.bottom_radius = .15
	mesh.height = 18
	beacon.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("edc65d")
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	beacon.material_override = material
	beacon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(beacon)
	for i in Layout.RACE.size():
		var gate := Node3D.new()
		gate.position = Layout.RACE[i]
		add_child(gate)
		for x in [-10,10]: district.box("RaceFlag",Vector3(.3,4,.3),Vector3(x,2,0),material,false,gate)
		var sign := Label3D.new()
		sign.text = "CHEGADA" if i == 7 else "CHECKPOINT %d" % (i+1)
		sign.font_size = 56
		sign.pixel_size = .02
		sign.position.y = 4.5
		sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		gate.add_child(sign)
		gate.hide()
		gate_markers.append(gate)
	pickup_person = person(Vector3(240,.1,3),self)
	passenger = person(Vector3(.4,.1,-.1),driver.visual)
	passenger.scale = Vector3(.75,.75,.75)
	cargo = Node3D.new()
	driver.add_child(cargo)
	cargo_box = district.box("Cargo",Vector3(1.0,.55,.65),Vector3(0,1.75,.5),district.mat("cargo","ad925c"),false,cargo)
	cargo_trash = Node3D.new()
	cargo.add_child(cargo_trash)
	for i in 4:
		var sack := MeshInstance3D.new()
		var shape := SphereMesh.new()
		shape.radius = .24
		shape.height = .5
		shape.radial_segments = 10
		shape.rings = 5
		sack.mesh = shape
		sack.position = Vector3(-.26+(i%2)*.52,1.75,.3+(i/2)*.48)
		sack.material_override = district.mat("trash","252b31")
		cargo_trash.add_child(sack)
	refresh_props()
	update_camera(1)
	if profile.blocked: show_notice(profile.message)
func person(at: Vector3, parent: Node3D) -> Node3D:
	var node := Node3D.new()
	node.position = at
	parent.add_child(node)
	var mesh := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = .23
	capsule.height = 1.65
	mesh.mesh = capsule
	mesh.position.y = .84
	mesh.material_override = district.mat("person","b27054")
	node.add_child(mesh)
	return node
func suspended() -> bool:
	return paused or photo_mode or (hud != null and (hud.panel.visible or hud.result.visible))
func sync_controls() -> void:
	if driver == null: return
	driver.controls_enabled = not suspended() and race.phase in ["idle","running"]
	if not driver.controls_enabled:
		driver.nitro_active = false
		driver.flame.hide()
func set_paused(value: bool) -> void:
	paused = value
	if value: hud.open("help")
	else: hud.close()
	sync_controls()
func _physics_process(delta: float) -> void:
	if not suspended():
		jobs.step(delta,driver.position,driver.speed)
		if race.phase in ["countdown","running"]:
			if driver.position.distance_to(last_position)>25: cancel_activity("Tentativa encerrada por reposicionamento.")
			else: race.step(delta,driver.position)
		if profile.data.heat>0:
			heat_timer = heat_timer+delta if driver.position.distance_to(police.position)>110 else 0.0
			if heat_timer>35:
				profile.set_heat(int(profile.data.heat)-1)
				heat_timer = 0
	last_position = driver.position
	sync_controls()
func _process(delta: float) -> void:
	if driver == null or hud == null: return
	if not photo_mode: update_camera(delta)
	beacon.position = target_position()+Vector3(0,9,0)
	for i in gate_markers.size(): gate_markers[i].visible = race.phase in ["countdown","running"] and i == race.next_gate
	hud.refresh()
func target_position() -> Vector3:
	if race.phase in ["countdown","running"]: return Layout.RACE[race.next_gate]
	return jobs.target() if not jobs.active.is_empty() else navigation
func update_camera(delta: float) -> void:
	var offset := Vector3(0,3.8,8.5) if camera_mode == 0 else Vector3(0,1.2,-1.05)
	var desired: Vector3 = driver.global_position+driver.global_basis*offset
	camera.global_position = desired if camera_mode == 1 else camera.global_position.lerp(desired,1-exp(-8*delta))
	camera.look_at(driver.global_position+driver.global_basis*Vector3(0,1,-6))
func show_notice(text: String) -> void:
	if hud != null: hud.report(text)
func refresh_props() -> void:
	district.refresh_bins(jobs.available)
	if passenger == null: return
	var occupied: bool = not jobs.active.is_empty() and jobs.active.kind == "uber" and jobs.active.stage>0
	passenger.visible = occupied
	pickup_person.visible = not occupied
	cargo.visible = not jobs.active.is_empty() and jobs.active.kind != "uber" and jobs.active.stage>0
	cargo_trash.visible = cargo.visible and jobs.active.kind == "garbage"
	cargo_box.visible = cargo.visible and jobs.active.kind != "garbage"
func accept_job(kind: String) -> bool:
	if race.phase != "idle":
		show_notice("Encerre a corrida antes de aceitar um emprego.")
		return false
	return jobs.accept(kind)
func navigate(place: String) -> void:
	navigation = Layout.BANK if place == "bank" else Layout.GARAGE
	navigation_label = "Banco Aurora" if place == "bank" else "Oficina"
func near_service(place: String) -> bool:
	var at := Layout.BANK if place == "bank" else Layout.GARAGE
	return driver.position.distance_to(at)<20 and absf(driver.speed)<.5
func buy_part(key: String, account: String) -> bool:
	if not near_service("garage") or race.phase != "idle":
		profile.message = "Pare junto à oficina, fora de uma corrida, para instalar peças."
		return false
	if key not in profile.data.inventory and not profile.buy(key,account): return false
	if not profile.equip(customization.performance_level if key == "nitro" else profile.CATALOG[key].level,true if key == "nitro" else customization.nitro_enabled): return false
	driver.visual.apply_customization(customization)
	vitals_changed.emit()
	profile.message = "Peça instalada e mantida no inventário."
	return true
func repair_cost() -> int:
	return preload("res://scripts/economy/vehicle_service.gd").cost(customization)
func repair(account: String = "bank") -> bool:
	if not near_service("garage"):
		navigate("garage")
		show_notice("Pare na oficina para reparar. Local marcado no GPS.")
		return false
	if race.phase != "idle": cancel_activity()
	var cost := repair_cost()
	if not driver.service(account):
		show_notice(profile.message)
		return false
	show_notice("Carro reparado e nitro recarregado: "+profile.money(cost))
	return true
func start_race() -> bool:
	if not near_service("garage") or customization.vehicle_health<=0:
		show_notice("A corrida começa na oficina. Pare ali com o motor funcionando.")
		navigate("garage")
		return false
	if not jobs.active.is_empty() or race.phase != "idle":
		show_notice("Encerre o serviço ou a tentativa atual antes de se inscrever.")
		return false
	var id: String = profile.enter_race()
	if id.is_empty():
		show_notice(profile.message)
		return false
	driver.reset_vehicle()
	last_position = driver.position
	race.start(id,driver.position)
	sync_controls()
	show_notice("3, 2, 1… Complete os 8 checkpoints em ordem. Inscrição sem reembolso.")
	return true
func finish_race() -> void:
	if race.phase != "finished": return
	driver.speed = 0
	driver.velocity = Vector3.ZERO
	if not race.result_paid: race.result_paid = profile.reward(race.id,90000,"cash","Premiação da corrida",race.elapsed)
	var note: String = "Corrida concluída • prêmio "+profile.money(90000) if race.result_paid else "Pagamento pendente: "+profile.message
	hud.result_text.text = note+"\nTempo: "+Race.format_time(race.elapsed)+"\nRecorde: "+Race.format_time(profile.data.best_race)
	hud.result.show()
	sync_controls()
func close_result() -> void:
	if not race.result_paid:
		show_notice("A premiação ainda não foi salva. Tente gravá-la novamente.")
		return
	race.phase = "idle"
	hud.result.hide()
	sync_controls()
func cancel_activity(text: String = "Atividade encerrada sem prêmio; inscrição não reembolsada.") -> void:
	if race.phase == "finished" and not race.result_paid:
		show_notice("Resolva a premiação pendente antes de sair.")
		return
	jobs.cancel(text)
	race.phase = "idle"
	hud.result.hide()
	sync_controls()
func rescue() -> void:
	cancel_activity("Guincho acionado. Serviço e tentativa encerrados.")
	driver.reset_vehicle()
	if customization.vehicle_health<=0:
		customization.vehicle_health = 35
		customization.nitro_charge = 0
		driver.visual.apply_customization(customization)
		vitals_changed.emit()
		show_notice("Assistência básica: motor a 35%, sem recarga. Reparo completo é pago.")
	last_position = driver.position
	update_camera(1)
func police_stop() -> void:
	if profile.data.heat<=0: return
	if profile.fine(30000):
		cancel_activity("Abordagem policial: atividade encerrada e multa cobrada.")
		driver.reset_vehicle()
		last_position = driver.position
		police.position = Vector3(0,.04,-240)
		heat_timer = 0
	else: show_notice(profile.message)
func ask_photo() -> void:
	if hud.panel.visible or hud.result.visible: return
	photo_requested.emit()
func ask_garage() -> void:
	if race.phase == "finished" and not race.result_paid:
		show_notice("Tente salvar a premiação pendente antes de voltar.")
		return
	garage_requested.emit()
func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo or photo_mode: return
	if event.keycode == KEY_ESCAPE:
		if hud.panel.visible: hud.close()
		elif not hud.result.visible: set_paused(true)
		return
	if hud.panel.visible or hud.result.visible: return
	match event.keycode:
		KEY_J: hud.open("jobs")
		KEY_B: hud.open("bank")
		KEY_L: hud.open("shop")
		KEY_M: hud.minimap.toggle()
		KEY_E: jobs.interact(driver.position,driver.speed)
		KEY_R: rescue()
		KEY_P: ask_photo()
		KEY_C:
			camera_mode = (camera_mode+1)%2
			update_camera(1)

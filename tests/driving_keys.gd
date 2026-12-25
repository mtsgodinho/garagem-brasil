extends SceneTree
var checks := 0
var failed := false
var gui_arrows := 0
const KEYS := [KEY_W,KEY_S,KEY_A,KEY_D,KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT]
func _initialize() -> void: call_deferred("run")
func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok and not failed:
		failed = true
		push_error(text)
		quit(1)
func key(code: int, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()
func release() -> void:
	for code in KEYS: key(code,false)
func frames(n: int) -> void:
	for i in n: await physics_frame
func probe_event(event: InputEvent) -> void:
	if event is InputEventKey and event.keycode in [KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT]: gui_arrows += 1
func run() -> void:
	var garage: Node3D = load("res://scenes/garage.tscn").instantiate()
	garage.persistence_enabled = false
	root.add_child(garage)
	for city_mode in [false,true]:
		release()
		garage.enter_track(city_mode)
		await process_frame
		var track: Node3D = garage.track
		var driver: CharacterBody3D = track.driver
		check(not driver.manual_controls,"Teste usa entrada de teclado, sem override manual")
		var probe := SpinBox.new()
		probe.min_value = 0
		probe.max_value = 100
		probe.value = 10
		probe.position = Vector2(650,400)
		track.hud.get_child(0).add_child(probe)
		probe.get_line_edit().gui_input.connect(probe_event)
		probe.get_line_edit().grab_focus()
		await process_frame
		check(root.gui_get_focus_owner() == probe.get_line_edit(),"Campo GUI com foco para verificar captura das setas")
		gui_arrows = 0
		var start: Vector3 = driver.position
		key(KEY_UP,true)
		await frames(90)
		check(driver.speed>2 and driver.position.z<start.z-2,"↑ acelera sem W")
		key(KEY_RIGHT,true)
		var yaw: float = driver.rotation.y
		await frames(45)
		check(driver.rotation.y<yaw-.02,"→ vira à direita sem D")
		key(KEY_RIGHT,false)
		key(KEY_LEFT,true)
		await frames(40)
		yaw = driver.rotation.y
		await frames(35)
		check(driver.steering<0 and driver.rotation.y>yaw+.01,"← vira à esquerda sem A")
		check(gui_arrows == 0 and probe.value == 10,"Setas de direção não chegam ao campo GUI com foco")
		check(track.camera_mode == 0,"Setas não alternam o modo de câmera")
		release()
		driver.reset_vehicle()
		key(KEY_DOWN,true)
		await frames(60)
		check(driver.speed < -1,"↓ dá ré após parar")
		release()
		driver.reset_vehicle()
		key(KEY_W,true)
		await frames(60)
		var before: float = driver.speed
		key(KEY_W,false)
		key(KEY_DOWN,true)
		await frames(10)
		check(driver.speed<before,"↓ freia o movimento para frente")
		release()
		driver.reset_vehicle()
		key(KEY_W,true)
		key(KEY_UP,true)
		key(KEY_D,true)
		key(KEY_RIGHT,true)
		await frames(60)
		check(driver.speed>2 and driver.steering>0,"WASD continua funcionando junto das setas")
		check(driver.steering <= deg_to_rad(28)+.001,"D + → não dobram a direção")
		key(KEY_A,true)
		key(KEY_LEFT,true)
		await frames(30)
		check(absf(driver.steering)<.001,"Direções opostas se anulam")
		release()
		track.set_paused(true)
		probe.get_line_edit().grab_focus()
		gui_arrows = 0
		var paused_at: Vector3 = driver.position
		key(KEY_UP,true)
		await frames(10)
		check(driver.position == paused_at,"Pausa mantém carro imóvel com ↑ pressionada")
		check(gui_arrows>0,"Campo GUI recebe setas quando a direção está pausada")
		release()
		track.set_paused(false)
		probe.get_line_edit().release_focus()
		garage.enter_photo()
		await process_frame
		var photo_yaw: float = garage.photo.camera.yaw
		paused_at = driver.position
		key(KEY_RIGHT,true)
		await frames(10)
		check(driver.position == paused_at and garage.photo.camera.yaw == photo_yaw,"Foto não move carro nem gira câmera pelas setas")
		release()
		garage.photo.close()
		await process_frame
		probe.queue_free()
		garage.leave_track()
		await process_frame
	release()
	await create_timer(.1).timeout
	if not failed:
		print("PASS: %d verificações de setas WASD GUI pausa e foto na cidade/pista" % checks)
		garage.request_exit()

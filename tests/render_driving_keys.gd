extends SceneTree
var output := "/workspace/.runtime/keys-captures/run-%s" % str(Time.get_unix_time_from_system()).replace(".","-")
func _initialize() -> void: call_deferred("run")
func key(code: int, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()
func capture(name: String) -> void:
	for i in 5: await process_frame
	await RenderingServer.frame_post_draw
	var path := output.path_join(name+".png")
	if root.get_texture().get_image().save_png(path) != OK:
		push_error("Falha na captura de controles")
		quit(1)
	print("CAPTURE: "+path)
func run() -> void:
	DirAccess.make_dir_recursive_absolute(output)
	var app: Node = load("res://scenes/main.tscn").instantiate()
	app.persistence_enabled = false
	app.allow_window_changes = false
	app.settings_path = output+"/settings.cfg"
	root.add_child(app)
	app.play_city()
	key(KEY_UP,true)
	for i in 90: await physics_frame
	key(KEY_RIGHT,true)
	for i in 20: await physics_frame
	await capture("129-cidade-setas-e-wasd")
	key(KEY_UP,false)
	key(KEY_RIGHT,false)
	app.garage.leave_track()
	await process_frame
	app.garage.enter_track()
	key(KEY_UP,true)
	for i in 90: await physics_frame
	key(KEY_RIGHT,true)
	for i in 20: await physics_frame
	await capture("130-pista-setas-e-wasd")
	key(KEY_UP,false)
	key(KEY_RIGHT,false)
	app.garage.request_exit()

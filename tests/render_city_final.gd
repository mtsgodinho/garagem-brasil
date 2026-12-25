extends SceneTree
var output := "/workspace/.runtime/city-final/run-%s" % str(Time.get_unix_time_from_system()).replace(".","-")
var app: Node
var city: Node3D
func _initialize() -> void: call_deferred("run")
func capture(name: String) -> void:
	for i in 6: await process_frame
	await RenderingServer.frame_post_draw
	var path := output.path_join(name+".png")
	if root.get_texture().get_image().save_png(path) != OK:
		push_error("Falha na captura final")
		quit(1)
	print("CAPTURE: "+path)
func run() -> void:
	DirAccess.make_dir_recursive_absolute(output)
	app = load("res://scenes/main.tscn").instantiate()
	app.persistence_enabled = false
	app.allow_window_changes = false
	app.settings_path = output+"/settings.cfg"
	root.add_child(app)
	app.play_city()
	city = app.garage.track
	city.driver.manual_controls = true
	await capture("124-bairro-aurora-intersecoes-e-predios")
	city.accept_job("garbage")
	city.driver.position = Vector3(-237,.04,185)
	city.last_position = city.driver.position
	city.update_camera(100)
	city.jobs.interact(city.driver.position,0)
	await capture("125-coleta-sacos-no-carro-de-apoio")
	city.jobs.cancel()
	city.hud.open("bank")
	await capture("126-banco-saldos-e-pix-final")
	city.hud.close()
	city.driver.position = Vector3(0,.04,120)
	city.last_position = city.driver.position
	city.update_camera(100)
	city.hud.minimap.toggle()
	await capture("127-centro-do-bairro-mapa-final")
	app.garage.leave_track()
	app.garage.request_exit()

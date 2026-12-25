extends SceneTree
var output := "/workspace/.runtime/city-captures/run-%s" % str(Time.get_unix_time_from_system()).replace(".","-")
var app: Node
var city: Node3D
func _initialize() -> void: call_deferred("run")
func capture(name: String) -> void:
	for i in 5: await process_frame
	await RenderingServer.frame_post_draw
	var path := output.path_join(name+".png")
	if root.get_texture().get_image().save_png(path) != OK:
		push_error("Falha na captura: "+path)
		quit(1)
	print("CAPTURE: "+path)
func place(at: Vector3, yaw: float = 0) -> void:
	city.driver.position = at+Vector3(0,.04,0)
	city.driver.rotation.y = yaw
	city.driver.speed = 0
	city.last_position = city.driver.position
	city.update_camera(100)
func run() -> void:
	DirAccess.make_dir_recursive_absolute(output)
	app = load("res://scenes/main.tscn").instantiate()
	app.persistence_enabled = false
	app.allow_window_changes = false
	app.settings_path = output+"/settings.cfg"
	root.add_child(app)
	await capture("108-menu-mundo-aberto")
	app.play_city()
	city = app.garage.track
	city.driver.manual_controls = true
	await capture("109-primeiro-bairro-aurora")
	city.hud.minimap.toggle()
	await capture("110-mapa-do-bairro")
	city.hud.minimap.toggle()
	city.hud.open("jobs")
	await capture("111-trabalhos-legais-e-ilegais")
	city.hud.open("bank")
	await capture("112-banco-carteira-e-pix")
	city.hud.open("shop")
	await capture("113-loja-de-preparacao-e-nitro")
	city.hud.close()
	city.accept_job("garbage")
	place(Vector3(-237,0,185))
	await capture("114-lixeira-com-sacos-de-lixo")
	city.jobs.interact(city.driver.position,0)
	await capture("115-lixeira-esvaziada-apos-coleta")
	city.jobs.cancel()
	city.accept_job("uber")
	place(Vector3(240,0,8))
	await capture("116-motorista-busca-passageiro")
	city.jobs.interact(city.driver.position,0)
	await capture("117-passageiro-embarcado")
	place(city.jobs.target())
	city.jobs.interact(city.driver.position,0)
	city.hud.open("bank")
	await capture("118-viagem-concluida-pagamento-no-banco")
	city.hud.close()
	city.rescue()
	city.start_race()
	await capture("119-corrida-contagem-de-largada")
	while city.race.phase == "countdown": await physics_frame
	await capture("120-corrida-largada-vai")
	# Cena preparada de chegada para documentar a tela, sem alegar tempo de condução real.
	city.set_physics_process(false)
	for point in city.Layout.RACE: city.race.step(18,point)
	await capture("121-resultado-corrida-premio-e-recorde")
	city.close_result()
	city.set_physics_process(true)
	city.rescue()
	city.hud.open("bank")
	await capture("122-extrato-premios-e-inscricao")
	city.hud.close()
	app.garage.leave_track()
	await capture("123-retorno-oficina-perfil-preservado")
	app.garage.request_exit()

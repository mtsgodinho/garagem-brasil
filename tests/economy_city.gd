extends SceneTree
const Profile = preload("res://scripts/economy/city_profile.gd")
const State = preload("res://scripts/customization/vehicle_customization.gd")
const Jobs = preload("res://scripts/city/city_jobs.gd")
const Race = preload("res://scripts/city/city_race.gd")
const Layout = preload("res://scripts/city/city_layout.gd")
var checks := 0
var failed := false
func _initialize() -> void: call_deferred("run")
func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok and not failed:
		failed = true
		push_error(text)
		quit(1)
func frames(n: int) -> void:
	for i in n: await physics_frame
func run() -> void:
	var dir := "/workspace/.runtime/economy-tests-%s" % Time.get_ticks_usec()
	DirAccess.make_dir_recursive_absolute(dir)
	var profile := Profile.new()
	profile.file_path = dir+"/profile.json"
	var state := State.new()
	profile.load_profile(state)
	check(profile.data.cash == 25000 and profile.data.bank == 150000,"Saldos iniciais de carteira e banco")
	check(profile.transfer("cash",10000),"Depósito")
	check(profile.data.cash == 15000 and profile.data.bank == 160000,"Depósito conserva dinheiro total")
	check(not profile.transfer("bank",-5000) and not profile.transfer("cash",20000),"Recusa valor negativo e saldo insuficiente")
	check(profile.pix(10000,"Mercado do Bairro"),"PIX para conta simulada")
	check(profile.data.bank == 150000,"PIX debita banco")
	check(not profile.pix(10000,"conta arbitrária"),"Recusa destinatário inválido")
	check(profile.buy("engine_1","bank") and state.performance_level == 1,"Compra debita e instala preparação")
	var balance: int = profile.data.bank
	check(not profile.buy("engine_1","bank") and profile.data.bank == balance,"Peça possuída não é cobrada novamente")
	check(not profile.buy("engine_3","bank"),"Não compra sem saldo")
	check(not profile.equip(3,false) and state.performance_level == 1,"Não instala preparação não possuída")
	check(profile.buy("nitro","bank") and state.nitro_enabled,"Nitro comprado e instalado")
	var ticket := profile.reserve_ticket("delivery")
	check(not ticket.is_empty(),"Identificador persistente de serviço")
	check(not profile.reward(ticket,999999,"bank","falso"),"Recusa prêmio adulterado")
	check(profile.reward(ticket,35000,"bank","Entrega"),"Paga serviço ativo uma vez")
	balance = profile.data.bank
	check(not profile.reward(ticket,35000,"bank","Entrega") and profile.data.bank == balance,"Pagamento duplicado bloqueado")
	var clone := Profile.new()
	clone.file_path = profile.file_path
	var reloaded := State.new()
	clone.load_profile(reloaded)
	check(clone.data.bank == balance and "engine_1" in clone.data.inventory and "nitro" in clone.data.inventory,"Saldo e peças reabertos juntos")
	check(reloaded.performance_level == 1 and reloaded.nitro_enabled,"Equipamentos restaurados pelo perfil financeiro")
	check(not clone.reward(ticket,35000,"bank","Entrega"),"Duplicação continua bloqueada após reabrir")
	var newer := clone.reserve_ticket("uber")
	check(newer != ticket and not clone.reward(ticket,35000,"bank","Entrega"),"Contador persistente impede reaproveitar identificador antigo")
	clone.abandon_ticket()
	state.vehicle_health = 45
	state.nitro_charge = 40
	var cost := preload("res://scripts/economy/vehicle_service.gd").cost(state)
	balance = profile.data.bank
	check(preload("res://scripts/economy/vehicle_service.gd").repair(profile,state),"Cobrança compartilhada de reparo")
	check(profile.data.bank == balance-cost and state.vehicle_health == 100 and state.nitro_charge == 100,"Cobrança e reparo na mesma transação")
	clone.load_profile(reloaded)
	check(reloaded.vehicle_health == 100 and clone.data.bank == profile.data.bank,"Reparo pago persiste junto do saldo")
	# Falha de disco não entrega peça nem repara nem debita dinheiro.
	state.vehicle_health = 10
	balance = profile.data.bank
	DirAccess.make_dir_absolute(profile.file_path+".tmp")
	check(not profile.service("bank") and state.vehicle_health == 10 and profile.data.bank == balance,"Falha ao salvar não cobra nem repara")
	check(not profile.reserve_ticket("delivery").length(),"Não inicia contrato se não consegue gravar")
	DirAccess.remove_absolute(profile.file_path+".tmp")
	check(profile.save_vehicle(),"Estado mecânico pode ser gravado depois da falha")
	var corrupted := FileAccess.open(profile.file_path,FileAccess.WRITE)
	corrupted.store_string("{invalid"); corrupted.close()
	clone.load_profile(reloaded)
	check(not clone.blocked and clone.data.cash == profile.data.cash,"Recupera backup financeiro válido")
	corrupted = FileAccess.open(profile.file_path+".bak",FileAccess.WRITE)
	corrupted.store_string("invalid"); corrupted.close()
	var locked := Profile.new()
	locked.file_path = profile.file_path
	locked.load_profile()
	check(locked.blocked and not locked.transfer("bank",1),"Perfil corrompido preservado e bloqueado")
	check(FileAccess.get_file_as_string(profile.file_path) == "{invalid","Não sobrescreve arquivo inválido sem recuperação")

	# Um save visual inválido não pode substituir o perfil financeiro válido.
	var visual_path := dir+"/bad-visual.json"
	corrupted = FileAccess.open(visual_path,FileAccess.WRITE)
	corrupted.store_string('{"schema_version":5,"body_color":"invalid"}')
	corrupted.close()
	var safe_profile := Profile.new()
	safe_profile.file_path = dir+"/safe-profile.json"
	var legacy_state := State.new()
	legacy_state.performance_level = 3
	legacy_state.nitro_enabled = true
	legacy_state.vehicle_health = 55
	safe_profile.load_profile(legacy_state)
	var visual_garage: Node3D = load("res://scenes/garage.tscn").instantiate()
	visual_garage.save_path = visual_path
	visual_garage.profile_path = safe_profile.file_path
	root.add_child(visual_garage)
	check(visual_garage.profile.data.bank == 150000 and visual_garage.profile.data.inventory.size() == 4,"Save visual inválido preserva saldo e inventário")
	check(visual_garage.customization.performance_level == 3 and visual_garage.customization.nitro_enabled and visual_garage.customization.vehicle_health == 55,"Mecânica financeira recuperada apesar do visual inválido")
	visual_garage.queue_free()
	await process_frame

	var jobs_profile := Profile.new()
	jobs_profile.enabled = false
	jobs_profile.load_profile(State.new())
	var jobs := Jobs.new()
	jobs.profile = jobs_profile
	for kind in ["delivery","uber","traffic","robbery"]:
		check(jobs.accept(kind),"Aceita "+kind)
		var pay: Dictionary = Jobs.OFFERS[kind]
		var before: int = jobs_profile.data[pay.account]
		check(not jobs.interact(Vector3(290,0,290),0),"Não interage longe do objetivo")
		check(not jobs.interact(jobs.target(),10),"Não interage em movimento")
		jobs.interact(jobs.target(),0)
		if kind == "robbery":
			check(jobs.active.stage == 0,"Roubo exige permanecer no local")
			jobs.step(6.1,jobs.target(),0)
		check(jobs.active.stage == 1,"Passou da retirada para entrega")
		jobs.interact(jobs.target(),0)
		check(jobs.active.is_empty() and jobs_profile.data[pay.account] == before+pay.pay,"Serviço completo paga "+kind)
	check(jobs_profile.data.heat == 3,"Atividades ilícitas elevam atenção policial")
	check(jobs.accept("garbage"),"Aceita rota de lixeiro")
	for i in 6:
		jobs.interact(jobs.target(),0)
		check(not jobs.available[i],"Coleta esvazia lixeira %d" % i)
	var before_garbage: int = jobs_profile.data.bank
	check(jobs.active.stage == 6 and jobs_profile.data.bank == before_garbage,"Coletar sem descarregar não paga")
	jobs.interact(jobs.target(),0)
	check(jobs.active.is_empty() and jobs_profile.data.bank == before_garbage+70000,"Descarga conclui e paga coleta")
	check(not jobs.accept("garbage"),"Lixeiras vazias não geram coleta repetida")
	jobs.step(121,Vector3.ZERO,0)
	check(false not in jobs.available and jobs.accept("garbage"),"Lixo reaparece após intervalo")
	jobs.cancel()
	jobs.accept("delivery")
	jobs.step(300,Vector3.ZERO,0)
	check(jobs.active.is_empty(),"Prazo encerra serviço sem pagamento")

	var trial := Race.new()
	trial.start("test",Vector3(-240,0,230))
	trial.step(2,Vector3(-240,0,230))
	check(trial.phase == "countdown" and trial.elapsed == 0,"Largada mantém cronômetro zerado")
	trial.step(1,Vector3(-240,0,230))
	check(trial.phase == "running","3 2 1 libera corrida")
	trial.step(1,Layout.RACE[7])
	check(trial.next_gate == 0,"Chegada sem checkpoints não conclui corrida")
	trial.last_position = Vector3(-240,0,230)
	for point in Layout.RACE:
		trial.step(20,point)
	check(trial.phase == "finished" and trial.next_gate == 8,"Circuito completo exige oito checkpoints em ordem")
	check(Race.format_time(61.234) == "01:01.234","Formato de tempo")

	var garage: Node3D = load("res://scenes/garage.tscn").instantiate()
	garage.persistence_enabled = false
	root.add_child(garage)
	garage.enter_track(true)
	await process_frame
	var city: Node3D = garage.track
	check(city.district.bins.size() == 6 and city.district.batch_count<30,"Cidade tem lixeiras e geometria agrupada")
	city.driver.manual_controls = true
	city.driver.test_accelerate = true
	await frames(120)
	check(city.driver.position.z<225 and city.driver.speed>3,"Direção real na cidade")
	city.hud.open("bank")
	var pos: Vector3 = city.driver.position
	await frames(20)
	check(city.driver.position == pos,"Banco pausa o veículo")
	city.hud.open("shop")
	city.hud.open("jobs")
	city.hud.open("help")
	city.hud.close()
	city.driver.test_accelerate = false
	city.driver.speed = 0
	city.rescue()
	check(city.start_race(),"Inscrição válida começa corrida")
	var start_balance: int = city.profile.data.cash
	await frames(60)
	check(city.driver.position.z == 230 and not city.driver.controls_enabled,"Largada bloqueia movimento")
	city.hud.open("help")
	var countdown: float = city.race.countdown
	await frames(30)
	check(city.race.countdown == countdown,"Pausa congela contagem")
	city.hud.close()
	garage.enter_photo()
	await frames(30)
	check(city.race.countdown == countdown,"Foto congela corrida")
	garage.photo.close()
	await process_frame
	check(not city.driver.controls_enabled,"Foto não libera carro antes da largada")
	city.cancel_activity()
	check(city.profile.data.cash == start_balance,"Cancelamento não devolve inscrição")
	check(not city.start_race(),"Sem espécie não se inscreve em outra tentativa")
	check(city.profile.transfer("bank",20000),"Pode sacar a próxima inscrição")
	check(city.start_race(),"Pode iniciar outra tentativa com nova inscrição")
	var after_fee: int = city.profile.data.cash
	city.race.step(3,city.driver.position)
	for point in Layout.RACE: city.race.step(20,point)
	check(city.race.phase == "finished" and city.hud.result.visible,"Chegada abre resultado na cidade")
	check(city.profile.data.cash == after_fee+90000 and city.profile.data.best_race>0,"Premiação e recorde aplicados juntos")
	var paid_balance: int = city.profile.data.cash
	city.finish_race()
	check(city.profile.data.cash == paid_balance,"Tela de resultado não paga uma segunda vez")
	city.close_result()
	check(city.race.phase == "idle" and not city.hud.result.visible,"Resultado retorna ao mundo aberto")

	city.profile.data.cash = 0
	city.profile.data.bank = 0
	garage.customization.vehicle_health = 0
	city.rescue()
	check(garage.customization.vehicle_health == 35 and garage.customization.nitro_charge == 0,"Assistência básica evita bloqueio sem saldo")
	city.jobs.accept("garbage")
	city.driver.position = city.jobs.target()+Vector3(0,.04,0)
	city.jobs.interact(city.driver.position,0)
	check(not city.district.bins[0].get_node("Trash").visible,"Coleta oculta lixo real da lixeira")
	city.profile.set_heat(2)
	city.police_stop()
	check(city.profile.data.heat == 0 and city.jobs.active.is_empty(),"Abordagem encerra serviço e atenção")
	garage.leave_track()
	await process_frame
	check(garage.visible,"Volta à garagem preservando estado")
	await create_timer(.1).timeout
	if not failed:
		print("PASS: %d verificações de economia empregos lixeiras corrida e cidade" % checks)
		quit()

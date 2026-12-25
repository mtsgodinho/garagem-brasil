extends CanvasLayer
const Profile = preload("res://scripts/economy/city_profile.gd")
const Jobs = preload("res://scripts/city/city_jobs.gd")
const Race = preload("res://scripts/city/city_race.gd")
var city: Node3D
var wallet: Label
var objective: Label
var status: Label
var stats: Label
var countdown: Label
var race_info: Label
var minimap: Control
var panel: Control
var panel_title: Label
var content: VBoxContainer
var panel_status: Label
var current_tab := ""
var result: Control
var result_text: Label
var amount: SpinBox
var account: OptionButton
var pix_target: OptionButton
var bank_balances: Label
var bank_statement: Label

func label(parent: Node, value: String, font: int = 18) -> Label:
	var node := Label.new()
	node.text = value
	node.add_theme_font_size_override("font_size",font)
	parent.add_child(node)
	return node
func button(parent: Node, text: String, action: Callable) -> Button:
	var node := Button.new()
	node.text = text
	node.custom_minimum_size.y = 38
	node.focus_mode = Control.FOCUS_NONE
	node.pressed.connect(action)
	parent.add_child(node)
	return node
func card(parent: Node, at: Vector2, width: float = 0) -> VBoxContainer:
	var box := PanelContainer.new()
	box.position = at
	box.custom_minimum_size.x = width
	parent.add_child(box)
	var margin := MarginContainer.new()
	for edge in ["left","right","top","bottom"]: margin.add_theme_constant_override("margin_"+edge,12)
	box.add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation",8)
	margin.add_child(column)
	return column
func modal(root: Control, minimum: Vector2) -> Array:
	var overlay := Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(overlay)
	var shade := ColorRect.new()
	shade.color = Color(.02,.04,.06,.88)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var box := PanelContainer.new()
	box.custom_minimum_size = minimum
	center.add_child(box)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("172b38")
	style.set_corner_radius_all(12)
	box.add_theme_stylebox_override("panel",style)
	var margin := MarginContainer.new()
	for edge in ["left","right","top","bottom"]: margin.add_theme_constant_override("margin_"+edge,20)
	box.add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation",12)
	margin.add_child(column)
	overlay.hide()
	return [overlay,column]
func _ready() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	var top := HBoxContainer.new()
	top.position = Vector2(16,12)
	top.add_theme_constant_override("separation",8)
	root.add_child(top)
	label(top,"AURORA / MUNDO ABERTO",20)
	for spec in [["Trabalhos (J)",func(): open("jobs")],["Banco / PIX (B)",func(): open("bank")],["Loja (L)",func(): open("shop")],["Foto (P)",city.ask_photo],["Oficina",city.ask_garage]]: button(top,spec[0],spec[1])
	var money_card := card(root,Vector2(20,65),460)
	wallet = label(money_card,"",20)
	stats = label(money_card,"",17)
	var mission_card := card(root,Vector2(20,172),660)
	objective = label(mission_card,"",19)
	objective.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	objective.custom_minimum_size.x = 625
	var race_card := card(root,Vector2(727,65),525)
	race_info = label(race_card,"",18)
	minimap = preload("res://scripts/city/city_map.gd").new()
	minimap.city = city
	root.add_child(minimap)
	status = label(root,"Bairro aberto. J: escolher serviço • E: interagir parado.",18)
	status.position = Vector2(24,550)
	status.custom_minimum_size = Vector2(950,50)
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var controls := label(root,"W/↑: acelerar • S/↓: frear/ré • A/← e D/→: virar • Espaço: freio • SHIFT: nitro\nE: interagir parado • M: mapa • C: câmera • ESC: pausa • R: guincho básico",16)
	controls.position = Vector2(24,654)
	countdown = label(root,"",80)
	countdown.position = Vector2(520,280)
	countdown.custom_minimum_size = Vector2(240,120)
	countdown.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var parts := modal(root,Vector2(620,580))
	panel = parts[0]
	var column: VBoxContainer = parts[1]
	panel_title = label(column,"",26)
	var tabs := HBoxContainer.new()
	column.add_child(tabs)
	for tab in [["Trabalhos","jobs"],["Banco / PIX","bank"],["Loja","shop"],["Ajuda","help"]]:
		var key: String = tab[1]
		button(tabs,tab[0],func(): open(key))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(580,370)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(scroll)
	content = VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation",10)
	scroll.add_child(content)
	panel_status = label(column,"",16)
	panel_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel_status.custom_minimum_size.x = 570
	button(column,"Voltar à cidade (ESC)",close)
	parts = modal(root,Vector2(560,330))
	result = parts[0]
	column = parts[1]
	result_text = label(column,"",24)
	result_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result_text.custom_minimum_size.x = 520
	button(column,"Tentar gravar premiação novamente",func(): city.finish_race())
	button(column,"Continuar na cidade",func(): city.close_result())
	button(column,"Voltar à oficina",city.ask_garage)

func open(tab: String) -> void:
	if result.visible: return
	current_tab = tab
	for node in content.get_children():
		content.remove_child(node)
		node.queue_free()
	bank_statement = null
	bank_balances = null
	panel.show()
	city.sync_controls()
	panel_status.text = ""
	match tab:
		"jobs": build_jobs()
		"bank": build_bank()
		"shop": build_shop()
		_: build_help()
func close() -> void:
	panel.hide()
	city.paused = false
	city.sync_controls()
func report(text: String) -> void:
	status.text = text
	if panel.visible: panel_status.text = text
func refresh() -> void:
	if city.profile.blocked:
		wallet.text = "Perfil financeiro bloqueado • arquivos preservados"
	else: wallet.text = "Carteira: "+Profile.money(int(city.profile.data.cash))+"  |  Banco: "+Profile.money(int(city.profile.data.bank))
	stats.text = "%03d km/h • Estado %.0f%% • Nitro %.0f%% • Procurado %d/3" % [absf(city.driver.speed)*3.6,city.customization.vehicle_health,city.customization.nitro_charge,city.profile.data.heat]
	var target: Vector3 = city.target_position()
	var distance := Vector2(city.driver.position.x-target.x,city.driver.position.z-target.z).length()
	var mission: String = city.jobs.objective()
	if not city.jobs.active.is_empty():
		mission += "\nPrazo: %.0f s • Destino: %.0f m" % [city.jobs.active.remaining,distance]
		if city.jobs.active.action>0: mission += "\nAção em andamento: %.1f s" % city.jobs.active.action
	else: mission += "\n"+city.navigation_label+" • %.0f m" % distance
	objective.text = mission
	var race: RefCounted = city.race
	var record := Race.format_time(city.profile.data.best_race) if city.profile.data.best_race>0 else "--:--.---"
	race_info.text = "Circuito de rua • Recorde: "+record
	if race.phase in ["countdown","running"]: race_info.text += "\n"+Race.format_time(race.elapsed)+" • Checkpoint %d / 8" % (race.next_gate+1)
	countdown.text = str(ceili(race.countdown)) if race.phase == "countdown" else ("VAI!" if race.phase == "running" and race.elapsed<.8 else "")
	if bank_balances != null and is_instance_valid(bank_balances): bank_balances.text = wallet.text
	if bank_statement != null and is_instance_valid(bank_statement):
		var lines: Array[String] = []
		for i in mini(8,city.profile.data.ledger.size()): lines.append(city.profile.data.ledger[i].text)
		bank_statement.text = "Últimos movimentos:\n"+"\n".join(lines)
func build_jobs() -> void:
	panel_title.text = "TRABALHOS E CORRIDAS"
	label(content,"Escolha um serviço e siga o marcador amarelo.\nO pagamento exige concluir todas as etapas.",16)
	for key in Jobs.OFFERS:
		var kind: String = key
		var offer: Dictionary = Jobs.OFFERS[key]
		var payment := "PIX / banco" if offer.account == "bank" else "dinheiro vivo"
		button(content,offer.name+" • "+Profile.money(offer.pay)+" • "+payment,func():
			if city.accept_job(kind): close())
	button(content,"Corrida de rua • inscrição R$ 200,00 • prêmio R$ 900,00",func():
		if city.start_race(): close())
	button(content,"Encerrar serviço atual (sem pagamento)",func(): city.cancel_activity(); report("Serviço encerrado."))
	label(content,"Coleta leve usa seu carro de apoio.\nRoubos e tráfico são missões fictícias deste bairro.",16)
func build_bank() -> void:
	panel_title.text = "BANCO AURORA / PIX DO JOGO"
	bank_balances = label(content,"",18)
	label(content,"Deposite e saque parado junto ao banco.\nPIX pelo aplicativo: contas simuladas da cidade.",16)
	amount = SpinBox.new()
	amount.min_value = .01
	amount.max_value = 100000
	amount.step = .01
	amount.value = 100
	amount.prefix = "R$ "
	content.add_child(amount)
	var row := HBoxContainer.new()
	content.add_child(row)
	for spec in [["Depositar espécie","cash"],["Sacar do banco","bank"]]:
		var source: String = spec[1]
		button(row,spec[0],func():
			if not city.near_service("bank"): report("Dirija ao banco e pare para depositar ou sacar."); return
			city.profile.transfer(source,roundi(amount.value*100))
			report(city.profile.message))
	button(content,"Marcar banco no GPS",func(): city.navigate("bank"); close())
	pix_target = OptionButton.new()
	for name in ["Mercado do Bairro","Posto Central","Serviços Municipais"]: pix_target.add_item(name)
	content.add_child(pix_target)
	button(content,"Pagar por PIX o valor acima",func():
		city.profile.pix(roundi(amount.value*100),pix_target.get_item_text(pix_target.selected))
		report(city.profile.message))
	bank_statement = label(content,"",15)
	bank_statement.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
func build_shop() -> void:
	panel_title.text = "OFICINA / PEÇAS E SERVIÇOS"
	label(content,"Compre e instale parado junto à oficina.\nPeças compradas ficam no inventário.",16)
	account = OptionButton.new()
	account.add_item("Pagar com banco / PIX")
	account.add_item("Pagar em espécie")
	content.add_child(account)
	button(content,"Marcar oficina no GPS",func(): city.navigate("garage"); close())
	for key in Profile.CATALOG:
		var item_key: String = key
		var item: Dictionary = Profile.CATALOG[key]
		var owned: bool = key in city.profile.data.inventory
		button(content,("Instalar possuído: " if owned else "Comprar: ")+item.label+("" if owned else " • "+Profile.money(item.price)),func():
			city.buy_part(item_key,"bank" if account.selected == 0 else "cash")
			report(city.profile.message))
	button(content,"Reparar e recarregar • "+Profile.money(city.repair_cost()),func(): city.repair("bank" if account.selected == 0 else "cash"))
	label(content,"Pintura e acessórios visuais continuam livres no estúdio.\nA preparação e o nitro agora exigem peças possuídas.",16)
func build_help() -> void:
	panel_title.text = "BAIRRO AURORA / PAUSA"
	label(content,"W ou ↑: acelerar • S ou ↓: frear/ré\nA/D ou ←/→: direção • Espaço: freio de mão\nSHIFT: nitro instalado\nE: interagir parado, perto do marcador\nJ: empregos • B: banco/PIX • L: loja\nM: ampliar mapa • C: câmera • P: foto\nR: guincho (encerra serviço e corrida)\nESC: pausa e retorno\n\nPainéis e modo foto congelam prazos e corrida.\nA polícia patrulha: atenção sobe com missões ilícitas.\nParado perto da viatura, uma abordagem cobra multa\ne encerra o serviço. Afaste-se para a atenção cair.\n\nSaldo, inventário e recorde ficam salvos.\nO serviço atual é encerrado ao voltar à oficina.\nEsta versão usa interações no carro, sem caminhada.",17)
	button(content,"Continuar",close)
	button(content,"Guincho para a oficina",func(): city.rescue(); close())
	button(content,"Voltar à oficina (encerra serviço)",city.ask_garage)

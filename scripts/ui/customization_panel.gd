extends CanvasLayer

const State = preload("res://scripts/customization/vehicle_customization.gd")

signal repair_requested
signal menu_requested
signal preview_requested(active: bool)
signal drive_requested
signal photo_requested
signal customization_changed
signal restore_camera
signal view_requested(part: String)
signal opening_requested(part: String, opened: bool)
signal save_requested
signal exit_requested

var state: Resource
var tabs: TabContainer
var body_picker: ColorPickerButton
var wheel_picker: ColorPickerButton
var finish_option: OptionButton
var gloss_slider: HSlider
var wheel_option: OptionButton
var size_slider: HSlider
var film_option: OptionButton
var film_slider: HSlider
var film_value: Label
var finish_value: Label
var size_value: Label
var status: Label
var save_button: Button
var opening_checks: Dictionary = {}
var sport_intake_check: CheckButton
var turbo_check: CheckButton
var brace_check: CheckButton
var audio_option: OptionButton
var upholstery_option: OptionButton
var interior_picker: ColorPickerButton
var seat_picker: ColorPickerButton
var bumper_option: OptionButton
var fender_option: OptionButton
var kit_option: OptionButton
var tail_option: OptionButton
var sticker_option: OptionButton
var sticker_picker: ColorPickerButton
var lowering_slider: HSlider
var intake_option: OptionButton
var sound_option: OptionButton
var volume_slider: HSlider
var preview_check: CheckButton
var front_option: OptionButton
var rear_option: OptionButton
var skirt_option: OptionButton
var economy: RefCounted
var performance_option: OptionButton
var nitro_check: CheckButton
var condition_label: Label
var category_buttons: Array[Button] = []

func setup(customization: Resource) -> void:
	state = customization
	build()

func label(text: String, size: int = 16) -> Label:
	var node := Label.new()
	node.text = text
	node.add_theme_font_size_override("font_size",size)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node

func dropdown(options: Array, selected: int) -> OptionButton:
	var node := OptionButton.new()
	node.custom_minimum_size.y = 36
	for option in options:
		node.add_item(option)
	node.selected = selected
	return node

func slider(minimum: float, maximum: float, step_value: float, value: float) -> HSlider:
	var node := HSlider.new()
	node.min_value = minimum
	node.max_value = maximum
	node.step = step_value
	node.value = value
	node.custom_minimum_size.y = 28
	return node

func picker(color: Color) -> ColorPickerButton:
	var node := ColorPickerButton.new()
	node.color = color
	node.edit_alpha = false
	node.custom_minimum_size.y = 40
	return node

func page(title: String) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.name = title
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	tabs.add_child(scroll)
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for edge in ["left","right","top","bottom"]:
		margin.add_theme_constant_override("margin_" + edge, 14)
	scroll.add_child(margin)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation",10)
	margin.add_child(column)
	return column

func note(column: VBoxContainer, text: String) -> void:
	var node := label(text,14)
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	node.modulate = Color("aabacb")
	column.add_child(node)

func build() -> void:
	var root := Control.new()
	root.name = "CustomizationUI"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	var heading := label("GARAGEM BRASIL\nESTÚDIO 12 / BAIRRO AURORA",22)
	heading.position = Vector2(28,22)
	root.add_child(heading)
	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	panel.offset_left = -336
	panel.offset_right = -16
	panel.offset_top = 20
	panel.offset_bottom = -112
	var style := StyleBoxFlat.new()
	style.bg_color = Color("101b27")
	style.border_color = Color("3c5266")
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(12)
	panel.add_theme_stylebox_override("panel",style)
	root.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation",12)
	panel.add_child(column)
	var menu_button := Button.new()
	menu_button.text = "Menu principal (ESC)"
	menu_button.pressed.connect(func() -> void: menu_requested.emit())
	column.add_child(menu_button)
	column.add_child(label("PERSONALIZAR",20))
	var categories := GridContainer.new()
	categories.columns = 3
	categories.add_theme_constant_override("h_separation",4)
	categories.add_theme_constant_override("v_separation",4)
	column.add_child(categories)
	var group := ButtonGroup.new()
	var titles := ["Pintura","Rodas","Vidros","Aberturas","Motor / som","Interior","Exterior","Adesivos","Suspensão","Desempenho"]
	for index in titles.size():
		var button := Button.new()
		button.text = titles[index]
		button.toggle_mode = true
		button.button_group = group
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size.y = 32
		button.pressed.connect(func() -> void: tabs.current_tab = index)
		category_buttons.append(button)
		categories.add_child(button)
	category_buttons[0].button_pressed = true
	tabs = TabContainer.new()
	tabs.tabs_visible = false
	tabs.tab_changed.connect(func(index: int) -> void: category_buttons[index].set_pressed_no_signal(true))
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(tabs)
	build_paint(page("Pintura"))
	build_wheels(page("Rodas"))
	build_film(page("Vidros"))
	build_openings(page("Aberturas"))
	build_mechanics(page("Motor e som"))
	build_interior(page("Interior"))
	build_exterior(page("Exterior"))
	build_stickers(page("Adesivos"))
	build_suspension(page("Suspensão"))
	build_performance(page("Desempenho"))
	save_button = Button.new()
	save_button.text = "Salvar modificações"
	save_button.custom_minimum_size.y = 36
	save_button.pressed.connect(func() -> void: save_requested.emit())
	column.add_child(save_button)
	var bottom := PanelContainer.new()
	bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.offset_top = -96
	var bottom_style := StyleBoxFlat.new()
	bottom_style.bg_color = Color(0.035,0.05,0.07,0.97)
	bottom_style.content_margin_left = 24
	bottom_style.content_margin_right = 24
	bottom_style.content_margin_top = 12
	bottom_style.content_margin_bottom = 12
	bottom.add_theme_stylebox_override("panel",bottom_style)
	root.add_child(bottom)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",14)
	bottom.add_child(row)
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(info)
	info.add_child(label("GOL G3 • MODELO PROVISÓRIO / geometria aproximada",15))
	info.add_child(label("Arraste na cena: girar • Roda do mouse: zoom • R: restaurar câmera",14))
	status = label("Personalize seu carro • salvamento automático ativo",14)
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.modulate = Color("e3b36c")
	info.add_child(status)
	var drive := Button.new()
	drive.text = "Testar carro"
	drive.pressed.connect(func() -> void: drive_requested.emit())
	row.add_child(drive)
	var photo := Button.new()
	photo.text = "Modo foto"
	photo.pressed.connect(func() -> void: photo_requested.emit())
	row.add_child(photo)
	var reset := Button.new()
	reset.text = "Restaurar câmera"
	reset.pressed.connect(func() -> void: restore_camera.emit())
	row.add_child(reset)
	var quit := Button.new()
	quit.text = "Sair"
	quit.pressed.connect(func() -> void: exit_requested.emit())
	row.add_child(quit)

func changed() -> void:
	if economy != null and not economy.equip(state.performance_level,state.nitro_enabled):
		set_save_status(economy.message,true)
		performance_option.select(state.performance_level)
		nitro_check.set_pressed_no_signal(state.nitro_enabled)
		return
	customization_changed.emit()

func build_paint(column: VBoxContainer) -> void:
	column.add_child(label("Cor da carroceria"))
	body_picker = picker(state.body_color)
	body_picker.name = "BodyColor"
	column.add_child(body_picker)
	body_picker.color_changed.connect(func(color: Color) -> void:
		state.body_color = color
		changed())
	var palette := GridContainer.new()
	palette.columns = 6
	palette.add_theme_constant_override("separation",6)
	column.add_child(palette)
	for hex in ["b8cbd5","c43c42","2469ad","183f36","e2bd57","171d26","f1f0e8","a6a6a6","643798","df7723","32b8a4","a74d7b","536575","6b161d","5f543c","91c943","222b58","c3a55e"]:
		var swatch := Button.new()
		swatch.custom_minimum_size = Vector2(30,28)
		var style := StyleBoxFlat.new()
		var color := Color(hex)
		style.bg_color = color
		style.set_corner_radius_all(4)
		for mode in ["normal","hover","pressed","focus"]:
			swatch.add_theme_stylebox_override(mode, style)
		swatch.tooltip_text = "#" + hex
		swatch.pressed.connect(func() -> void:
			state.body_color = color
			body_picker.color = color
			changed())
		palette.add_child(swatch)
	column.add_child(label("Acabamento"))
	finish_option = dropdown(State.FINISHES,state.finish)
	column.add_child(finish_option)
	finish_option.item_selected.connect(func(index: int) -> void:
		state.finish = index
		changed())
	finish_value = label("Brilho: %d%%" % roundi(state.gloss * 100))
	column.add_child(finish_value)
	gloss_slider = slider(0,1,0.01,state.gloss)
	column.add_child(gloss_slider)
	gloss_slider.value_changed.connect(func(value: float) -> void:
		state.gloss = value
		finish_value.text = "Brilho: %d%%" % roundi(value * 100)
		changed())
	note(column,"Clique na amostra grande para escolher qualquer cor. O acabamento fosco mantém os reflexos suaves, mesmo com brilho alto.")

func build_wheels(column: VBoxContainer) -> void:
	column.add_child(label("Desenho"))
	wheel_option = dropdown(State.WHEEL_NAMES,state.wheel_model)
	column.add_child(wheel_option)
	wheel_option.item_selected.connect(func(index: int) -> void:
		state.wheel_model = index
		changed())
	column.add_child(label("Cor das rodas"))
	wheel_picker = picker(state.wheel_color)
	column.add_child(wheel_picker)
	wheel_picker.color_changed.connect(func(color: Color) -> void:
		state.wheel_color = color
		changed())
	size_value = label("Aro: %d polegadas" % state.wheel_inches)
	column.add_child(size_value)
	size_slider = slider(13,17,1,state.wheel_inches)
	column.add_child(size_slider)
	size_slider.value_changed.connect(func(value: float) -> void:
		state.wheel_inches = roundi(value)
		size_value.text = "Aro: %d polegadas" % state.wheel_inches
		changed())
	note(column,"Cinco desenhos procedurais próprios. O aro muda e o perfil do pneu compensa, mantendo o diâmetro externo e a altura do carro.")

func build_film(column: VBoxContainer) -> void:
	column.add_child(label("Tipo de película"))
	film_option = dropdown(State.FILMS,state.film)
	column.add_child(film_option)
	film_value = label("Intensidade: %d%%" % roundi(state.film_intensity * 100))
	column.add_child(film_value)
	film_slider = slider(0,1,0.01,state.film_intensity)
	film_slider.editable = state.film != 0
	column.add_child(film_slider)
	film_option.item_selected.connect(func(index: int) -> void:
		state.select_film(index)
		film_slider.set_value_no_signal(state.film_intensity)
		film_slider.editable = index != 0
		film_value.text = "Intensidade: %d%%" % roundi(state.film_intensity * 100)
		changed())
	film_slider.value_changed.connect(func(value: float) -> void:
		state.film_intensity = value
		film_value.text = "Intensidade: %d%%" % roundi(value * 100)
		changed())
	note(column,"Ajuste a transparência. A espelhada usa o ambiente de iluminação; não mostra um reflexo exato dos objetos da garagem.")

func set_save_status(text: String, warning: bool = false) -> void:
	status.text = text
	status.modulate = Color("e3b36c") if warning else Color("98d7b0")

func check_button(column: VBoxContainer, text: String, value: bool) -> CheckButton:
	var button := CheckButton.new()
	button.text = text
	button.button_pressed = value
	button.custom_minimum_size.y = 34
	column.add_child(button)
	return button

func request_open(part: String, opened: bool) -> void:
	if opening_checks.has(part):
		opening_checks[part].set_pressed_no_signal(opened)
	opening_requested.emit(part,opened)

func build_openings(column: VBoxContainer) -> void:
	column.add_child(label("Abrir e fechar"))
	for spec in [["left_door","Porta esquerda"],["right_door","Porta direita"],["hood","Capô"],["trunk","Porta-malas"]]:
		var key: String = spec[0]
		var button := check_button(column,spec[1],false)
		opening_checks[key] = button
		button.toggled.connect(func(opened: bool) -> void: opening_requested.emit(key,opened))
	var row := HBoxContainer.new()
	column.add_child(row)
	for opened in [true,false]:
		var button := Button.new()
		button.text = "Abrir tudo" if opened else "Fechar tudo"
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size.y = 34
		button.pressed.connect(func() -> void:
			for key in opening_checks:
				request_open(key,opened))
		row.add_child(button)
	note(column,"Duas portas laterais neste hatch provisório. As aberturas são animadas; ao reabrir o jogo, as peças começam fechadas.")

func build_mechanics(column: VBoxContainer) -> void:
	column.add_child(label("Peças do motor"))
	var show_engine := Button.new()
	show_engine.text = "Ver motor (abrir capô)"
	show_engine.custom_minimum_size.y = 34
	show_engine.pressed.connect(func() -> void:
		request_open("hood",true)
		view_requested.emit("hood"))
	column.add_child(show_engine)
	sport_intake_check = check_button(column,"Filtro esportivo",state.sport_intake)
	sport_intake_check.toggled.connect(func(enabled: bool) -> void:
		state.sport_intake = enabled
		state.intake_style = 1 if enabled else 0
		intake_option.select(state.intake_style)
		changed()
		request_open("hood",true))
	turbo_check = check_button(column,"Kit turbo visual",state.turbo_visual)
	turbo_check.toggled.connect(func(enabled: bool) -> void:
		state.turbo_visual = enabled
		changed()
		request_open("hood",true))
	brace_check = check_button(column,"Barra de amarração",state.strut_brace)
	brace_check.toggled.connect(func(enabled: bool) -> void:
		state.strut_brace = enabled
		changed()
		request_open("hood",true))
	note(column,"Peças visuais: não alteram potência ou física nesta entrega.")
	intake_option = exterior_option(column,"Modelo de filtro",State.INTAKES,"intake_style")
	intake_option.item_selected.connect(func(index: int) -> void:
		state.sport_intake = index > 0
		sport_intake_check.set_pressed_no_signal(index > 0)
		changed()
		request_open("hood",true))
	sound_option = exterior_option(column,"Ronco do motor",State.ENGINE_SOUNDS,"engine_sound")
	column.add_child(label("Volume do motor"))
	volume_slider = slider(0,1,0.05,state.engine_volume)
	column.add_child(volume_slider)
	volume_slider.value_changed.connect(func(value: float) -> void:
		state.engine_volume = value
		changed())
	preview_check = check_button(column,"Ouvir prévia (W para acelerar)",false)
	preview_check.toggled.connect(func(active: bool) -> void: preview_requested.emit(active))
	note(column,"Roncos sintetizados: Automático adapta ao filtro e prioriza o turbo instalado. As peças continuam sem alterar potência.")
	column.add_child(HSeparator.new())
	column.add_child(label("Som no porta-malas"))
	audio_option = dropdown(State.AUDIO_NAMES,state.audio_setup)
	column.add_child(audio_option)
	audio_option.item_selected.connect(func(index: int) -> void:
		state.audio_setup = index
		changed()
		request_open("trunk",true))
	var show_trunk := Button.new()
	show_trunk.text = "Ver porta-malas (abrir)"
	show_trunk.custom_minimum_size.y = 34
	show_trunk.pressed.connect(func() -> void:
		request_open("trunk",true)
		view_requested.emit("trunk"))
	column.add_child(show_trunk)
	note(column,"Montagens visuais de caixas e falantes; ainda não reproduzem áudio.")

func build_interior(column: VBoxContainer) -> void:
	column.add_child(label("Estofado"))
	upholstery_option = dropdown(State.UPHOLSTERIES,state.upholstery)
	column.add_child(upholstery_option)
	upholstery_option.item_selected.connect(func(index: int) -> void:
		state.upholstery = index
		changed())
	column.add_child(label("Cor dos bancos"))
	seat_picker = picker(state.seat_color)
	column.add_child(seat_picker)
	seat_picker.color_changed.connect(func(color: Color) -> void:
		state.seat_color = color
		changed())
	column.add_child(label("Cor do painel e portas"))
	interior_picker = picker(state.interior_color)
	column.add_child(interior_picker)
	interior_picker.color_changed.connect(func(color: Color) -> void:
		state.interior_color = color
		changed())
	var show := Button.new()
	show.text = "Ver interior (abrir portas)"
	show.custom_minimum_size.y = 34
	show.pressed.connect(func() -> void:
		request_open("left_door",true)
		request_open("right_door",true)
		view_requested.emit("interior"))
	column.add_child(show)
	note(column,"Tecido, couro sintético e esportivo bicolor são materiais simplificados. No bicolor, as laterais dos bancos usam a cor do interior.")

func exterior_option(column: VBoxContainer, title: String, choices: Array, field: String) -> OptionButton:
	column.add_child(label(title))
	var option := dropdown(choices,state.get(field))
	column.add_child(option)
	option.item_selected.connect(func(index: int) -> void:
		state.set(field,index)
		changed())
	return option

func build_exterior(column: VBoxContainer) -> void:
	bumper_option = exterior_option(column,"Conjunto de para-choques",State.BUMPERS,"bumper_style")
	front_option = independent_option(column,"Para-choque dianteiro",["Usar conjunto","Original","Esportivo","Touring","Baixo • arrasta no chão"],"front_bumper_style")
	rear_option = independent_option(column,"Para-choque traseiro",["Usar conjunto","Original","Esportivo","Touring","Baixo • arrasta no chão"],"rear_bumper_style")
	skirt_option = independent_option(column,"Saia lateral",["Usar body kit","Sem saia","Esportiva","Baixa • arrasta no chão"],"side_skirt_style")
	fender_option = exterior_option(column,"Para-lamas / alargadores",State.FENDERS,"fender_style")
	kit_option = exterior_option(column,"Body kit",State.KITS,"body_kit")
	tail_option = exterior_option(column,"Sinaleiras / lanternas traseiras",State.TAILLIGHTS,"taillight_style")
	note(column,"Peças procedurais próprias. O kit aero acrescenta saias, lip e aerofólio; os alargadores acompanham a carroceria.")

func build_stickers(column: VBoxContainer) -> void:
	sticker_option = exterior_option(column,"Desenho do adesivo",State.STICKERS,"sticker_style")
	column.add_child(label("Cor do adesivo"))
	sticker_picker = picker(state.sticker_color)
	column.add_child(sticker_picker)
	sticker_picker.color_changed.connect(func(color: Color) -> void:
		state.sticker_color = color
		changed())
	note(column,"Faixa lateral, listras no capô/teto ou número nas portas. Os adesivos das portas e do capô acompanham a abertura das peças.")

func build_suspension(column: VBoxContainer) -> void:
	var value := label("Rebaixamento: %.1f cm" % state.lowering_cm)
	column.add_child(value)
	lowering_slider = slider(0,6,0.5,state.lowering_cm)
	column.add_child(lowering_slider)
	lowering_slider.value_changed.connect(func(amount: float) -> void:
		state.lowering_cm = amount
		value.text = "Rebaixamento: %.1f cm" % amount
		changed())
	note(column,"Regulagem visual de 0 a 6 cm. As rodas continuam apoiadas no piso; a carroceria e seus acessórios descem juntos. Ainda não simula suspensão durante a direção.")

func independent_option(column: VBoxContainer, title: String, options: Array, field: String) -> OptionButton:
	column.add_child(label(title))
	var option := dropdown(options,int(state.get(field))+1)
	column.add_child(option)
	option.item_selected.connect(func(index: int) -> void:
		state.set(field,index-1)
		changed())
	return option

func build_performance(column: VBoxContainer) -> void:
	performance_option = exterior_option(column,"Preparação do motor",State.PREPARATIONS,"performance_level")
	nitro_check = check_button(column,"Instalar nitro",state.nitro_enabled)
	nitro_check.toggled.connect(func(enabled: bool) -> void:
		if enabled and economy != null and "nitro" not in economy.data.inventory:
			nitro_check.set_pressed_no_signal(false)
			return
		state.nitro_enabled = enabled
		changed())
	condition_label = label("")
	column.add_child(condition_label)
	refresh_condition()
	var repair := Button.new()
	repair.text = "Reparar e recarregar nitro"
	repair.custom_minimum_size.y = 38
	repair.pressed.connect(func() -> void: repair_requested.emit())
	column.add_child(repair)
	note(column,"Preparações aumentam aceleração e velocidade. Na pista, segure SHIFT ao acelerar para usar nitro. Colisões reduzem o estado e o desempenho; em 0% o motor deixa de acelerar. Preparação e nitro exigem peças possuídas; compre na loja do bairro. Reparo é pago pelo banco.")

func refresh_condition() -> void:
	if economy != null and performance_option != null:
		performance_option.select(state.performance_level)
		if nitro_check != null: nitro_check.set_pressed_no_signal(state.nitro_enabled)
		for level in performance_option.item_count: performance_option.set_item_disabled(level,not economy.owns_level(level))
		if nitro_check != null: nitro_check.disabled = "nitro" not in economy.data.inventory
	if condition_label != null:
		condition_label.text = "Estado: %.0f%% • Nitro: %.0f%%" % [state.vehicle_health,state.nitro_charge]

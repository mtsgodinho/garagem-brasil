extends RefCounted
## Valores em centavos; uma transação só é aplicada após gravação bem-sucedida.
signal changed
const PAYMENTS := {"delivery":[35000,"bank"],"uber":[45000,"bank"],"garbage":[70000,"bank"],"traffic":[110000,"cash"],"robbery":[140000,"cash"],"race":[90000,"cash"]}
const LIMIT := 1000000000
const CATALOG := {
	"engine_1":{"label":"Preparação Rua","price":60000,"level":1},
	"engine_2":{"label":"Preparação Esportiva","price":140000,"level":2},
	"engine_3":{"label":"Preparação Competição","price":240000,"level":3},
	"nitro":{"label":"Kit nitro","price":85000,"level":0},
}
var file_path := "user://cidade/profile.json"
var enabled := true
var blocked := false
var message := ""
var vehicle: Resource
var data: Dictionary = defaults()

static func defaults() -> Dictionary:
	return {"schema":3,"ticket_counter":0,"pending_ticket":"","health":100.0,"charge":100.0,"equipped_level":0,"equipped_nitro":false,"cash":25000,"bank":150000,"heat":0,"inventory":[],"completed":[],"ledger":[],"best_race":0.0}

static func money(cents: int) -> String:
	return "R$ %d,%02d" % [cents/100,cents%100]

static func whole(value: Variant, maximum: int = LIMIT) -> bool:
	return typeof(value) in [TYPE_INT,TYPE_FLOAT] and is_finite(float(value)) and float(value)==floorf(float(value)) and value>=0 and value<=maximum

func decode(raw: Variant) -> Dictionary:
	if not raw is Dictionary or not whole(raw.get("schema"),3) or int(raw.schema) not in [1,2,3]: return {}
	if raw.schema == 1:
		raw = raw.duplicate(true)
		for key in ["health","charge","equipped_level","equipped_nitro"]: raw[key] = defaults()[key]
		raw.schema = 2
	if raw.schema == 2:
		raw = raw.duplicate(true)
		raw.ticket_counter = 0
		raw.pending_ticket = ""
		raw.schema = 3
	if not whole(raw.get("ticket_counter")) or not raw.get("pending_ticket") is String or raw.pending_ticket.length()>140: return {}
	for key in ["health","charge"]:
		var value: Variant = raw.get(key)
		if typeof(value) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(float(value)) or value<0 or value>100: return {}
	if not whole(raw.get("equipped_level"),3) or typeof(raw.get("equipped_nitro")) != TYPE_BOOL: return {}
	for key in ["cash","bank"]:
		if not whole(raw.get(key)): return {}
	if not whole(raw.get("heat"),3): return {}
	for key in ["inventory","completed","ledger"]:
		if not raw.get(key) is Array: return {}
	if raw.inventory.size()>4 or raw.completed.size()>256 or raw.ledger.size()>60: return {}
	for key in raw.inventory:
		if not key is String or not CATALOG.has(key): return {}
	if raw.equipped_level>0 and "engine_%d" % int(raw.equipped_level) not in raw.inventory: return {}
	if raw.equipped_nitro and "nitro" not in raw.inventory: return {}
	for key in raw.completed:
		if not key is String or key.is_empty() or key.length()>140: return {}
	for entry in raw.ledger:
		if not entry is Dictionary or not entry.get("text") is String or entry.text.length()>200: return {}
	var best: Variant = raw.get("best_race")
	if typeof(best) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(float(best)) or best<0 or best>86400: return {}
	return raw.duplicate(true)

func read_document(path: String) -> Dictionary:
	if not FileAccess.file_exists(path): return {}
	var file := FileAccess.open(path,FileAccess.READ)
	if file == null or file.get_length()>131072: return {}
	var parser := JSON.new()
	if parser.parse(file.get_as_text()) != OK: return {}
	return decode(parser.data)

func load_profile(legacy: Resource = null) -> void:
	blocked = false
	message = ""
	vehicle = legacy
	if not enabled:
		data = initial_data(legacy)
		return
	var saved := read_document(file_path)
	if saved.is_empty() and (FileAccess.file_exists(file_path) or FileAccess.file_exists(file_path+".bak")):
		saved = read_document(file_path+".bak")
		if saved.is_empty():
			blocked = true
			message = "Perfil financeiro inválido. Arquivos preservados; transações bloqueadas."
			return
		message = "Perfil recuperado do backup."
	if not saved.is_empty():
		data = saved
		apply_vehicle()
		return
	data = initial_data(legacy)
	commit(data,"Bem-vindo ao bairro: carteira e conta abertas")

func initial_data(legacy: Resource) -> Dictionary:
	var initial := defaults()
	if legacy != null:
		for level in range(1,legacy.performance_level+1): initial.inventory.append("engine_%d" % level)
		if legacy.nitro_enabled: initial.inventory.append("nitro")
		initial.equipped_level = legacy.performance_level
		initial.equipped_nitro = legacy.nitro_enabled
		initial.health = legacy.vehicle_health
		initial.charge = legacy.nitro_charge
	return initial

func vehicle_base() -> Dictionary:
	var next := data.duplicate(true)
	if vehicle != null:
		next.health = vehicle.vehicle_health
		next.charge = vehicle.nitro_charge
	return next

func apply_vehicle() -> void:
	if vehicle == null: return
	vehicle.vehicle_health = data.health
	vehicle.nitro_charge = data.charge
	vehicle.performance_level = int(data.equipped_level)
	vehicle.nitro_enabled = data.equipped_nitro

func save_vehicle() -> bool:
	if vehicle == null: return true
	if is_equal_approx(data.health,vehicle.vehicle_health) and is_equal_approx(data.charge,vehicle.nitro_charge): return true
	return commit(vehicle_base(),"Estado mecânico salvo")

func commit(candidate: Dictionary, text: String) -> bool:
	if blocked:
		message = "Perfil financeiro bloqueado; seus arquivos foram preservados."
		return false
	var next := candidate.duplicate(true)
	next.ledger.push_front({"text":text,"at":Time.get_datetime_string_from_system()})
	while next.ledger.size()>60: next.ledger.pop_back()
	if decode(next).is_empty():
		message = "Transação inválida."
		return false
	if enabled:
		var error := DirAccess.make_dir_recursive_absolute(file_path.get_base_dir())
		if error == OK:
			var file := FileAccess.open(file_path+".tmp",FileAccess.WRITE)
			if file == null: error = FileAccess.get_open_error()
			else:
				file.store_string(JSON.stringify(next,"\t"))
				file.flush()
				error = file.get_error()
				file.close()
		if error == OK and FileAccess.file_exists(file_path):
			if not read_document(file_path).is_empty(): error = DirAccess.copy_absolute(file_path,file_path+".bak")
			else:
				error = DirAccess.rename_absolute(file_path,file_path+".invalid-%s-%s" % [Time.get_unix_time_from_system(),Time.get_ticks_usec()])
		if error == OK: error = DirAccess.rename_absolute(file_path+".tmp",file_path)
		if error != OK:
			message = "Não foi possível gravar. Saldo e peças não foram alterados."
			return false
	data = next
	apply_vehicle()
	message = text
	changed.emit()
	return true

func transfer(source: String, amount: int) -> bool:
	if source not in ["cash","bank"] or amount<=0 or amount>LIMIT:
		message = "Informe um valor positivo."
		return false
	var target := "bank" if source == "cash" else "cash"
	if data[source]<amount:
		message = "Saldo insuficiente."
		return false
	var next := vehicle_base()
	next[source] -= amount
	next[target] += amount
	return commit(next,("Depósito: " if source == "cash" else "Saque: ")+money(amount))

func pix(amount: int, target: String) -> bool:
	if target not in ["Mercado do Bairro","Posto Central","Serviços Municipais"]:
		message = "Destinatário simulado inválido."
		return false
	return spend("bank",amount,"PIX no jogo → "+target)

func spend(account: String, amount: int, label: String) -> bool:
	if account not in ["cash","bank"] or amount<=0 or amount>LIMIT or data[account]<amount:
		message = "Valor inválido ou saldo insuficiente."
		return false
	var next := vehicle_base()
	next[account] -= amount
	return commit(next,label+": -"+money(amount))

func reward(id: String, amount: int, account: String, label: String, race_time: float = 0) -> bool:
	if id.is_empty() or id != data.pending_ticket or id in data.completed or amount<=0 or amount>LIMIT or account not in ["cash","bank"]:
		message = "Pagamento já processado ou inválido."
		return false
	var kind := id.get_slice("-",0)
	if not PAYMENTS.has(kind) or amount != PAYMENTS[kind][0] or account != PAYMENTS[kind][1]:
		message = "Valor de prêmio incompatível com o serviço."
		return false
	if not is_finite(race_time) or race_time<0 or race_time>86400: return false
	if (kind == "race" and race_time<=0) or (kind != "race" and race_time != 0): return false
	var next := vehicle_base()
	next[account] += amount
	next.completed.append(id)
	next.pending_ticket = ""
	while next.completed.size()>256: next.completed.pop_front()
	if race_time>0 and (next.best_race == 0 or race_time<next.best_race): next.best_race = race_time
	return commit(next,label+": +"+money(amount))

func buy(key: String, account: String) -> bool:
	if not CATALOG.has(key) or key in data.inventory or account not in ["bank","cash"]:
		message = "Peça inválida ou já possuída."
		return false
	var item: Dictionary = CATALOG[key]
	if data[account]<item.price:
		message = "Saldo insuficiente para esta peça."
		return false
	var next := vehicle_base()
	next[account] -= item.price
	next.inventory.append(key)
	if key == "nitro": next.equipped_nitro = true
	else: next.equipped_level = CATALOG[key].level
	return commit(next,"Compra: "+item.label+" -"+money(item.price))

func owns_level(level: int) -> bool:
	return level == 0 or "engine_%d" % level in data.inventory

func set_heat(value: int) -> bool:
	if value == data.heat: return true
	var next := vehicle_base()
	next.heat = clampi(value,0,3)
	return commit(next,"Atenção policial: %d / 3" % next.heat)

func reserve_ticket(kind: String) -> String:
	if not PAYMENTS.has(kind) or kind == "race": return ""
	var next := vehicle_base()
	next.ticket_counter += 1
	var id := kind+"-%d" % int(next.ticket_counter)
	next.pending_ticket = id
	return id if commit(next,"Serviço aceito: "+kind) else ""

func abandon_ticket() -> bool:
	if data.pending_ticket.is_empty(): return true
	var next := vehicle_base()
	next.pending_ticket = ""
	return commit(next,"Atividade encerrada sem premiação")

func enter_race(fee: int = 20000) -> String:
	if fee != 20000 or data.cash<fee:
		message = "A inscrição exige "+money(20000)+" em espécie."
		return ""
	var next := vehicle_base()
	next.ticket_counter += 1
	var id := "race-%d" % int(next.ticket_counter)
	next.pending_ticket = id
	next.cash -= fee
	next.heat = maxi(1,int(next.heat))
	return id if commit(next,"Inscrição na corrida de rua: -"+money(fee)) else ""

func fine(amount: int) -> bool:
	var next := vehicle_base()
	var from_cash := mini(int(next.cash),amount)
	next.cash -= from_cash
	var from_bank := mini(int(next.bank),amount-from_cash)
	next.bank -= from_bank
	next.heat = 0
	next.pending_ticket = ""
	return commit(next,"Abordagem: multa de "+money(from_cash+from_bank))

func equip(level: int, nitro: bool) -> bool:
	if not owns_level(level) or (nitro and "nitro" not in data.inventory):
		message = "Compre a peça na loja da cidade antes de instalar."
		apply_vehicle()
		return false
	if data.equipped_level == level and data.equipped_nitro == nitro: return true
	var next := vehicle_base()
	next.equipped_level = level
	next.equipped_nitro = nitro
	return commit(next,"Peças possuídas instaladas")

func service(account: String) -> bool:
	if vehicle == null or account not in ["bank","cash"]: return false
	var cost := roundi((100-vehicle.vehicle_health)*100+(100-vehicle.nitro_charge)*50)
	if data[account]<cost:
		message = "Saldo insuficiente para reparar e recarregar."
		return false
	var next := vehicle_base()
	next[account] -= cost
	next.health = 100.0
	next.charge = 100.0
	return commit(next,"Reparo e recarga: -"+money(cost))

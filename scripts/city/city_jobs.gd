extends RefCounted
signal changed
signal notice(text: String)
const Layout = preload("res://scripts/city/city_layout.gd")
const OFFERS := {
	"delivery":{"name":"Entregador • encomendas","pay":35000,"account":"bank","seconds":240.0,"pickup":Vector3(-120,0,240),"drop":Vector3(120,0,120)},
	"uber":{"name":"Motorista de aplicativo","pay":45000,"account":"bank","seconds":300.0,"pickup":Vector3(240,0,0),"drop":Vector3(-120,0,-120)},
	"garbage":{"name":"Lixeiro • coleta leve","pay":70000,"account":"bank","seconds":600.0,"pickup":Vector3.ZERO,"drop":Layout.RECYCLING},
	"traffic":{"name":"Tráfico • carga de droga fictícia","pay":110000,"account":"cash","seconds":300.0,"pickup":Vector3(-240,0,-240),"drop":Vector3(240,0,-120)},
	"robbery":{"name":"Roubo • estabelecimento fictício","pay":140000,"account":"cash","seconds":300.0,"pickup":Vector3(0,0,0),"drop":Vector3(120,0,-240)},
}
var profile: RefCounted
var active: Dictionary = {}
var available: Array[bool] = [true,true,true,true,true,true]
var refill: Array[float] = [0.0,0.0,0.0,0.0,0.0,0.0]
var sequence := 0
var session := str(Time.get_unix_time_from_system())+"-"+str(Time.get_ticks_usec())

func new_id(prefix: String) -> String:
	sequence += 1
	return prefix+"-"+session+"-"+str(sequence)

func accept(kind: String) -> bool:
	if not active.is_empty() or not OFFERS.has(kind):
		notice.emit("Conclua ou encerre o serviço atual.")
		return false
	if kind == "garbage" and false in available:
		notice.emit("A coleta anterior esvaziou lixeiras. Elas voltam a encher em até 2 minutos.")
		return false
	var ticket: String = profile.reserve_ticket(kind)
	if ticket.is_empty():
		notice.emit(profile.message)
		return false
	active = {"kind":kind,"id":ticket,"stage":0,"remaining":OFFERS[kind].seconds,"action":0.0}
	notice.emit("Serviço aceito. Siga o marcador no mapa e pressione E parado.")
	changed.emit()
	return true

func target() -> Vector3:
	if active.is_empty(): return Layout.OFFICE
	if active.kind == "garbage":
		return Layout.BINS[active.stage] if active.stage<6 else Layout.RECYCLING
	return OFFERS[active.kind].pickup if active.stage == 0 else OFFERS[active.kind].drop

func objective() -> String:
	if active.is_empty(): return "J: trabalhos • B: banco • L: loja • M: mapa"
	if active.kind == "garbage": return "Coletar lixo %d / 6 • E parado" % (active.stage+1) if active.stage<6 else "Descarregar no centro de reciclagem • E"
	if active.kind == "uber": return "Buscar passageiro • E parado" if active.stage == 0 else "Levar passageiro ao destino • E parado"
	if active.kind == "robbery": return "Iniciar roubo fictício • E e aguarde parado 6 s" if active.stage == 0 else "Entregar carga roubada no esconderijo • E"
	return "Retirar carga • E parado" if active.stage == 0 else "Entregar carga no destino • E parado"

func interact(at: Vector3, speed: float) -> bool:
	if active.is_empty(): return false
	if absf(speed)>0.5 or Vector2(at.x-target().x,at.z-target().z).length()>9:
		notice.emit("Pare perto do marcador amarelo para interagir.")
		return false
	if active.kind == "robbery" and active.stage == 0:
		if active.action <= 0:
			active.action = 6.0
			notice.emit("Ação fictícia em andamento. Mantenha o veículo parado junto ao local.")
		return true
	return reach_target()

func reach_target() -> bool:
	var kind: String = active.kind
	if kind == "garbage" and active.stage<6:
		available[active.stage] = false
		refill[active.stage] = 120.0
		active.stage += 1
		notice.emit("Lixeira esvaziada. "+objective())
	elif kind != "garbage" and active.stage == 0:
		if kind in ["traffic","robbery"] and not profile.set_heat(maxi(int(profile.data.heat),2 if kind == "traffic" else 3)):
			notice.emit(profile.message)
			return false
		active.stage = 1
		notice.emit("Passageiro embarcou. Siga ao destino." if kind == "uber" else "Carga recolhida. Siga ao destino.")
	else:
		var offer: Dictionary = OFFERS[kind]
		if not profile.reward(active.id,offer.pay,offer.account,offer.name):
			notice.emit(profile.message+" Pressione E para tentar novamente.")
			return false
		notice.emit("Serviço concluído: "+profile.money(offer.pay)+(" na conta por PIX." if offer.account == "bank" else " em espécie."))
		active.clear()
	changed.emit()
	return true

func step(delta: float, at: Vector3, speed: float) -> void:
	for i in refill.size():
		if refill[i]>0:
			refill[i] = maxf(0,refill[i]-delta)
			if refill[i] == 0:
				available[i] = true
				changed.emit()
	if active.is_empty(): return
	active.remaining = maxf(0,active.remaining-delta)
	if active.remaining == 0:
		cancel("Prazo encerrado. Serviço cancelado sem pagamento.")
		return
	if active.action>0:
		if absf(speed)>0.5 or at.distance_to(target())>9:
			active.action = 0.0
			notice.emit("Ação interrompida. Pare no marcador e pressione E novamente.")
		else:
			active.action = maxf(0,active.action-delta)
			if active.action == 0: reach_target()

func cancel(text: String = "Serviço encerrado sem pagamento.") -> void:
	profile.abandon_ticket()
	active.clear()
	notice.emit(text)
	changed.emit()

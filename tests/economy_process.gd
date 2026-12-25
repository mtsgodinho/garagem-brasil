extends SceneTree
func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var state = load("res://scripts/customization/vehicle_customization.gd").new()
	var profile = load("res://scripts/economy/city_profile.gd").new()
	profile.file_path = args[1]
	if args[0] == "write":
		state.performance_level = 3
		state.nitro_enabled = true
		state.vehicle_health = 42
		state.nitro_charge = 30
	profile.load_profile(state)
	if args[0] == "write":
		var ticket: String = profile.reserve_ticket("delivery")
		if not profile.reward(ticket,35000,"bank","Entrega") or not profile.transfer("cash",10000) or not profile.service("bank"):
			push_error("Falha ao gravar transações de teste")
			quit(1); return
	else:
		if profile.data.bank != 185700 or profile.data.cash != 15000 or state.performance_level != 3 or not state.nitro_enabled or state.vehicle_health != 100 or state.nitro_charge != 100:
			push_error("Carteira peças e reparo não voltaram juntos em outro processo")
			quit(1); return
		if profile.reward("delivery-1",35000,"bank","Duplicado") or profile.data.bank != 185700:
			push_error("Prêmio duplicado após reabrir")
			quit(1); return
	print("PASS: perfil financeiro em processo independente "+args[0])
	quit()

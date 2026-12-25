extends RefCounted
## Único ponto de cobrança de reparo para oficina, pista e cidade.
static func cost(state: Resource) -> int:
	return roundi((100-state.vehicle_health)*100+(100-state.nitro_charge)*50)
static func repair(profile: RefCounted, state: Resource, account: String = "bank") -> bool:
	if profile == null: return false
	if profile.vehicle != state: return false
	return profile.service(account)

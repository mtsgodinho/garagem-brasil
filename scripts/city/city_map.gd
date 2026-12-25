extends Control
const Layout = preload("res://scripts/city/city_layout.gd")
var city: Node3D
var expanded := false
func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	resize_map()
func toggle() -> void:
	expanded = not expanded
	resize_map()
func resize_map() -> void:
	size = Vector2(540,540) if expanded else Vector2(220,220)
	position = Vector2(370,80) if expanded else Vector2(1036,135)
func point(at: Vector3) -> Vector2:
	return Vector2((at.x+320)/640.0,(at.z+320)/640.0)*(size-Vector2(20,20))+Vector2(10,10)
func _process(_delta: float) -> void: queue_redraw()
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color(.035,.07,.09,.95))
	for line in Layout.ROADS:
		draw_line(point(Vector3(line,0,-280)),point(Vector3(line,0,280)),Color("64727c"),size.x*18/640)
		draw_line(point(Vector3(-280,0,line)),point(Vector3(280,0,line)),Color("64727c"),size.x*18/640)
	if city == null or city.driver == null: return
	var target: Vector3 = city.target_position()
	var route := Layout.route(city.driver.position,target)
	for i in range(1,route.size()): draw_line(point(route[i-1]),point(route[i]),Color("d9b75c"),2)
	for i in Layout.BINS.size(): draw_circle(point(Layout.BINS[i]),3,Color("63c782") if city.jobs.available[i] else Color("50615c"))
	draw_circle(point(Layout.BANK),5,Color("7d9ee5"))
	draw_circle(point(Layout.GARAGE),5,Color("a3a9b3"))
	draw_circle(point(target),6,Color("f0bf45"),false,2)
	if city.police != null: draw_circle(point(city.police.position),4,Color("e96a6a") if city.profile.data.heat>0 else Color("519fe1"))
	var at := point(city.driver.position)
	var forward := Vector2(-sin(city.driver.rotation.y),-cos(city.driver.rotation.y))
	var side := Vector2(-forward.y,forward.x)
	draw_colored_polygon(PackedVector2Array([at+forward*8,at-forward*5+side*5,at-forward*5-side*5]),Color("eff3eb"))
	draw_string(ThemeDB.fallback_font,Vector2(8,18),"N ↑  AURORA   [M]",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("d4e2e4"))
	if expanded: draw_string(ThemeDB.fallback_font,Vector2(12,size.y-14),"Amarelo: objetivo • Azul: banco • Cinza: oficina • Verde: lixo",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color.WHITE)

extends Node3D
const Layout = preload("res://scripts/city/city_layout.gd")
var bins: Array[Node3D] = []
var materials := {}
var batch_count := 0

func mat(key: String, color: String, metallic: float = 0.0) -> StandardMaterial3D:
	if materials.has(key): return materials[key]
	var result := StandardMaterial3D.new()
	result.albedo_color = Color(color)
	result.roughness = .82
	result.metallic = metallic
	materials[key] = result
	return result

func box(label: String, size: Vector3, at: Vector3, material: Material, solid: bool = false, parent: Node3D = self) -> MeshInstance3D:
	var shape := BoxMesh.new()
	shape.size = size
	var node := MeshInstance3D.new()
	node.mesh = shape
	node.name = label
	node.position = at
	node.material_override = material
	parent.add_child(node)
	if solid:
		var body := StaticBody3D.new()
		var collision := CollisionShape3D.new()
		var collider := BoxShape3D.new()
		collider.size = size
		collision.shape = collider
		body.position = at
		body.add_child(collision)
		add_child(body)
	return node

func text(value: String, at: Vector3, size: int = 42) -> void:
	var node := Label3D.new()
	node.text = value
	node.position = at
	node.font_size = size
	node.pixel_size = .015
	node.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	node.no_depth_test = false
	add_child(node)

func _ready() -> void:
	name = "BairroAurora"
	box("Ground",Vector3(650,1,650),Vector3(0,-.51,0),mat("earth","607a54"),true)
	for road in Layout.ROADS:
		box("Road",Vector3(18,.02,555),Vector3(road,-.01,0),mat("asphalt","353b42"))
		box("Road",Vector3(555,.02,18),Vector3(0,-.009,road),materials.asphalt)
		for edge in [-9.5,9.5]:
			for interval in [[-277.5,-249.5],[-230.5,-129.5],[-110.5,-9.5],[9.5,110.5],[129.5,230.5],[249.5,277.5]]:
				var length: float = interval[1]-interval[0]
				var center: float = (interval[1]+interval[0])*.5
				box("Curb",Vector3(.4,.16,length),Vector3(road+edge,.07,center),mat("curb","a9a89d"))
				box("Curb",Vector3(length,.16,.4),Vector3(center,.07,road+edge),materials.curb)
		for z in range(-270,271,15):
			var at := Vector3(road,.012,z)
			var skip := false
			for cross in Layout.ROADS:
				if absf(z-cross)<14: skip = true
			if not skip:
				box("LaneMark",Vector3(.16,.006,5),at,mat("mark","e8ce7a"))
				box("LaneMark",Vector3(5,.006,.16),Vector3(z,.013,road),materials.mark)
	for x in [-180,-60,60,180]:
		for z in [-180,-60,60,180]:
			box("Sidewalk",Vector3(100,.12,100),Vector3(x,.04,z),mat("paving","898c87"))
			if x == 60 and z == 60:
				box("Park",Vector3(88,.10,88),Vector3(x,.15,z),mat("grass","518157"))
				for a in [-22,22]:
					for b in [-22,22]: tree(Vector3(x+a,0,z+b))
				for a in [-12,12]:
					box("BenchSeat",Vector3(3,.18,.7),Vector3(x+a,.65,z),mat("wood","795c45"))
					box("BenchBack",Vector3(3,.7,.12),Vector3(x+a,1,z+.4),materials.wood)
				continue
			for a in [-25,25]:
				for b in [-25,25]:
					if x == -180 and z == 180 and a == -25 and b == 25: continue
					var height := 7.0+float(posmod(int(x/12)+int(z/12)*3+int(a>0)*2+int(b>0),6))*3.0
					var at := Vector3(x+a,height/2+.1,z+b)
					var color_index := posmod(int(x/12)+int(z/12)+int(a>0)+int(b>0)*2,4)
					var color: String = ["9b846f","7d8c9a","ab9a7a","768e86"][color_index]
					box("Building",Vector3(25,height,28),at,mat("building%d" % color_index,color),true)
					box("Roof",Vector3(26,.35,29),at+Vector3(0,height/2,0),mat("roof","4d5861"))
					for floor_index in int(height/3):
						for window_x in [-8,-3,3,8]:
							box("Window",Vector3(1.8,1.6,.08),Vector3(at.x+window_x,2+floor_index*3,at.z+14.05),mat("glass","344d60",.4))
							box("Window",Vector3(.08,1.6,1.8),Vector3(at.x+12.55,2+floor_index*3,at.z+window_x),materials.glass)
					box("Door",Vector3(2,2.6,.10),Vector3(at.x,1.4,at.z+14.1),materials.glass)
			for a in [-42,42]: tree(Vector3(x+a,0,z))
	for side in [-1,1]:
		for center in [-180,-60,60,180]:
			for orientation in [0,1]:
				var at := Vector3(side*272,6.1,center) if orientation == 0 else Vector3(center,6.1,side*272)
				box("BorderBuilding",Vector3(23,12,23),at,mat("borderhouse","9b927d"),true)
				box("BorderRoof",Vector3(24,.3,24),at+Vector3(0,6,0),materials.roof)
				for floor_index in 3:
					for offset in [-7,0,7]:
						var window_at := Vector3(at.x-side*11.6,2+floor_index*3,at.z+offset) if orientation == 0 else Vector3(at.x+offset,2+floor_index*3,at.z-side*11.6)
						box("Window",Vector3(.08,1.6,1.8) if orientation == 0 else Vector3(1.8,1.6,.08),window_at,materials.glass)
	# Fachada da oficina, ponto de retorno do bairro.
	box("WorkshopBuilding",Vector3(25,7,24),Vector3(-216,3.6,224),mat("workshop","345d76"),true)
	box("WorkshopGate",Vector3(.12,4,10),Vector3(-228.6,2,224),mat("garagegate","27313c"))
	for h in range(1,8): box("GarageSlat",Vector3(.14,.06,9.5),Vector3(-228.7,h*.5,224),materials.curb)
	for place in [[Layout.GARAGE,"OFICINA / GARAGEM"],[Layout.BANK,"BANCO AURORA / PIX"],[Layout.OFFICE,"CENTRAL DE TRABALHOS"],[Layout.RECYCLING,"RECICLAGEM / DESCARGA"]]:
		var at: Vector3 = place[0]
		box("ServicePost",Vector3(.15,4,.15),at+Vector3(8,2,8),materials.roof)
		box("ServiceSign",Vector3(8,1.2,.2),at+Vector3(8,4,8),mat("sign","1d4c5d"))
		text(place[1],at+Vector3(8,4,8.15),36)
	for i in Layout.BINS.size(): make_bin(i,Layout.BINS[i])
	text("BAIRRO AURORA",Vector3(-240,7,267),64)
	for line in Layout.ROADS:
		for cross in [-240,0,240]:
			for offset in [-12,12]:
				box("LampPole",Vector3(.16,5,.16),Vector3(line+offset,2.5,cross+12),materials.roof)
				box("LampHead",Vector3(.5,.18,1.6),Vector3(line+offset,5,cross+11.5),mat("lamp","e1ddba"))
	for side in [-1,1]:
		box("Boundary",Vector3(2,1,620),Vector3(side*305,.5,0),materials.curb,true)
		box("Boundary",Vector3(620,1,2),Vector3(0,.5,side*305),materials.curb,true)
	bake()

func tree(at: Vector3) -> void:
	box("Trunk",Vector3(.6,3,.6),at+Vector3(0,1.5,0),mat("trunk","6a5644"))
	var crown := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 2.4
	mesh.height = 5
	mesh.radial_segments = 10
	mesh.rings = 5
	crown.mesh = mesh
	crown.position = at+Vector3(0,4.4,0)
	crown.material_override = mat("leaves","356448")
	add_child(crown)

func make_bin(index: int, at: Vector3) -> void:
	var bin := Node3D.new()
	bin.position = at
	bin.name = "Lixeira%d" % index
	add_child(bin)
	box("Container",Vector3(1.2,1.25,1.0),Vector3(0,.64,0),mat("bin","3e7854"),false,bin)
	box("Lid",Vector3(1.35,.10,.45),Vector3(0,1.30,.38),materials.bin,false,bin)
	var trash := Node3D.new()
	trash.name = "Trash"
	bin.add_child(trash)
	for i in 4:
		var sack := MeshInstance3D.new()
		var shape := SphereMesh.new()
		shape.radius = .26
		shape.height = .55
		shape.radial_segments = 10
		shape.rings = 5
		sack.mesh = shape
		sack.position = Vector3(-.3+(i%2)*.55,1.22+(i/2)*.18,-.2+(i/2)*.3)
		sack.material_override = mat("trash","252b31")
		trash.add_child(sack)
	bins.append(bin)

func refresh_bins(available: Array[bool]) -> void:
	for i in bins.size(): bins[i].get_node("Trash").visible = available[i]

func bake() -> void:
	var groups := {}
	for node in get_children():
		if not node is MeshInstance3D: continue
		var id: int = node.material_override.get_instance_id()
		if not groups.has(id):
			var surface := SurfaceTool.new()
			surface.begin(Mesh.PRIMITIVE_TRIANGLES)
			groups[id] = {"surface":surface,"material":node.material_override}
		groups[id].surface.append_from(node.mesh,0,node.transform)
		remove_child(node)
		node.queue_free()
	for id in groups:
		var batch := MeshInstance3D.new()
		batch.mesh = groups[id].surface.commit()
		batch.material_override = groups[id].material
		add_child(batch)
		batch_count += 1

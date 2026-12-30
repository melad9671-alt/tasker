extends Node3D

const ROAD_WIDTH := 18.0
const SEGMENT_LENGTH := 90.0
const SEGMENTS := 5
const SPEED := 28.0
const LANE_LIMIT := 6.0

var car: Node3D
var camera: Camera3D
var road_segments: Array[Node3D] = []
var scenery: Array[Node3D] = []
var target_x := 0.0
var touch_start := Vector2.ZERO
var dragging := false
var world_env: WorldEnvironment

func _ready() -> void:
	_setup_environment()
	_build_road()
	_build_car()
	_build_scenery()
	_build_camera()
	_build_ui()

func _setup_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.12, 0.30, 0.52)
	sky_mat.sky_horizon_color = Color(0.72, 0.82, 0.91)
	sky_mat.ground_bottom_color = Color(0.12, 0.16, 0.19)
	sky_mat.ground_horizon_color = Color(0.55, 0.62, 0.65)
	sky.sky_material = sky_mat
	env.sky = sky
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.65, 0.72, 0.82)
	env.ambient_light_energy = 0.8
	world_env = WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -28, 0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	add_child(sun)

func _mat(color: Color, roughness := 0.8, metallic := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	m.metallic = metallic
	return m

func _box(parent: Node3D, size: Vector3, pos: Vector3, material: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = pos
	node.material_override = material
	parent.add_child(node)
	return node

func _build_road() -> void:
	for i in range(SEGMENTS):
		var seg := Node3D.new()
		seg.position.z = -float(i) * SEGMENT_LENGTH
		add_child(seg)
		road_segments.append(seg)
		_box(seg, Vector3(ROAD_WIDTH, 0.35, SEGMENT_LENGTH), Vector3(0, -0.2, -SEGMENT_LENGTH * 0.5), _mat(Color(0.075,0.085,0.10),0.95))
		_box(seg, Vector3(0.22,0.04,SEGMENT_LENGTH), Vector3(-ROAD_WIDTH*0.5+0.5,0.01,-SEGMENT_LENGTH*0.5), _mat(Color(0.95,0.78,0.32)))
		_box(seg, Vector3(0.22,0.04,SEGMENT_LENGTH), Vector3(ROAD_WIDTH*0.5-0.5,0.01,-SEGMENT_LENGTH*0.5), _mat(Color(0.95,0.78,0.32)))
		for lane_x in [-3.0, 3.0]:
			for dash in range(9):
				_box(seg, Vector3(0.13,0.035,5.0), Vector3(lane_x,0.015,-float(dash)*10.0-4.0), _mat(Color(0.82,0.85,0.88)))
		_box(seg, Vector3(0.7,0.7,SEGMENT_LENGTH), Vector3(-ROAD_WIDTH*0.5-0.4,-0.02,-SEGMENT_LENGTH*0.5), _mat(Color(0.48,0.49,0.48)))
		_box(seg, Vector3(0.7,0.7,SEGMENT_LENGTH), Vector3(ROAD_WIDTH*0.5+0.4,-0.02,-SEGMENT_LENGTH*0.5), _mat(Color(0.48,0.49,0.48)))

func _build_car() -> void:
	car = Node3D.new()
	car.position = Vector3(0,0.15,-8)
	add_child(car)
	var red := _mat(Color(0.72,0.025,0.035),0.24,0.72)
	var dark := _mat(Color(0.025,0.04,0.06),0.18,0.25)
	var glass := _mat(Color(0.035,0.12,0.18),0.16,0.35)
	_box(car,Vector3(2.15,0.58,4.5),Vector3(0,0.65,0),red)
	_box(car,Vector3(1.72,0.55,2.0),Vector3(0,1.15,0.12),glass)
	_box(car,Vector3(1.9,0.12,1.1),Vector3(0,1.38,-1.42),red)
	for x in [-1.12,1.12]:
		for z in [-1.45,1.45]:
			var wheel := MeshInstance3D.new()
			var cylinder := CylinderMesh.new()
			cylinder.top_radius=0.39
			cylinder.bottom_radius=0.39
			cylinder.height=0.22
			wheel.mesh=cylinder
			wheel.rotation_degrees.z=90
			wheel.position=Vector3(x,0.42,z)
			wheel.material_override=dark
			car.add_child(wheel)
	_box(car,Vector3(0.55,0.12,0.12),Vector3(-0.55,0.62,-2.28),_mat(Color(1.0,0.8,0.55),0.25))
	_box(car,Vector3(0.55,0.12,0.12),Vector3(0.55,0.62,-2.28),_mat(Color(1.0,0.8,0.55),0.25))
	_box(car,Vector3(0.65,0.12,0.12),Vector3(-0.55,0.62,2.28),_mat(Color(0.8,0.015,0.02)))
	_box(car,Vector3(0.65,0.12,0.12),Vector3(0.55,0.62,2.28),_mat(Color(0.8,0.015,0.02)))

func _build_scenery() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed=20261230
	for side in [-1.0,1.0]:
		for i in range(34):
			var z := -float(i)*17.0-18.0
			var x := side*(14.0+rng.randf_range(0,15))
			var h := rng.randf_range(5.0,13.0)
			var w := rng.randf_range(5.0,9.0)
			var building := Node3D.new()
			building.position=Vector3(x,h*0.5-0.15,z)
			add_child(building)
			var palette=[Color(0.54,0.57,0.59),Color(0.72,0.67,0.56),Color(0.42,0.49,0.55),Color(0.65,0.62,0.58)]
			_box(building,Vector3(w,h,w*0.75),Vector3.ZERO,_mat(palette[rng.randi_range(0,palette.size()-1)]))
			var rows:=int(h/1.8)
			for row in range(rows):
				for col in range(2):
					var wx := (float(col)-0.5)*w*0.55
					_box(building,Vector3(0.48,0.72,0.04),Vector3(wx, -h*0.5+1.2+float(row)*1.65, -w*0.375-0.025),_mat(Color(0.16,0.27,0.35),0.3,0.15))
			scenery.append(building)
	for i in range(18):
		for side in [-1.0,1.0]:
			var tree := Node3D.new()
			tree.position=Vector3(side*12.0,0,-float(i)*32.0-15.0)
			add_child(tree)
			var trunk:=MeshInstance3D.new()
			var tm:=CylinderMesh.new()
			tm.top_radius=0.18
			tm.bottom_radius=0.28
			tm.height=2.4
			trunk.mesh=tm
			trunk.position.y=1.2
			trunk.material_override=_mat(Color(0.25,0.15,0.09))
			tree.add_child(trunk)
			var crown:=MeshInstance3D.new()
			var sm:=SphereMesh.new()
			sm.radius=1.7
			sm.height=3.5
			crown.mesh=sm
			crown.position.y=3.1
			crown.material_override=_mat(Color(0.12,0.28,0.18))
			tree.add_child(crown)
			scenery.append(tree)

func _build_camera() -> void:
	camera=Camera3D.new()
	camera.position=Vector3(0,5.2,10.5)
	camera.rotation_degrees=Vector3(-15,0,0)
	camera.current=true
	camera.fov=68
	car.add_child(camera)

func _build_ui() -> void:
	var layer:=CanvasLayer.new()
	add_child(layer)
	var label:=Label.new()
	label.text="HIGHWAY DRIVE"
	label.position=Vector2(28,22)
	label.add_theme_font_size_override("font_size",26)
	label.add_theme_color_override("font_color",Color(1,1,1))
	layer.add_child(label)
	var hint:=Label.new()
	hint.text="DRAG LEFT / RIGHT TO STEER"
	hint.position=Vector2(30,58)
	hint.add_theme_font_size_override("font_size",14)
	hint.add_theme_color_override("font_color",Color(0.82,0.88,0.93))
	layer.add_child(hint)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			touch_start=event.position
			dragging=true
		else:
			dragging=false
	elif event is InputEventScreenDrag and dragging:
		target_x=clamp(target_x+event.relative.x*0.018,-LANE_LIMIT,LANE_LIMIT)
	elif event is InputEventMouseButton:
		dragging=event.pressed
		touch_start=event.position
	elif event is InputEventMouseMotion and dragging:
		target_x=clamp(target_x+event.relative.x*0.025,-LANE_LIMIT,LANE_LIMIT)
	elif event is InputEventKey and event.pressed:
		if event.keycode==KEY_A or event.keycode==KEY_LEFT:
			target_x=max(-LANE_LIMIT,target_x-1.5)
		elif event.keycode==KEY_D or event.keycode==KEY_RIGHT:
			target_x=min(LANE_LIMIT,target_x+1.5)

func _process(delta: float) -> void:
	car.position.x=lerp(car.position.x,target_x, min(1.0,delta*5.0))
	car.position.z=-8.0
	for seg in road_segments:
		seg.position.z+=SPEED*delta
		if seg.position.z>SEGMENT_LENGTH:
			seg.position.z-=SEGMENT_LENGTH*SEGMENTS
	for obj in scenery:
		obj.position.z+=SPEED*delta
		if obj.position.z>18.0:
			obj.position.z-=610.0

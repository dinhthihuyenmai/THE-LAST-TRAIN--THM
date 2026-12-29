class_name Outside
extends Node3D
## Cảnh ngoài cửa sổ. Tàu đứng yên, cảnh vật trượt theo trục X.

const LOOP := 90.0
var travelled := 0.0
var _props: Array = []

func _ready() -> void:
	var sky := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(190, 95)
	sky.mesh = quad
	var sm := StandardMaterial3D.new()
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.albedo_texture = load("res://assets/scenery/sky.png")
	sm.disable_fog = true
	sky.material_override = sm
	sky.position = Vector3(-10, 25, -70)
	add_child(sky)
	var back := sky.duplicate()
	back.position = Vector3(10, 25, 70)
	back.rotation_degrees.y = 180
	add_child(back)
	Kit.box(self, Vector3(0, -1.15, 0), Vector3(220, 0.1, 140), Kit.mat(Color("241f33")))
	var pole := Kit.mat(Color("1d1722"))
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 40:
		var near := i % 4 == 0
		var side := -1.0 if i % 3 != 0 else 1.0
		var z := side * (rng.randf_range(11, 14) if near else rng.randf_range(15, 34))
		var h := rng.randf_range(5, 8)
		var p := Kit.picture(self, "res://assets/scenery/%s.png" % ("sakura" if i % 3 == 0 else "pine"), Vector3(0, -1.2, z), h, Color(0.62, 0.55, 0.78))
		p.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
		_props.append([p, rng.randf_range(0, LOOP)])
	for i in 6:
		_props.append([Kit.cyl(self, Vector3(0, 1.8, -4.2), 0.09, 6.0, pole), i * LOOP / 6.0])
	_place()

func advance(metres: float) -> void:
	travelled += metres
	_place()

func _place() -> void:
	for p in _props:
		var x := fposmod(p[1] - travelled, LOOP) - LOOP * 0.5
		p[0].position.x = x

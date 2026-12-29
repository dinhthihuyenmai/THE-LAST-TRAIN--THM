class_name TrainCar
extends Node3D
## Toa tàu duy nhất. Cửa lên tàu nằm ở phía -Z, sàn tàu ở y = 0.

const DOOR_Z := -1.4
var door: Node3D
var candle: OmniLight3D

func _ready() -> void:
	var wood := Kit.mat(Color("4a2a1c"), 0.0, 0.5)
	var dark := Kit.mat(Color("2b1712"), 0.0, 0.5)
	var red := Kit.mat(Color("8a1f1c"), 0.0, 0.55)
	var gold := Kit.mat(Color("b98a3e"), 0.0, 0.35)
	var lamp := Kit.mat(Color("ffd08a"), 1.6)
	Kit.box(self, Vector3(0, -0.05, 0), Vector3(9, 0.1, 2.8), Kit.mat(Color("3a332c")))
	Kit.box(self, Vector3(0, 2.55, 0), Vector3(9, 0.1, 2.8), wood)
	for x in [-3.0, -1.5, 0.0, 1.5, 3.0]:
		Kit.box(self, Vector3(x, 2.46, 0), Vector3(0.08, 0.08, 2.8), gold)
	for x in [-4.5, 4.5]:
		Kit.box(self, Vector3(x, 1.25, 0), Vector3(0.1, 2.6, 2.8), wood)
		Kit.box(self, Vector3(x - signf(x) * 0.07, 1.65, 0), Vector3(0.04, 0.9, 1.5), gold)
		Kit.box(self, Vector3(x - signf(x) * 0.1, 1.65, 0), Vector3(0.04, 0.8, 1.4), Kit.mat(Color("2c2a55"), 0.3))
		_seat(Vector3(x - signf(x) * 0.4, 0, 0), 90.0 if x < 0 else -90.0, 1.9, red, dark)
	_wall(1.4, false, wood, dark, gold)
	_wall(DOOR_Z, true, wood, dark, gold)
	for x in [-2.7, 0.0, 2.7]:
		_seat(Vector3(x, 0, 1.0), 180, 2.0, red, dark)
	for x in [-3.6, -1.45, 1.45, 3.6]:
		Kit.cyl(self, Vector3(x, 1.95, 1.3), 0.06, 0.26, lamp)
	Kit.light(self, Vector3(-2.3, 2.1, 0.5), Color("ffb066"), 1.5, 4.5)
	Kit.light(self, Vector3(2.3, 2.1, 0.5), Color("ffb066"), 1.5, 4.5)
	# Bàn nhỏ và ngọn nến
	Kit.box(self, Vector3(1.75, 0.6, -0.95), Vector3(0.6, 0.05, 0.5), Kit.mat(Color("7a4522"), 0.0, 0.4))
	Kit.box(self, Vector3(1.75, 0.3, -0.95), Vector3(0.1, 0.6, 0.1), dark)
	Kit.cyl(self, Vector3(1.75, 0.72, -0.95), 0.05, 0.18, Kit.mat(Color("fff0d0"), 0.6))
	Kit.cyl(self, Vector3(1.75, 0.84, -0.95), 0.012, 0.06, Kit.mat(Color("ffc45a"), 4.0))
	candle = Kit.light(self, Vector3(1.75, 0.98, -0.9), Color("ffa040"), 0.8, 2.6)
	_build_door(dark, gold)

func _wall(z: float, has_door: bool, wood: Material, dark: Material, gold: Material) -> void:
	var glass := Kit.mat(Color(0.55, 0.6, 0.9, 0.07))
	var spans := [[-4.5, -0.98], [0.98, 4.5]] if has_door else [[-4.5, 4.5]]
	for s in spans:
		var c: float = (s[0] + s[1]) * 0.5
		var w: float = s[1] - s[0]
		Kit.box(self, Vector3(c, 0.45, z), Vector3(w, 0.9, 0.1), wood)
		Kit.box(self, Vector3(c, 2.28, z), Vector3(w, 0.45, 0.1), wood)
		Kit.box(self, Vector3(c, 0.92, z), Vector3(w, 0.05, 0.16), gold)
		Kit.box(self, Vector3(c, 2.04, z), Vector3(w, 0.05, 0.16), gold)
		Kit.box(self, Vector3(c, 1.48, z), Vector3(w, 1.1, 0.02), glass)
		var n := int(round(w / 1.17))
		for i in n + 1:
			Kit.box(self, Vector3(s[0] + w * i / n, 1.27, z), Vector3(0.2, 2.55, 0.14), dark)
	if has_door:
		Kit.box(self, Vector3(0, 2.38, z), Vector3(2.0, 0.3, 0.14), wood)
		Kit.box(self, Vector3(0, 2.22, z + 0.02), Vector3(2.0, 0.05, 0.16), gold)

func _seat(pos: Vector3, rot: float, w: float, red: Material, dark: Material) -> void:
	var s := Node3D.new()
	s.position = pos
	s.rotation_degrees.y = rot
	add_child(s)
	Kit.box(s, Vector3(0, 0.2, 0), Vector3(w, 0.4, 0.5), dark)
	Kit.box(s, Vector3(0, 0.46, 0), Vector3(w, 0.12, 0.55), red)
	Kit.box(s, Vector3(0, 0.76, -0.24), Vector3(w, 0.5, 0.1), red)
	for x in [-w * 0.5, w * 0.5]:
		Kit.box(s, Vector3(x, 0.5, 0), Vector3(0.06, 0.5, 0.55), dark)

func _build_door(dark: Material, gold: Material) -> void:
	door = Node3D.new()
	door.position = Vector3(0, 0, DOOR_Z - 0.09)
	add_child(door)
	for x in [-0.94, 0.94]:
		Kit.box(door, Vector3(x, 1.1, 0), Vector3(0.1, 2.2, 0.05), dark)
	Kit.box(door, Vector3(0, 0.2, 0), Vector3(1.95, 0.4, 0.05), dark)
	Kit.box(door, Vector3(0, 0.42, 0.01), Vector3(1.8, 0.03, 0.06), gold)
	Kit.box(door, Vector3(0, 2.16, 0), Vector3(1.95, 0.1, 0.05), dark)
	Kit.box(door, Vector3(0.86, 1.1, 0.05), Vector3(0.03, 0.3, 0.05), gold)
	Kit.box(door, Vector3(0, 1.27, 0), Vector3(1.8, 1.7, 0.01), Kit.mat(Color(0.6, 0.65, 1.0, 0.06)))

func move_door(open: bool) -> void:
	var t := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(door, "position:x", -1.95 if open else 0.0, 0.8)
	await t.finished

func _process(_d: float) -> void:
	var t := Time.get_ticks_msec() * 0.001
	candle.light_energy = 0.8 + sin(t * 11.0) * 0.08 + sin(t * 23.0) * 0.06

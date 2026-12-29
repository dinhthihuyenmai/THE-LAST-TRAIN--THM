extends Node3D
## Vòng chơi: tàu chạy, dừng ga, quan sát, quyết định, kết quả.

const EYE := Vector3(0, 1.45, 0.6)
const FOV_TRAVEL := 58.0

var car := TrainCar.new()
var outside := Outside.new()
var hud := Hud.new()
var view := StationView.new()
var cam := Camera3D.new()
var sounds := {}
var girls: Array[Girl] = []
var aboard: Array[Passenger] = []
var stop := 0
var left_behind := 0
var phase := "title"
var picked: Girl
var yaw := 0.0
var pitch := 0.0
var fov := FOV_TRAVEL
var speed := 0.0
var stare := 0.0
var stare_line := 0
var _press := Vector2.ZERO
var _drag := false

func _ready() -> void:
	randomize()
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("2a2148")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("8d83c4")
	env.ambient_light_energy = 0.55
	env.fog_enabled = true
	env.fog_light_color = Color("4a3b6e")
	env.fog_density = 0.018
	we.environment = env
	add_child(we)
	var moon := DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-40, 155, 0)
	moon.light_color = Color("a9a5ff")
	moon.light_energy = 0.35
	add_child(moon)
	add_child(outside)
	add_child(car)
	cam.position = EYE
	cam.near = 0.05
	cam.far = 160
	add_child(cam)
	add_child(view)
	add_child(hud)
	hud.action.connect(_on_action)
	for n in ["train", "whistle", "door", "scream", "heart", "ambient", "chime"]:
		var p := AudioStreamPlayer.new()
		var st: AudioStreamWAV = load("res://assets/sounds/%s.wav" % n)
		if n in ["train", "ambient", "heart"]:
			st.loop_mode = AudioStreamWAV.LOOP_FORWARD
			st.loop_end = int(st.get_length() * st.mix_rate)
		p.stream = st
		add_child(p)
		sounds[n] = p
	speed = 9.0
	hud.show_card("The Last Train", "Chuyến tàu cuối cùng\n\nĐưa đúng người lên tàu... hoặc đối mặt với cơn ác mộng.", "Bấm để bắt đầu", 0.5)

func _on_action(a: String) -> void:
	match phase:
		"title":
			if a == "card":
				sounds.ambient.play()
				sounds.train.play()
				hud.hide_card()
				_travel()
		"over":
			if a == "card":
				hud.hide_card()
				hud.scare.visible = false
				hud.flash.color = Color(0, 0, 0, 0)
				view.reset()
				_arrive()
		"end":
			if a == "card":
				for g in aboard:
					g.queue_free()
				aboard.clear()
				stop = 0
				left_behind = 0
				hud.hide_card()
				_travel()
		"observe":
			match a:
				"wide":
					view.target = 0.0
					hud.buttons.wide.visible = false
				"talk": _talk()
				"whistle": _whistle()
				"one": _open([picked])
				"all": _open(girls.filter(func(g): return g.state == "waiting"))
				"none": _leave()

# --- Tàu chạy -------------------------------------------------------------

func _travel() -> void:
	phase = "travel"
	fov = FOV_TRAVEL
	_status()
	hud.say("", "Tàu đang lao đi trong đêm. Kéo chuột để nhìn quanh toa." if stop == 0 else "Tàu lại chạy tiếp. Hành khách của bạn đang ở phía cuối toa.")
	var t := create_tween()
	t.tween_property(self, "speed", 16.0, 2.0)
	await get_tree().create_timer(GameData.TRAVEL_TIME - 3.0).timeout
	hud.say("", "Phía trước có ánh đèn. Tàu đang chậm lại...")
	_clear_girls()
	_spawn_girls()
	phase = "braking"
	create_tween().tween_property(self, "speed", 3.0, 2.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	create_tween().tween_property(sounds.train, "volume_db", -30.0, 3.2)
	await get_tree().create_timer(2.6).timeout
	await hud.fade(1.0, 0.45)
	sounds.train.stop()
	speed = 0.0
	view.reset()
	view.visible = true
	_begin_observe()
	await hud.fade(0.0, 0.8)

func _arrive() -> void:
	# Chơi lại ga vừa thua: người và quái vật được xáo lại
	_clear_girls()
	_spawn_girls()
	_status()
	_begin_observe()

func _spawn_girls() -> void:
	var s: Dictionary = GameData.STOPS[stop]
	var ids: Array = s.girls.duplicate()
	ids.shuffle()
	var roles := []
	var monsters := randi_range(s.min_monsters, s.max_monsters)
	for i in ids.size():
		roles.append(i < monsters)
	roles.shuffle()
	for i in ids.size():
		var g := Girl.new()
		var c := GameData.CLUES.duplicate()
		if ids[i] in GameData.CAN_BLINK:
			c.append("blink")
		c.shuffle()
		c = c.slice(0, maxi(1, s.clues)) if roles[i] else []
		if ids[i] == "shiro":
			c = ["shadow", "wind"]
		g.setup(ids[i], roles[i], c)
		g.position = Vector2(640 + (i - (ids.size() - 1) * 0.5) * 190.0, StationView.FEET_Y)
		view.actors.add_child(g)
		girls.append(g)

func _clear_girls() -> void:
	for g in girls:
		if g.state == "waiting":
			g.queue_free()
	girls.clear()
	picked = null

# --- Quan sát và quyết định ----------------------------------------------

func _begin_observe() -> void:
	phase = "observe"
	stare = 0.0
	stare_line = 0
	sounds.heart.volume_db = -10
	sounds.heart.play()
	var n := girls.size()
	hud.say("Ga Nửa Đêm", "Một cô gái đang chờ tàu. Hãy quan sát kỹ trước khi mở cửa." if n == 1 else "%d cô gái đang chờ tàu. Bấm vào từng người để quan sát." % n)
	hud.buttons.none.text = "Không mở cửa"
	hud.show_choices(true)
	hud.buttons.wide.visible = false
	_pick(girls[0])

func _pick(g: Girl) -> void:
	picked = g
	view.focus_on(g)
	for x in girls:
		if x.state == "waiting":
			x.set_focus(x == g)
	var waiting := girls.filter(func(x): return x.state == "waiting").size()
	hud.buttons.all.visible = waiting > 1

## Khi nói chuyện thì chuyển sang khung cận
func _talk() -> void:
	view.target = 1.0
	hud.buttons.wide.visible = true
	stare = 0.0
	hud.say(GameData.NAMES[picked.id], "“%s”" % picked.next_line())

func _whistle() -> void:
	sounds.whistle.play()
	stare = 0.0
	var who: Girl = null
	for g in girls:
		if g.state == "waiting" and g.hear_whistle() and (who == null or g == picked):
			who = g
	if picked == who:
		hud.say(GameData.NAMES[who.id], "“%s”" % GameData.WHISTLE_REACT.pick_random())
	else:
		hud.say(GameData.NAMES[picked.id], "...")

func _open(list: Array) -> void:
	phase = "result"
	hud.show_choices(false)
	hud.say("", "Cửa tàu mở ra...")
	sounds.door.play()
	view.target = 0.0
	await view.move_door(true)
	# Người thật lên trước, quái vật lên sau cùng
	list.sort_custom(func(a, b): return not a.is_monster and b.is_monster)
	for g in list:
		if g.is_monster:
			await _attack(g)
			return
		await _board(g)
	sounds.door.play()
	await view.move_door(false)
	var waiting := girls.filter(func(x): return x.state == "waiting")
	if waiting.is_empty():
		_leave()
		return
	phase = "observe"
	hud.buttons.none.text = "Cho tàu chạy"
	hud.show_choices(true)
	hud.say("", "Vẫn còn người đang chờ bên ngoài.")
	_pick(waiting[0])

func _board(g: Girl) -> void:
	g.state = "aboard"
	hud.say(GameData.NAMES[g.id], "“Cảm ơn bạn đã mở cửa cho mình.”")
	sounds.chime.play()
	g.set_focus(true)
	# Bước lại gần cửa rồi vào toa
	var t := create_tween().set_parallel()
	t.tween_property(g, "scale", Vector2(1.5, 1.5), 1.1)
	t.tween_property(g, "position:y", 860.0, 1.1)
	t.tween_property(g, "modulate:a", 0.0, 0.35).set_delay(0.8)
	await t.finished
	var p := Passenger.new()
	p.setup(g.id)
	p.position = _seat_for(aboard.size())
	car.add_child(p)
	aboard.append(p)
	_status()
	await get_tree().create_timer(0.3).timeout

func _seat_for(i: int) -> Vector3:
	var side := -1.0 if i % 2 == 0 else 1.0
	return Vector3(side * (2.1 + (i >> 1) * 0.65), 0, 0.35 - (i >> 1) * 0.3)

func _leave() -> void:
	phase = "leaving"
	sounds.heart.stop()
	hud.show_choices(false)
	view.target = 0.0
	var humans := 0
	var monsters := 0
	for g in girls:
		if g.state == "waiting":
			g.set_focus(true)
			if g.is_monster:
				monsters += 1
				g.reveal()
			else:
				humans += 1
	left_behind += humans
	var msg := "Tàu rời ga."
	if monsters > 0 and humans > 0:
		msg = "Tàu rời ga. Có kẻ ngoài kia đã lộ nguyên hình... nhưng bạn cũng đã bỏ lại %d người thật." % humans
	elif monsters > 0:
		msg = "Tàu rời ga. Ngoài sân ga, một hình thù quỷ dị nhìn theo bạn. Bạn đã đúng."
	elif humans > 0:
		msg = "Tàu rời ga. Cô gái òa khóc nhìn theo. Bạn đã bỏ lại %d người thật." % humans
	hud.say("", msg)
	await get_tree().create_timer(2.6).timeout
	sounds.train.volume_db = -40
	sounds.train.play()
	create_tween().tween_property(sounds.train, "volume_db", 0.0, 2.5)
	await hud.fade(1.0, 0.6)
	view.visible = false
	speed = 5.0
	yaw = 0.0
	pitch = 0.0
	hud.fade(0.0, 0.8)
	await get_tree().create_timer(1.2).timeout
	stop += 1
	if stop >= GameData.STOPS.size():
		_clear_girls()
		phase = "end"
		hud.show_card("Trời sáng rồi", "Bạn đã sống sót qua đêm nay.\nĐã cứu: %d người.   Bỏ lại: %d người." % [aboard.size(), left_behind], "Đi chuyến nữa")
	else:
		_travel()

# --- Quái vật lao tới -----------------------------------------------------

func _attack(g: Girl) -> void:
	sounds.heart.stop()
	hud.box.visible = false
	view.focus_on(g)
	view.target = 0.85
	if g.id == "shiro":
		await g.transform_slowly()
	else:
		for i in 3:
			hud.flash.color = Color(0, 0, 0, 0.85)
			await get_tree().create_timer(0.07).timeout
			hud.flash.color = Color(0, 0, 0, 0)
			if i == 0:
				g.reveal()
			await get_tree().create_timer(0.12).timeout
		await get_tree().create_timer(0.35).timeout
	sounds.scream.play()
	view.shake = 1.0
	# Lao thẳng về phía camera: phóng to quanh khuôn mặt
	var face := Vector2(g.position.x, g.position.y - g.height * 0.88)
	var t := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_method(func(k: float):
		g.scale = Vector2(k, k)
		g.position = face + Vector2(0, g.height * 0.88) * k + Vector2(0, 40) * (k - 1.0) / 3.5
	, 1.0, 4.5, 0.42)
	await t.finished
	hud.flash.color = Color(0.12, 0, 0.02, 0.92)
	var own := "res://assets/characters/%s/scare.png" % g.id
	hud.scare.texture = load(own if ResourceLoader.exists(own) else "res://assets/characters/scare.png")
	hud.scare.visible = true
	hud.scare.pivot_offset = hud.root.size * 0.5
	hud.scare.scale = Vector2(0.7, 0.7)
	var z := create_tween()
	z.tween_property(hud.scare, "scale", Vector2(1.55, 1.55), 0.9).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)
	await z.finished
	view.shake = 0.0
	phase = "over"
	g.visible = false
	var why := []
	for c in g.clues:
		why.append(GameData.CLUE_TEXT[c])
	hud.show_card("Bạn đã bị cắn", "%s là quái vật.\nDấu hiệu: %s." % [GameData.NAMES[g.id], ", ".join(why)], "Chơi lại ga này", 0.8)

# --- Khung hình và điều khiển --------------------------------------------

func _status() -> void:
	hud.top.text = "Chặng %d / %d" % [mini(stop + 1, GameData.STOPS.size()), GameData.STOPS.size()]
	hud.saved.text = "Hành khách: %d" % aboard.size()

func _process(delta: float) -> void:
	if speed > 0.0 and phase in ["title", "travel", "braking", "leaving", "end"]:
		outside.advance(speed * delta)
	# Nhìn cô gái kimono trắng đủ lâu thì cô ấy tự lên tiếng
	if phase == "observe" and picked and picked.id == "shiro" and stare_line < GameData.SHIRO_STARE.size():
		stare += delta
		if stare > GameData.STARE_TIME:
			stare = 0.0
			hud.say(GameData.NAMES[picked.id], "“%s”" % GameData.SHIRO_STARE[stare_line])
			stare_line += 1
	var target := fov
	var size := get_viewport().get_visible_rect().size
	if size.x < size.y:
		target = minf(target * 1.35, 80.0)
	cam.fov = lerpf(cam.fov, target, 1.0 - exp(-delta * 2.6))
	var time := Time.get_ticks_msec() * 0.001
	var sway := clampf(speed / 16.0, 0.0, 1.0)
	cam.position = EYE + Vector3(0, sin(time * 9.0) * 0.004, sin(time * 2.1) * 0.006) * sway
	var base_pitch := -0.03
	var k := 1.0 - exp(-delta * 9.0)
	cam.rotation.y = lerp_angle(cam.rotation.y, yaw, k)
	cam.rotation.x = lerpf(cam.rotation.x, pitch + base_pitch, k)
	cam.rotation.z = sin(time * 1.7) * 0.004 * sway
	if OS.is_debug_build() and OS.has_feature("web"):
		_report()

func _unhandled_input(e: InputEvent) -> void:
	if phase in ["title", "over", "end"]:
		return
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed:
				_press = e.position
				_drag = false
			elif not _drag and phase == "observe":
				_click(e.position)
		elif e.pressed and phase == "observe":
			if e.button_index == MOUSE_BUTTON_WHEEL_UP:
				view.target = 1.0
				hud.buttons.wide.visible = true
			elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				view.target = 0.0
				hud.buttons.wide.visible = false
	elif e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT:
		if e.position.distance_to(_press) > 8.0:
			_drag = true
		if _drag and not view.visible:
			var s := deg_to_rad(cam.fov) / get_viewport().get_visible_rect().size.y
			yaw += e.relative.x * s
			pitch = clampf(pitch + e.relative.y * s, -0.7, 0.6)

func _click(at: Vector2) -> void:
	var best: Girl = null
	var gap := INF
	for g in girls:
		if g.state != "waiting":
			continue
		var p := view.screen_point(g)
		if absf(p.x - at.x) < gap:
			gap = absf(p.x - at.x)
			best = g
	var reach := 90.0 * view.actors.scale.x
	if best and gap < reach:
		_pick(best)
		stare = 0.0
		hud.say(GameData.NAMES[best.id], "“%s”" % best.next_line() if best.id == "shiro" else "Cô ấy đang nhìn bạn qua lớp kính.")

## Chỉ có trong bản debug: cho phép kiểm thử tự động đọc trạng thái.
func _report() -> void:
	var out := []
	for g in girls:
		out.append({"id": g.id, "monster": g.is_monster, "state": g.state, "clues": g.clues, "x": view.screen_point(g).x})
	var rects := {}
	for b in hud.buttons:
		if hud.buttons[b].is_visible_in_tree():
			var c: Vector2 = hud.buttons[b].get_global_rect().get_center()
			rects[b] = [c.x, c.y]
	if hud.cover.visible:
		var c: Vector2 = hud.card_button.get_global_rect().get_center()
		rects["card"] = [c.x, c.y]
	JavaScriptBridge.eval("window.tlt=" + JSON.stringify({"phase": phase, "buttons": rects, "close": view.close, "line": hud.line.text, "stop": stop, "aboard": aboard.size(), "left": left_behind, "girls": out, "picked": picked.id if picked else "", "fps": Engine.get_frames_per_second()}))

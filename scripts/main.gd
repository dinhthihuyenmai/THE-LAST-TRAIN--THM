extends Node
## Vòng chơi: tàu chạy, dừng ga, quan sát, quyết định, kết quả.

var ride := RideView.new()
var hud := Hud.new()
var view := StationView.new()
var sounds := {}
var girls: Array[Girl] = []
var aboard: Array[String] = []
var stop := 0
var left_behind := 0
var phase := "title"
var picked: Girl
var stare := 0.0
var stare_line := 0
var talk_id := 0  # tăng lên để hủy câu thoại đang chờ

func _ready() -> void:
	randomize()
	add_child(ride)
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
	ride.speed = 9.0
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
				ride.clear_people()
				ride.show_scene("car")
				aboard.clear()
				stop = 0
				left_behind = 0
				hud.hide_card()
				sounds.ambient.volume_db = 0.0
				_travel()
		"observe":
			match a:
				"wide":
					view.target = 0.0
					hud.buttons.wide.visible = false
				"talk": _talk()
				"answer0": _answer(0)
				"answer1": _answer(1)
				"answer2": _answer(2)
				"one": _open([picked])
				"all": _open(girls.filter(func(g): return g.state == "waiting"))
				"none": _leave()

# --- Tàu chạy -------------------------------------------------------------

func _travel() -> void:
	phase = "travel"
	_status()
	hud.say("", _ride_line())
	var t := create_tween()
	t.tween_property(ride, "speed", 16.0, 2.0)
	await get_tree().create_timer(GameData.CAR_TIME).timeout
	await hud.fade(1.0, 0.35)
	ride.show_scene("night")
	hud.say("", "Trời đổ mưa. Ngoài cửa kính chỉ còn vài ngọn đèn thưa thớt.")
	await hud.fade(0.0, 0.5)
	await get_tree().create_timer(GameData.RAIN_TIME).timeout
	hud.say("", "Phía trước có ánh đèn. Tàu đang chậm lại...")
	_clear_girls()
	_spawn_girls()
	phase = "braking"
	create_tween().tween_property(ride, "speed", 3.0, 2.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	create_tween().tween_property(sounds.train, "volume_db", -30.0, 3.2)
	await get_tree().create_timer(2.6).timeout
	await hud.fade(1.0, 0.45)
	sounds.train.stop()
	ride.speed = 0.0
	ride.visible = false
	view.reset()
	view.visible = true
	_begin_observe()
	await hud.fade(0.0, 0.8)

func _ride_line() -> String:
	if stop == 0:
		return "Tàu đang lao đi trong đêm. Trong toa chỉ có một mình bạn."
	if aboard.is_empty():
		return "Tàu lại chạy tiếp. Toa tàu vẫn trống trơn, chỉ có tiếng bánh sắt."
	return "Tàu lại chạy tiếp. %s đứng lặng dưới ánh đèn, khẽ gật đầu chào bạn." % GameData.REAL_NAMES[aboard[-1]]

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
			c = ["shadow", "wind", "whistle"]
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
	hud.say("Ga Nửa Đêm", GameData.ARRIVAL[girls[0].id])
	hud.buttons.talk.text = "Hỏi chuyện"
	talk_id += 1
	for g in girls:
		if g.id == "shiro":
			g.bow_down()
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
	var g := picked
	var t: Dictionary = GameData.DIALOGS[g.id][g.turn]
	talk_id += 1
	var mine := talk_id
	view.target = 1.0
	stare = 0.0
	hud.buttons.talk.visible = false
	hud.buttons.wide.visible = false
	g.raise_head()
	if t.has("ask"):
		hud.say("Bạn", "“%s”" % t.ask)
		await get_tree().create_timer(1.3).timeout
		if mine != talk_id:
			return
		if t.has("whistle"):
			sounds.whistle.play()
			g.hear_whistle()
			await get_tree().create_timer(1.3).timeout
			if mine != talk_id:
				return
	hud.say(GameData.NAMES[g.id], "“%s”" % t.line)
	hud.show_answers(t.choices)

func _answer(i: int) -> void:
	var g := picked
	var list: Array = GameData.DIALOGS[g.id]
	var c: Array = list[g.turn].choices[i]
	hud.answers.visible = false
	stare = 0.0
	hud.say(GameData.NAMES[g.id], "“%s”" % c[1])
	if c.size() > 2:
		g.smile()
	g.turn = (g.turn + 1) % list.size()
	hud.buttons.talk.text = "Hỏi lại từ đầu" if g.turn == 0 else "Hỏi tiếp"
	hud.buttons.talk.visible = true
	hud.buttons.wide.visible = true

func _open(list: Array) -> void:
	talk_id += 1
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
	hud.say(GameData.REAL_NAMES[g.id], "“Cảm ơn anh đã cho tôi lên tàu.”")
	sounds.chime.play()
	g.set_focus(true)
	# Bước lại gần cửa rồi vào toa
	var t := create_tween().set_parallel()
	t.tween_property(g, "scale", Vector2(1.5, 1.5), 1.1)
	t.tween_property(g, "position:y", 860.0, 1.1)
	t.tween_property(g, "modulate:a", 0.0, 0.35).set_delay(0.8)
	await t.finished
	ride.add_passenger(g.id)
	aboard.append(g.id)
	_status()
	await get_tree().create_timer(0.3).timeout

func _leave() -> void:
	talk_id += 1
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
	ride.show_scene("car")
	ride.visible = true
	ride.speed = 5.0
	stop += 1
	if stop < GameData.STOPS.size():
		hud.fade(0.0, 0.8)
		_travel()
	else:
		_dawn()

## Đoạn kết: đêm đã qua, trời sáng ngoài cửa sổ
func _dawn() -> void:
	phase = "dawn"
	_clear_girls()
	hud.box.visible = false
	ride.show_scene("dawn")
	create_tween().tween_property(ride, "speed", 9.0, 2.0)
	create_tween().tween_property(sounds.ambient, "volume_db", -24.0, 2.0)
	await get_tree().create_timer(0.5).timeout
	await hud.fade(0.0, 2.0)
	hud.say("", "Mưa đã tạnh. Những tia nắng đầu tiên lọt qua cửa kính.")
	await get_tree().create_timer(3.5).timeout
	phase = "end"
	hud.show_card("Trời sáng rồi", "Bạn đã sống sót qua đêm nay.\nĐã cứu: %d người.   Bỏ lại: %d người." % [aboard.size(), left_behind], "Đi chuyến nữa", 0.5)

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
	hud.show_card("Bạn đã bị cắn", "%s là linh thể giả dạng.\nDấu hiệu: %s." % [GameData.REAL_NAMES[g.id], ", ".join(why)], "Chơi lại ga này", 0.8)

# --- Khung hình và điều khiển --------------------------------------------

func _status() -> void:
	hud.top.text = "Chặng %d / %d" % [mini(stop + 1, GameData.STOPS.size()), GameData.STOPS.size()]
	hud.saved.text = "Hành khách: %d" % aboard.size()

func _process(delta: float) -> void:
	# Nhìn cô gái kimono trắng đủ lâu thì cô ấy tự lên tiếng
	if phase == "observe" and picked and picked.id == "shiro" and hud.buttons.talk.visible and stare_line < GameData.SHIRO_STARE.size():
		# Đưa chuột (hoặc chạm) về phía cô ấy thì cô ấy từ từ ngẩng đầu
		if picked.bowed and stare > 2.0 and absf(view.screen_point(picked).x - get_viewport().get_mouse_position().x) < 90.0 * view.actors.scale.x:
			picked.raise_head()
		stare += delta
		if stare > GameData.STARE_TIME:
			stare = 0.0
			hud.say(GameData.NAMES[picked.id], "“%s”" % GameData.SHIRO_STARE[stare_line])
			stare_line += 1
	if OS.is_debug_build() and OS.has_feature("web"):
		_report()

func _unhandled_input(e: InputEvent) -> void:
	if phase in ["title", "over", "dawn", "end"]:
		return
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed and phase == "observe":
				_click(e.position)
		elif e.pressed and phase == "observe":
			if e.button_index == MOUSE_BUTTON_WHEEL_UP:
				view.target = 1.0
				hud.buttons.wide.visible = hud.buttons.talk.visible
			elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				view.target = 0.0
				hud.buttons.wide.visible = false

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
		best.raise_head()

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

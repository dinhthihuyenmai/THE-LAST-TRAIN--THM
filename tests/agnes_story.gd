extends SceneTree

var failures := 0
var route := []

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _init() -> void:
	for station in GameData.STOPS:
		route.append(station.girls[0])
	check(route == ["yuki", "shiro", "kuchi", "dao", "hong", "tuyet", "hy", "bach", "victoria", "amelia", "agnes", "evelyn", "eleanor", "lien"], "Expected 14 Story stops, got %s" % str(route))
	check(GameData.STOPS[6].station == "wedding", "Keep the bridal sedan at station 7")
	var amelia: Array = GameData.DIALOGS.get("amelia", [])
	check(amelia.size() == 3 and amelia.all(func(t): return t.choices.size() == 3), "Missing 3 x 3 Amelia dialogue")
	if failures:
		quit(1)
		return
	var hong := Girl.new()
	hong.setup("hong", false, [])
	check(hong.body.texture.resource_path.ends_with("hong/first.png"), "Keep Hong's original introduction PNG")
	check(hong._art_path("reply").ends_with("hong/reply.png"), "Keep Hong's reply PNG")
	hong.free()
	var dialogue: Array = GameData.DIALOGS.get("agnes", [])
	check(dialogue.size() == 3, "Missing Agnes dialogue")
	for turn in dialogue:
		check(turn.choices.size() == 3, "Expected three options per turn")
	var assets := ["scenery/cathedral", "characters/victoria/ride"]
	for pose in ["idle", "smile", "pray", "reveal", "summon", "fade", "demon_attack"]:
		assets.append("characters/agnes/" + pose)
	for asset in assets:
		var path := "res://assets/%s.webp" % asset
		check(ResourceLoader.exists(path) and load(path) is Texture2D, "Missing " + asset)
	check(GameData.agnes_hint(true, 0.329), "Victoria should notice just below 33%")
	check(not GameData.agnes_hint(true, 0.33), "Threshold must be exclusive")
	check(not GameData.agnes_hint(false, 0.0), "No hint without Victoria")
	call_deferred("run_scene")

func run_scene() -> void:
	Engine.time_scale = 20
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.hud.hide_card()
	for action in ["none", "one"]:
		game.stop = 5
		game.view.visible = true
		game._arrive()
		check(game.sounds.zither.playing, "Missing music at Cầm Âm")
		game._on_action(action)
		while game.stop == 5:
			await process_frame
		check(game.sounds.zither.playing == (action == "one"), "Music must follow Tuyết only on boarding")
		while game.phase != "observe":
			await process_frame
		check(game.picked.id == "hy", "Wrong stop after Cầm Âm")
	game.stop = 8
	check(not game._ride_line().contains("ngồi xuống"), "Do not repeat Tuyết boarding after Bạch Linh")
	game.ride.add_passenger("victoria")
	var victoria = game.ride.people.back()
	var previous_scene = game.ride.scene
	for scene in ["car", "europe_day", "car"]:
		game.ride.show_scene(scene)
		var pose := "seated" if scene == "car" else "ride"
		check(victoria.body.texture.resource_path.ends_with("victoria/%s.webp" % pose), "Victoria pose in " + scene)
	game.ride.show_scene(previous_scene)
	game.aboard.append("victoria")
	var before = game.aboard.duplicate()
	var left = game.left_behind
	game.stop = route.find("agnes")
	game._arrive()
	game.remark = "test"
	game._on_action("talk")
	game._on_action("answer1")
	await create_timer(5.0).timeout
	check(game.remark == "test", "No clue before a question about the church")
	for index in [0, 1]:
		game._on_action("talk")
		game._on_action("answer%d" % index)
	await create_timer(5.0).timeout
	check(game.remark.is_empty(), "Missing clue after asking about the church")
	game._on_action("talk")
	game._on_action("answer0")
	check(game.remark.is_empty(), "Repeating questions must not reroll the hint")
	game._arrive()
	game.remark = "test"
	for choice in [0, 0, 2]:
		game._on_action("talk")
		game._on_action("answer%d" % choice)
	await create_timer(5.0).timeout
	check(game.remark.is_empty() and game.hud.line.text.contains("test"), "Fast 1A, 2A, 3C dropped Victoria's hint")
	game._on_action("one")
	var saw_close := false
	while game.phase == "result":
		if game.ride.guest and game.ride.guest.id == "agnes" and game.hud.line.text.contains("tự nguyện"):
			saw_close = game.ride.near >= 0.9 and not game.ride.people[0].visible
		await process_frame
	check(saw_close, "Agnes must fill frame without other passengers from boarding")
	check(game.phase == "over", "Unprotected invitation should be fatal")
	game._on_action("card")
	check(game.ride.people[0].visible and game.stop == route.find("agnes") and game.picked.id == "agnes" and game.aboard == before, "Retry must restore station 11")
	for branch in ["refuse", "charm", "sword"]:
		game.stop = route.find("agnes")
		game._arrive()
		if branch == "sword":
			game.aboard.append_array(["dao", "hong"])
			game.skill = "seal"
		game._set_charm(true)
		game._on_action("none" if branch == "refuse" else "one")
		var faded := false
		while game.phase not in ["observe", "over"]:
			if game.ride.guest and game.ride.guest.id == "agnes" and game.ride.guest._form == "fade":
				faded = game.ride.near >= 1.0 and not game.ride.people[0].visible
			await process_frame
		check(faded == (branch != "refuse"), branch + ": unexpected fade state")
		check(game.stop == route.find("evelyn") and game.picked.id == "evelyn" and not game.ride.guest and game.ride.people[0].visible and game.ride.near == 0.0, branch + ": London not restored")
		check(game.charm == (branch != "charm"), branch + ": wrong charm consumption")
		check(game.left_behind == left and "agnes" not in game.aboard, branch + ": wrong rescue count")
	for choice in ["none", "one"]:
		game.stop = route.find("amelia")
		game._arrive()
		var missed = game.left_behind
		game._on_action(choice)
		var warned := false
		while game.phase != "observe":
			if game.hud.line.text.contains("dòng tu đó"):
				warned = true
			await process_frame
		check(warned == (choice == "one"), "Amelia should only speak from aboard")
		check(game.picked.id == "agnes", "Both routes lead to Agnes")
		check(game.aboard.count("amelia") == int(choice == "one"), "Amelia counted incorrectly")
		check(game.left_behind == missed + int(choice == "none"), "Wrong missed count")
	# Cùng trúng: kiếm giữ bùa và lượt Amelia. Trượt không tiêu lượt.
	for outcome in ["sword", "miss", "purify", "spent"]:
		game.stop = route.find("agnes")
		game._arrive()
		while game.phase != "observe":
			await process_frame
		game._set_charm(true)
		game.skill = "seal" if outcome == "sword" else ""
		game.amelia_roll = 0.33 if outcome == "miss" else 0.32
		game._on_action("one")
		while game.phase not in ["observe", "over"]:
			await process_frame
		check(game.amelia_used == (outcome in ["purify", "spent"]), outcome + ": wrong use count")
		check(game.charm == (outcome in ["purify", "sword"]), outcome + ": incorrect charm")
		check(game.picked.id == "evelyn", outcome + ": not in London")
	# Chơi đủ bốn mức điểm. Hai lần Tuyết trấn an liên tiếp không tốn lượt.
	for score in range(4):
		game.stop = route.find("hy")
		game._arrive()
		game._set_charm(false)
		game.skill = "seal"
		game.tuyet_roll = 0.32
		game._on_action("one")
		var music := false
		var seamless := false
		for i in range(3):
			while game.phase != "quiz":
				await process_frame
			game._on_action("answer%d" % (i if i < score else (i + 1) % 3))
		while game.phase not in ["observe", "over"]:
			music = music or game.sounds.zither.playing
			if game.ride.guest and game.ride.guest._form == "cry":
				seamless = game.ride.guest.body.texture.resource_path.ends_with("hy/monster.png")
			await process_frame
		check(game.picked.id == "bach" and music == (score <= 1), "Quiz: %d/3" % score)
		check(seamless == (score <= 1), "Bride should fade directly from monster into crying pose")
		check(game.charm == (score == 3), "Only a perfect score awards Hồng Hỷ")
	game.ride.clear_people()
	game.aboard.clear()
	for id in ["yuki", "dao", "hong", "tuyet", "victoria", "amelia"]:
		game.ride.add_passenger(id)
		game.aboard.append(id)
	game.stop = route.find("agnes")
	game._arrive()
	while game.phase != "observe":
		await process_frame
	game.skill = ""
	game._set_charm(false)
	game._on_action("one")
	while game.phase == "result":
		await process_frame
	check(game.phase == "over", "Spent Amelia cannot save the driver again")
	game._on_action("card")
	while game.phase != "observe":
		await process_frame
	check(game.aboard.size() == 6 and game.ride.people.size() == 6 and game.aboard.count("amelia") == 1, "Duplicate after retry")
	game.ride.visible = true
	for width in [1280, 1840, 2560]:
		game.ride.root.size = Vector2(width, 720)
		for scene in ["europe_night", "europe_day", "car"]:
			game.ride.show_scene(scene)
			game.ride._process(0.0)
			check(game.ride.people.size() == 6 and game.aboard.size() == 6, "Passengers lost")
			for person in game.ride.people:
				check(person.is_visible_in_tree() == (scene == "car"), "Wrong visibility at %d in %s" % [width, scene])
	game.ride.clear_people()
	game.ride.show_scene("night")
	for id in game.aboard:
		game.ride.add_passenger(id)
		check(game.ride.people[0].is_visible_in_tree() == (id != "amelia"), "Door capacity at " + id)
	for player in game.sounds.values():
		player.stop()
	Engine.time_scale = 1
	await create_timer(0.25).timeout
	game.queue_free()
	await process_frame
	print("Story: ", "PASS" if failures == 0 else "%d failures" % failures)
	quit(1 if failures else 0)


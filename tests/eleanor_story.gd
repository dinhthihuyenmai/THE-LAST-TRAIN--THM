extends SceneTree
# godot --headless --script res://tests/eleanor_story.gd

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	Engine.time_scale = 35
	var cast := ["yuki", "dao", "hong", "tuyet", "victoria", "amelia"]
	for scenario in [[-1, 6], [0, 6], [1, 0], [2, 6], [2, 1], [2, 2], [2, 3], [2, 4], [2, 5], [2, 0]]:
		var choice: int = scenario[0]
		var game = load("res://scenes/main.tscn").instantiate()
		root.add_child(game)
		await process_frame
		game.hud.hide_card()
		game.stop = 12
		var guests = cast.slice(6 - scenario[1])
		if scenario[1] == 3:
			guests = ["yuki", "hong", "tuyet"]
		for id in guests:
			game.aboard.append(id)
			game.ride.add_passenger(id)
		var count = game.aboard.size()
		game._set_charm(true)
		game._arrive()
		assert(game.picked.id == "eleanor" and game.view._pics.sunset.visible)
		if choice == 0:
			for i in 3:
				for t in 3:
					game._on_action("talk")
					await create_timer(0.6).timeout
					assert(not game.picked.smiling)
					game._on_action("answer%d" % i)
					await create_timer(0.6).timeout
					assert(game.picked.smiling == (i == 1 and t > 0))
		if choice == -1:
			await game._leave()
		else:
			game._open([game.picked])
			while game.ride.guest == null:
				await process_frame
			assert(game.ride.near == 1.0)
			game.ride._process(0.0)
			for person in game.ride.people:
				assert(game.ride.guest.height * game.ride.guest.scale.y > person.height * person.scale.y)
				if person.id in ["dao", "amelia"]:
					assert(person.position.y > 536 and person.height * person.scale.y > 332)
					assert(absf(person.position.x - game.ride.guest.position.x) > 250)
			if count == 6:
				assert(game.ticket_scene == null and game.ride.guest.visible)
				assert(not game.ride.passenger_layer.visible)
				while game.ride.near < 1.3:
					await process_frame
				assert(game.ticket_scene == null and game.ride.guest.visible)
				while game.ticket_scene == null:
					await process_frame
				assert(not game.hud.band.visible and not game.ride.guest.visible)
				assert(game.ticket_scene.get_child(0).texture.resource_path.ends_with("ticket_check.webp"))
			var gone := 0
			var seen := []
			while game.phase != "quiz":
				if game.ticket_scene and game.hud.band.visible:
					var art = game.hud.band_art
					assert(art.size.y > game.hud.band.size.y)
					var active = art.texture.resource_path.get_file().get_basename()
					if seen.is_empty() or seen.back() != active:
						seen.append(active)
				if game.ticket_scene:
					for person in game.ride.people:
						if not person.visible:
							gone = maxi(gone, game.ride.people.find(person) + 1)
				await process_frame
			assert(seen == game.aboard and not game.hud.band.visible)
			assert(gone == count and game.ticket_scene == null and game.ride.guest.visible)
			assert(game.hud.answers.visible and game.ride.guest._mood == "punch")
			for person in game.ride.people:
				assert(not person.visible)
			game._on_action("answer%d" % choice)
		while game.phase not in ["end", "over"]:
			# Eleanor không còn là ga cuối: chặng Ngọc Liên luôn đến sau khi vượt qua cô.
			if game.phase == "observe" and game.picked.id == "lien":
				await game._leave()
			await process_frame
		if choice in [0, 1]:
			assert(game.phase == "over" and game.ride.guest._mood == "bow")
			game._on_action("card")
			assert(game.phase == "observe" and game.picked.id == "eleanor")
		else:
			assert(game.phase == "end")
		assert(game.charm and not game.amelia_used and game.aboard.size() == count)
		assert(game.ride.people.size() == count and game.ride.guest == null)
		for person in game.ride.people:
			assert(person.visible)
		print("PASS choice=", choice, " passengers=", count)
		Engine.time_scale = 1
		await create_timer(0.3).timeout
		for player in game.sounds.values():
			player.stop()
			player.stream = null
		await create_timer(0.25).timeout
		Engine.time_scale = 35
		game.queue_free()
		await process_frame
	quit()

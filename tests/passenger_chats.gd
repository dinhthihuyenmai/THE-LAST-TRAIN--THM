extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	Engine.time_scale = 25
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.hud.hide_card()
	game.ride.visible = true
	game.ride.show_scene("car")
	for entry in [["dao","hong","dao_hong"], ["yuki","tuyet","tuyet_yuki"], ["yuki","victoria","yuki_victoria"]]:
		game.aboard.assign([entry[0], entry[1]])
		for i in GameData.STOPS.size():
			if GameData.STOPS[i].girls[0] == entry[1]:
				game.stop = i + 1
				break
		game._passenger_chat()
		await create_timer(0.7).timeout
		assert(game.hud.band.visible and not game.ride.passenger_layer.visible)
		assert(game.hud.band_art.texture.resource_path.ends_with(entry[2] + ".webp"))
		assert(game.hud.band_art.size.y > game.hud.band.size.y)
		assert(game.hud.band.position.y + game.hud.band.size.y < game.hud.box.position.y)
		while game.hud.band.visible:
			await process_frame
		assert(game.ride.passenger_layer.visible)
		game.aboard.erase(entry[0])
		await game._passenger_chat()
		assert(not game.hud.band.visible)
		print("PASS ", entry[2])
	game.queue_free()
	await process_frame
	quit()

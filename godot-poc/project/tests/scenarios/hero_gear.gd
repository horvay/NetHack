extends Scenario
## The preview follows the selected hero, including alternatives that
## only the game can roll and race-specific equipment.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.apply_ui_scale()
	app.show_title()
	await get_tree().create_timer(0.32).timeout
	await click_control(app.title.menu.get_child(0))
	await get_tree().create_timer(0.38).timeout
	var creation := app.title as CharacterCreation
	if not expect(creation != null, "can choose a character"):
		return
	for role in CharacterOptions.ROLE_ORDER:
		await click_control(creation._role_buttons[role])
		if not expect(creation.selection.role == role, "selected " + role):
			return
		for race in CharacterOptions.races_for(role):
			if race != creation.selection.race:
				await click_control(creation._choices.race[race])
			await get_tree().process_frame
			await get_tree().process_frame
			var rect := creation._gear.get_global_rect()
			expect(creation.selection.race == race, "selected " + race)
			expect(creation._gear_icons[0].texture and creation._gear_icons[1].texture, "icons for %s %s" % [race, role])
			expect(get_viewport().get_visible_rect().grow(1).encloses(creation.begin.get_global_rect()), "start remains in reach")
			expect(rect.position.x > creation._left.get_global_rect().end.x and rect.end.x < creation._right.get_global_rect().position.x, "gear fits between panels")
			expect(creation._gear_join.text.contains("or") == (role == "Bar"), "only a Barbarian rolls one of two weapons")
			if role == "Bar" and race == "Orc":
				await screenshot("barbarian-weapons")
			if role == "Ran" and race == "Gno":
				expect(creation._gear_names[0].text == "Crossbow", "Gnomes start with a crossbow")
				await screenshot("gnome-crossbow")
			if role == "Wiz" and race == "Hum":
				await screenshot("wizard")

extends Scenario
## The field guide and Quick start are both reachable before committing to
## a run. No name, class, alignment or NetHack configuration is required.


func run() -> void:
	app.show_title()
	await get_tree().create_timer(0.3).timeout
	var title := app.title as TitleScreen
	await click_control(title._links.get_child(1))
	await get_tree().create_timer(0.35).timeout
	var guide := title.root.get_child(-1) as HelpScreen
	if not expect(guide != null, "the field guide can be opened before play"):
		return
	await screenshot("guide-before-play")
	await click_control(guide.footer.get_child(-1))
	await get_tree().create_timer(0.28).timeout
	expect(not session.is_running(), "browsing the guide did not start a game")
	mark()
	await click_control(title.menu.get_child(1))
	game = app.game
	if not expect(game != null, "one click starts the dungeon"):
		return
	await wait_for_command_prompt()
	expect(not game.state.restored and game.state.character.role == "Val" and game.state.character.race == "Hum", "Quick start makes a new human Valkyrie")
	expect(not str(game.state.character.name).is_empty(), "the game picked a name")
	await screenshot("quick-start")
	await click_control(game.dialogs.active.footer.get_child(-1))
	await get_tree().create_timer(0.28).timeout
	expect(not game.dialogs.owns_input() and game.state.status.turn() == 1, "closing the introduction is free")
	await screenshot("ready-to-play")

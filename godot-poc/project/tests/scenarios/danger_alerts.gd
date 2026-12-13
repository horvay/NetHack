extends Scenario
## Life-or-death states can't be missed (bridge fixture: a Valkyrie fainting
## from hunger, with a food ration):
##   1. a pulsing alert at the top says FAINTING FROM HUNGER, the screen edge
##      glows red, and the alarm sounds once;
##   2. it stays visible over an open panel;
##   3. its Eat button starts NetHack's eat; eating the ration clears it.


func run() -> void:
	await start_fixture("Brunhild-Val-Hum-Fem-Law", "status/fainting-hunger")
	await press(KEY_ESCAPE)
	await get_tree().create_timer(0.5).timeout
	var alert: DangerAlert = game.danger
	note("hunger: %s, alerts: %s" % [game.state.status.hunger(), alert.alerts().map(func(a: Dictionary) -> String: return str(a.title))])
	expect(alert.panel.visible and alert.title_label.text == "FAINTING FROM HUNGER", "the alert says FAINTING FROM HUNGER (%s)" % alert.title_label.text)
	expect(alert._glow.visible, "the screen edge glows red")
	var audio = game.get_node("AudioDirector")
	note("deadly states seen: %s" % [alert._seen_at.keys()])
	# Once per deadly state (passing out, "Fainted", is a new one), never
	# again for status updates of the same state.
	expect(int(audio.played.get("alarm", 0)) >= 1 and int(audio.played.get("alarm", 0)) <= alert._seen_at.size(), "the alarm sounded once per deadly state (%d for %d)" % [int(audio.played.get("alarm", 0)), alert._seen_at.size()])
	expect(alert.action_button.visible, "it offers Eat")
	await screenshot("fainting-alert", 0.3)
	expect(not game.hud.level_banner.visible, "the level title yields to an alert")
	expect(not is_instance_valid(game.status_announcer._notice), "there is only one hunger alert")

	# Leave room for an action prompt even between both enlarged corners.
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.settings.detailed_status = true
	app.settings.minimap_size = "large"
	app.apply_ui_scale()
	await get_tree().create_timer(0.5).timeout
	var rect := alert.panel.get_global_rect()
	expect(not rect.intersects(game.hud.hero_card.get_global_rect()) and not rect.intersects(game.hud.minimap.get_global_rect()), "the full alert fits between the corners")
	await screenshot("narrow-alert")
	var turn := game.state.status.turn()
	await type_text("o")
	await get_tree().create_timer(0.4).timeout
	expect(game.dialogs.banner.visible and game.state.request.get("kind") == "direction", "Open is waiting for a direction")
	expect(alert.panel.visible and not alert.action_button.visible and not alert.panel.get_global_rect().intersects(game.dialogs.banner.get_global_rect()), "the direction choices are clear and Eat cannot answer a prompt")
	await screenshot("alert-over-direction")
	await press(KEY_ESCAPE)
	await wait_for_command_prompt()
	expect(game.state.status.turn() == turn, "canceling the direction did not spend a turn")

	# Over an open panel it still shows.
	await type_text("i")
	await get_tree().create_timer(0.4).timeout
	expect(game.dialogs.active is InventoryScreen and alert.panel.visible and alert.layer > game.dialogs.layer, "the alert stays above the open inventory")
	var pack := game.dialogs.active as InventoryScreen
	expect(pack and not alert.action_button.visible and not alert.panel.get_global_rect().intersects(pack._card.get_global_rect()), "the alert fits above the pack")
	await screenshot("alert-over-inventory", 0.2)
	await press(KEY_ESCAPE)
	await get_tree().create_timer(0.3).timeout

	# Eat from the alert: NetHack asks what to eat; the ration.
	mark()
	await click_control(alert.action_button)
	await wait_for_event(func(e: Dictionary) -> bool: return e.get("lifecycle") == "opened" and str(e.get("query", "")).to_lower().contains("eat"), "what to eat")
	var ration := ""
	for item in game.state.inventory:
		if ItemText.display_name(item).contains("food ration"):
			ration = char(int(item.get("selector", 0)))
	await type_text(ration)
	var deadline := Time.get_ticks_msec() + 30000
	while Time.get_ticks_msec() < deadline and game.state.status.hunger() in ["Fainting", "Fainted", "Weak"]:
		var request := game.state.request
		if str(request.get("kind", "")) == "yn" and game.dialogs.active is QuestionDialog:
			await type_text("y")
		await get_tree().process_frame
	await wait_for_command_prompt()
	await get_tree().create_timer(0.3).timeout
	note("after eating: %s" % game.state.status.hunger())
	expect(not alert.panel.visible and not alert._glow.visible, "eating cleared the alert")
	var notice := game.status_announcer._notice
	expect(not is_instance_valid(notice) or notice.get_meta("ended") or notice.get_meta("status_id") not in DangerAlert.DEADLY_HUNGER, "no stale Fainted notice after eating")
	if is_instance_valid(notice):
		var bounds := notice.get_global_rect()
		expect(get_viewport().get_visible_rect().encloses(bounds) and not bounds.intersects(game.hud.minimap.get_global_rect()) and not bounds.intersects(game.hud.hero_card.get_global_rect()), "the recovery message fits between the corners")
	await screenshot("after-eating")

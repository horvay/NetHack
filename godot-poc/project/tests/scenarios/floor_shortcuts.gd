extends Scenario
## One gesture, two real actions. No free equipment turns. Pinning after
## pickup is local, and danger can interrupt the second command.

var pack: InventoryScreen


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.apply_ui_scale()
	await _open("ground/pickup-pile-on-hero")
	if not expect(pack != null, "the pack is open over the pile"):
		return
	var turn := game.state.status.turn()
	var food := _floor("ration")
	var id := int(food.get_meta("floor_id"))
	var since := events.size()
	mark()
	await _drag(food, pack.quick_bar.buttons[1], "pick-and-pin")
	await wait_for_command_prompt(5.0)
	await _settle()
	expect(game.quick_items.ids[1] == id and game.state.status.turn() == turn + 1 and commands_run(",".unicode_at(0), since).size() == 1 and commands_run("e".unicode_at(0), since).is_empty(), "food pinned for only the cost of taking it")
	expect(int(game.quick_items.item_at(1).get("quantity", 0)) == 2, "no ration eaten")
	await screenshot("ready-to-eat")
	var dagger := _floor("dagger")
	id = int(dagger.get_meta("floor_id"))
	since = events.size()
	mark()
	await _drag(dagger, pack.gear.buttons.mainHand, "pick-and-equip")
	await wait_for_command_prompt(5.0)
	await wait_for_command_prompt(5.0)
	await _settle()
	if not expect(game.dialogs.active == pack and int(pack.gear.item_in("mainHand").get("objectId", 0)) == id and game.state.status.turn() == turn + 3, "taking the dagger and wielding it spends two real turns"):
		await screenshot("after-dagger")
		return
	expect(events_named("shim_equipment_change_confirmed", since).size() == 1, "one equipment change after the pickup")
	await screenshot("wielded")
	var arrows := _floor("arrow")
	id = int(arrows.get_meta("floor_id"))
	mark()
	await _drag(arrows, pack.gear.portrait, "hero-decides-slot")
	await wait_for_command_prompt(5.0)
	await wait_for_command_prompt(5.0)
	await _settle()
	expect(int(pack.gear.item_in("quiver").get("objectId", 0)) == id and game.state.map.pile(game.state.map.hero).is_empty(), "the final floor stack used the no-menu path and readied the arrows")
	await screenshot("quivered")
	await click_control(pack.get_meta("safe_focus"))
	session.stop_game()
	await wait_for_game_end(10.0)
	if app.has_node("EndScreen"):
		app.get_node("EndScreen").queue_free()
	await _open("ground/guarded-pickup")
	if not expect(pack != null, "the second pack opened"):
		return
	turn = game.state.status.turn()
	dagger = _floor("dagger")
	id = int(dagger.get_meta("floor_id"))
	since = events.size()
	mark()
	await _drag(dagger, pack.gear.buttons.mainHand, "guarded-dagger")
	await wait_for_command_prompt(5.0)
	await _settle()
	expect(not game.dialogs.owns_input() and game.state.status.turn() == turn + 1, "danger yields the next action to the player")
	expect(not game.quick_items.find_item(id).is_empty() and events_named("shim_equipment_change_queued", since).is_empty(), "only picked up while a creature is beside us")
	await screenshot("stopped-after-pickup")


func _open(fixture: String) -> void:
	await start_fixture("Nyx-Val-Hum-Fem-Law", fixture)
	await press(KEY_ESCAPE)
	await _settle()
	await click_control(game.hud.action_bar._buttons.inventory)
	await _settle()
	pack = game.dialogs.active as InventoryScreen


func _floor(word: String) -> Button:
	for item in game.state.map.pile(game.state.map.hero):
		if ItemText.display_name(item).contains(word):
			for child in pack.floor_strip.items.get_children():
				if int(child.get_meta("floor_id", -1)) == int(item.objectId):
					return child
	fail("no %s at your feet" % word)
	return null


func _drag(source: Control, target: Control, label: String) -> void:
	await drag_between(source.get_global_rect().get_center(), target.get_global_rect().get_center(), label)


func _settle() -> void:
	await get_tree().create_timer(0.42).timeout

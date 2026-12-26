extends Scenario
## NetHack can wake a newt without repainting its glyph. The hover
## card and the creature menu must agree with the public message.


func run() -> void:
	get_window().size = Vector2i(1366, 768)
	await start_fixture("Lyra-Ran-Elf-Fem-Cha", "monster/wake-in-place")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var target := state.map.hero + Vector2i(2, 0)
	var id := str(state.map.cell(target).get("actorId", ""))
	if not expect(id != "" and state.creature_status.keys() == [id] and state.creature_status[id] == ["asleep"], "only the visible newt is reported"):
		note("visible states %s" % state.creature_status)
		await screenshot("before")
		return
	await hover_cell(target)
	await screenshot("asleep")
	var actor: Dictionary = game.world.actors.actors[id]
	expect(actor.has("sleep") and actor.sleep.is_visible_in_tree(), "the newt has a sleep mark")
	expect(_mentions_sleep(game.hud.inspector), "the first hover reports sleep")
	await click_cell(target)
	var menu := game.dialogs.active as ContextMenu
	if not expect(menu != null, "a target gives a choice of attacks"):
		return
	mark()
	for button in menu._buttons:
		if button.get_meta("action", "") == "fire-target":
			await click_control(button)
			break
	await wait_for_command_prompt()
	await settle_camera()
	await hover_cell(target)
	await screenshot("awake")
	expect(not actor.has("sleep") or not actor.sleep.is_visible_in_tree(), "the mark leaves when the newt wakes")
	expect(state.messages.entries.any(func(e: Dictionary) -> bool: return "newt wakes up" in e.text), "NetHack announced that the newt woke up")
	expect(state.map.cell(target).get("actorId") == id and state.creature_status.get(id) == [], "the awake newt is still on its square")
	expect(game.hud.inspector.visible and not _mentions_sleep(game.hud.inspector), "the hover card is current")
	await click_cell(target, MOUSE_BUTTON_RIGHT)
	menu = game.dialogs.active as ContextMenu
	expect(menu != null and not _mentions_sleep(menu), "the attack menu is current too")
	await screenshot("target")


func _mentions_sleep(panel: Control) -> bool:
	for node in panel.find_children("*", "Label", true, false):
		if node.visible and "asleep" in node.text.to_lower():
			return true
	return false

extends Scenario
## Reproduces Rune's missing stack. Walking onto a partially known pile
## lets look_here name the bottom object after the map was drawn.


func run() -> void:
	get_window().size = Vector2i(1366, 768)
	await start_fixture("Rune-Wiz-Elf-Fem-Cha", "ground/fresh-loot")
	await press(KEY_ESCAPE)
	await settle_camera()
	var map := game.state.map
	var east := map.hero + Vector2i.RIGHT
	var peek := game.hud.pile_peek
	expect(map.pile(east).size() == 2, "only the two seen stacks are known from a distance")
	await hover_cell(east)
	await screenshot("from-here")
	var since := events.size()
	mark()
	await click_cell(east)
	await wait_for_command_prompt()
	await settle_camera()
	var native := events.slice(since).any(func(e: Dictionary) -> bool:
		return e.name == "shim_putstr" and "5 daggers" in str(e.get("text", "")))
	expect(native, "NetHack named the daggers in its list")
	if not expect(peek.visible and peek._list.get_child_count() == 3 and map.pile(east).size() == 3, "the whole visible pile appears on arrival"):
		return
	var rows := peek._list.get_children().filter(func(b: Button) -> bool: return "5 daggers" in b.text)
	if not expect(rows.size() == 1 and rows[0].has_meta("floor_id"), "one real target for the bottom stack"):
		return
	await screenshot("on-arrival")
	var id := int(rows[0].get_meta("floor_id"))
	var turn := game.state.status.turn()
	var button := game.hud.action_bar.quick.buttons[3]
	mark()
	await drag_between(rows[0].get_global_rect().get_center(), button.get_global_rect().get_center())
	await wait_for_command_prompt()
	await settle_camera()
	expect(game.quick_items.ids[3] == id and int(game.quick_items.item_at(3).get("quantity", 0)) == 5, "dragging the last row pins exactly those daggers")
	expect(game.state.status.turn() == turn + 1 and map.pile(east).size() == 2 and not peek.visible, "one turn and two stacks left")
	await screenshot("picked-up")

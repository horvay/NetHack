extends Scenario
## A real mouse-only round trip with a known floor pile. The item stays
## the same through pickup, equipping, pinning, taking off and dropping.
## Invalid drags and shortcut edits must not spend turns.

var pack: InventoryScreen


func run() -> void:
	await start_fixture("Kit-Val-Hum-Fem-Law", "ground/pickup-pile-on-hero")
	await press(KEY_ESCAPE)
	await _settle()
	var start := game.state.status.turn()
	var bar := game.hud.action_bar
	await click_control(bar._buttons.inventory)
	await _settle()
	pack = game.dialogs.active as InventoryScreen
	if not expect(pack != null, "the Inventory button opens the pack"):
		return
	var item := _floor("dagger")
	var id := int(item.get("objectId", 0))
	var dagger := _floor_button(id)
	if not expect(dagger != null and id > 0, "the actual dagger is at our feet"):
		return
	await screenshot("one-workspace")
	var since := events.size()
	await drag_between(_center(dagger), _center(pack.gear.buttons["armor.helm"]))
	await _settle()
	expect(commands_run(0, since).is_empty() and game.state.status.turn() == start, "dropping a floor item on the wrong slot does nothing")
	# A filter hiding the new item should clear when the player brings it in.
	await click_control(pack._search)
	await type_text("scroll")
	await _settle()
	if not expect(pack._search.text == "scroll" and pack._slots.size() == 1, "only scrolls match the current search"):
		return
	mark()
	await drag_between(_center(dagger), _center(pack._pack), "floor-to-pack")
	await wait_for_command_prompt(4.0)
	await _settle()
	expect(_floor("dagger").is_empty() and not _floor("arrow").is_empty() and not _floor("ration").is_empty(), "only the requested stack left the pile")
	var tile := _tile(id)
	if not expect(tile != null and game.dialogs.active == pack, "same object in the open pack after pickup"):
		return
	expect(pack._search.text == "" and tile.is_selected and pack.selected.get("objectId") == id, "picking up the dagger clears the filter and shows its actions immediately")
	expect(game.state.status.turn() == start + 1, "a real pickup takes one turn")
	since = events.size()
	await drag_between(_center(tile), _center(pack.gear.buttons["armor.helm"]))
	await _settle()
	expect(commands_run(0, since).is_empty(), "a dagger cannot be equipped as a hat")
	await drag_between(_center(tile), _center(pack.quick_bar.buttons[3]), "pin-dagger")
	await _settle()
	expect(game.quick_items.ids[3] == id, "a drag pins the actual dagger")
	await drag_between(_center(pack.quick_bar.buttons[3]), _center(pack.quick_bar.buttons[0]))
	await _settle()
	expect(game.quick_items.ids[0] == id and game.quick_items.ids[3] == 0, "moving a shortcut leaves only one copy")
	expect(game.state.status.turn() == start + 1 and commands_run(0, since).is_empty(), "shortcut edits and invalid drops are free")

	mark()
	await drag_between(_center(_tile(id)), _center(pack.gear.buttons.mainHand), "equip-in-hand")
	await wait_for_command_prompt(4.0)
	await _settle()
	expect(int(pack.gear.item_in("mainHand").get("objectId", 0)) == id, "NetHack puts that dagger in the hero's hand")
	expect(game.state.status.turn() == start + 2, "equipping uses the real wield turn")
	await screenshot("equipped")
	mark()
	await drag_between(_center(pack.gear.buttons.mainHand), _center(pack._pack), "hand-to-pack")
	await wait_for_command_prompt(4.0)
	await _settle()
	expect(pack.gear.item_in("mainHand").is_empty() and _tile(id) != null and _tile(id).is_selected, "a drag back to the pack puts the dagger away and selects it")
	await click_control(pack.get_meta("safe_focus"))
	await _settle()
	expect(not game.dialogs.owns_input(), "the visible Close button returns to the level")
	var before := game.state.status.turn()
	await click_at(_center(bar.quick.buttons[0]), MOUSE_BUTTON_RIGHT)
	await _settle()
	pack = game.dialogs.active as InventoryScreen
	if not expect(pack != null, "right-clicking a shortcut inspects its item"):
		return
	expect(int(pack.selected.get("objectId", 0)) == id and game.state.status.turn() == before, "inspection targets the right item and spends no turn")
	await click_control(pack.get_meta("safe_focus"))
	await _settle()
	await screenshot("hud-ready")
	mark()
	await click_control(bar.quick.buttons[0])
	await wait_for_command_prompt(4.0)
	await _settle()
	expect(int(game.quick_items.find_item(id).get("wornMask", 0)) & 0x100 != 0 and game.state.status.turn() == before + 1, "one click on Wield uses the item and one real turn")
	expect(bar.quick.buttons[0].get_meta("verb") == "throw", "the shortcut now shows the new action")
	await screenshot("hud-verb-changed")
	since = events.size()
	await drag_between(_center(bar.quick.buttons[0]), _center(bar.quick.buttons[3]), "reorder-on-hud")
	await _settle()
	expect(game.quick_items.ids[3] == id and game.quick_items.ids[0] == 0 and commands_run(0, since).is_empty(), "dragging a shortcut never fires it")
	mark()
	await click_control(bar.quick.buttons[3])
	await _settle()
	if not expect(game.state.request.get("kind") == "direction", "throwing waits for an aim"):
		return
	var target := game.state.map.hero + Vector2i.RIGHT * 2
	await hover_cell(target)
	await screenshot("aim")
	expect(game.dialogs.banner.visible and game.dialogs.banner_chips.get_child_count() > 0, "the direction prompt has on-screen answers")
	await click_cell(target, MOUSE_BUTTON_RIGHT)
	await wait_for_command_prompt(4.0)
	await _settle()
	expect(game.state.status.turn() == before + 1 and not game.quick_items.item_at(3).is_empty(), "right-click cancelled aiming without throwing or spending a turn")
	await click_control(game.hud.hero_card)
	await _settle()
	pack = game.dialogs.active as InventoryScreen
	if not expect(pack is EquipmentScreen, "the hero card leads straight to gear"):
		return
	mark()
	await drag_between(_center(_tile(id)), _center(pack.floor_strip.items), "drop-on-floor")
	await wait_for_command_prompt(4.0)
	await _settle()
	expect(_floor_button(id) != null and _tile(id) == null and game.state.map.pile(game.state.map.hero).size() == 3, "the dropped dagger returned to the pile")
	expect(game.quick_items.ids[3] == 0, "the missing object is unpinned automatically")
	await screenshot("back-on-floor")


func _floor(word: String) -> Dictionary:
	for item in game.state.map.pile(game.state.map.hero):
		if word in str(item.get("displayName", "")):
			return item
	return {}


func _floor_button(id: int) -> Button:
	for child in pack.floor_strip.items.get_children():
		if child is Button and int(child.get_meta("floor_id", -1)) == id:
			return child
	return null


func _tile(id: int) -> InventorySlot:
	for tile in pack._slots:
		if int(tile.item.objectId) == id:
			return tile
	return null


func _center(control: Control) -> Vector2:
	return control.get_global_rect().get_center()


func _settle() -> void:
	await get_tree().create_timer(0.32).timeout

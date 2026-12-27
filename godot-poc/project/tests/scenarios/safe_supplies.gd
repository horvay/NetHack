extends Scenario
## A hidden potion and an identified cursed one must not become suggestions.


func run() -> void:
	await start_fixture("Tess-Val-Hum-Fem-Law", "status/unknown-treatment")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var turn := state.status.turn()
	expect(state.status.hunger() == "Satiated" and game.danger.announces("hp"), "injured and already full")
	expect(ItemActions.supply(state, "healing").is_empty() and not game.danger.action_button.visible, "no hint from a hidden identity or a known curse")
	await screenshot("no-remedy")
	await type_text("i")
	await get_tree().create_timer(0.35).timeout
	var pack := game.dialogs.active as InventoryScreen
	if not expect(pack and pack.selected.get("publicClass") != "potion", "ordinary pack selection"):
		return
	await screenshot("no-potion-suggested")
	await press(KEY_ESCAPE)
	await get_tree().create_timer(0.35).timeout
	await click_control(game.hud.action_bar.quick.buttons[0])
	await get_tree().create_timer(0.35).timeout
	var warning := game.dialogs.blocking_modal() as ConfirmDialog
	if not expect(warning != null and warning.get_meta("safe_focus").has_focus(), "quick meal warns about choking and defaults to Cancel"):
		return
	await screenshot("full")
	await press(KEY_ENTER)
	await get_tree().create_timer(0.35).timeout
	expect(not game.dialogs.owns_input() and state.status.turn() == turn and game.quick_items.item_at(0).get("quantity") == 2, "Enter cancels without eating")

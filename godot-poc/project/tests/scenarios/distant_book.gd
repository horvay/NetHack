extends Scenario
## A player walked to a purple spellbook, then found a brown parchment
## book in the pack. Do not invent a cover the hero hasn't seen.


func run() -> void:
	get_window().size = Vector2i(1366, 768)
	await start_fixture("Jill-Val-Hum-Fem-Law", "object/distant-book")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var book := state.map.hero + Vector2i.RIGHT * 6
	var resolver := TileResolver.shared()
	var far := state.map.cell(book)
	expect(TerrainLayer.object_style(far) == "distant" and resolver.asset_for_cell(far) == "spellbook-class-icon", "NetHack only reports a class at range")
	await hover_cell(book)
	await screenshot("from-a-distance")
	expect(game.hud.inspector._icon.texture == resolver.object_texture("spellbook-class-icon", "distant"), "a neutral silhouette with a question mark")
	mark()
	await click_cell(book + Vector2i.LEFT)
	await wait_for_command_prompt()
	await settle_camera()
	var near := state.map.cell(book)
	expect(TerrainLayer.object_style(near) == "plain" and resolver.asset_for_cell(near) == "parchment-spellbook", "the real cover appears within reach")
	await hover_cell(book)
	await screenshot("up-close")
	mark()
	await click_cell(book)
	await wait_for_command_prompt()
	await settle_camera()
	var pile := state.map.pile(book)
	if not expect(state.map.hero == book and not pile.is_empty(), "reached the book"):
		return
	var art := ItemText.icon(pile[0], state)
	expect(art == resolver.texture("parchment-spellbook"), "the floor shows the same material")
	await screenshot("at-feet")
	mark()
	await type_text(",")
	await wait_for_command_prompt()
	await get_tree().create_timer(0.4).timeout
	await type_text("i")
	await get_tree().create_timer(0.4).timeout
	await screenshot("in-pack")
	expect(state.inventory.size() == 1 and not state.inventory[0].semanticKnown and ItemText.icon(state.inventory[0], state) == art, "the same unknown cover from pickup to pack")

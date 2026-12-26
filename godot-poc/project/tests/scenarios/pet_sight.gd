extends Scenario
## An elf can still see the dog when the corridor itself is dark.
## No paw should suggest a second dog behind the one on screen.


func run() -> void:
	get_window().size = Vector2i(1366, 768)
	await start_fixture("Sigrun-Ran-Elf-Fem-Cha", "pet/infrared")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var here := state.map.hero
	var ways := state.wayfinding
	await screenshot("beside")
	if not expect(ways.pets == [here + Vector2i.LEFT], "a visible dog on the adjacent square"):
		return
	var id := str(state.map.cell(ways.pets[0]).actorId)
	for i in 6:
		mark()
		await press(KEY_RIGHT)
		await wait_for_command_prompt()
		await settle_camera()
		var actors := state.map.actors()
		if not actors.has(id):
			break
		if not state.map.is_visible(actors[id]):
			expect(game.world.actors.actors.has(id), "the dog is drawn over an unlit square")
			expect(ways.last_seen.is_empty(), "a rendered dog has no separate paw")
			expect(game.world.actors.actors[id].ring.z_index > game.world.fog.z_index, "the pet ring stays legible")
			await screenshot("infravision")
			return
	await screenshot("missing")
	fail("no sighting in the dark")

# Finding the way through NetHack

## Playtests without a walkthrough

Fresh agents played separate copies using only the game window. Some started at the title, some in a staged room and two on a generated third floor. These are observations from AI playtests across successive builds. They are useful for reproducing points of confusion. They do not measure human success rates.

| Run | What happened | Change or check |
| --- | --- | --- |
| Rowan, dwarven Valkyrie | Reached depth 3. A fox killed Rowan after two differently ordered prayer prompts. | Show the three-turn risk beside a single decision. Test both NetHack confirmation settings and cancellation. |
| Kestrel, elven Ranger | Meant to shoot a jackal, hit it with the bow and misjudged a long walk. | Distinguish firing from bashing. Preview the route and distance. |
| Aster, first room | Assumed ten attempts proved a wall was solid. A second pass worked. Reached a general store and bought food. | Show which squares a search covers, keep an attempt tally and display the bill in gold. |
| Brunhild, dwarven Valkyrie | Reached depth 2 with the kitten. Dragging armor worked. Items underfoot and the armor number were confusing. | Show the item at the hero’s feet and which direction improves armor. |
| Aster, second run | Revisited marked walls using the guide. Reached depth 2 and played to turn 371. | Label repeat searches and walks. Keep the last native discovery or warning readable. |
| Aster, third run | Reached depth 2, then defeated a newt. Needed the guide to learn that a marked wall can still hide a door. | Show a marked wall turning into a door in the small first-time picture. |
| Aster, mouse only | Found the door on the twelfth search, descended on turn 165 without opening the guide and defeated three enemies. The first melee result and interrupted rest were hard to read. | Put combat feedback over the foe. Show rest duration, interruptions and health recovered. |
| Indy, dwarven Archeologist | Discovered a dart trap under a corpse. The room went dark. Dug down, fought and reached the Mines on depth 5. Checking the box underfoot required picking its location again. | Replay the redraw, keep light and known hazards visible, and supply the direction only for the selected box. |
| Brunhild, laptop | Reached depth 2 and went back for the kitten. Hover still said Kitten after naming it Miso. Two dark green bottles looked cream. | Offer a one-turn wait on the stairs, name pets from their square and match a stack to its public bottle color. |
| Vale, mouse only | Walked straight to the last wall through two ordinary doors. Three attempts still showed turn 14. Reached the stairs on turn 28. | Show the picture after the first unsuccessful search with no visible routes. Sync the clock and group attempts from the same square. |
| Anwen, Wizard | Reached depth 2 on turn 144 with Miso. Canceling Force bolt twice spent Power both times. Nearly missed the contents of a broken box. | Offer aim before paying. Show the risk of forcing a box and offer Check debris. |
| Vale, second run | Paused in the final room on turn 13. Reached the stairs at full health on turn 27 in about 75 seconds. | Cover the case where the player stops to think before trying Search. |
| Rune, Wizard | Pinned and used Force bolt, reached a shop at depth 2 and got to turn 105. When identifying a ring, a scroll took priority. One tin underfoot was missing from the list. | Submit one explicit item for limited identification. Refresh the pile after NetHack lists its contents. |
| Vale, third run | Used 11 left clicks to pass two doors, uncover a hidden exit and descend at full health in about 77 seconds. Collected 13 gold on turn 31. | Check that the pictures and marks agree. Leave Search under the pointer on arrival at a wall. |
| Thora, Wizard | Arrived on depth 2 with Miso, four gold and full health on turn 155. Looked for Cast on an enemy. Force bolt looked usable at 4 Power. | Put Cast on the enemy menu. Show the current cost on the shortcut, dim it when short and show Power recovered by resting. |
| Aster, 1280 × 720 | Found a hidden door on turn 122. An attack from the menu did nothing on turn 128. Misclicked an adjacent door when the stairs button shifted. A gnome lord killed Aster in the Mines on turn 179. | Highlight a less searched section after a full pass. Keep the stairs in place. A normal attack on a visible foe now lands after travel. |
| Aster, after the stairs fix | Nine different search positions led to a door on turn 109 and a descent on turn 114. The player finished alive on turn 196 with 17 gold. A temporary change into a black light left a misleading Kick option. | Hide Kick when the current form cannot kick. Mark remembered enemies separately. Show the picture sooner in a sealed starting room. |
| Aster, mouse and Escape | Reached depth 3 in 4 minutes 19 seconds, without opening the guide. Defeated a kobold zombie unarmed. A boulder offered “Walk to item.” Some gold stayed on the floor after a long walk. | Stop a walk beside the boulder. Show Push boulder and the direction from there. Make the separate pickup visible when traveling to gold. |
| Kestrel, human Wizard | Pinned Force bolt, defeated a newt and a goblin, reached level 2 and looted a locked chest. Cast aimed at the kitten first. A run replaced Open door under the pointer. Drinking an unknown potion looked encouraged. | Preserve the selected target. Keep the lock actions under the pointer. Make Drink neutral and link to a known identify scroll. |
| Aster, key hints hidden | Used the pictures and search area, then doubted that a marked wall could still hide a door. Found it on turn 215. Reached depth 2, killed a jackal and picked up a scroll. Finished alive on turn 232. | Use the first quiet result after a full circuit to explain the marks in one line. Collapse repeated misses. Clear the look label on the next action. |
| Aster, five minutes at 1280 × 720 | With key hints off, followed the pictures and found the hidden door on turn 44. Pinned food, equipped armor and escaped a water elemental. Reached depth 4 with 16/16 health on turn 152. A run passed a side path. Tried to force a chest barehanded. | Stop at forks by default. Show chest choices, the weapon requirement and wall attempts. Distinguish rations from gold and mark damaged writing. |
| Liriel, new adventure from the title | Reached turn 94 in five minutes on a fresh random first floor. Killed two jackals, two kobolds and a sewer rat. Recovered and read a scroll, rested and entered a fourth room with 18/18 health. The dog stopped the first walk. A run pushed a rock in darkness. | Replay seed 17519337929819686876. Name the blocker by the hero, mark the last sighting, limit the passage button to the marker and distinguish pushing from squeezing. Show whether armor improved. |
| Morwen, Samurai on a controller | Explored four rooms in five minutes. Fired arrows, swapped weapons, then accidentally lifted a heavy box. Used Commands to unlock it on turn 96. Closing the guide during setup lost focus. | Give the focused button a teal border and keep gold for the selected role. Return to the same title button after closing each panel. Move A to the action it performs. Put opening the chest ahead of picking it up. |
| Astrid, elven Ranger on a controller | Identified a zombie and attacked it, took one sling, fired at a grid bug and descended on turn 70. A teleport trap put her near the stairs. Trying to pan the overview cost three turns. Quick items showed the wrong weapon after a swap. | Keep overview movement local until A confirms the destination. Show the weapon a swap would equip. Mark the fountain with L3 and distinguish ceiling and floor from north and south. |
| Aster, first sealed room with a controller | Used eleven button presses for a long search and a move. Reached depth 2, survived a fox with 2 Health and rested until interrupted. | Offer the same ten-turn search and walk directly on the controller. Keep a single search available. |
| Aster, second sealed room with a controller | Used RT + A and RT + Y. Found the hidden door on turn 109 and reached depth 2 on turn 159. Collected 13 gold and pinned a wand. An arrow pointed through a wall at a bend. | Draw the first step, preview the bend, keep pin choices current and offer RT + X for the Field guide. |
| Liriel, Monk with a controller | Visited three rooms, killed four creatures, wore boots, cast Protection, probed the dog and tried a whistle. The dog covered loot, and the first wand charge was spent before aiming. No descent by turn 60. | Mark visible loot at a creature’s feet. Show the effect and controller shortcut for Cast. Preview aimed wands while the item question stays open. |
| Ysolde, controller only | Explored four rooms, cast Protection, drank a pinned potion after a trap, pried open a box and took 97 gold. Had lost an earlier character selection by moving right. Gold shifted the pack and a mistaken choice removed the robe. | Stop at the last alignment. Keep coins after the other items. Highlight A on the active action and L3 on the relevant menu. Change stack sizes with LB and RB. |
| Sigrun, mouse only | Reached depth 2 on turn 167 with 14 Health, after three kills and a locked chest. Mistook Up for a kobold north of the hero and saw both a dog and a paw in the dark. | Label the ceiling and floor. Offer the same attack choice from the dock and map. Suppress the paw while the dog is in view. Show a pet’s last known depth after the stairs. |
| Ash, mouse only | Reached depth 2 on turn 35. Defeated all four hostile newts and spared the peaceful one. Couldn’t tell an off-angle shot from a blocked lane or read the final arrow count. | Distinguish the blocker on the map. Offer a single step to line up a shot. Show the last arrow, the empty quiver and the Fire pin when NetHack readies recovered ammunition. |
| Rowan, 1280 × 720 with a controller | Kicked through a door on the ninth try, looted a chest and defeated three enemies in 122 turns. Had to guess the kick control. Repeating a route shortcut opened Commands. Missed the stairs. | Give the lock a visible A badge and a choice before kicking. Report when the lock holds. Keep RT + Y for routes. Skip disabled character choices and label the quick group. |
| Vale, controller | Searched the correct wall first. After revisiting marked walls, found the door on turn 358. Reached depth 3 with full Health and 10 darts on turn 424. Down on the darts jumped to an empty quick slot. | Direct the last pack row to the floor controls and return to the selected stack on Up. Keep the retry reminder available in the guide. |
| Ash, mouse only | Reached depth 2 by turn 12. Switched to a dagger and had to choose it seven times against a jackal. Found three gold under a locked box and forced the lock. | A click up close uses the melee weapon in hand. Keep Fire on the creature menu and show the selected firing line. Use the same pickup controls when NetHack reveals another stack. |
| Elspeth and Rowan, controller | An elven Ranger shot two enemies but died on turn 43 after putting on an unidentified cursed amulet. A Valkyrie left the kitten behind, then returned and descended together. A double passage looked like a wall. | Give unknown amulets the same warning, keep the lore button focused, label the waiting action and leave the mouth of a broad passage open. |
| Liriel and Isolde, mouse only | Liriel pinned a whistle and lined up a shot. Drinking from a fountain summoned six snakes. She died on turn 152. Isolde found the engraving prompt but could not enter a word with the mouse. | Offer one shot, flag the fountain risk and keep drinking from it out of the combat actions. Add a small writing keyboard with an editable choice of Elbereth. Clear Run after one direction. |
| Lyra, elven Ranger | Followed downward chevrons expecting stairs, searched 14 times in the dark with a kitten blocking the exit and saw a newt still labeled asleep after it woke. Found the hidden door and descended with the kitten. Survived a fight with two jackals on depth 2. | Replace the chevrons with blue footprints. Keep counted search at a dark end and offer a swap when the kitten can move. Refresh sleep state even when the creature stays put. |
| Lyra, second mouse player | Identified armor upgrades, found the hidden door on turn 74 and waited for the kitten. Answered two reversed prompts for a hole and found Go down in Commands. Reached depth 3 on turn 105. A dagger broke while prying. Finished on turn 142 with 15 HP. | Keep Pick up beside My tile when food adds Eat. Show the search area in the dark. Use one trap decision, offer a descent from the hole and retain lost health in the arrival message. |
| Lyra, mouse with key labels hidden | Searched a passage end 52 times before trying the room wall. Found the hidden door. Repeating Step into passage moved a boulder by mistake. Reached depth 3 with the kitten and 13 of 14 HP on turn 243. | After a counted search, suggest a change of spot in the existing hint. Remove the stale miss when a door appears. When the action changes from walking to pushing, open the boulder choices with Look closely selected. |
| Lyra, third player on the same floor, mouse with key labels hidden | Tried the east wall after the dead end and found the hidden door. Reached depth 2 on turn 65 with the kitten. Repeating Step sent Lyra back to the previous room. Wanted to swap to a dagger beside a monster and repeat a search beside a second dead end. Finished on turn 156 at full health. | Keep the forward step in place. Offer an explicit choice before turning back and absorb a repeated click on a vanished button. Put the alternate weapon and its turn cost beside the attack. After a local search at a dead end, offer another ten even if a door remains elsewhere. |
| Lyra, fourth player on the same floor, mouse with key labels hidden | Tried a room wall after 23 attempts at a dead end. The fourth search found the door. Three resisted openings suggested a tool was needed. Firing the last arrow moved a ration under the dagger’s old position. Ate it during a fight. Reached the Gnomish Mines on depth 3 with the kitten and 21/21 health on turn 148. | Offer Try door again after resistance. Keep the dagger in place when the arrow stack disappears. Offer Check health with a stethoscope next to a creature. |
| Indy, mouse player on the generated third floor, key labels hidden | Used the pictures and the search counts. Found a locked door at the third search position, kicked it open and cleared a blocked rock. Killed a jackal and a gnome zombie with the pick. Stopped on turn 120 with 7/15 health and 18 gold before finding the stairs. | Keep Search still during pickup. Check a single box once. Offer the pick on the rock and let the player swing it directly at a hostile creature. |
| Sigrun, elven Ranger, new game from the title screen | Explored with Sirius, fought a fox and a lichen, pried open a box and learned Healing and Light. Guessed how to get out of a bear trap. Learning a spell moved Inventory. Searched a dead end 14 times. Stopped on turn 196 at full health with other paths still open on depth 1. | Offer Struggle for one turn at a time. Light up spell controls in place. Highlight already visible alternatives on the minimap after a long search at a dead end. |

The staged rooms test specific situations. A private copy for the second Archeologist opened the missing data screen before the playtest. After I included the game data, two digs brought the hero to the same room as the first Archeologist. Some start with an empty pack or no pet. Ordinary games start with the equipment and companions that NetHack assigns. The elapsed times include viewing screenshots and issuing input. In the 1280 × 720 Mines run, a manual test launch had a stale script cache for the map key. The player never opened it. The supported launcher imports the project before starting. Fresh imports and the separate map key scenario check that path.

Controller playtests sent simulated joypad events to a private launch of the actual game. The first controller copy started without its data files. I restored the files before the timed run and added a specific message for a missing sysconf.

One controller test display closed after Rowan stopped playing. The game log shows the X11 connection breaking and Godot crashing during shutdown. The crash followed 122 turns of play. In a separate window a controller opened the door, saved Vale on turn 3, and quit from the summary. The process exited with code 0 and a save file. A bare test display had no window manager to register the close protocol. With that protocol present before launch, an external close while Inventory was open saved Astrid on turn 6. Continue restored her position, equipment and companion. A second close also exited with code 0.

## How to reproduce the checks

Run `godot-poc/tests/run.sh` from the repository root after building the release and fixture cores as described in [TESTING.md](../../TESTING.md). Each scenario starts with separate preferences and game data. Logs and images go in `godot-poc/test-output/<scenario>/`. To replay just the first encounter, run `godot-poc/tests/run.sh sealed_arrival paused_exit hidden_exit hidden_equivalence`.

- [High contrast](#ui_panels) waits beyond the normal nine-second fade. It checks that both lines still read at full strength, a click on the message can open history and a point just past the last word belongs to the map.
- [Sealed arrival](#sealed_arrival) starts at turn 1. [The last visible room](#paused_exit) starts with a walk through two ordinary doors. In each case the pictures appear while the hero stands still. [Direct search](#direct_search) covers the player who tries the action first. After a resisted opening, the door and the action bar both offer another try. [Hint preferences](#hint_preferences) covers dismissal, disabling, resetting and a 150% interface with a large map.
- [Hidden exit](#hidden_exit) follows a missed search through discovery, opening the door, walking onto the stairs and choosing to descend. [Hidden door comparison](#hidden_equivalence) changes the secret location on two otherwise identical maps. It compares the public hover labels, destinations, routes and tallies at four points before discovery.
- [Search circuit](#search_circuit) checks that the next action stays under the pointer and the highlight changes after a full search. [Revisit walls](#revisit_walls) uses the number pad with the pictures disabled. Re-enabling hints produces one reminder in place of a routine miss. [Route hints](#route_hints) checks a bend, a refused diagonal step through a door, visible stairs and a four-square treasury.
- [Fork in a passage](#run_fork) checks a stop one step before a side path. [Following bends](#follow_passage) verifies the longer run remains an explicit option. A first run stopped the sprite one tile short, leaving the stairs outside the frame. Splitting the real engine events at the bend reproduced the error. The test now checks the sprite against the engine position and keeps both sets of stairs in view.
- [Passage limit](#passage_limit) compares the two key layouts on a two-step route. Rush stops a square before a bend. Walking with the number pad reaches the marker. [Liriel’s dog](#trail_companion) uses the original release seed to check the interruption, last sighting, explicit pushes and reunion. This replay skips the intervening chest actions.
- [Blocked boulder](#blocked_boulder) places a jackal out of sight and confirms its name stays hidden until the hero can see it. A squeeze keeps the boulder on the hero’s square. [Equipment](#hero_stances) checks both directions of the armor change, its dismissal and the grip on each side.
- [Starting gear](#hero_gear) checks the race and weapon examples. [Choosing an alignment](#pad_alignment) replays the exact controller sequence from Ysolde’s first attempt and keeps the chosen hero’s name.
- [Map equipment](#hero_lineup) compares the painted portrait and real map actor before and after putting away equipment for the other 52 heroes. [Paired weapons](#paired_weapons) checks drawing and sheathing a second sword through the pack and the classic command.
- [Controller pickup](#pad_pickup) takes two arrows from a stack of three using the shoulder buttons. [Gold](#walk_to_gold) checks that the first coins leave the scroll and robe where they were.
- [Infravision](#pet_sight) shows the dog over an unlit square. [Separation](#pet_separated) goes down without a kitten and comes back up. [Travelling together](#pet_stairs) waits for Miso first.
- [Descent](#descent) drops Indy 31 columns away on the next floor. On the very first rendered frame it checks the actor’s actual position and screen bounds, then checks the landing again during the fade. [Combat](#combat_feedback) captures a swing only when the sprite has moved at least three pixels toward the foe.
- [Walking and throwing](#animation_beats) checks the marker against the sprite in the rendered frame, then clicks again during a walk. [Panning](#map_gestures) checks that inspecting a tile keeps the minimap and a nearby enemy visible.
- [First controller session](#pad_first_run) opens the guide, returns to Settings, selects Samurai and starts a fresh game from the role grid. [Controller actions](#pad_actions) backs out of an unlock, tries again and takes one item without picking up the chest. [Gamepad play](#gamepad_play) tests search and safe cancellation on the stairs leading out of the dungeon.
- [Controller map](#pad_map) replays Astrid’s Right, Right, Up sequence. It checks both the turn count and the commands received by NetHack before the trip. The same scenario swaps weapons and inspects the destination shown on the shortcut. [Fountain](#pad_fountain) checks the optional choices on the current tile and a switch from keyboard to controller during travel.
- [Search on a controller](#pad_search) checks the shortcut and the single turn action. [A turn in the dark](#dark_turn) checks the first step at a bend and the limit of a known route. [Controls](#guide_controls) checks the button labels after changing devices.
- [Chest tools](#chest_tools) learns the lock through a real opening attempt. It checks bare hands, a sling and a dagger. [Using a key](#chest_key) checks the transition back to **Open container** after unlocking.
- [A locked door](#locked_door) checks the available tools after dropping and recovering the lock pick. [Swapping letters](#adjust_drag) and [scrolling](#pack_scrolling) check the actual item under the pointer. [Dropping four](#pack_amounts) checks the amount in the header, the floor target, the remaining quiver and the turn count.
- [Layered armor](#equipment_swaps) follows a swap under a cloak in both directions. The comparison uses the two complete outfits. During a new drag the mannequin shows the current armor class so the previous change cannot look like a prediction. [Controller shortcuts](#pad_shortcuts) checks a preview, assignment, cancellation and a single shot with the stick held.
- [Oil lamp](#quick_items) checks the cold and burning sprites and equal treatment of unidentified lamps. [Item appearances](#item_appearances) and [Discoveries](#large_documents) check a gem by color and books that share names with scrolls and wands.
- [Worn text](#worn_text) writes in the dust, reads the message and returns over the engraving. The live caption treats a question mark before a letter as missing text. A deliberately typed question mark in that position can also get the caption. History preserves what NetHack printed.
- [A generated level](#natural_exit) and [trap redraw](#trap_redraw) use the release core and seed 74. The Archeologist digs down twice. Two redraws follow investigating a corpse and stepping onto gold. Compare the visibility grid, trap marker and actions before and after.
- [Approach a boulder](#push_boulder) stops beside it, then pushes once with the menu, once with the button and once with a click. [Gold](#walk_to_gold) checks the purse, pickup message and floor after a single step and after a trip. [Pet on stairs](#pet_stairs) follows naming a kitten, waiting and descending together.
- [Melee](#melee_click) checks the first attack after travel. In a separate comparison the force-fight prefix retained a run while a normal movement key made the expected melee attempt. Manual force-fight is still available. [An invisible mark](#unseen_mark) and [polymorph](#polymorph) cover remembered enemies and actions that are unavailable in a different form.
- [Spell cost](#cast_cost), [pinning](#spell_pins) and [controller casting](#spell_bar) check preview, cancellation, cost, a spell shortcut, the original typed path, and Power recovered by resting. [Debris](#break_loot), [floor updates](#fresh_loot) and [a limited identification](#identify_pick) check which objects the hero can actually see and which the player selected.
- [Magic on a controller](#pad_magic) checks the first affordable spell, effect, aiming and cancellation. [Wand charges](#wand_cost) covers the boots under the kitten, a declined friendly hit, two unidentified wands, one direction, a free cancellation and the typed path.
- [Spell targeting](#creature_spell) recreates the positions from Kestrel’s run. [Door at a junction](#door_junction) checks a repeat click after the door resists. [Save and resume](#run_lifecycle) checks the illustrated summary, full log and continuation at two window sizes.
- [Copy seed](#share_seed) compares a new random game to a second start with the copied number. In the earlier Kestrel build the last system seed could come from a separate display draw. That run could not be recreated with its number alone. New adventures supply the same random seed for all startup requests. The comparison uses the same hero, options, version and isolated game files. A different build, options or a bones file can change the result.
- [Ranged choices](#ranged_actions) include a shot beside a hostile, a swap to a dagger and a single shot from a distant target’s own menu. [The last arrow](#ranged_preview) covers the line through a peaceful creature, a shot off the diagonal, cancellation, the last shot, retrieval of a separate stack, the restored shortcut and one step to line up another shot. Only the deliberate shot spends ammunition.
- [Controller at a door](#pad_door) declines automatic unlock, inspects both choices, drops the tool, opens the remaining choice and kicks once. [Controller hero selection](#pad_ranger) moves through the available races and lands on the only legal alignment for a Gnome Ranger.
- [Two adjacent passages](#wide_passage) puts a single marker in the hero’s lane. After changing lanes the other edge retains its open appearance. Walking stops at the limit of sight.
- [Risk and lore](#pad_lore) opens the entry for an unknown amulet, returns to Read lore, then compares the warning on two amulets with different hidden properties. A canceled attempt through the equipment slot also leaves the hero’s turn unchanged.
- [Dark passage](#dark_search) counts searches without changing an unobserved square. [A kitten at a dead end](#pet_dead_end) tries a stale swap, a real swap and a counted search with a sleeping pet in the way. [A newt waking up](#creature_status) checks the sleep mark, hover card and menu without revealing a second creature out of sight.
- [Writing in dust](#engrave_word) uses the mouse and reads the result back. [Drinking](#fountain_choice) checks choosing a particular potion on a fountain and backing out of the fountain prompt. [A single arrow](#single_shot) checks the bow, equipped slot, empty quiver, canceled aim and one arrow spent. The second run uses number pad and a 150% interface.
- [Food pickup](#food_pickup) uses the same mouse position for a dagger and a ration and cancels the other choice. [A known hole](#known_shaft) checks both trap warning settings. It declines a step onto a trap door, declines a jump through the hole, then jumps and compares the arrival message to the health lost.
- [A fork](#passage_choices) repeats the same click four times. The first three go west. The fourth opens a return choice without moving. [Another dead end](#second_dead_end) checks that a missing button cannot turn the next click into travel. Searching there offers another ten turns even with a door in sight. The first picture remains unused.
- [A stowed bow](#stowed_bow) checks the cost on the shortcut and target menu, then shoots exactly one arrow over two turns. [Switching in combat](#melee_quiver) changes from dagger to bow and back again before a separate melee attack.
- [Pack positions](#pack_positions) fires two arrows, checks the gap with the keyboard and double-clicks the dagger’s old location. The hero wields the dagger and keeps both rations.
- [Stethoscope](#check_health) checks a newt and a kitten. Only NetHack supplies a reading. The first use is free and the second costs a turn. A stale choice and a distant target cannot trigger the tool.
- [Digging through a boulder](#boulder_tools) keeps the monster out of sight until the rock breaks. Wielding the pick takes a separate turn. A failed push offers both actions. Only the push shows an arrow. Clicking the jackal after digging attacks with the pick.
- [One box](#check_one_box) checks the native question about a chest with two items. An explicit command and a choice of two boxes both keep the question. A hidden trap can be discovered and left armed. [A known trap](#check_box) still requires the disarm decision. Early tests marked an untrapped chest as a known trap. The revised fixture supports a hidden one through `trapKnown`.
- [Search after pickup](#search_after_pickup) clicks the previous center of Search after taking a potion. The [gold walk](#walk_to_gold) compares the change in the purse after a step, travel and a separate pickup. One early capture showed the coins above the departure square. The effect now waits for the hero's destination.
- [First adventure](#first_adventure) rests the pointer over Ranger at the largest interface scale. Valkyrie keeps the checkmark and the other role's advice stays off the portrait.
- [Escaping a trap](#struggle) checks a bear trap by mouse, a web with a simulated controller and a pit with the number pad and controller. Each Struggle attempt uses one movement command. An extra click after escape leaves the food on the ground.
- [First spell](#first_spell) checks that learning Healing activates the same buttons in place at two interface scales. [Other routes](#second_dead_end) checks that repeated searching at a dead end draws attention to routes the player already knows.
- The [guide photograph scenario](#guide_photos) captures five 288 × 216 crops from real play. All five matched the shipped files byte for byte on this run. See the [art notes](../tools/art/scenery.md) for sources and selection checks.

The inventory deliberately hides an item letter while it belongs to an available action. In the first pack view, typing `d` means Drop for the inspected weapon. [Inventory equipment](#inventory_equipment) checks that a ration never advertises `d` at the same time.

### Check against ordinary starting rooms

An additional headless check started a human Valkyrie with each release seed from 1 through 256. It checked the seed, first command, visible hero and turn number before testing whether a pause could show the hint. Each game stopped and unloaded before the next began. All 256 rooms had a known door or a possible way forward. None qualified for the picture. This checks suppression on arrival. The generated room on depth 3 in [Natural exit](#natural_exit) checks discovery in play.

## Limits of the assistance

The hint checks the explored map on ordinary main-dungeon floors. Known closed doors, a possible way forward, a known descent, blindness, visible threats and a vault-shaped room suppress it. It can still suggest searching when a wall hides nothing. NetHack decides whether a search succeeds. A gold mark records an attempt. It never rules out a door.

On a floor with no apparent routes, the first picture can appear after 5.5 seconds in a sealed starting room, a pause of 2.75 seconds after moving, an unsuccessful search or five steps without new ground. A single trip contributes at most three steps. The pause counts while the window has focus and the map is ready for input. The two picture hints and the one-line reminder for marked walls share a persistent seen list. Actions remain available after a picture is dismissed.

Dotted paths show a possible route over known ground. Native travel can stop early or take a different path. Gold pickup depends on NetHack’s options and the type of move. The camera fits an ordinary entry room as space allows and holds its scale while exploring. Very large rooms and manual close-ups can extend under the corner panels or the dock. Dragging the view, zooming out and returning to the hero are free.

The All view remembers inventory letter positions during a session. Items can reuse vacancies, completely empty rows collapse and a resize can change the column count. A filtered view packs the results together. Restoring a save starts with a fresh layout.

## Before and now

The 1600 × 900 pairs in `godot-poc/test-output/wayfinding-comparison/` compare the Godot interface at `2a40c9e0d` with the updated interface. Both use the same updated native fixture core. Each copy opens the title and hero selection before loading the same staged room. The selection screen uses a generated name for the suggested Valkyrie. The staged room uses Lyra the Ranger. Both games wait on turn 1, walk six squares east, search once and open the pack. Both engine logs reach turn 8. The earlier HUD still showed turn 6 during the search.

- `original/01-title.png` shows a gold New adventure button against the dark cave, with both start options clear of the illuminated castle.
- `current/01-title.png` shows a teal outline around New adventure and a separate Quick start row that names the Human Valkyrie.
- `original/02-choose.png` shows Kestrel holding a sword and shield between the role and character panels, with a two-line recommendation below.
- `current/02-choose.png` shows Kestrel’s checked Valkyrie role, highlighted Human, Female and Neutral choices, and readable spear and shield labels.
- `original/03-dungeon.png` shows a white kitten above Lyra, with a pale triangular marker beside her head that gives little indication of stairs.
- `current/03-dungeon.png` shows Lyra the elven Ranger with full health and power, a visible stair arrow and an unobstructed minimap.
- `original/04-stuck.png` shows the enclosed room still on turn one, with Search in the dock and no indication of where to use it.
- `current/04-stuck.png` shows the illustrated Hidden doors hint above the room and a highlighted Walk to wall button beside My tile.
- `original/05-search.png` shows a single outlined wall tile beside Lyra and a readable Search nearby tooltip that leaves the search area unclear.
- `current/05-search.png` shows three marks along the east wall, a one-turn tooltip outside the room and a distinct ten-turn search button.
- `original/06-pack.png` shows the wielded bow selected and twelve arrows quivered, yet Throw is the highlighted action and firing is absent from the list.
- `current/06-pack.png` shows five stacks, the equipped bow selected and separate Fire and Fire one actions without clipping or overlap.

The offline gallery contains 24 views from these tests. The comparison pairs and the first 18 gallery views predate the fixed spell buttons. The final six show trap escapes, the minimap after repeated searches and studying a spellbook.

### Mouse-only playtest

The offline comparison also includes ten moments from the fourth mouse player on Lyra’s floor. In `playtest/index.html`, use the left and right arrows or select a turn on the timeline. These images precede the changes to pack positions, resistant doors and the stethoscope action.

- `playtest/turn-001.png` shows turn 1. Lyra starts beside her kitten and a fountain, bow in hand.
- `playtest/turn-028.png` shows turn 28. The passage south of the room ends in darkness.
- `playtest/turn-031.png` shows turn 31. After three searches, the illustrated hint says to try more than once.
- `playtest/turn-051.png` shows turn 51. The count reaches 23 and the hint now reads “Try a room wall next.”
- `playtest/turn-060.png` shows turn 60. Four searches reveal a hidden door in the east wall.
- `playtest/turn-064.png` shows turn 64. The door opens on the fourth try, revealing the stairs down.
- `playtest/turn-101.png` shows turn 101. The bow preview marks the kitten blocking Lyra’s shot at a gnome.
- `playtest/turn-113.png` shows turn 113. Lyra is overfull from a ration with the dwarf still beside her.
- `playtest/turn-116.png` shows turn 116. Lyra has her dagger in hand and the log confirms she killed the dwarf.
- `playtest/turn-148.png` shows turn 148. Lyra has 21/21 health on depth 3 of the Gnomish Mines, with another gnome ahead.

## Rendered checks

**160 scenarios passed**. The 158 scenarios with pictures produced **846 individually reviewed PNGs**. A temporary directory filled during an early run. The interrupted group passed using separate space on disk. A descent test still expected “Choose down” after the floor picker changed to “Choose the floor.” The corrected check passed. An intermediate run passed 139 of 142 scenarios. Two checks failed on clearance above the action row and the price on the payment button. The third reported two resources in use when Godot exited after the rest test. Five isolated verbose rest runs and the following 148-scenario run passed. The next run passed all 150 scenarios with 786 screenshots reviewed before adding five more scenarios. All 155 then passed with 812 screenshots.

Inspection of the expanded run caught dim messages in high contrast and a momentary camera jump after digging. In the first frame the hero sprite was still at column 67 on the old floor. By the next frame the hero had landed in column 36 but was outside the window. The corrected replay places the sprite in column 36 before the first camera update. The combat captures also moved earlier to show the lunge. After the camera and combat adjustments, 14 focused scenarios passed. Three new scenarios and 28 related cases covered the changes from the next playtest. A separate script check in a trial copy exited without an error description. The direct check found zero broken scripts and the normal runner passed on retry. The final focused checks covered two new scenarios and two returning ones in a separate copy of the game. Their tested scripts and captures were copied back into this checkout. These counts combine the most recent passing run of each scenario across builds. The full suite was not rerun after the last HUD changes.

The runs used Godot 4.7.2 with the OpenGL compatibility renderer, a private X11 display and dummy audio. The suite includes 1280 × 720 at 150% interface scale and 1920 × 1080. The recovery test deliberately reads malformed settings. Each PNG below was opened individually to check the state, art and how the controls fit.

### adjust_drag

- `01-dragging.png` shows a small ration icon beside the highlighted spear, with the proposed letter swap readable below the quick slots.
- `02-swapped.png` shows the ration selected at letter a and the spear still marked Main hand in the fourth position.

### aimed_shortcuts

- `01-quiver-and-wands.png` shows 12 quivered arrows and two distinct wand icons, with the selected light wand’s charge cost clearly highlighted.
- `02-light.png` shows the area lighting prompt above Rei’s highlighted square, with a separate cancellation hint and no directional line.
- `03-diagonal.png` shows a teal arrow pointing northeast into the outlined target square, matching the firing prompt above the room.
- `04-dig-east.png` shows a dashed aiming line extending three squares east beneath the fallen arrow, matching the wand prompt.
- `05-after-zap.png` shows the eastern wall opened and marked with blue footprints on both maps, with Rei still on the stairs.

### animation_beats

- `01-dagger-in-flight.png` shows a bright airborne dagger pointing west across the stone floor as Brunhild faces its path.
- `02-travel-mid-walk.png` shows Brunhild midway across the room, with the minimap marker centered between the western doorway and eastern stairs.
- `03-travel-arrived.png` shows Brunhild settled three squares east of the grounded dagger, matching the white ring on the minimap.
- `04-changed-destination.png` shows Brunhild facing east one square back from the previous destination and the kitten alongside the yellow book.

### art_gallery

- `01-art-monsters-1.png` shows sleeping dragons in distinct colors around Brunhild, with blue rings on the minimap and a clear stair arrow.
- `02-art-monsters-2.png` shows the pale quivering blob and blue shocking sphere clearly separated from the hero, with stairs visible to the east.
- `03-art-monsters-3.png` shows four sleepers across the top row, with the red insect’s pale wings clearly separated from the gold below.
- `04-art-monsters-4.png` shows an orange vortex and blue jellyfish against gray stone, with three readable directional Chat buttons below the room.
- `05-art-monsters-5.png` shows two blue vortices with distinct silhouettes among robed sleepers, each marked with a legible Z.
- `06-art-monsters-6.png` shows the kitten and little dog side by side, with both faces clear beneath their sleep markers.
- `07-art-objects-1.png` shows several cloak colors, a slim bow and an arrow on separate tiles, with a plus beside the pointed hat.
- `08-art-objects-2.png` shows two scrolls, a tin opener and a whistle aligned across the top row, with gold clearly visible below.

### bestiary

- `01-bestiary.png` shows four vanquished creatures across three illustrated cards, with a gold ×2 beside Jackal and visible focus on Close.

### blind_step

- `01-unseen-neighbor.png` shows a dark square west of Runa labeled Unexplored, with only a directional hint beneath the Blind warning.
- `02-unseen-actions.png` shows Try a step and Search around alongside Close, leaving Runa and the outlined unknown square visible.
- `03-one-step.png` shows Runa one square west of the doorway on turn four, with distinct Blind and Hungry badges.

### blocked_boulder

- `01-before.png` shows a gold arrow pointing east from the highlighted boulder into darkness, with no monster visible on either map.
- `02-beside.png` shows a rock badge at Liriel’s feet, a newly visible jackal and two distinct messages explaining the failed push.
- `03-actions.png` shows “Try to lift boulder” below the highlighted “Look here” option, leaving Liriel and the jackal visible.

### boulder_tools

- `01-choices.png` shows an eastward push arrow beside the boulder and a legible one-turn cost for wielding the pick-axe.
- `02-blocked.png` shows the equipped pick-axe and a monster warning, with matching Dig or push actions beside the boulder and above the dock.
- `03-dig-first.png` shows Dig with pick-axe highlighted below Last push blocked, leaving the rock and the unidentified monster silhouette visible.
- `04-retry.png` shows a gold hover outline around Try pushing again and an eastward arrow pointing toward the monster silhouette.
- `05-broken.png` shows the jackal on the cleared tile beside Indy, with a red ring and an unobstructed Attack button.
- `06-pick-in-hand.png` shows a tooltip identifying the hostile jackal and naming the equipped pick-axe for the attack without obscuring either sprite.
- `07-strike.png` shows distinct Miss and −1 HP labels above the combatants, matching the bite message and Indy's remaining 14 health.

### break_loot

- `01-risk.png` shows the pickaxe equipped and a clear destruction warning above Bash open, while the panel partly covers the dimmed feed.
- `02-broken.png` shows the chest destruction message and Check debris action on turn seven, with only the stairs marked under Ari.
- `03-survivor.png` shows the newly revealed dagger beside the stair arrow and a matching Pick up icon, still on turn seven.
- `04-recovered.png` shows the dagger assigned inventory letter g on turn eight, with its floor badge and pickup action gone.

### cast_cost

- `01-creature-actions.png` shows the outlined hostile lichen beside a clear menu offering Cast a spell between walking and looking closely.
- `02-spells.png` shows Force bolt marked Aim and Protection marked Cast, each with a readable cost and distinct spellbook artwork.
- `03-out-of-line.png` shows red brackets on the lichen and an Out of line warning explaining straight or diagonal aiming.
- `04-guard-kitten.png` shows the kitten highlighted west of Anwen above a confirmation with Cancel focused and Attack in red.
- `05-guard-self.png` shows Anwen clearly outlined above the warning, with the full self-targeting action label fitting beside Cancel.
- `06-free-cancel.png` shows the normal map and shortcut bar restored with Anwen still at full health and Power on turn one.
- `07-classic-aim.png` shows the eastward chest target and a clear warning that Escape may hit Anwen after spending five Power.
- `08-cast.png` shows the targeting prompt cleared, with Anwen still between kitten and chest on turn two at 2/7 Power.

### check_box

- `01-box-actions.png` shows “Disarm box” highlighted first, a disabled Force lock option and two red warnings fully inside the menu.
- `02-check-traps.png` shows a separate disarm question with three legible responses and a teal outline marking Cancel as the default.
- `03-cancelled.png` shows the map restored on turn one, with “Disarm box” and “Pick up” clearly separated above the shortcuts.
- `04-sack.png` shows a sack badge beside the stair arrow and a menu offering Open container and Tip it out without lock actions.

### check_health

- `01-listen-newt.png` shows the nearer sleeping newt outlined beside a readable Check health option naming the stethoscope, with no health disclosed.
- `02-reading-newt.png` shows the sleeping newt’s full 2 HP and armor class 8 in one readable line on turn one.
- `03-listen-kitten.png` shows the sleeping kitten outlined beside its menu, with Check health and Stethoscope clearly visible below Swap places.
- `04-reading-kitten.png` shows the kitten’s full 5 HP and tame status beneath the earlier newt reading, clear of the dock on turn two.

### check_one_box

- `01-result.png` shows separate chest and stair badges by opposite boots while the log reports no traps on the chest.
- `02-manual.png` shows the manual trap check with Cancel selected, its top border grazing the dimmed chest and stair badges.
- `03-two-boxes.png` shows a legible 2 at the left boot, separate from the stair arrow whose lower rim meets the trap prompt.
- `04-trap-found.png` shows a clear disarm prompt with Leave it selected and the box and stair badges separated above it.
- `05-trap-still-armed.png` shows Disarm box highlighted beside the hero, with the melee weapon requirement and both red warning actions fully visible.

### chest_key

- `01-use-key.png` shows Unlock with skeleton key highlighted above three complete alternatives, with the melee weapon requirement visible in gray.
- `02-confirm.png` shows the two-line unlock question and all three answers clearly, though the panel covers part of the dimmed message behind it.
- `03-unlocked.png` shows the success message on turn three and a gold Open container button with a matching chest icon.
- `04-contents.png` shows a dagger and food ration opposite three pack items, with every checkbox and footer control fully visible.

### chest_tools

- `01-untried.png` shows an ordinary chest icon beside the stair arrow and an Open container button before Aster discovers the lock.
- `02-discovered.png` shows the lock discovery message and a Locked chest button in the same position as the original opening action.
- `03-empty-hands.png` shows Check for traps highlighted while the disabled Force lock row explains that unarmed Aster needs a melee weapon.
- `04-sling.png` shows the equipped sling in both portrait panel and map sprite, with forcing disabled and the full square menu visible.
- `05-dagger.png` shows the silver dagger in Aster’s hand and an enabled Force its lock option below Check for traps.
- `06-pry.png` shows a legible warning that prying can break the blade, with separate Pry open, Skip and default Cancel buttons.

### choice_menus

- `01-name-choices.png` shows six illustrated naming choices, with separate shortcuts for a particular inventory object and its type.
- `02-terrain-choices.png` shows three terrain filters, with the first outlined in teal and its two lines of exclusions fully visible.
- `03-terrain-view.png` shows the known room with the hero framed on the stairs, the pet hidden and Return clearly labeled above.
- `04-look-choices.png` shows eleven look options with legible shortcuts distinguishing nearby traps and engravings from all remembered ones.
- `05-look-carrying.png` shows four illustrated carried items under three headings, with Main hand, Alternate and Shield labels fully visible.
- `06-help-choices.png` shows fifteen help topics arranged in four columns, with longer captions wrapping above their gold letter shortcuts.
- `07-help-page.png` shows aligned movement diagrams and command descriptions, with search, a scrollbar and a visible Page Down hint.

### classic_keys_screens

- `01-comma-floor-screen.png` shows four floor stacks opposite three carried suits of splint mail, with Burdened visible beside the pack heading.
- `02-drop-several.png` shows six floor stacks after the drop, one remaining suit in the pack and no remaining Burdened label.
- `03-key-I.png` shows the inventory class question wrapped cleanly over two lines, with Weapons focused above Armor and the unknown status filter.
- `04-key-star.png` shows the selected Main hand slot and long sword details, with six floor items summarized beneath the pack.
- `05-drop-star-list.png` shows the original drop question above sword and armor choices, with both inventory letters and enchantments readable.

### combat_feedback

- `01-fight-1.png` shows Brunhild lunging toward the flashing yellow newt, with the gold pile clearly visible to the pet’s left.
- `02-victory.png` shows Brunhild between two scrolls after the newt disappears, with the kill message readable and the gold pile untouched.

### commands_mouse

- `01-pile-on-stairs.png` shows Kit standing on the up stairs with a three-stack badge matching the rations, dagger and arrows listed at right.
- `02-equipment.png` shows the Equipment filter selected, with distinct lowercase and uppercase shortcuts for swapping weapons and using two weapons.
- `03-gear.png` shows Kit’s empty Main hand slot highlighted beside a single identification scroll and three illustrated floor stacks.
- `04-search-by-alias.png` shows the query “grab” returning only Pick up, highlighted in teal with its comma shortcut aligned at right.
- `05-choose-stack.png` shows both rations checked as one selected stack, the dagger and arrows unchecked, and Pick up enabled.
- `06-picked-up.png` shows the two rations under pack letter g, leaving the dagger and three arrows on the floor.

### container_amounts

- `01-three-stacks.png` shows three checked rows with readable quantity controls set to four of six arrows and two of three apples.
- `02-take-selected.png` shows an apple icon and three-stack drag preview over the teal pack target, clear of both occupied rows.
- `03-remaining.png` shows two arrows and one apple remaining in the bag, with five distinct stacks in the burdened pack.
- `04-stash-and-merge.png` shows five arrows merged beside four stashed darts, while one dart remains labeled at the ready in the pack.
- `05-refused-and-restored.png` shows both cursed loadstones restored in red, with the amber refusal fully readable above the transfer buttons.

### container_cases

- `01-loot-which.png` shows distinct chest and large box icons beside unchecked rows, with one and three items respectively.
- `02-box-emptied.png` shows zero stacks in the large box and three clearly illustrated pack entries for dagger, ration and scroll.
- `03-partial-native.png` shows the native empty box menu with Look inside focused and all five keyboard choices visible.
- `04-confused-loot.png` shows the Confused status above the transfer panel, with a ration and identify scroll opposite an empty pack.
- `05-cursed-bag-after.png` shows three stacks on each side and a quantity control set to eight clear of the arrow label.
- `06-bag-exploded.png` shows 37 of 60 health after the explosion, a clear stair arrow and an apple beside the coins.
- `07-heavy-take-all.png` shows one splint mail remaining and a readable warning that two of three items moved into the stressed pack.
- `08-second-container.png` shows a dagger, ration and identify scroll aligned in the large box, with zero stacks in the pack.

### containers

- `01-box-underfoot.png` shows Brunhild standing over distinct box and stair markers, with Open container and Pick up available above the dock.
- `02-container-screen.png` shows four illustrated box items opposite two pack items, with the cursed dagger distinctly labeled in red.
- `03-after-take-out.png` shows the dagger and ration in pack slots h and i while the potion and apple remain in the box.
- `04-after-put-in.png` shows the tin opener atop the box contents and three stacks on each side, with the scroll row outlined.
- `05-dragging-scroll.png` shows the full scroll name and icon floating over the teal drop target below the existing box rows.
- `06-after-drag.png` shows the scroll atop four box stacks, leaving the cursed dagger and ration in their original pack slots.
- `07-box-emptied.png` shows a centered instruction inside the empty box and six fully visible pack rows ending with the apple.
- `08-closed.png` shows the restored dungeon view with four pickup messages and both box actions available above the unobstructed dock.
- `09-known-lock.png` shows the skeleton key choice highlighted beside Brunhild, with a disabled forcing option and a readable Try opening alternative.
- `10-locked-chest.png` shows the lock message and a skeleton key confirmation with Cancel selected, keeping the chest contents hidden.
- `11-single-class-box-emptied.png` shows an empty box opposite two distinct scroll icons, with the XOR OTA label and uncursed identify description fully readable.

### crash_recovery

- `01-title-with-crash.png` shows Recover Crashy selected with the December 22 timestamp aligned on the right and Crashed runs directly below.
- `02-crashed-runs.png` shows two Crashy the Wizard checkpoints with matching dates, distinct Recover and Discard controls, and a clear deletion warning.
- `03-replace-save-question.png` shows a centered replacement warning distinguishing today’s save from the December 22 checkpoint, with Cancel selected beside Recover anyway.
- `04-recovered.png` shows Continue selected for Crashy the Wizard, one saved hero and a gold recovery confirmation below the menu.
- `05-resumed.png` shows Crashy restored on the upstairs tile at depth 2, with the welcome message and stairs action fully visible.
- `06-settings-unreadable.png` shows a legible gold warning below Settings explaining the parse error and fallback to defaults against the castle backdrop.

### creature_spell

- `01-starting-room.png` shows a sleeping yellow newt west of Kestrel and a white kitten to the north, each with a distinct ring.
- `02-selected-newt.png` shows the westward arrow highlighting the newt, a five Power cost and clear instructions for confirming or canceling.
- `03-confirmed.png` shows the newt’s remains, the unharmed kitten and a readable kill message with two Power left on turn two.

### creature_status

- `01-asleep.png` shows a yellow newt with a clear Z marker and an adjacent hover card identifying it as asleep.
- `02-awake.png` shows the same highlighted newt without the Z or sleep label, matching the wake message in the combat log.
- `03-target.png` shows four numbered actions beside the awake newt, with Fire arrows highlighted and the Esc shortcut fully visible.

### danger_alerts

- `01-fainting-alert.png` shows the red fainting warning with an Eat shortcut, matching status badge and red glow around the screen edges.
- `02-narrow-alert.png` shows the narrow hunger warning wrapping cleanly between the stats and minimap while keeping Eat accessible.
- `03-alert-over-direction.png` shows the compact red warning above the door prompt, leaving Here, Cancel and the direction markers unobstructed.
- `04-alert-over-inventory.png` shows the warning strip clear of Inventory, with the food ration visible beside the selected long sword.
- `05-after-eating.png` shows a green No Longer Fainting notice, an empty F3 slot and the message confirming the ration was eaten.

### dark_search

- `01-first-try.png` shows one gold stroke on each of five dark squares around Liriel, leaving the blue passage footprints clear.
- `02-three-tries.png` shows five distinct ×3 markers against darkness and a matching message reporting three unsuccessful turns of searching.
- `03-after-search.png` shows the search markers gone and a readable Step into passage tooltip beside the highlighted southeast footprints.

### dark_turn

- `01-elbow.png` shows blue footprints southeast of Vale on both maps, matching the diagonal arrow beside the left stick prompt.
- `02-around-corner.png` shows Vale around the bend on turn two, with eastward footprints on lit ground and dim stairs behind her.
- `03-travel-step.png` shows gold brackets around the adjacent corridor square and a matching one-step route on the minimap.
- `04-travel-dark.png` shows the cursor below the passage in darkness, with no route dots and an explicit unexplored area warning.
- `05-travel-end.png` shows Vale still in the lit corridor with a gold message explaining that travel stopped short of unexplored ground.

### death_screen

- `01-dying.png` shows the Valkyrie between two red-ringed ants beneath a prominent warning that only 3 of 40 hit points remain.
- `02-death-screen.png` shows a single soldier ant epitaph above Last moments, with a grayscale Valkyrie and no lingering damage effects.

### descent

- `01-level-1.png` shows Indy holding a bullwhip on the upstairs tile, with separate green pet and red hostile markers.
- `02-dig-direction.png` shows the pickaxe equipped below the stairs and a centered digging prompt offering only Floor and Cancel.
- `03-dig-refused-click.png` shows a red outline around the rejected square, a clear cancellation tooltip and the reminder to choose the floor.
- `04-pad-down.png` shows Floor RB and Cancel B clearly separated in the prompt, with the mouse tooltip gone.
- `05-level-2-arrival.png` shows Indy fully visible beneath the Depth 2 banner, with matching −1 HP messages overhead and in the feed.
- `06-level-2.png` shows the landing room after the banner clears, with a bright blue fountain and the damage summary still readable.
- `07-level-2-explored.png` shows Indy between a magenta creature and a closed door, matching the left and right action arrows.
- `08-level-2-overview.png` shows both rooms and their connecting paths, with the dim fountain and stair arrow still distinguishable.
- `09-feed-scrolled-back.png` shows the earlier fall and ration messages above a gold reminder that two newer messages await.
- `10-history-from-feed.png` shows the depth change on turn 11 and five separate closed door messages under turn 40.

### direct_search

- `01-try-again.png` shows the outlined wooden door and matching Try door again labels in the hover panel and action bar.
- `02-tried-search.png` shows a gold search grid around Vale, a readable miss message and the illustrated suggestion to search beside a wall.
- `03-repeat-here.png` shows three distinct ×3 wall markers matching the grouped three-turn miss message, with the ten-turn retry clearly labeled.

### documents

- `01-character-sheet.png` shows Probe’s armored Valkyrie portrait beside six legible characteristic bars, including Strength at 18/01, with spear proficiency under Status.
- `02-discoveries.png` shows all 43 known objects selected, with distinct weapon sprites, appearance subtitles and a gold star legend above the dock.
- `03-discoveries-next-tab.png` shows the teal focus outline on Weapons, with 25 of 43 known objects reported below the grid.
- `04-discoveries-appearance.png` shows one illustrated Elven dagger card matching the focused “runed dagger” query, with both names fully legible.
- `05-overview.png` shows the gold “You are here” label beside level 1 in the Dungeons of Doom, above the focused Close button.
- `06-conduct.png` shows two columns of gold stars with complete wrapped descriptions for wielded weapons and genocide above the fixed footer.
- `07-chronicle.png` shows Probe’s entry into the dungeon on turn 1, with the timeline marker clearly separated from the sentence.

### door_junction

- `01-junction.png` shows separate Open door and Run straight buttons pointing toward the wooden door and northern footprints respectively.
- `02-locked.png` shows the lock message above the dock and Locked door replacing Open door while Run straight stays put.
- `03-door-options.png` shows Kick it open highlighted above Look closely and Close beside the fully visible outlined door.
- `04-kick.png` shows a newly visible room southwest of Kestrel, the successful kick message and the unchanged Run straight button.

### doorways

- `01-hero-in-open-door.png` shows Brunhild filling the doorway below the gold, with separate sleep and trap symbols over the nearby newt.
- `02-open-door-empty.png` shows the empty arch clearly above Brunhild and the sleeping newt still marked with a warning triangle.

### drag_cancel

- `01-pack-intact.png` shows all twelve arrows still quivered, distinct wand icons and an empty floor beneath the pack.
- `02-aim-preview.png` shows the eastward firing line, highlighted target square and unobscured right-click cancellation hint above the dock.
- `03-map-intact.png` shows Dawn still on the stairs at turn one with twelve arrows and the aiming overlay gone.

### dungeon_art

- `01-mines.png` shows Lark standing over a white gem beneath the Gnomish Mines banner, framed by lanterns and blue crystals.
- `02-mines-overview.png` shows the gem badge and matching Pick up button clearly visible against timber walkways at the smaller resolution.
- `03-underworld.png` shows the Gehennom depth 26 banner above the illuminated central tiles, with lava streaming down both outer cliffs.
- `04-underworld-overview.png` shows the hero centered between lava falls, with Center hero and the full action bar visible at smaller scale.

### engine_lifecycle

Engine event and request checks over repeated starts and stops.

### engrave_word

- `01-floor.png` shows Isolde beside a numbered menu with Engrave here directly beneath the teal selection on Look here.
- `02-fingertip.png` shows Use bare hands as the sole writing option above three clearly separated controls, with Cancel outlined in teal.
- `03-suggestion.png` shows a blank inscription field with a visible caret and a separate Elbereth suggestion below the fingertip instructions.
- `04-ready.png` shows Elbereth fully legible in the focused field while Cancel and OK remain available below it.
- `05-read-back.png` shows the altered spelling “Elbxreth” in blue above the dock, with Isolde still on the lit floor at turn three.

### equipment_swaps

- `01-compare.png` shows the selected leather armor beside worn splint mail, with a readable warning about removing the cloak.
- `02-body-slot.png` shows the highlighted Body armor slot with Take off and Inspect item above the leather armor replacement.
- `03-swapped.png` shows the cloak and leather armor equipped together, with the change from armor class 1 to 5 marked Weaker.
- `04-dragging-onto-hero.png` shows the splint mail icon over Brunhild’s shoulder while a teal border marks Body armor as a valid target.
- `05-restored-armor.png` shows splint mail back in the selected body slot and a green Improved message beneath the portrait for armor class 1.
- `06-two-handed-blocked.png` shows the quarterstaff dimmed under Wield instead, with a clear instruction to remove the shield first.
- `07-dragging-to-quiver.png` shows the dragged quarterstaff beside the arrows in the highlighted Quiver slot, with the destination repeated in the footer.

### first_adventure

- `01-fresh-install.png` shows the teal outline enclosing New adventure and its full Choose your hero caption against the blue castle scene.
- `02-recommended-hero.png` shows a gold check beside Valkyrie while Ranger is hovered, leaving the Valkyrie portrait and first game recommendation unobstructed.
- `03-dwarven-valkyrie.png` shows Kestrel in dwarven armor with Lawful selected and both Dwarvish spear and Small shield legible below her portrait.
- `04-arrival.png` shows Kestrel’s Valkyrie sprite above the quest title, with the blue amulet clear of the stairs objective.
- `05-first-step.png` shows the spear in Kestrel’s hand below the white kitten, with the stairs arrow visible to their left.
- `06-pack.png` shows four distinct inventory cards and the selected Dwarvish spear matching the main hand slot and weapon details.

### first_spell

- `01-before.png` shows dimmed Cast and Spells between Rest and Look, with Sigrun, coins and the upstairs arrow clearly visible.
- `02-compact.png` shows the compact dock retaining dimmed Cast between Rest and Commands, with the passage action clear of the map.
- `03-book.png` shows the selected blessed healing spellbook with matching heart artwork and Study highlighted above Drop.
- `04-learned.png` shows the healing confirmation and newly illuminated Cast button with its Z shortcut in the same compact position.
- `05-ready.png` shows both magic buttons lit on the wide dock, with Rest, Look and Map still in their original positions.
- `06-cast.png` shows Healing requires five power with three available, a 60% failure chance and visible Pin to bar and Close controls.

### floor_shortcuts

- `01-pick-and-pin.png` shows the ration preview overlapping the edge of highlighted F4 while the quick slot instructions remain legible.
- `02-ready-to-eat.png` shows two rations pinned to F4 with the Eat action highlighted and the remaining floor items clearly separated.
- `03-pick-and-equip.png` shows the dagger hovering over Main hand and a readable footer explaining that pickup and equipping take separate actions.
- `04-wielded.png` shows the dagger marked Main hand in both equipment and pack, with only three arrows left on the floor.
- `05-hero-decides-slot.png` shows an arrow preview over the portrait, with Quiver named as the destination in the unobstructed footer.
- `06-quivered.png` shows three arrows in the selected quiver, an empty floor and separate controls for firing one or several.
- `07-guarded-dagger.png` shows the sole floor dagger dragged toward Main hand while the ration remains pinned to F3.
- `08-stopped-after-pickup.png` shows Nyx still unarmed beside a sleeping creature, with a clear message explaining why equipping stopped after pickup.

### follow_passage

- `01-at-door.png` shows a three-step walk preview through the doorway, with blue footprints framed beside a readable distance tooltip.
- `02-passage-actions.png` shows Walk to passage selected above Look closely and Close, leaving Lark and the corridor marker visible.
- `03-choice.png` shows Lark on the threshold with blue footprints ahead and an eastward Run straight button above the dock.
- `04-stop.png` shows Lark beyond the bend beside an open arch, with the entire teal staircase visible in the next room.

### food_pickup

- `01-dagger.png` shows distinct dagger and staircase badges beneath Lyra, a ration across the room and Pick up beside My tile.
- `02-ration.png` shows a ration badge at Lyra’s feet and Eat from the floor left of the unchanged Pick up button.
- `03-eat-choice.png` shows the food warning below the outlined tile, with Cancel focused on the left and both choices fully readable.
- `04-picked-up.png` shows the ration recorded as item h in the feed, with the floor badge and both food actions gone.

### fountain_choice

- `01-risk.png` shows the warning “May summon monsters.” in gold above separate Drink and No choices, with No marked Default.
- `02-declined.png` shows the prompt closed on turn one with “Never mind.” in the log and Drink from fountain still accessible.
- `03-native-choice.png` shows a red healing potion beside the letter g in the drink prompt, with Cancel clearly outlined below.
- `04-bottle.png` shows the selected healing potion beside a dagger, with Drink highlighted above the other actions in the details panel.
- `05-drank-potion.png` shows a green +1 HP above Liriel, 15/15 health on turn two and the fountain action still available.
- `06-threat.png` shows a red ring under the adjacent creature, a matching minimap diamond and an Attack suggestion beside My tile.
- `07-all-options.png` shows Drink from fountain and Dip into fountain in separate menu rows while the adjacent hostile remains visible.

### fresh_loot

- `01-from-here.png` shows the apple tile marked two with a tooltip listing only the apple and eleven arrows beside Rune.
- `02-on-arrival.png` shows five daggers as the third row under At your feet, above readable instructions for dragging the stack.
- `03-picked-up.png` shows five daggers pinned to F6 with a Wield action while the pickup button reports two remaining stacks.

### gamepad_play

- `01-pad-menu.png` shows Resume B outlined in teal above the menu grid, with Quit run clearly separated in red.
- `02-pad-inventory.png` shows Brunhild’s equipped spear highlighted beside the matching portrait, with browsing instructions and weapon actions fully visible.
- `03-pad-palette.png` shows Look here outlined in teal under Available here, with the category icons and Cancel B clearly visible.
- `04-pad-safe-stairs.png` shows Brunhild standing on the upward stairs beside her kitten, with A assigned to Search and no exit prompt.
- `05-stairs-menu.png` shows the tile menu beside Brunhild with Look here focused and the red exit warning near the bottom.
- `06-pad-confirm-leave.png` shows the warning that climbing ends the run, with Cancel B focused beside the red exit choice.
- `07-pad-keyboard.png` shows the engraving keyboard focused on q, with Elbereth above and separate Cancel B and OK Start buttons below.
- `08-engrave-add-default.png` shows Yes highlighted and explicitly marked Default beneath the engraving question, alongside readable No and Cancel choices.

### gray_stones

- `01-gray-stones-in-pack.png` shows four identical gray stone icons labeled f through i, with matching art enlarged in the details panel.
- `02-gray-stone-under-hero.png` shows the stone badge at Brunhild’s feet clear of the stair arrow, with matching artwork on Pick up.
- `03-gray-stone-on-floor.png` shows the warmly lit stone on the stair tile immediately left of Brunhild, with the upward arrow still visible.

### guide_controls

- `01-trigger.png` shows Guide RT+X clearly above the dock while the Inventory button has no competing X badge.
- `02-pack.png` shows six illustrated Pack tips in two columns, with teal focus around Pack and Close B below.
- `03-controller.png` shows three aligned controller columns and separate RT+A search and RT+Y route shortcuts beneath the divider.
- `04-map.png` shows nine labeled map examples with distinct stair arrows, blue footprints and clearly differentiated creature rings.
- `05-survival.png` shows eight readable Survival tips with crisp icons and enough room for the wrapped cockatrice warning.
- `06-keyboard.png` shows Everyday controls grouped under Explore, Interact and Menus, with Close Esc in the lower corner.
- `07-classic-keys.png` shows the full Items and magic reference, including separate lowercase zap and uppercase cast keys.
- `08-list-keys.png` shows the Lists and other keys tab separating search and selection controls from classic movement letters.
- `09-mouse-pack.png` shows mouse instructions for dragging equipment, aiming and swapping pack letters beside their corresponding icons.

### guide_photos

- `01-wall.png` shows three gold search marks beside Lark, a legible Hidden doors hint and a clearly labeled ten-turn retry.
- `02-discovery.png` shows a closed wooden door replacing the center search mark, with Open door pointing right and the discovery message below.
- `03-doorway.png` shows the open arch east of Lark, with the newly visible teal descent distinct from the gold stairs behind her.
- `04-crossing.png` shows Lark beyond the arch in the torchlit room, with the previous room fading into shadow on the left.
- `05-stairs.png` shows the teal downward arrow one square east of Lark on both the board and minimap at turn twelve.
- `crossing.png` shows the complete open arch left of Lark in a tight crop that keeps her helmet and boots visible.
- `discovery.png` shows the full wooden door beside Lark, with its dark horizontal brace and ring clearly visible.
- `doorway.png` shows Lark standing left of the open stone arch, with a bright path through its dark interior.
- `stairs.png` shows the teal descent badge entirely inside the crop, with the stair treads and Lark still distinguishable.
- `wall.png` shows one diagonal gold search stroke isolated beside Lark, with neighboring strokes excluded from the crop.

### hero_gear

- `01-barbarian-weapons.png` shows the checked Orc Barbarian with an axe and a readable gold “or” separating both possible starting weapons.
- `02-wizard.png` shows the human Wizard’s purple spell effects inside the center panel, with Quarterstaff and Magic marker clearly labeled below.
- `03-gnome-crossbow.png` shows a checked Ranger and a green Gnome portrait above distinct Crossbow and Dagger icons with room for both labels.

### hero_lineup

- `01-heroes-01.png` shows human barbarians bracing swords and orcs bracing axes, with both groups spreading their empty hands after unwielding.
- `02-heroes-10.png` shows priests holding maces and round shields clear of their faces, with both items gone in each Empty pose.
- `03-heroes-19.png` shows distinct broad elven and narrow human daggers, with each ranger’s extended fist visible after unwielding.
- `04-heroes-28.png` shows hooked orcish daggers, short swords and coiled bullwhips aligned with outstretched hands and absent from adjacent Empty poses.
- `05-heroes-37.png` shows coiled whips beside dwarf and gnome archeologists, with readable Bullwhip and Empty captions beneath each comparison.
- `06-heroes-46.png` shows bright scalpels in all four healers’ hands and pink slime molds held by both tourists, all clearing when unwielded.

### hero_stances

- `01-human-armed.png` shows Lark holding a spear and round shield above the kitten, with the stair arrow clear of the spearhead.
- `02-human-guard.png` shows Lark retaining the shield after stowing the spear, matching the visible Shield only label beside her portrait.
- `03-human-free.png` shows Lark with empty hands and a separate amber notice explaining that armor class rising to ten weakens protection.
- `04-human-left.png` shows Lark facing left with the dagger aligned to her grip and the exposed upward stairs immediately behind her.
- `05-human-dagger.png` shows the dagger on the right again, clear of the stair badge after the temporary armor notice disappears.
- `06-human-restored.png` shows the shield back alongside the dagger and a green notice marking the improvement from ten to six.
- `07-dwarf-armed.png` shows Rowan carrying a broad shield and spear, with the full Dwarvish spear label fitting beside her portrait.
- `08-dwarf-guard.png` shows Rowan’s empty fist above the stair marker and the round shield matching the Shield only status.
- `09-dwarf-free.png` shows Rowan without either item, with the amber Weaker notice below her portrait and the kitten clearly visible above her.
- `10-dwarf-left.png` shows Rowan facing left beside the illuminated stairs, her raised dagger matching the icon in the Throw slot.
- `11-dwarf-dagger.png` shows Rowan back on the stairs with the blade angled right and the gold arrow visible below its handle.
- `12-dwarf-restored.png` shows Rowan holding both shield and dagger again, with the green Improved notice matching armor class six.

### hidden_equivalence

Event comparison of two identical-looking rooms with different hidden doors. The four choices agreed.

### hidden_exit

- `01-walk-to-wall.png` shows teal dots stopping one square before the eastern wall, leaving the six-step tooltip clear of the endpoint.
- `02-picture-hint.png` shows distinct before and after illustrations above the room, leaving the hero card and minimap unobstructed.
- `03-search-area.png` shows eight outlined neighbors around Lark and a separate one-turn search tooltip beside the eastern wall.
- `04-door-found.png` shows the new wooden door on both maps, with discovery text above the dock and no lingering hint.
- `05-extra-search.png` shows two ×2 marks flanking the door while the feed preserves the discovery above the extra search turn.
- `06-stairs-revealed.png` shows a three-step path through the arch to turquoise stairs, with the tooltip clear of the down arrow.
- `07-go-down.png` shows the down arrow beside Lark’s feet and a separate Go down the stairs button at Depth 1.
- `08-next-floor.png` shows the Depth 2 banner above a fresh room with distinct key, coin pile and blue footprints.

### hint_preferences

- `01-muted-action.png` shows Echo on the stairs with Walk to wall highlighted above the dock and no picture covering the room.
- `02-first-hint.png` shows the illustrated Hidden doors hint between the hero panel and minimap, with readable instructions and a separate dismiss button.
- `03-muted.png` shows First-time picture hints set to Off beside Show again, clearly separated from the locked-door suggestions below.

### history_search

- `01-latest.png` shows the scrollbar at the bottom and four teal questions interleaved with white cancellation messages under Turn 1.
- `02-prologue.png` shows the italic Book of Tyr prologue wrapping inside the history pane with a clear gap before Turn 1.
- `03-found-phrase.png` shows both words of “most powerful” highlighted across a line break in the single matching prologue paragraph.
- `04-empty-questions.png` shows Questions selected with zero matches, a readable suggestion to clear the search and a dimmed Copy shown button.
- `05-question.png` shows four teal prompts after clearing the query, including both direction questions and the drop and wield selectors.

### hud_pickup

- `01-at-your-feet.png` shows four illustrated rows between the minimap and controls, matching the gold four beside Lotte’s boot.
- `02-pick-and-pin.png` shows the eleven-arrow drag preview above the dock, with F6 outlined in gold among teal targets.
- `03-pinned.png` shows eleven arrows labeled Ready in F6 and a three-stack badge clear of the adjacent stair arrow.
- `04-readied.png` shows Fire beneath the arrow icon in F6, with all eleven arrows confirmed in the quiver.
- `05-pick-into-pack.png` shows five daggers in the drag preview above Inventory while the floor list still displays three stacks.
- `06-single-stack.png` shows an apple marker at Lotte’s boot, a matching drag preview and a gold border around F7.
- `07-apple-ready.png` shows Eat beneath the F7 apple, an unobstructed hero and separate blue footprints at both passage ends.

### hud_sizes

- `01-width-1067.png` shows Wilhelmina’s full name and detailed stats beside the door prompt, leaving the wizard and kitten unobstructed.
- `02-width-1201.png` shows the welcome message wrapping above the dock while the door question stays clear of the minimap.
- `03-width-1391.png` shows the full dungeon name above the minimap and separate Look and Map buttons beside Cast.
- `04-width-1600.png` shows distinct Cast and Spells icons with the door prompt well above the gold directional markers.
- `05-compact-status.png` shows the canceled prompt gone, keyboard hints restored and the staircase description fully readable beneath Wilhelmina’s attributes.
- `06-resized-pack.png` shows three inventory columns beside the selected quarterstaff’s actions, with a scrollbar marking the partially visible fourth row.

### identify_pick

- `01-unknown-effect.png` shows the milky potion marked Effect unknown, with Show identify scroll highlighted and Drink left neutral.
- `02-found-scroll.png` shows two uncursed scrolls of identify selected, with Read highlighted above the separate Drop quantity controls.
- `03-identify-picked.png` shows the emerald potion outlined in teal among six choices, with legible category headings and distinct Cancel and Identify buttons.
- `04-identified.png` shows the unobstructed dungeon and a gold message identifying item h as an uncursed potion of sleeping.

### inventory_equipment

- `01-inventory.png` shows the spear selected among four stacks, with letter d reserved for Drop and absent from the food rations.
- `02-dagger-selected.png` shows the blessed dagger outlined in teal, with Alternate highlighted and Swap to this weapon clearly marked for Enter.
- `03-equipment.png` shows the dagger in Main hand and the spear under Wield instead, with its description wrapping inside the row.
- `04-shield-slot.png` shows the worn shield beside Brunhild and matching blessed +3 details above separate Take off and Inspect item buttons.
- `05-after-takeoff.png` shows the empty Shield slot still selected, the shield available again and armor worsening from 6 to 10.
- `06-alternate-slot.png` shows the empty Alternate slot offering a spear and a dagger, with the equipped dagger clearly identified in its row.
- `07-alternate-set.png` shows the spear in Alternate while the dagger stays in Main hand, with Use both weapons available.
- `08-spear-selected.png` shows the selected spear marked as the alternate weapon, with the slash shortcut visible beside Read lore.
- `09-lookup.png` shows the complete spear passage and Mark Twain attribution comfortably above the focused Back to inventory button.
- `10-back-to-spear.png` shows the spear still selected after returning from lore, with its +1 enchantment and swap action visible.

### inventory_places

- `01-inventory-places.png` shows eleven gold equipment labels across thirteen stacks, with distinct red curse and blue blessing badges on the remaining two.
- `02-chain-mail-detail.png` shows the chain mail identified as worn body armor, with the two-line cloak warning fully visible above Take off.
- `03-lamp-actions.png` shows the wielded oil lamp with Light highlighted and Rub clearly separated from Put away and Drop.
- `04-after-rub.png` shows Brunhild holding the lamp beside the stair marker, with “Nothing happens.” legible above the toolbar.

### invisibility

- `01-invisible.png` shows Ghost’s dimmed portrait and a cyan silhouette on the stairs, leaving the steps visible through the hero.
- `02-visible-again.png` shows the restored portrait and solid hero sprite on turn 442, matching the feed’s message that invisibility ended.

### item_appearances

- `01-gems-in-pack.png` shows identical green gems in slots f and g alongside distinct red, blue and yellow facets and a dull gray stone.

### item_picks

- `01-look-which-item.png` shows the equipped spear highlighted under Weapons, with its letter and full description beneath the lookup grid.
- `02-eat-which-item.png` shows the eating question above all four pack items, with the ration under Comestibles and Cancel clearly focused.
- `03-wield-which-item.png` shows two weapon tiles and a separate Your bare hands button displaying the minus shortcut beside Cancel.

### known_shaft

- `01-step-choice.png` shows the selected trap door east of Lyra, with Look closely highlighted above the red step option.
- `02-native.png` shows a single fall warning below the exposed hazards, with Cancel marked as the default on the left.
- `03-my-tile.png` shows Lyra outlined between the hazards while her menu identifies the hole and offers Jump down the hole.
- `04-risk.png` shows the gold outline around Lyra above the jump confirmation, with the health warning and both buttons fully readable.
- `05-landing.png` shows the entire depth 2 room, including both western exits and gold, with five HP lost in the feed.
- `06-step-choice.png` shows three orange warning triangles distinct from the stair arrow, with the trap door menu beside its outlined square.
- `07-fallback.png` shows the trap door outlined in gold above a single step confirmation with Cancel focused on the left.
- `08-my-tile.png` shows the turn counter still at one and the red jump option fully visible under Pack and equipment.
- `09-risk.png` shows a centered warning below the highlighted hero with the jump action separated from the teal Cancel button.
- `10-landing.png` shows Lyra under the northeast lamp with 9/14 health, matching the five HP loss reported above the dock.

### large_documents

- `01-attributes.png` shows Tala’s purple wizard portrait and all six stat bars, with further Status text below the scroll boundary.
- `02-discoveries.png` shows distinct starburst, spiral, missile and crescent artwork beside four fully readable spellbook names in the two columns.
- `03-skills.png` shows gold Basic diamonds for Attack and Enchantment spells, with separate scrollbars for weapon and spellcasting skills.
- `04-conduct.png` shows ten readable conduct descriptions across two columns, including the wrapped weapon condition and the final wishes entry.
- `05-overview.png` shows level 1 highlighted in the centered overview with ample space between the branch name and Close.
- `06-options.png` shows clearly differentiated autodig and autoopen switches with Show descriptions and Done fully visible beneath the scrolling settings.
- `07-name.png` shows six illustrated naming choices with gold shortcuts, including separate cards for a particular object and its type.
- `08-look.png` shows distinct lowercase and uppercase monster shortcuts, with another row partially visible above the fixed Cancel button.
- `09-guides.png` shows twelve legible help choices in four columns, with the options command wrapping neatly above shortcut i.
- `10-last-guide.png` shows the final Support information card fully outlined in teal after scrolling, with its crystal ball and shortcut visible.

### large_interface

- `01-introduction.png` shows Tala’s opening objective beside the illuminated amulet, with Enter the dungeon clearly focused beneath the artwork.
- `02-playing.png` shows Tala and the cat clear of both upper panels, with Write, Zap and Cast visible on the dock.
- `03-inventory.png` shows the selected quarterstaff marked for both hands, with the scrolling pack confined above the floor panel.
- `04-help.png` shows complete stairs and wall search illustrations above a partial third lesson inside the scrollable guide.
- `05-history.png` shows the full Thoth prologue and Tala’s opening messages above the entry count and three footer buttons.
- `06-palette.png` shows the focused search field above Look here and a red warning that leaving the dungeon ends the run.
- `07-settings.png` shows all four autopickup choices in one row, with ample separation between the movement controls and focused Close button.
- `08-game_menu.png` shows Resume highlighted above the pause menu, with seed 1001 and clearly differentiated save and quit choices.
- `09-transfers.png` shows an empty floor beside six full pack rows, with the next row contained inside the scrolling list.
- `10-spells.png` shows separate Force bolt and Confuse monster cards with distinct Aim and Cast labels, costs and pin buttons.

### last_room

- `01-ordinary-door.png` shows Vale beside the highlighted wooden door with Open door readable both beside the tile and above the dock.
- `02-ordinary-door.png` shows the second closed door against a lit corridor while the first open arch and upstairs remain visible behind Vale.
- `03-out-of-options.png` shows three highlighted eastern wall tiles beside Vale, with the illustrated search hint clear of both corner panels.
- `04-the-way-down.png` shows an open third arch revealing teal downstairs, while gold upstairs remain distinct on the map and minimap.

### life_saving

- `01-before-the-lava.png` shows glowing lava directly east of the hero and a readable log entry confirming the amulet of life saving is worn.

### locked_door

- `01-locked-door-actions.png` shows the closed wooden door east of Brunhild and separate lock pick and boot icons above the dock.
- `02-known-lock.png` shows the numbered menu beside the outlined door, with Unlock focused above Kick it open and Look closely.
- `03-palette-lock-actions.png` shows Unlock with lock pick above Kick it open under Available here, with controller instructions below.
- `04-pad-kick-in-palette.png` shows a teal outline around Kick it open, with A to choose and B to cancel clearly visible.
- `05-unlock-question.png` shows the unlock prompt below the door, with separate Yes and No choices and Cancel marked as default.
- `06-hero-card-ground.png` shows the expanded hero card identifying the staircase out of the dungeon and the newly available Open door action.
- `07-pick-dropped.png` shows the dropped pick beside the stair arrow, with Kick it open and Pick up available above the dock.
- `08-pick-returned.png` shows the recovered pick in the message log and its icon restored beside Unlock with lock pick.

### look_and_minimap

- `01-hover-pet.png` shows the framed white kitten above a readable card identifying its size, temperament and Swap places action.
- `02-look-target.png` shows gold brackets around Brunhild and a centered Look prompt with clear Select and Cancel controls.
- `03-look-result.png` shows the Tame kitten label beneath the pet, leaving Brunhild and the upward stair marker unobstructed.
- `04-pet-context-menu.png` shows five numbered pet actions beside the kitten, with Swap places focused and Kick it distinguished in red.
- `05-preview-travel.png` shows matching teal routes west on both maps, with a four-step caption and a ring around the destination.
- `06-after-minimap-travel.png` shows Brunhild at the destination with both routes cleared and the kitten beside the exposed stairs.

### loot_redirect

- `01-loot-redirected.png` shows distinct icons and readable labels for XOR OTA and the uncursed scroll of identify in the large box.
- `02-scroll-taken.png` shows XOR OTA under pack letter f while the gold outline surrounds the identification scroll remaining in the box.
- `03-carried-sack.png` shows a ration and scroll inside the bag, with only a dagger and three apples available to put inside.
- `04-carried-sack-after.png` shows the dagger alone in the bag and three neatly aligned pack rows for apples, scroll and ration.

### map_gestures

- `01-survey.png` shows the room shifted left beneath a clear Center hero control, with the newt still asleep on turn one.
- `02-zoom.png` shows an enlarged room with distinct gold, sleeping newt and stair icons beneath the highlighted zoom control.
- `03-overview.png` shows the entire visible corridor and room between panels, retaining the sleep marker and the eastward Attack prompt.
- `04-hero-menu.png` shows Rin’s menu clear of the newt and minimap, with the warning about leaving the dungeon fully visible.

### melee_click

- `01-stick-attack.png` shows a sleeping kobold west of Aster and a left arrow fitting between Attack and the Left stick badge.
- `02-attack-command.png` shows Attack unarmed with a left arrow under Available here, clearly separated from the Items section in Commands.
- `03-attack-action.png` shows Attack unarmed focused beside the sleeping kobold, leaving its gold selection frame and Aster fully visible.
- `04-blow-1.png` shows a gold Hit above the flashing kobold. The sleep marker has cleared and the feed reports its awakening.
- `05-blow-2.png` shows white Miss over the kobold and red −1 HP over Aster on separate lines, with health at 15/16.
- `06-blow-3.png` shows a gold Hit and green +1 HP above their respective sprites, with Aster back at full health.
- `07-afterwards.png` shows the awake kobold beside Aster after both floating labels clear, with the latest hit still visible in the feed.

### melee_quiver

- `01-friendly-lane.png` shows the peaceful western newt outlined in gold and Cancel focused. The confirmation partially covers the dimmed welcome message.
- `02-dagger-ready.png` shows a red frame around the sleeping southern newt beside a clear Attack with dagger tooltip and twelve readied arrows.
- `03-attack-options.png` shows Attack with dagger highlighted above both firing choices, with the one-turn bow cost visible beneath the newt’s status.
- `04-swap-to-dagger.png` shows Ash holding the bow and a separate one-turn Swap to dagger option above Bash with bow.
- `05-after-swap.png` shows the dagger in Ash’s hand on turn five, with the adjacent newt still asleep and twelve arrows available.
- `06-dagger-strike.png` shows Miss below the southern newt, matching the feed, with distinct south and east Attack buttons above the dock.

### mixed_controls

- `01-repeat-23.png` shows Repeat 23 above keyboard shortcuts for Search, Wait and Cancel, with no competing key labels on the dock.
- `02-devices-switched.png` shows Repeat 2 with the controller’s Cancel B hint and a readable warning to finish the current prompt.
- `03-commands-key.png` shows the focused command search field above seven illustrated categories and a red warning that leaving ends the run.
- `04-keep-direction.png` shows the Open prompt with stick and directional pad guidance, plus distinct Here A and Cancel B buttons.
- `05-number-pad-12.png` shows Repeat 12 centered between Num’s status card and minimap, with room for all three keyboard choices.
- `06-pad-step.png` shows Num one square left of the stairs on turn two, with dock shortcuts restored and the count banner gone.

### movement_menu

- `01-choose.png` shows all six illustrated choices within the movement menu, with Walk focused and Aya’s turn count unobstructed.
- `02-too-far.png` shows a distant outlined square beside the warning that Fight needs a neighboring square, while Fight stays highlighted.
- `03-guard-kitten.png` shows the kitten highlighted west of Aya beneath a confirmation dialog with Cancel focused and Attack in red.
- `04-guard-peaceful.png` shows a confirmation below the highlighted peaceful lichen, keeping Aya and the target visible while covering part of the dimmed dock.
- `05-hostile.png` shows a tooltip identifying the hostile goblin and dagger attack beside its red ring, clear of the selected tile.
- `06-back-to-walk.png` shows Hit above the goblin and matching combat feedback in the log, with Walk restored on turn two.
- `07-look.png` shows gold brackets around Aya under a Look banner with Select and Cancel shortcuts absent from the dock.
- `08-travel.png` shows the Travel prompt between status and minimap, with the cursor around Aya and all three neighboring creatures visible.

### music

- `01-oracle.png` shows the depth 6 arrival above four blue fountains surrounding the Oracle, with the nearby Chat action clearly visible.
- `02-mines-calm.png` shows the Gnomish Mines depth 10 banner above a quiet patch of floor with a white gem and matching pickup icon.
- `03-sokoban.png` shows Sokoban depth 3 with two adjacent boulders, separate directional push controls and a row of marked pits below.
- `04-medusa.png` shows the depth 24 arrival banner above Medusa on the downstairs tile, with separate Attack and Open door controls.
- `05-now-playing.png` shows the Audio tab listing dungeon-calm-t4-s32506 alongside Reject this take, with music at 60% and master volume at 70%.
- `06-rejected.png` shows dungeon-calm-t3-s31497 in gold under Now playing and dungeon-calm-t4-s32506 on a separate Last rejected line.
- `07-tense.png` shows two soldier ants flanking Music beneath a red warning that matches the health bar at 3 of 40.
- `08-tombstone.png` shows the soldier ant death after two turns, with a grayscale Valkyrie portrait and the complete Last moments log.

### native_pickup

- `01-pickup-list.png` shows three illustrated rows with empty checkboxes, controller quantity hints and a dimmed Pick up button.
- `02-two-arrows.png` shows the checked three-arrow stack set to two, matching the item total beside the enabled pickup controls.
- `03-another-stack.png` shows both food rations checked beneath the remaining arrow and dagger, with mouse instructions above the list.
- `04-picked-up.png` shows the dagger pickup message and two remaining stacks, with separate count and stair badges beside Liriel.

### natural_exit

- `01-depth-three.png` shows Indy beside a potion and coins in a torchlit room, with the depth three arrival and health loss clearly logged.
- `02-natural-hint.png` shows five outlined corner walls beside Indy and an illustrated Hidden doors hint clear of both corner panels.
- `03-working-around.png` shows five legible ×10 marks around the southwest corner and a gold Next wall button following the unsuccessful search.
- `04-outcome.png` shows a wooden door directly above Indy, a matching minimap marker and an upward Open door action replacing search suggestions.

### options_page

- `01-options.png` shows autopickup enabled beside its separate exceptions control, with other behavior switches aligned in two columns.
- `02-options-described.png` shows autopickup disabled and distinct explanations beneath the toggle and exceptions labels, with Hide descriptions visible below.

### oracle

- `01-oracle.png` shows the Oracle’s introduction above four unclipped lines of cockatrice advice on parchment, with Continue clearly highlighted below.

### overview_branches

- `01-overview-branches.png` shows separate Dungeons of Doom and Gnomish Mines columns, with You are here highlighted in gold at Mines depth ten.

### pack_amounts

- `01-choose-four.png` shows twelve quivered arrows, a quantity of four and a matching Drop 4 button above the fully visible naming controls.
- `02-drag-four.png` shows the dragged arrow inside the teal floor panel, with Drop 4 matching the header’s four of twelve.
- `03-eight-left.png` shows eight arrows on the quiver card and F3 shortcut, with four separately counted in the floor strip.
- `04-one-ready.png` shows one arrow remaining on F3 after dropping seven, with distinct arrow and staircase markers at Ari’s feet.

### pack_positions

- `01-before.png` shows six stacks with arrows second, dagger third and two food rations fourth across the top row.
- `02-empty-quiver.png` shows the Quiver empty message above the dock, with two rations still pinned beside the vacant Fire shortcut.
- `03-vacancy.png` shows a blank second slot between bow and dagger, with the rations still fourth and Choose ammo available.
- `04-skip-gap.png` shows teal focus on the dagger beyond the gap, matching the footer text and the highlighted Wield action.
- `05-in-hand.png` shows Lyra holding the dagger on turn four, with matching portrait panel text and both rations still available.

### pack_scrolling

- `01-top.png` shows the selected quarterstaff beside the cloak of magic resistance, whose full name fits neatly on two lines.
- `02-holding-at-bottom.png` shows the highlighted magic marker below two spellbooks, with the footer previewing a swap between letters a and m.
- `03-holding-at-top.png` shows the marker at the top under letter a, with the dragged quarterstaff still identified as letter m.
- `04-pointer-menu.png` shows all seven magic marker actions inside the popup, leaving the charge count and F7 quarterstaff shortcut visible.
- `05-filter.png` shows one cloak matching the search, with the worn slot highlighted and Take off prominent in the details.
- `06-no-results.png` shows zero results for cloakx, a clear search icon and a wide Show all items button beside the empty grid.

### pack_workflow

- `01-one-workspace.png` shows Kit’s empty equipment slots, five free shortcuts and three distinct floor stacks below the selected scroll of identify.
- `02-floor-to-pack.png` shows the dagger over a teal pack area while the scroll filter remains active and the footer explains pickup.
- `03-pin-dagger.png` shows the dragged dagger above F6, with a clear search field and only rations and arrows left on the floor.
- `04-equip-in-hand.png` shows the dagger above the highlighted Main hand slot, with matching equip instructions and Wield already pinned to F3.
- `05-equipped.png` shows the dagger marked Main hand in both gear and pack, with Put away available and F3 reading Throw.
- `06-hand-to-pack.png` shows the dagger over the highlighted pack, with the takeoff hint beneath the still visible Throw shortcut.
- `07-hud-ready.png` shows Kit unarmed on turn four, with Wield on F3 and separate pile and stair badges beside the sprite.
- `08-hud-verb-changed.png` shows Kit holding the dagger on turn five, with F3 now offering Throw and the log confirming the weapon.
- `09-reorder-on-hud.png` shows the dagger being dragged from F3 toward highlighted F6, with a readable cancellation hint above the dock.
- `10-aim.png` shows a teal arrow pointing two squares east, with the aiming tooltip clear of the target and cancellation controls visible.
- `11-drop-on-floor.png` shows the dragged dagger touching the arrow stack count in the highlighted floor strip, with the Arrows label still readable.
- `12-back-on-floor.png` shows the dagger first among three floor stacks, an empty Main hand slot and all five shortcuts cleared.

### pad_actions

- `01-box-actions.png` shows separate chest and stair badges below Morwen, with A assigned to Locked chest and the key visible below.
- `02-use-key.png` shows “Unlock with skeleton key” highlighted beside Morwen, with the tile outline crossing the bottom edges of both badges.
- `03-confirm.png` shows the full unlock question above three choices, with Cancel highlighted as default and both controller prompts legible.
- `04-unlocked.png` shows a successful unlock message and the A badge beside Open container while the chest remains under Morwen.
- `05-contents.png` shows the dagger focused above the gunyoki, three distinct pack icons and an unobstructed X Take out hint.
- `06-taken.png` shows the gunyoki focused alone in the chest and the dagger clearly labeled as the fourth pack item.

### pad_alignment

- `01-monk.png` shows the checked Monk in orange robes, teal focus around Female and gold selection on Neutral.
- `02-alignment.png` shows teal focus on Chaotic while Neutral retains its gold fill and the Monk portrait stays visible.
- `03-arrival.png` shows Anwen’s Monk sprite beside her name and a clear A prompt on Enter the dungeon below the amulet.

### pad_door

- `01-two-choices.png` shows Rowan beside a closed wooden door, with separate controller shortcuts for unlocking or kicking and walking toward the passage.
- `02-pick-or-kick.png` shows the lock pick option focused above Kick it open, with the outlined door fully visible beside the menu.
- `03-kick-ready.png` shows the dropped lock pick beside the stair badge and separate A and L3 prompts for kicking and pickup.
- `04-choose-kick.png` shows the highlighted kick choice beside the closed door, with Look closely and Close still available below.
- `05-result.png` shows the closed door on turn three, a gold Still locked notice below the impact message and a visible retry action.

### pad_first_run

- `01-guide-return.png` shows teal focus back on Field guide, clearly separated from the Settings and Quit links beneath Quick start.
- `02-hero-chooser.png` shows the checked Valkyrie with controller focus, a full portrait, spear and shield previews, and visible Back and Start prompts.
- `03-role-focus.png` shows the teal outline on Samurai while the gold check and central portrait still identify Valkyrie.
- `04-samurai.png` shows Samurai checked and focused, with a matching armored portrait, Lawful alignment and readable Katana and Yumi labels.
- `05-introduction.png` shows Astrid’s introduction beside the glowing amulet, with Enter the dungeon focused and its A prompt fully visible.
- `06-overview.png` shows Astrid highlighted on the upstairs tile, with a readable action tooltip and B to center the hero above the minimap.
- `07-history-focus.png` shows a teal outline around Message history in the pause menu, separate from the seed and save controls.
- `08-history.png` shows the complete Odin prologue and turn one messages below the filters, with Close B outlined in teal.

### pad_fountain

- `01-fountain.png` shows Astrid covering much of the fountain sprite, with L3 clearly labeled Fountain options and A assigned to Search.
- `02-options.png` shows Drink from fountain highlighted beside Astrid’s outlined tile, with distinct options to dip an item or close the menu.
- `03-travel.png` shows a destination one square east on both maps, with clear D-pad browsing instructions and separate travel and cancel buttons.

### pad_gear

- `01-shield.png` shows the worn blessed shield outlined in teal, with its enchantment and controller prompts clearly separated.
- `02-take-off.png` shows teal focus on Take off while the footer repeats the action beside the Back prompt.
- `03-replace.png` shows the empty shield slot and an amber warning that armor worsened from 6 to 10 beside the replacement choice.
- `04-equipped.png` shows focus back on the equipped shield, with green text confirming armor improved from 10 to 6.

### pad_lore

- `01-amulet.png` shows the oval amulet selected in gold beside a distinct hexagonal pendant, with teal focus on Put on.
- `02-lore.png` shows teal focus on Read lore and a matching A button hint beneath the five empty quick slots.
- `03-reader.png` shows the complete oval amulet excerpt and Edith Nesbit attribution above an unobstructed Back to inventory button.
- `04-return.png` shows Read lore focused again for the same oval amulet, whose details still say Effect unknown.
- `05-risk.png` shows a clear choking and curse warning with Cancel highlighted and the underlying inventory shortcut hidden.

### pad_magic

- `01-cast-key.png` shows RT+RB above the Cast icon, with the entire dock fitting below the wizard and kitten.
- `02-effect.png` shows teal focus on Force bolt beside Protection, with effects, five power costs and zero failure rates visible.
- `03-spellbook.png` shows Spellbook reordering instructions above both cards and teal focus on Close B beside Sort.
- `04-point.png` shows the aiming compass around Liriel with Force bolt’s cost and distinct ceiling, self, floor and cancel buttons.

### pad_map

- `01-browse.png` shows a gold wall cursor and a readable one-turn search preview beside Brunhild and her white kitten.
- `02-walk-here.png` shows a dotted teal route ending three squares west of Brunhild, with the walking prompt clear of the destination.
- `03-arrival.png` shows Brunhild beside the kitten on turn four, with the stairs visible to their right and the normal dock restored.
- `04-swap-back.png` shows the spear icon highlighted in Quick items with Swap to spear visible while the hero card lists the dagger.
- `05-inspect-weapon.png` shows the selected spear labeled Alternate weapon and the dagger identified as both Main hand and In hand.

### pad_pickup

- `01-floor-options.png` shows the three-stack badge and stair arrow at opposite feet, with A on pickup and L3 on food.
- `02-food-focus.png` shows teal focus on Eat from the floor, above the red exit warning and clear of Liriel.
- `03-two-arrows.png` shows two of three arrows selected, with matching Pick up 2 labels and readable bumper controls.
- `04-one-left.png` shows focus on the single remaining floor arrow and two matching arrows below the scroll in the pack.

### pad_ranger

- `01-enabled.png` shows the checked human Ranger with Female selected in gold and Male outlined in teal for controller focus.
- `02-elf.png` shows the Elf selection with Chaotic highlighted, a pointed ear visible beneath the hat and both Elven gear labels intact.
- `03-gno.png` shows the Gnome button outlined in teal and the shorter Ranger portrait above the crossbow and dagger preview.
- `04-neutral.png` shows the teal outline around Neutral between dimmed alternatives, with Ranger still checked and the Start hint fully visible.

### pad_search

- `01-sealed.png` shows the illustrated hint fitting between enlarged panels and a two-step route aligned with the RT+Y walking action.
- `02-walk.png` shows teal focus around Walk to wall above Look here, with Cancel B fully inside the dialog.
- `03-beside-wall.png` shows Aster beneath three outlined blocks with separate RT+Y and RT+A badges for moving and searching.
- `04-confirm-search.png` shows Search 10 turns focused above Next wall, clearly separated from the ordinary Search around command.
- `05-marked.png` shows three ×10 marks above Aster and a three-step dotted route toward the next section of wall.
- `06-effort.png` shows the Wall · Searched 10 turns callout fitting between the picture hint and the marked masonry.
- `07-door.png` shows a wooden door northeast of Aster, matching the Open door arrow beside the Left stick badge.
- `08-route-ended.png` shows No route here beneath the discovery message while the map remains visible on turn 44.

### pad_shortcuts

- `01-fire.png` shows Fire focused on the arrow icon, with twelve arrows listed and a clear warning that firing may use several.
- `02-wand.png` shows the digging wand highlighted under Zap, with the A Aim instruction and charge cost clearly separated.
- `03-inspect.png` shows the digging wand selected in the pack, with three charges and every action visible above the panel edge.
- `04-action.png` shows teal focus on Zap while the digging wand retains a gold border and the footer offers B Back.
- `05-repinned.png` shows Unpin focused above Zap, matching the footer hint and the restored digging wand in the second quick slot.
- `06-empty.png` shows the empty third slot outlined in teal, with Assign available and Inspect visibly disabled.
- `07-assign.png` shows the wand of light selected and previewed dimly in slot three, with separate pin and cancel instructions.
- `08-pinned.png` shows the bright wand of light in slot three, with a confirmation below and all three charges intact.
- `09-aim.png` shows the firing prompt above the unobstructed hero, with distinct Ceiling LB, Floor RB and Cancel B buttons.
- `10-fired.png` shows an arrow near the eastern wall, eleven remaining in the dock and Ari still on the staircase.

### pad_small_pack

- `01-floor-control.png` shows teal focus on Pick up & drop below the pack while the bow remains selected in gold.
- `02-back-in-pack.png` shows focus on the second stack, with matching arrow artwork and counts in the pack, details and quick slot.

### paired_weapons

- `01-spare.png` shows Hiro holding only the curved katana, with the spare blade visible on the F3 Swap button.
- `02-use-both.png` shows the wakizashi selected under Alternate, with Use both weapons clearly separated from Swap to this weapon.
- `03-paired.png` shows the broad wakizashi and curved katana in separate hands, matching both icons beside Two weapons.
- `04-off-hand.png` shows the wakizashi labeled Off hand and the fully readable Use main weapon only button beneath Swap hands.
- `05-one-blade.png` shows the katana alone again on Hiro and his card, with the switch message clear above the dock.

### partial_pickup

- `01-floor-before.png` shows three suits of splint mail and a dagger on the floor, with Burdened clearly marked beside the pack.
- `02-lifting-question.png` shows the lifting question wrapped cleanly above three labeled choices, with Cancel highlighted as the default.
- `03-after-partial-pickup.png` shows two suits remaining on the floor and a readable amber summary matching the dagger and armor added to the pack.
- `04-stopped-pickup.png` shows both suits still on the floor, with the footer distinguishing the declined suit from the remaining one.

### passage_choices

- `01-two-ways.png` shows blue footprints at both corridor ends, with distinct arrow labels for running east and stepping west.
- `02-forward-1.png` shows Lyra one square farther west on turn two, with Turn back beside the unchanged westward step button.
- `03-forward-2.png` shows the westward footprints beside Lyra on turn three, while both direction buttons remain in place above the dock.
- `04-turn-around.png` shows a newly visible bend west of Lyra and a single eastward Turn back button beside My tile.
- `05-choose-direction.png` shows the outlined eastern destination beside a menu with Walk to passage focused and both running options fully readable.
- `06-return.png` shows Lyra facing the eastern footprints on turn ten, with the distant bend dimmed and the step arrow pointing right.

### passage_limit

- `01-ordinary.png` shows Vale just beyond the doorway on turn six, with blue footprints ahead and a southeast arrow beside “Walk to bend.”
- `02-bend-route.png` shows a two-step teal route ending at boxed footprints, matching the minimap preview and the RT+Y shortcut.
- `03-bend-end.png` shows Vale at the bend on turn eight, with footprints near the next doorway and the previous route cleared.
- `04-number-pad.png` shows Vale at the corner on turn seven, with a downward arrow beside “Walk to bend” and footprints farther south.

### paused_exit

- `01-before.png` shows Vale inside the second room on turn 13, with two open archways behind her and no search prompt.
- `02-idle-help.png` shows the illustrated wall search tip and highlighted Walk to wall action while Vale remains on turn 13.
- `03-one-time.png` shows a clear space above the room after dismissal, with Walk to wall still available beside My tile.

### pet_dead_end

- `01-end.png` shows Lyra immediately right of the white kitten, matching the adjacent gold and green minimap markers.
- `02-search-or-swap.png` shows Swap places left of Search 10 turns, with the illustrated hidden door tip above the corridor.
- `03-back-to-room.png` shows Lyra and the kitten trading positions on both maps while Next wall replaces Swap places.
- `04-kitten-asleep.png` shows a sleep marker beside the kitten and Search 10 turns in its usual position without Swap places.
- `05-search-on-map.png` shows seven single search marks and a one-turn Stone tooltip distinct from the ten-turn button below.
- `06-counted-misses.png` shows seven ×11 counts and Step back highlighted left of Search again after the kitten wakes.

### pet_separated

- `01-last-floor.png` shows Lark alone on the up stairs, with the kitten’s last sighting clearly labeled Depth 1 beneath the log.
- `02-return.png` shows the kitten across the room at depth 1, with Wait for kitten restored and the separation notice gone.

### pet_sight

- `01-beside.png` shows a sleeping white dog directly left of Sigrun, with a green ring and distinct sleep symbol.
- `02-infravision.png` shows the dog visible in the dark corridor behind Sigrun with a green ring and no duplicate paw marker.

### pet_stairs

- `01-downstairs.png` shows Brunhild on the down stairs and a white kitten five squares east, both clear of the surrounding panels.
- `02-pad-wait.png` shows distinct L3 and A badges for waiting and descending, with both characters clearly visible above the dock.
- `03-wait-selected.png` shows Wait for kitten focused in the left menu, leaving the outlined stairs and distant companion fully visible.
- `04-pet-actions.png` shows the selected kitten beside a menu identifying it as tame and offering Name pet below Walk here.
- `05-name-kitten.png` shows Miso in the input field beside a kitten icon, with the matching pet outlined above the dialog.
- `06-miso.png` shows the hover label Miso (kitten) beside the sprite and Wait for Miso above the dock on turn two.
- `07-together.png` shows Miso immediately east of Brunhild, with the stair arrow visible and the pet wait action gone.
- `08-waiting-below.png` shows Miso one square north of Brunhild on depth 2, with the eastern door and both passage markers in frame.

### pickup_drag

- `01-floor.png` shows three distinct floor stacks opposite one scroll, with quantity controls aligned beside rations and arrows.
- `02-all-picked-up.png` shows four legible pack rows and a drop instruction in the empty floor pane, with pickup controls dimmed.

### polymorph

- `01-polymorphed.png` shows the fire elemental in both portrait and map, with Blind and Flying badges and a dim remembered room.
- `02-without-legs.png` shows the remembered floor menu offering Step here and Look closely, with Kick absent for the legless elemental.
- `03-character-sheet.png` shows the elemental portrait beside 38 hit points and transformation details, with the next status line partly visible at the scroll boundary.
- `04-own-form.png` shows the Valkyrie portrait and lit room restored, with No Longer Blind and a separate warning about weaker armor.
- `05-legs-restored.png` shows Kick restored as the third floor action, with the adjacent square outlined and Step here still highlighted.

### portrait_gallery

- `01-portraits-01.png` shows dwarf pickaxes and elf bows with clean edges on both backgrounds, leaving room for all nine captions.
- `02-portraits-10.png` shows the elf wizards’ purple spells and gnome healers’ small bottles against both backgrounds without visible matte residue.
- `03-portraits-19.png` shows the gnome wizards’ glowing books and human archeologists’ maps clearly separated from adjacent portraits and labels.
- `04-portraits-28.png` shows the knights’ sword tips and trailing monk robes fully inside their panels on stone and checkerboard.
- `05-portraits-37.png` shows the rogues’ dark cloaks, samurai helmets and tourists’ backpacks with distinct outlines and unobstructed labels.
- `06-portraits-46.png` shows the orc barbarians’ axes and rangers’ bows with intact silhouettes, including the narrow gaps around the bowstrings.
- `07-gear-medallions.png` shows all 54 faces inside separate gold circles, with room above the samurai crests and wizard hats.
- `08-hero-cards.png` shows six evenly spaced rows of busts with every face visible, including the hooded rogues against black.

### potion_stack

- `01-two-unknown.png` shows two yellow bottles selected with separate Cursed and Effect unknown badges, while Drink has no gold emphasis.
- `02-discovered.png` shows the gold Yellow potion → Healing notice directly below You feel better, leaving the action row clear.
- `03-one-known.png` shows a single red healing potion in slot h, with the curse penalty Heals less legible above Drink.

### prayer_choice

- `01-prayer.png` shows a single prayer question with the three-turn risk in amber, current health visible and No marked as default.
- `02-prayer-fallback.png` shows one fallback warning about attacks during prayer, with Cancel visibly focused and Pray clearly separated.

### prompt_search

- `01-choose-item.png` shows the drop question with six readable item rows, letter shortcuts, a scrollbar and a separate Cancel button.
- `02-no-match.png` shows the focused search for “typo” with a clear button and a visible Show all option below the field.
- `03-marker.png` shows a teal outline around the sole magic marker result, with its purple icon, letter m and remaining charges visible.
- `04-dropped.png` shows the dropped marker beside the stair arrow at Tala’s feet and a matching Pick up action above the dock.

### push_boulder

- `01-approach.png` shows a dotted teal route ending one square before the rock, matching the two steps listed in the tooltip.
- `02-beside.png` shows Aster beside the rock on turn three, with the tooltip below the eastward arrow and clear of its destination.
- `03-push-action.png` shows “Push boulder” highlighted above Kick and Look closely, with the menu beyond the arrow’s tip.
- `04-moving.png` shows a gold “Pushed” label centered above the moved boulder, leaving Aster’s silhouette and the rock unobstructed.
- `05-pushed.png` shows the tooltip above the boulder on turn six, leaving both the eastward arrow and newly visible downstairs clear.

### quick_aim

- `01-pet-protected.png` shows a red outline around the kitten and a readable warning explaining that releasing the dagger here cancels the throw.
- `02-off-axis.png` shows a red square two tiles east and one north of Aya, with instructions to aim straight or diagonally.
- `03-throw-east.png` shows a teal arrow toward the adjacent goblin and a clear instruction to release the dagger to throw east.
- `04-thrown.png` shows Aya unarmed on turn two, an empty F7 slot and a message confirming the dagger hit the goblin.

### quick_items

- `01-choose-quick-item.png` shows the selected oil lamp previewed in F7, with Pin Light to F7 and Cancel selection clearly separated.
- `02-lamp-pinned.png` shows the unlit lamp in F7, the pin confirmation below the shortcuts and Unpin in the details panel.
- `03-lamp-on.png` shows the flame inside the F7 lamp icon and the Snuff action, matching the message that the lamp is on.
- `04-lamp-off.png` shows the restored Light action beneath an empty lamp chimney and a message confirming the lamp is off.

### quick_start

- `01-guide-before-play.png` shows the Basics tab over the dimmed title screen, with all three illustrated lessons and Close visible together.
- `02-quick-start.png` shows Anwen’s Valkyrie introduction with a prominent stair objective beside the glowing amulet and Enter the dungeon in focus.
- `03-ready-to-play.png` shows Anwen on the upstairs tile with a kitten nearby, two marked passages and mouse instructions above the dock.

### ranged_actions

- `01-close-choice.png` shows the downward Fight arrow matching the highlighted sleeping newt below Ash, with attack options explained beside it.
- `02-vertical-targets.png` shows separate Ceiling and Floor shortcuts alongside Cancel in the targeting banner, with twelve arrows remaining.
- `03-close-quarters.png` shows the adjacent southern newt beside a readable menu offering Fire arrows, Fire one and Bash with bow.
- `04-line-of-fire.png` shows a dashed gold line to the eastern newt, with the attack tooltip beyond the highlighted target.
- `05-choose-attack.png` shows the entire firing line beside a menu separating both shooting options from Walk toward enemy.
- `06-shot.png` shows ten arrows remaining after two shots, with the eastern newt awake and the hit and miss reported separately.
- `07-swapped.png` shows Ash wielding the bow again while the Swap slot displays a dagger and the log confirms the alternate weapon.
- `08-multiple-targets.png` shows distinct south and east Fight arrows, with the eastern newt highlighted beneath an unobstructed attack preview.
- `09-one-arrow.png` shows the enlarged menu covering part of the stair tile while keeping Fire one, the target and firing line visible.
- `10-one-spent.png` shows eleven arrows in the Fire slot on turn two, with Ash stationary and the eastern newt awake.

### ranged_preview

- `01-blocked-by-friend.png` shows the amber firing line stopping at the sleeping friendly newt, with the X clear of its Z marker.
- `02-approach.png` shows Walk toward enemy highlighted beside the blocked route, leaving both western newts and the obstruction marker visible.
- `03-move-into-line.png` shows a teal arrow one square east of Ash and a dashed diagonal from that square to the sleeping target.
- `04-bad-angle.png` shows Out of line in red beside the northeast newt, with one arrow left and Cancel visible above.
- `05-blocked-shot.png` shows Shot blocked beside the distant hostile, with a gold border and cross marking the sleeping friend in between.
- `06-protect-ally.png` shows the peaceful western newt outlined above the attack confirmation, with keyboard focus on Cancel.
- `07-clear-shot.png` shows an unobstructed teal line to the eastern newt and a readable right-click cancellation hint beside it.
- `08-empty.png` shows the miss message above Quiver empty, an empty F3 slot and Bash available against the southern newt.
- `09-arrows-back.png` shows eleven arrows restored to F3, matching the quiver message, while the empty warning has cleared.
- `10-line-up.png` shows the highlighted sidestep matching the east arrow on the board, with the diagonal sightline clear of the menu.
- `11-in-line.png` shows Ash east of the exposed stairs, aligned diagonally with the newt and still carrying eleven arrows.

### rest_feedback

- `01-recovered.png` shows a green +5 HP above Aria and the same recovery in the feed after 20 turns of rest.
- `02-interrupted.png` shows four surrounding hostiles, a red −2 HP label and a readable interruption notice after two of 20 turns.

### revisit_walls

- `01-marked-walls.png` shows search marks around the entire room with distinct ×10 and ×20 counts beside Lark in the northwest corner.
- `02-second-pass.png` shows Lark farther south beside three ×10 labels on the west wall, with Search again highlighted above the dock.
- `03-repeat-tally.png` shows a wall tooltip beside three ×20 labels distinguishing the single search from the ten turns offered below.
- `04-look-at-wall.png` shows the compact Wall label confirming 20 turns of searching without obscuring Lark or any adjacent counters.
- `05-try-again.png` shows three counters advancing to ×21 and a clear reminder that marked walls can still hide doors.

### ring_finger

- `01-ring-finger-question.png` shows separate Right hand and Left hand buttons with letter shortcuts and a clearly outlined Cancel button below.

### route_hints

- `01-open-passage.png` shows a six-step dotted path through the doorway to blue footprints, with the label beyond the destination.
- `02-diagonal-doorway.png` shows the illustrated straight-through doorway instruction and close button fitting cleanly between the hero card and minimap.
- `03-known-descent.png` shows the second room centered around Lark and the cyan descent marker, with the earlier room visibly dimmed.
- `04-minimap-stairs.png` shows three steps in the minimap title and matching dotted routes ending at the cyan stairs on both maps.
- `05-compact-guide.png` shows the Basics tab with readable stair and search illustrations, a visible scrollbar and a separate Close button.
- `06-map-key.png` shows all nine map symbols and captions fitting above the navigation instructions, including the trap warning and colored rings.
- `07-two-by-two.png` shows Piper in a sealed four-tile room with 222 gold and a fading coin icon touching her helmet.

### run_fork

- `01-before.png` shows Aster at the corridor entrance, with a rightward Run straight button and matching footprints on the minimap.
- `02-preview.png` shows the dotted route extending offscreen to the right while the minimap displays the complete ten-step preview.
- `03-stop.png` shows Aster one step short of the fork, with separate blue footprints marking both branches and no route dots.

### run_lifecycle

- `01-title.png` shows New adventure outlined in teal above the Human Valkyrie shortcut against a dark arch overlooking the castle.
- `02-creation-wizard.png` shows the selected chaotic female elf Wizard with a purple portrait, seed 4242 and readable quarterstaff and marker previews.
- `03-playing.png` shows the Wizard holding a quarterstaff beside the white kitten, with Write assigned to F7 and F3 empty.
- `04-save-question.png` shows the save confirmation with Keep playing focused and marked Default, leaving both keyboard choices readable.
- `05-saved.png` shows the Wizard beside a campfire scene, with turn three, depth one and full health and power clearly displayed.
- `06-saved-log.png` shows Full log selected, with the Book of Anhur prologue and turn three save messages fitting inside the panel.
- `07-saved-compact.png` shows the compact summary keeping the character portrait, campfire, health bars and both bottom buttons inside the window.
- `08-title-continue.png` shows Continue focused beside the matching Wizard portrait, with the full hero name and one saved game visible.
- `09-saved-heroes.png` shows the Wizard save outlined in teal, its timestamp fully visible and Delete and Cancel B separately positioned.
- `10-delete-question.png` shows a warning naming GodotLifeTest, with Cancel Esc focused beside red Delete and the underlying picker dimmed.
- `11-continued.png` shows the restored Wizard beside the kitten with Write still on F7 and the long hero name shortened with an ellipsis.
- `12-quit-question.png` shows the quit warning wrapping above both answers, with Keep playing outlined in teal and marked Default.
- `13-quit-end.png` shows the grayscale Wizard and focused New adventure button beside a scrollable possessions list with a partially visible next line.
- `14-quit-full-log.png` shows Full log highlighted above four readable lines covering restoration, the welcome message, the full moon and quitting.
- `15-quit-wide.png` shows the wide summary with six aligned statistics, the complete restored session log and three unobstructed bottom buttons.

### safety

- `01-options-menu-rest_on_space-0.png` shows rest_on_space marked for change while its value reads false, with one selection and Confirm visible below.
- `02-options-menu-rest_on_space-0.png` shows the selected rest_on_space row now reading true, with the toggle message visible behind the options panel.
- `03-drop-question-with-q.png` shows the uncursed food ration assigned to q in the drop list, with Cancel and its Esc shortcut clearly highlighted.
- `04-saved-from-prompt.png` shows the Samurai beside a white pet, with Never mind followed by Saving in the unobstructed message log.

### sealed_arrival

- `01-first-look.png` shows Aster on the upstairs tile in a fully framed torchlit room with no hint on turn one.
- `02-sealed-room.png` shows the illustrated Hidden doors tip between both corner panels and a gold Walk to wall action above the dock.
- `03-beside-wall.png` shows three outlined wall sections above Aster with separate, legible Next wall and Search 10 turns buttons.
- `04-larger-window.png` shows the enlarged room fitting between the illustrated hint and bottom dock, with the stair arrow distinct from Aster.
- `05-manual-zoom.png` shows manual zoom cropping the far wall while the hero, three search targets and nearby controls remain visible.

### search_after_pickup

- `01-before.png` shows a yellow potion beside Indy’s boot and separate Pick up, Next wall and Search 10 turns controls.
- `02-after.png` shows the potion in the feed, the boot marker gone and Search 10 turns in its original position.
- `03-counted.png` shows three ×10 labels along the west wall and a highlighted Next wall button below the room.

### search_circuit

- `01-next-wall.png` shows a dotted two-step path from Aster to a teal ring directly below three outlined wall tiles.
- `02-ready-to-search.png` shows Aster beneath three highlighted blocks, with Search 10 turns highlighted beside the quieter Next wall button.
- `03-coverage.png` shows five legible ×10 counts around the northeast corner and earlier slash marks extending west across the lantern.
- `04-end-of-circuit.png` shows an arched wooden door beside Aster on turn 301, with Open door replacing both wall search options.

### second_dead_end

- `01-route-ended.png` shows a closed wooden door above the stone room and Lyra one tile from the corridor end.
- `02-other-route.png` shows Lyra at the eastern tip with the standard depth heading and an unringed orange minimap door.
- `03-try-again.png` shows single search marks around Lyra and Search again highlighted directly left of My tile.
- `04-eleven.png` shows seven ×11 counts, Other routes above a turquoise ring around the minimap door, and Search again unchanged in position.
- `05-away.png` shows the depth heading restored and the route ring, search counts and retry button gone one step west.

### settings_pages

- `01-play.png` shows Useful items and Number pad highlighted, with Space waits a turn enabled and the footer fully visible.
- `02-display.png` shows the interface at 150% with automatic zoom and Small selected in the three minimap choices.
- `03-accessibility.png` shows both visibility switches enabled, the classic symbols control outlined, and both lines of explanatory text clear.
- `04-audio.png` shows Music at 24% and Master volume at 70%, with the track identifier clear of Reject this take.
- `05-advanced.png` shows the focused options field holding the cat preference, with its caret and clear button distinctly visible.
- `06-reset.png` shows the smaller Advanced card with example text replacing the entered option and Undo reset beside Reset to defaults.
- `07-restored.png` shows the enlarged Advanced panel with the cat preference restored and a teal outline around Close.
- `08-saved-in-play.png` shows Reed and the kitten under distinct classic symbols, with both upper room corners clear of the enlarged panels.

### share_seed

- `01-random-start.png` shows Vale holding a spear near the northeast corner, a kitten one square southwest and footprints at the western exit.
- `02-copied.png` shows the full dungeon seed and Copied confirmation fitting comfortably between the pause menu’s settings and exit controls.
- `03-same-room.png` shows the same two lamps, western footprints, kitten and spear in their original positions on turn one.

### shop_ledger

- `01-inventory-bill.png` shows 2000 gold in the last slot after two marked unpaid items, with the floor dagger separately priced at five gold.
- `02-ledger.png` shows distinct ration and potion icons alongside aligned prices of 60 and 27 gold, totaling 87 at lower left.
- `03-paying.png` shows the payment dialog with an outlined ration row, empty checkboxes and visible instructions for selecting items with Space.
- `04-one-item.png` shows only the yellow potion checked, with 27 gold on the confirmation button and both keyboard hints fully visible.

### shopping

- `01-in-the-shop.png` shows a dagger badge by the hero’s lower left boot, clear of the neighboring spear and potion.
- `02-price-on-map.png` shows two blue gems priced at 4000 gold total with the tooltip clear of the highlighted tile.
- `03-before-choosing.png` shows unchecked ration and yellow potion rows with distinct artwork, readable prices and a disabled Pay button.
- `04-bill.png` shows the ration checked for 60 gold and the yellow potion unchecked, with the payment button fully visible.
- `05-after-paying.png` shows 1940 gold remaining and a 27 gold bill, with the dagger badge still beside the same boot.
- `06-sell-offer.png` shows the two gold offer for the dagger with Don’t sell highlighted and all four choices legible.
- `07-kept-dagger.png` shows a gold 2 replacing the dagger at the same lower left boot, matching the two stacks offered for pickup.

### single_shot

- `01-shot-choice.png` shows twelve quivered arrows and a separate Fire one button immediately below the warning that Fire may use several.
- `02-aim.png` shows the eastern target outlined in teal, a cancellation hint beside it and twelve arrows remaining in the banner.
- `03-eleven-left.png` shows one arrow on the eastern floor, eleven on the Fire shortcut and a matching message confirming the shot.
- `04-bow.png` shows the equipped bow selected, with Throw bow clearly distinguished from both firing options in the right panel.
- `05-bow-controls.png` shows the highlighted Main hand slot and separate buttons for firing several arrows, firing one and putting the bow away.
- `06-empty-quiver.png` shows an empty quiver outline, Choose ammo at the top of the bow controls and Ready on the arrow shortcut.
- `07-choose-ammo.png` shows eleven uncursed arrows in the ready prompt, with quantity controls aligned beside the stack and Cancel visible below.
- `08-larger-buttons.png` shows the enlarged inventory fitting four item cards into two columns while keeping Fire one and the quantity controls legible.
- `09-number-pad-shot.png` shows the enlarged dock displaying eleven arrows beneath the single shot message, with the fired arrow visible across the room.
- `10-bow-large.png` shows the enlarged Main hand panel with both firing choices and the full bare-handed action label inside its border.

### skills_ready

- `01-skill-ready-card.png` shows a gold Skill ready badge beneath Brunhild’s portrait and a separate card offering Open skills and Later below the room.
- `02-skills-screen.png` shows Long sword highlighted for advancement to Basic at a cost of one slot, with Hammer partly visible at the scroll boundary.
- `03-skills-after.png` shows Long sword at Basic with one gold diamond, zero free slots and no remaining Skill ready badge.

### small_window

- `01-playing.png` shows Brunhild and her cat beside a stair marker, with the lit room fitting between the HUD and dock.
- `02-inventory.png` shows four distinct item icons in one row and a selected spear with the complete action list visible.
- `03-equipment.png` shows the highlighted Main hand slot and a separate dagger replacement beneath the spear actions.
- `04-help.png` shows all three illustrated lessons on stairs, hidden doors and doorway movement fitting above the Close button.
- `05-history.png` shows the italic prologue separated from Brunhild’s first turn messages, with filters and footer controls fully visible.
- `06-settings.png` shows the compact Play panel with Gold only and arrow movement selected, leaving room for all five tabs.

### spell_bar

- `01-replace.png` shows all five occupied slots with distinct item artwork and a teal focus border around F3 Write for replacement.
- `02-quick-spell.png` shows Bolt selected in Quick Items, with the five Power cost and separate Inspect and Close controls clearly readable.
- `03-pad-aim.png` shows the aiming compass around Rune beneath a controller prompt separating Ceiling, Self, Floor and Cancel.
- `04-pad-cast.png` shows the compass gone on turn two, with Power at 2/7 and a red cost above the dimmed Bolt icon.
- `05-power-recovered.png` shows a legible gain of two Power after resting, with distinct stair and chest badges beside the kitten.

### spell_pins

- `01-pinned.png` shows Unpin F5 on the Force bolt card while Protection retains a clearly separate Pin to bar button.
- `02-bolt-on-bar.png` shows the blue Bolt icon in F5 with its five Power cost readable beside the shortcut key.
- `03-new-letter.png` shows Protection under letter a and Force bolt under b, with Unpin F5 still attached to Force bolt.
- `04-aim.png` shows Elva inside a gold compass with full Power and a readable prompt for straight or diagonal aiming.
- `05-restored.png` shows Elva back on the stairs at turn one, with the F5 Bolt shortcut and its cost intact.
- `06-low-power.png` shows the Bolt artwork dimmed and the cost in red beside F5 as Elva reaches 2/7 Power.
- `07-need-power.png` shows both spell cards dimmed with red Need 5 Power warnings while the Unpin F5 control remains legible.

### spells_and_skills

- `01-spellbook.png` shows Morwen’s two spell cards with clearly separated school, memory and failure details above the Sort and Close controls.
- `02-cast-choose.png` shows the immediate letter casting reminder above the two illustrated choices, both priced at five Power.
- `03-cast-direction.png` shows a teal arrow pointing toward the chest with an unobstructed tooltip explaining the eastward cast and cancellation.
- `04-extended-palette.png` shows a focused command field above the highlighted adjust row, with browse, choose and cancel instructions fully visible.
- `05-skills.png` shows three distinct skill columns with gold diamonds marking Basic proficiency in Quarterstaff, Attack spells and Enchantment spells.

### split_stacks

- `01-choose-amounts.png` shows checked rows for one ration and two arrows, with the dagger unchecked and both quantity controls readable.
- `02-drag-selected.png` shows the two-stack preview inside the highlighted pack pane without covering the scroll or selected quantities.
- `03-split-pickup.png` shows two arrows and one ration added to the pack, leaving a ration, dagger and single arrow on the floor.
- `04-split-drop.png` shows one arrow remaining under pack letter g and two separate arrow rows among the four floor stacks.
- `05-counted-single-pile.png` shows one arrow left on the floor opposite four pack rows, including two arrows with a legible quantity control.

### status_onset

- `01-hungry-announced.png` shows a gold Hungry announcement advising the player to eat soon, matching the bowl badge beneath Brunhild’s stats.
- `02-blind-announced.png` shows a crossed eye and a clear explanation of remembered terrain above the dim room, with Brunhild still identifiable.
- `03-blind-resized.png` shows the Blind explanation wrapping onto two lines between the expanded character panel and minimap without clipping.
- `04-confused-announced.png` shows a purple spiral and a complete warning about unintended movement above the darkened room.
- `05-badges.png` shows Blind and Confused badges side by side, with Hungry wrapping cleanly above the hero’s rank and attributes.
- `06-pray-question.png` shows the prayer confirmation listing full health, all three conditions and the three-turn risk, with No highlighted as default.

### stowed_bow

- `01-quiver.png` shows twelve selected arrows between bow and dagger cards, with the one-turn equip cost readable above both firing options.
- `02-before-shot.png` shows a dashed firing line reaching the eastern newt beside a menu that states the extra turn to equip the bow.
- `03-one-arrow.png` shows Ash holding the bow on turn five, eleven arrows remaining and a loose arrow east of the nearest newt.

### struggle

- `01-approach.png` shows the bear trap menu beside the ration, with Look closely selected and Close Esc fully visible.
- `02-danger.png` shows a centered confirmation over the dimmed room with Cancel selected and a separate red Step option.
- `03-caught.png` shows six health lost and a one-turn Struggle button left of both food actions above the toolbar.
- `04-my-tile.png` shows Struggle selected first in Sigrun’s bear trap menu, with Close Esc visible at the bottom.
- `05-still-caught.png` shows the trap warning beside Sigrun and Struggle holding its position after an unsuccessful attempt.
- `06-free.png` shows the escape message and remaining food actions in place after Struggle disappears.
- `07-walk-away.png` shows Sigrun west of the ration, with only My tile and Guide remaining above the toolbar.
- `08-web-caught.png` shows Sigrun beside the stairs and a web icon on the Struggle button immediately left of My tile.
- `09-web-again.png` shows the controller A prompt on Struggle while the log confirms Sigrun remains stuck in the web.
- `10-web-free.png` shows the disentanglement message and controller A restored to Search in the bottom toolbar.
- `11-pit-caught.png` shows darkened room edges, a six-point health loss and a pit icon on the one-turn Struggle button.
- `12-pit-again.png` shows Struggle still beside My tile as the log confirms Sigrun remains in the pit.
- `13-pit-free.png` shows full room lighting restored and Struggle gone after Sigrun reaches the edge of the pit.

### trail_companion

- `01-blocked.png` shows a compact warning above Liriel explaining that the little dog blocks travel, leaving both sprites fully visible.
- `02-together.png` shows the white dog at the corridor bend and blue footprints west of Liriel matching the passage button.
- `03-last-seen.png` shows a green paw at the doorway, with a tooltip dating the last sighting to turn twelve.
- `04-choose-push.png` shows Look closely focused above Kick and Push, with the westward arrow and boulder clear of the menu.
- `05-reunited.png` shows the dog beside Liriel again, a red ring under the jackal and Pushed below the boulder.

### trap_redraw

- `01-unknown-potion.png` shows a white bottle labeled Potion with three steps of teal route dots and a separate pickup instruction.
- `02-corpse.png` shows the highlighted gnome corpse beside Indy with a pile badge and a readable Step here prompt.
- `03-after-redraw.png` shows the room still lit after gold pickup, with orange trap warnings over the corpse and on the minimap.
- `04-revealed-hazard.png` shows Dart trap above the corpse description, with the warning triangle and pile badge in separate corners.
- `05-trap-options.png` shows Look closely focused in teal above Try to disarm and the red Step onto trap choice.
- `06-still-visible.png` shows the potion lit and selectable, with the dotted route passing above the newly marked dart trap.
- `07-approach-trap.png` shows a teal destination ring between Indy and the hazard, matching the Walk beside trap instruction.
- `08-fast-rest.png` shows Rested 20 turns beneath the lamp message, with the trap warning still visible across the floor.

### travel_and_transfer

- `01-after-travel.png` shows Brunhild beneath a torch on turn four, with the white kitten, yellow book and stairs clearly distinguishable.
- `02-drop-categories.png` shows empty checkboxes for every drop category and a teal focus outline around the fully readable automatic selection option.
- `03-drop-screen.png` shows the checked dagger and food rations, with the quantity control set to one and the footer reporting two selections.
- `04-pickup-screen.png` shows the dagger and ration in separate categories, both unchecked, with the Pick up button visibly disabled.
- `05-pickup-keyboard.png` shows both items checked, keyboard instructions above the list and a gold Pick up button beside Cancel.
- `06-after-pickup.png` shows gold messages confirming the dagger and two total rations, with no remaining pile marker beside Brunhild.
- `07-drop-count.png` shows the quantity set to one beside two food rations, with all four item icons and the Cancel shortcut visible.
- `08-floor-screen.png` shows the dagger and one ration on the floor opposite a single pack ration, with clear stack counts.
- `09-dragging-to-floor.png` shows a floating ration icon and label over the highlighted floor pane without obscuring either item row.
- `10-after-floor-drop.png` shows the rations combined into one stack of two above the dagger and an equipment reminder in the empty pack.
- `11-floor-picked-up.png` shows an empty floor with drag instructions and both recovered stacks in the pack, including the ration quantity control.
- `12-floor-dropped-two.png` shows two rations and a dagger back on the floor at turn eleven, with Pick up all enabled.

### travel_picker

- `01-travel-where.png` shows gold brackets around Probe two tiles east of the stairs, with Up stairs, Travel and Cancel clearly separated.
- `02-back-on-stairs.png` shows Probe standing on the marked stairs beside the dog, with the travel banner gone and keyboard shortcuts restored.
- `03-pet-in-way.png` shows the cursor framing the tame little dog and a matching Pet in the way warning above the minimap.
- `04-pardon.png` shows the readable Pardon me, little dog message above Probe on the stairs, with the dog now directly below.
- `05-clear.png` shows a turquoise ring on the cleared floor beside the stairs, matching the minimap preview of one step.
- `06-arrived.png` shows Probe one tile east of the stairs on turn seven, with targeting brackets and the travel prompt cleared.

### ui_panels

- `01-hero-card-expanded.png` shows Brunhild’s expanded portrait card with six attributes, zero experience and a complete description of the staircase.
- `02-help.png` shows three illustrated lessons on stairs, hidden doors and doorway movement, neatly aligned beside their instructions.
- `03-manual-search.png` shows one highlighted Elbereth match in Commands, with the preceding text partially visible at the scroll pane’s top edge.
- `04-settings.png` shows Play settings with picture hints enabled and clearly separated choices for pickup and movement keys.
- `05-settings-150.png` shows the Display tab enlarged to 150%, with both Reset to defaults and Close fully on screen.
- `06-settings-after-reset.png` shows the interface restored to 100% with Undo reset available and a teal focus outline around Close.
- `07-accessibility-map.png` shows both idle welcome and full moon messages equally bright above the dock, with bold symbols identifying hero and pet.
- `08-leave-confirm.png` shows the warning about ending the run, with Cancel focused and Leave the dungeon clearly marked in red.
- `09-palette-sections.png` shows Look here selected under Available here, Search listed under Recent and focus in the command search field.
- `10-history.png` shows the italic prologue followed by two distinct turn headings and the unsuccessful search in gold.
- `11-character-sheet.png` shows Brunhild’s full figure beside six attribute bars and a readable status panel confirming basic spear skill.
- `12-inventory-search-popup.png` shows one matching stack of two food rations and a six-action popup clear of the selected item.
- `13-pile-peek.png` shows the ration and dagger preview above the actions, with separate stack count and stair badges on Brunhild’s tile.
- `14-pile-peek-floor-screen.png` shows two unchecked floor stacks beside the empty pack pane, with quantity controls for the rations.

### unseen_mark

- `01-silhouette.png` shows a gray silhouette against dark stone and a tooltip describing its last known position while Aster is blind.
- `02-last-position.png` shows Step or attack highlighted beside the remembered silhouette, leaving both the mark and Aster visible.
- `03-result.png` shows the missed attack in the log and a floating loss of one health point matching Aster’s 39/40 health.

### walk_to_gold

- `01-nearby.png` shows the highlighted seven-coin pile beside Lark, with “Step onto gold” clear of both coin sprites.
- `02-collected-and-travel.png` shows a floating +7 and an unobstructed dotted route to 34 gold, with pickup explained separately.
- `03-after-travel.png` shows a coin badge at Lark’s feet, Gold 7 and a separate comma shortcut beside “Pick up 34 gold”.
- `04-no-keys.png` shows “Pick up 34 gold” fully readable without key hints, with the coin and descent markers distinct.
- `05-both-piles.png` shows +34 floating above Lark, a balance of 41 and two separate pickup messages matching the piles.
- `06-purse.png` shows 41 gold in the third inventory slot after the selected scroll and robe, matching the inventory header.

### wand_cost

- `01-covered-boots.png` shows the boots badge at the sleeping kitten’s feet beside the separate gold stair arrow.
- `02-no-charge-yet.png` shows a one-charge Zap preview above the compass with keyboard shortcuts for ceiling, self, floor and cancellation.
- `03-guard-kitten.png` shows the kitten outlined in gold and Cancel B focused beside the red Attack choice.
- `04-free-cancel.png` shows the normal controller dock restored on turn one, with Never mind above it and the kitten still asleep.
- `05-inventory-aim.png` shows the same generic one-charge aiming instructions after inventory selection, leaving the wand’s effect undisclosed.
- `06-pad-or-mouse.png` shows the Zap shortcut outlined on turn two with the compass centered on the unchanged hero position.
- `07-after-light.png` shows the kitten awake without its sleep marker and a bright yellow wand tip in the first shortcut.
- `08-classic.png` shows the classic Charge used warning above the compass, with Stop Esc alongside the three targeting options.

### wide_passage

- `01-edge.png` shows blue footprints ahead of Vale in the upper lane, with both corridor edges open toward darkness.
- `02-change-lane.png` shows Vale and the footprints aligned in the lower lane on both maps, with no duplicate marker above.
- `03-further.png` shows the corridor extended one square on turn nine, with blue footprints still ahead and keyboard shortcuts visible.

### wish_close

- `01-close-during-wish.png` shows one confirmation over the dimmed wish field, explaining the random object consequence and highlighting Cancel.
- `02-wish-resumed.png` shows the focused wish field with the caret after “blessed” and separate Esc and Enter shortcuts underneath.

### world_first_look

- `01-start.png` shows the illuminated Amulet of Yendor beside Brunhild’s objective, with Enter the dungeon clearly focused.
- `02-after-walk.png` shows Brunhild southwest of the illuminated stairs, with the kitten, gold book and passage footprints distinct.
- `03-overview.png` shows the whole chamber centered between panels, with three blue footprint markers and an unobstructed Center hero control.
- `04-palette.png` shows a focused search field above category icons and readable command rows, with shortcuts aligned along the right edge.
- `05-movement-menu.png` shows Walk highlighted above Run once and Fight once, with all three descriptions clear of the hero.
- `06-run-mode.png` shows the Run button outlined in gold and a readable reminder to click once or cancel with Escape.
- `07-newt.png` shows a bright yellow newt east of Brunhild, with a sleep marker, hostile ring and matching Attack arrow.
- `08-corpses.png` shows matching jackal corpse artwork beside and beneath Brunhild, with the smaller badge separate from the stair arrow.
- `09-pile.png` shows a four-stack badge and a clear inspector listing a bag, an apple, eleven arrows and five daggers.

### worn_text

- `01-inscription.png` shows the blue Partly legible caption retaining question marks in the damaged inscription above the action bar.
- `02-reread.png` shows the Reread inscription button beside My tile and two damaged readings separately visible in the message feed.

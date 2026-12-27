# Finding the next move

## What the playtests changed

The playtesters found stairs and followed footprints. Most hesitation came when a familiar click suddenly did something else. The new prompts show the action a click will take and preserve the choice to stop.

| What a player encountered | What changed |
| --- | --- |
| A room with no apparent way out and a lichen across the room | The illustrated search hint can appear. A lichen can move, so the ten-turn search stays unavailable while it poses a threat. |
| Three search marks looked like proof of a solid wall | The picture says the marks count tries. The next suggestion leads to another stretch of wall. Searching here again remains possible. |
| Returning to known stairs through several rooms | Open the map, select the stair symbol and preview the dotted path. Travel walks to the mark. Using the stairs takes another decision. |
| Walking off without a pet | The stair button says **Go down alone** while the pet is distant. **Wait for kitten** takes one turn. A separation can show the last confirmed floor. |
| Repeated clicks as the camera followed a walk | A quick repeat at the same screen location can preview a new wall or boulder without searching or pushing. A fresh aim or a pause releases the guard. |
| A visible enemy with a clear path but an occupied destination | The path ends beside the enemy. Closing the distance never queues an attack. |
| An extra potion picker or a corpse offered before an intended meal | Selecting an item in the pack targets that stack. The ordinary keyboard commands still offer native floor choices. |
| A diagonal passage that looked open but would not admit a heavily equipped Ranger | A click tries the same step as a direction key. NetHack’s reason appears beside the blocked square. A distant click with no progress also gets a response. |
| Normal fire used three arrows unexpectedly | The aiming strip warns that the hero may fire several shots. Switching between **Fire one** and **Volley** costs no turns or ammunition. |
| Run followed by an arrow key moved just one square | Mouse, arrow keys, keypad and D-pad can all finish the Run action. |
| Distinguishing objects from live creatures | The mold statue uses a stone finish and plinth. A fallen creature has a prone silhouette and skull badge. A book with no visible appearance has a neutral icon with a question mark. |
| An unarmed Ranger appearing to carry a bow | The inspector uses a portrait for the hero. Items and furniture at the hero’s feet have distinct markers. |
| Gold left behind after a long walk | A single free pile can offer **Pick up** beside the hero. A rising coin shows how much actually reached the purse. |
| A pet blocking travel | The interruption can offer **Swap** with an arrow pointing toward an adjacent pet. It asks for one step and leaves travel stopped. |
| A missed bolt despite a 0% failure rate | The meter specifies **casting failure**. An attack can miss after a successful cast. The aiming strip leaves the target description visible. |
| Uncertainty about whether to equip a new weapon or cloak | The pack compares known base damage and protection. A zero-protection cloak shows zero. Unidentified properties stay hidden. |

## First impressions

Six independent AI playtesters used the rendered game without a walkthrough. They played successive revisions in private sessions. They could see the game and its own guidance, with no source or test script. These sessions provide usability observations. They do not measure human completion rates.

| Start | Result | What the player noticed |
| --- | --- | --- |
| Low health and hunger in `status/supplies` | Reached the Mines at depth 3 and saved on turn 250, with 17 of 17 HP | Found the inventory and stairs. Needed help predicting travel distance, escaping a trap from the map, comparing weapons and finding lore for a corpse. |
| Ordinary dungeon, seed 390417 | Reached depth 5 and saved on turn 279, with 15 of 16 HP | Used a pick-axe to leave an apparently sealed room. The distant lichen suppressed the picture. A fall separated the kitten. Running passed branches. |
| Sealed starting room in `map/lichen-room`, seed 424242 | Found the secret door on turn 37, reached depth 4 and saved on turn 247 | The player saw the picture, fought the lichen, then used a counted search. They initially thought three marks might rule out a wall. The fixture deliberately starts without equipment. |
| Ordinary dungeon, seed 608050 | Took the dog to the Mines on depth 3 and saved on turn 145, with 16 of 16 HP | Waiting for the dog and comparing a cloak worked. The tester caught the misleading **Swap places** action, ambiguous pickup hint and accidental searches. |
| New adventure from the title screen, random seed | Chose an elven Ranger, brought Sirius down to depth 2 and saved on turn 284 with full health and 13 gold | A tight bend silently consumed turns. The Ranger expected a single arrow and tried to use an arrow key with Run. |
| New adventure from the title screen, 1280 × 720 at 150% scale with key hints hidden | Took a kitten to depth 2 as an elven Wizard, with 14 gold, full health and full power on turn 178 | Recognized the stair marker and broke a boulder with Force bolt. Read the casting failure rate as a promise to hit and nearly walked away from gold. |

## Checks and limits

- Two rooms with matching visible walls and different secret exits must give the same advice until discovery. The route and item previews use the information the hero can see or remember.
- **Run** uses the native straight run. The longer choice can follow bends. A run from the dock stops before a known boulder on the straight path. A hidden obstacle or a turn beyond sight can still surprise the player. Manual keyboard commands retain their normal behavior.
- A preview counts steps on known ground. The engine can stop earlier or take a different route. The first step toward a threat can still expose the hero to danger. A click on an adjacent, awake pet asks the game to swap places. Movement restrictions can prevent the swap.
- Supply suggestions skip unpaid items and known curses. A known item can still have unknown properties. The pack displays weapon rolls before adjustments for skills, enchantment and opponents. Armor totals require a known enchantment.
- The orange dragon cleanup affects its cached Godot texture. The source PNGs remain unchanged. The scale sheet checks real alpha over dungeon stone and a contrasting checker at enlarged size, plus 64, 32 and 16 pixel samples.
- The first full run exposed four failures. The wide map needed its scrollable log, keyboard selection needed to update the inventory footer even with a stationary mouse, and two seeded journeys depended on the phase of the moon. The two journeys now use a fixed test clock inside their launch sandboxes. Player sessions retain the real calendar.
- A script type error during an intermediate run interrupted three scenarios. The next full sweep kept one set of source files, verified by checksum. One controller check still looked for a capitalized “Fire” from the old banner. The revised check verifies the volley warning and aiming controls as well as the shot. We reran the affected scenarios after the visual review.
- The first arrival buttons briefly hid on every frame and sometimes lost clicks. A follow-up test caught a second click reaching the map after a pickup at 150% scale. The button now stays present during a press. A quick repeat in the same spot causes neither an extra move nor a preview of the square behind it. Moving the pointer to the stairs immediately restores the preview.
- On the compact pack screen, more actions continue below the visible list. The manual search centers its match. A neighboring line may be partly visible at the scroll boundary in either panel.
- The rendered scenarios use the native bridge on private X11 displays with dummy audio. Input covers mouse, keyboard and simulated controller events. Physical controller feel and audio playback were outside these checks.

## Reproducing the checks

Run these from the repository root after the [normal build](../README.md). [TESTING.md](../../TESTING.md) describes the sandbox and the screenshot inspection requirement.

```sh
python3 godot-poc/tools/sync_gear.py --check
godot-poc/tests/run.sh
```

A shorter pass through the new interactions can use these groups.

```sh
godot-poc/tests/run.sh map_landmarks blocked_landmark map_in_play hidden_equivalence lichen_room mold_room
godot-poc/tests/run.sh moving_click run_button run_boulder tight_corner pet_dead_end pet_stairs lost_after_fall trail_companion melee_click
godot-poc/tests/run.sh supplies safe_supplies lighten_load compare_gear walk_to_gold underfoot
godot-poc/tests/run.sh aimed_volley ranged_actions stowed_bow single_shot pad_shortcuts creature_spell
godot-poc/tests/run.sh object_art stone_mold distant_book trap_redraw art_gallery
```

## Rendered checks

The latest results for all **179 scenarios** pass across the full sweep and focused reruns. Reviewers opened all **945 final screenshots** individually. The 177 scenarios with images are listed below. `engine_lifecycle` and `hidden_equivalence` check behavior without capturing images. Paths are relative to `godot-poc/test-output/`. Running a scenario replaces its previous images.

### `adjust_drag`

- `adjust_drag/01-dragging.png` shows the ration beside the spear on its highlighted card and a clear preview of swapping letters d and a.
- `adjust_drag/02-swapped.png` shows the selected ration at letter a and the spear in the fourth position, still marked Main hand.

### `aimed_shortcuts`

- `aimed_shortcuts/01-quiver-and-wands.png` shows Rei’s equipped bow, twelve quivered arrows and two pinned wands, with the selected light wand’s charge cost clearly displayed.
- `aimed_shortcuts/02-light.png` shows the light wand beside Rei, a highlighted origin square and a readable release prompt without a directional line.
- `aimed_shortcuts/03-diagonal.png` shows a northeast firing preview with teal arrows, a highlighted target tile and a matching release prompt.
- `aimed_shortcuts/04-dig-east.png` shows an eastward digging preview spanning three tiles, with the previous arrow visible separately above the line.
- `aimed_shortcuts/05-after-zap.png` shows the newly opened eastern passage marked with blue footprints on both maps and the aiming overlay cleared.

### `aimed_volley`

- `aimed_volley/01-fire.png` shows possible multiple shots with twelve arrows left, distinct vertical controls and a clear Fire one option.
- `aimed_volley/02-limit.png` shows Fire one active with all twelve arrows intact and Volley available beside the vertical controls.
- `aimed_volley/03-shot.png` shows an arrow on the eastern floor, eleven left in the dock and a readable single shot message.
- `aimed_volley/04-keypad-fire.png` shows the bow equipped and all four aiming buttons fitting neatly between the portrait and minimap.
- `aimed_volley/05-pad-limit.png` shows single shot mode with Volley on X, directions on the stick or D-pad and Cancel on B.
- `aimed_volley/06-pad-volley.png` shows the multiple shot warning restored, twelve arrows remaining and Fire one mapped to X.
- `aimed_volley/07-pad-shot.png` shows the recovered controller shortcuts, eleven arrows remaining and a distinct arrow sprite near the eastern wall.

### `animation_beats`

- `animation_beats/01-dagger-in-flight.png` shows one bright dagger flying point first toward the western passage, clearly separated from Brunhild and the kitten.
- `animation_beats/02-travel-mid-walk.png` shows Brunhild crossing the room toward the landed dagger, with the minimap marker aligned to her intermediate position.
- `animation_beats/03-travel-arrived.png` shows Brunhild stationary three squares east of the dagger, with matching minimap position and unobstructed staircase.
- `animation_beats/04-changed-destination.png` shows Brunhild facing east at the revised destination, with the kitten beside the gold book and no lingering route.

### `art_gallery`

- `art_gallery/01-art-monsters-1.png` shows sleeping dragons, winged figures and a floating eye with distinct colors and clear sleep markers.
- `art_gallery/02-art-monsters-2.png` shows a ghost and a mammoth beside bright magical creatures, with separate stair arrows visible.
- `art_gallery/03-art-monsters-3.png` shows four sleeping figures along the upper wall and bright coins directly above the unobstructed Valkyrie.
- `art_gallery/04-art-monsters-4.png` shows a fiery vortex, jellyfish and white-clad figures whose silhouettes remain distinct against stone tiles.
- `art_gallery/05-art-monsters-5.png` shows sleeping armored figures, robed casters and two blue vortices with legible corner markers.
- `art_gallery/06-art-monsters-6.png` shows a kitten and puppy in adjacent squares, each individually recognizable beneath its sleep marker.
- `art_gallery/07-art-objects-1.png` shows colored cloaks, armor and scrolls on separate tiles, with a clear pile marker beside the hat.
- `art_gallery/08-art-objects-2.png` shows two scrolls, a hook, a whistle and a stone clearly separated above the gold pile.

### `bestiary`

- `bestiary/01-bestiary.png` shows three illustrated species cards counting two jackals, a sewer rat and a newt, totaling four.

### `blind_step`

- `blind_step/01-unseen-neighbor.png` shows the blindness warning above dim remembered terrain and an unexplored western square offering only a tentative step on hover.
- `blind_step/02-unseen-actions.png` shows the Unexplored menu offering Try a step and Search around without covering Runa or revealing the selected square.
- `blind_step/03-one-step.png` shows Runa west of the doorway on turn four, with readable Blind and Hungry badges alongside a separate hunger warning.

### `blocked_boulder`

- `blocked_boulder/01-before.png` shows a gold outline around the adjacent rock, an eastward push arrow and a readable tooltip below.
- `blocked_boulder/02-beside.png` shows the rock badge at Liriel’s boot and a red ring beneath the newly visible creature to her right.
- `blocked_boulder/03-actions.png` shows the current square menu with Look here focused and Try to lift boulder directly below.

### `blocked_landmark`

- `blocked_landmark/01-small-map.png` shows the red creature occupying the down stairs, with the teal arrow readable on both maps.
- `blocked_landmark/02-occupied.png` shows the occupied stair square bracketed in teal and a disabled No clear route button without misleading path dots.
- `blocked_landmark/03-clear-way.png` shows a clear two-step path to the up stairs, with Travel enabled and the distant blocker still visible.

### `boulder_tools`

- `boulder_tools/01-choices.png` shows an eastward push arrow and a separate choice stating the pick-axe takes one turn to wield.
- `boulder_tools/02-blocked.png` shows the boulder tooltip below the rock, leaving the gray silhouette beyond it and Dig or push visible.
- `boulder_tools/03-dig-first.png` shows Dig with pick-axe focused beneath Last push blocked, with no push arrow over the adjacent silhouette.
- `boulder_tools/04-retry.png` shows Try pushing again outlined in gold and the push arrow pointing toward the visible silhouette.
- `boulder_tools/05-broken.png` shows a hostile jackal beside Indy and a clear message that the boulder fell apart.
- `boulder_tools/06-pick-in-hand.png` shows the red outline around the jackal beside a tooltip offering Attack with pick-axe.
- `boulder_tools/07-strike.png` shows separate Miss and −1 HP notices above the combatants, matching the missed swing and jackal bite.

### `break_loot`

- `break_loot/01-risk.png` shows a locked chest containing one item, a clear destruction warning and Cancel visibly marked as the default.
- `break_loot/02-broken.png` shows a message confirming the chest was destroyed and a distinct Check debris action beside the passage option.
- `break_loot/03-survivor.png` shows a dagger badge opposite the stair arrow at Ari’s feet, matching the discovery message and Pick up icon.
- `break_loot/04-recovered.png` shows the recovered dagger listed under inventory letter g, with the floor badge and pickup button gone.

### `cast_cost`

- `cast_cost/01-creature-actions.png` shows a bright hostile lichen outlined beside a clear action menu offering approach, casting and inspection.
- `cast_cost/02-spells.png` shows Force bolt and Protection with distinct illustrations, effects, five power costs and zero percent casting failure.
- `cast_cost/03-out-of-line.png` shows the lichen framed in red above a readable warning to aim straight or diagonally.
- `cast_cost/04-guard-kitten.png` shows the kitten outlined west of the wizard, with Cancel focused beside the red Attack button.
- `cast_cost/05-guard-self.png` shows the highlighted wizard above a complete self harm warning and clearly separated confirmation buttons.
- `cast_cost/06-free-cancel.png` shows the undimmed room and keyboard shortcuts restored with seven power still available on turn one.
- `cast_cost/07-classic-aim.png` shows the committed spell warning, two remaining power and an eastward target marker over the chest.
- `cast_cost/08-cast.png` shows the restored map on turn two with two power remaining and no lingering targeting marks.

### `check_box`

- `check_box/01-box-actions.png` shows Disarm box highlighted first, with dangerous opening and exit choices in red below the disabled lock action.
- `check_box/02-check-traps.png` shows a separate disarm decision with readable Disarm, Skip and Cancel shortcuts and a clear default on Cancel.
- `check_box/03-cancelled.png` shows Lark still on turn one with the trapped box, stair arrow and separate disarm and pickup buttons.
- `check_box/04-sack.png` shows a sack beside Lark’s boots and choices to open or empty it without lock or trap actions.

### `check_health`

- `check_health/01-listen-newt.png` shows the nearer sleeping newt outlined beside a menu naming the stethoscope without revealing health.
- `check_health/02-reading-newt.png` shows the sleeping newt’s two hit points and armor class eight clearly reported on turn one.
- `check_health/03-listen-kitten.png` shows the sleeping kitten outlined beside Lark, with Check health focused above Chat and Name pet.
- `check_health/04-reading-kitten.png` shows the tame kitten’s five hit points and sleeping state beneath the prior newt reading on turn two.

### `check_one_box`

- `check_one_box/01-result.png` shows the single chest check reporting no traps, with distinct chest and staircase badges at Lark’s feet.
- `check_one_box/02-manual.png` shows the manual chest question above three fully visible choices, with Cancel marked as default.
- `check_one_box/03-two-boxes.png` shows a two-item ground badge and a prompt specifically naming the unlocked chest containing one item.
- `check_one_box/04-trap-found.png` shows the disarm question below Lark, with Leave it focused and Try to disarm in red.
- `check_one_box/05-trap-still-armed.png` shows the trapped, locked box menu with Disarm box first and both dangerous actions clearly marked in red.

### `chest_key`

- `chest_key/01-use-key.png` shows Unlock with skeleton key highlighted first in a large, readable menu beside Reyna and the chest marker.
- `chest_key/02-confirm.png` shows a two-line unlock question naming two items, with the Yes, No and default Cancel keys fully visible.
- `chest_key/03-unlocked.png` shows a successful unlock message and the restored Open container button with matching chest art above the dock.
- `chest_key/04-contents.png` shows a dagger and food ration opposite three pack items, with distinct icons, aligned checkboxes and clear transfer controls.

### `chest_tools`

- `chest_tools/01-untried.png` shows Aster unarmed above separate chest and stair markers, with Open container available before any lock discovery.
- `chest_tools/02-discovered.png` shows the lock discovery in the message feed and a matching Locked chest button above the dock.
- `chest_tools/03-empty-hands.png` shows Check for traps highlighted while the disabled Force lock row explains the melee weapon requirement.
- `chest_tools/04-sling.png` shows the sling in Aster’s hand and portrait panel, with Force lock still disabled in the tile menu.
- `chest_tools/05-dagger.png` shows a visibly equipped dagger and an enabled Force its lock action below the highlighted trap check.
- `chest_tools/06-pry.png` shows a warning that prying can break the blade, with distinct Pry open, Skip and default Cancel buttons.

### `choice_menus`

- `choice_menus/01-name-choices.png` shows six illustrated naming and annotation choices in two rows, each with its own legible keyboard shortcut.
- `choice_menus/02-terrain-choices.png` shows three illustrated map filters, with the option to hide monsters, objects and traps outlined in teal.
- `choice_menus/03-terrain-view.png` shows the known room with passage markers and stairs, a highlighted hero and a clear Return control above.
- `choice_menus/04-look-choices.png` shows eleven illustrated lookup choices with distinct uppercase and lowercase shortcuts and neatly wrapped engraving labels.
- `choice_menus/05-look-carrying.png` shows four carried items grouped under weapons, armor and comestibles, with clear equipment bands and letter shortcuts.
- `choice_menus/06-help-choices.png` shows fifteen illustrated help topics in four columns, with all shortcut letters visible above the Cancel button.
- `choice_menus/07-help-page.png` shows aligned movement diagrams and readable monospaced commands below the search field, with scrolling instructions and Close visible.

### `classic_keys_screens`

- `classic_keys_screens/01-comma-floor-screen.png` shows four floor stacks opposite three carried armor stacks, with Burdened clearly marked beside the pack heading.
- `classic_keys_screens/02-drop-several.png` shows six illustrated floor rows after dropping two suits, with only splint mail i remaining in the transfer list.
- `classic_keys_screens/03-key-I.png` shows the inventory category question wrapped across two lines and Weapons highlighted above Armor and unknown blessing status.
- `classic_keys_screens/04-key-star.png` shows the long sword selected in the main hand, two inventory cards and a separate six-item floor strip.
- `classic_keys_screens/05-drop-star-list.png` shows the drop question with clearly lettered sword and mail cards, the main hand band and a focused Cancel button.

### `combat_feedback`

- `combat_feedback/01-fight-1.png` shows Brunhild lunging toward the flashing yellow newt while the feed separately reports its miss and defeat.
- `combat_feedback/02-victory.png` shows the newt gone, both scrolls visible and the white dog standing over the still readable upward stair marker.

### `commands_mouse`

- `commands_mouse/01-pile-on-stairs.png` shows Kit standing on the upstairs with separate arrow and stack badges and three clearly illustrated floor entries.
- `commands_mouse/02-equipment.png` shows the Equipment category selected in Commands, with readable action names and corresponding keyboard shortcuts aligned right.
- `commands_mouse/03-gear.png` shows the empty Main hand highlighted beside Kit’s portrait, one identify scroll and three distinct floor stacks.
- `commands_mouse/04-search-by-alias.png` shows the query “grab” narrowing Commands to a single highlighted Pick up result with its comma shortcut.
- `commands_mouse/05-choose-stack.png` shows both food rations selected for pickup while the dagger and three arrows remain unchecked in separate rows.
- `commands_mouse/06-picked-up.png` shows both rations under pack letter g, with only the dagger and three arrows remaining on the floor.

### `compare_gear`

- `compare_gear/01-spear.png` shows the selected orcish spear alongside the equipped long sword with aligned damage ranges for both target sizes.
- `compare_gear/02-extra-dice.png` shows the two-handed sword’s 1–12 and 3–18 damage ranges above the long sword’s values in distinct rows.
- `compare_gear/03-protection.png` shows leather armor providing four total protection versus six for splint mail, with the cloak warning readable above Wear.
- `compare_gear/04-unknown.png` shows unidentified buckled boots with matching artwork and a Wear action while protection values remain hidden.
- `compare_gear/05-worn-cloak.png` shows the worn orcish cloak with zero protection and distinct Take off and Inspect item buttons.
- `compare_gear/06-newt-entry.png` shows the newt corpse lore with the dictionary entry, Macbeth quotation and Back to inventory button fully visible.

### `container_amounts`

- `container_amounts/01-three-stacks.png` shows three checked bag rows with a scroll, four of six arrows and two of three apples selected.
- `container_amounts/02-take-selected.png` shows an apple icon and three-stack drag preview over the teal pack pane, clear of existing rows.
- `container_amounts/03-remaining.png` shows two arrows and one apple left in the bag, with five individually labeled stacks in the pack.
- `container_amounts/04-stash-and-merge.png` shows four darts and five arrows stashed together, leaving one readied dart and one arrow in the pack.
- `container_amounts/05-refused-and-restored.png` shows both cursed loadstones still together in the pack and a gold message explaining the refusal.

### `container_cases`

- `container_cases/01-loot-which.png` shows an unlocked chest and large box with distinct icons, item counts and separate selection boxes.
- `container_cases/02-box-emptied.png` shows zero stacks in the large box and three clear pack rows for the dagger, ration and scroll.
- `container_cases/03-partial-native.png` shows NetHack’s empty box menu with Look inside focused and a separate choice to do nothing.
- `container_cases/04-confused-loot.png` shows the Confused badge above an open box containing a ration and scroll opposite an empty pack.
- `container_cases/05-cursed-bag-after.png` shows three stacks on each side, with tripe, eight arrows and a knife clearly listed in the pack.
- `container_cases/06-bag-exploded.png` shows the map after the explosion, a purple message above the dock and health at 37 of 60.
- `container_cases/07-heavy-take-all.png` shows one splint mail left in the box and a readable warning explaining why only two stacks moved.
- `container_cases/08-second-container.png` shows the second container open with three illustrated items, an empty pack and Close outlined in teal.

### `containers`

- `containers/01-box-underfoot.png` shows separate box and stair markers at Brunhild’s feet, with Open container and Pick up both available.
- `containers/02-container-screen.png` shows four illustrated box contents opposite two pack items, with the cursed dagger clearly labeled in red.
- `containers/03-after-take-out.png` shows the dagger and ration in the pack, leaving the yellow potion and apple in the box.
- `containers/04-after-put-in.png` shows the tin opener above the potion and apple, with three stacks now listed on each side.
- `containers/05-dragging-scroll.png` shows the scroll’s full name and icon over the highlighted box pane, clear of all item rows.
- `containers/06-after-drag.png` shows the scroll at the top of the box and only the dagger and ration in the pack.
- `containers/07-box-emptied.png` shows an empty box with a drag instruction, six legible pack rows and disabled take buttons.
- `containers/08-closed.png` shows the restored dungeon view, four recent item messages and both box actions above the dock.
- `containers/09-known-lock.png` shows the locked chest menu beside Brunhild, with skeleton key highlighted and the weapon requirement visible.
- `containers/10-locked-chest.png` shows a skeleton key confirmation below the chest marker, with Cancel clearly marked as the default.
- `containers/11-single-class-box-emptied.png` shows the empty box opposite two distinctly illustrated scrolls, including one labeled XOR OTA.

### `crash_recovery`

- `crash_recovery/01-title-with-crash.png` shows Recover Crashy focused beside a December 23 timestamp, with the Wizard portrait clear of the title menu.
- `crash_recovery/02-crashed-runs.png` shows two dated Crashy entries with aligned Recover and Discard buttons, highlighting the first recovery action.
- `crash_recovery/03-replace-save-question.png` shows a readable warning comparing today's save with the older checkpoint, with Cancel focused beside Recover anyway.
- `crash_recovery/04-recovered.png` shows the recovery confirmation beneath the menu and Continue highlighted for Crashy beside the matching Wizard portrait.
- `crash_recovery/05-resumed.png` shows Crashy on the upstairs tile at depth two, with matching stair arrows on the map and action button.
- `crash_recovery/06-settings-unreadable.png` shows a gold warning below the title controls explaining that unreadable settings caused defaults to load.

### `creature_spell`

- `creature_spell/01-starting-room.png` shows Kestrel between a sleeping yellow newt, a white kitten and the stairs, with clear status bars and map.
- `creature_spell/02-selected-newt.png` shows the outlined newt beside a legible card identifying its hostile state and westward force bolt direction.
- `creature_spell/03-small-aim.png` shows the larger kitten card clear of its target, while the casting instruction wraps above the controls.
- `creature_spell/04-confirmed.png` shows the dead newt beneath a skull marker, an unharmed kitten and a power reading of two out of seven.

### `creature_status`

- `creature_status/01-asleep.png` shows the yellow newt marked with a blue Z and a matching asleep description beside the firing line.
- `creature_status/02-awake.png` shows the same newt without its sleep badge or asleep description, matching the wake message in the log.
- `creature_status/03-target.png` shows the awake newt’s eastward attack menu beside a clear firing line, with two distinct shooting choices.

### `danger_alerts`

- `danger_alerts/01-fainting-alert.png` shows a red hunger warning and Eat shortcut above the lit room, well clear of both corner panels.
- `danger_alerts/02-narrow-alert.png` shows the warning wrapping cleanly between the expanded character card and minimap with Eat still visible.
- `danger_alerts/03-alert-over-direction.png` shows a compact red warning above the door prompt, with direction arrows surrounding the hero.
- `danger_alerts/04-alert-over-inventory.png` shows the compact warning clear of the inventory frame, with the ration selected and Eat emphasized.
- `danger_alerts/05-after-eating.png` shows a green recovery notice, cleared hunger status and empty quick slot after the ration was consumed.

### `dark_search`

- `dark_search/01-first-try.png` shows single gold strokes in five unexplored squares, leaving the hero and blue passage footprints clear.
- `dark_search/02-three-tries.png` shows five legible ×3 markers and a matching three-turn search message without revealing hidden terrain.
- `dark_search/03-after-search.png` shows the search marks cleared and a gold outline around the footprints beside a readable passage prompt.

### `dark_turn`

- `dark_turn/01-elbow.png` shows Vale at a lit bend, with blue footprints southeast and a matching diagonal direction on the dock.
- `dark_turn/02-around-corner.png` shows Vale around the bend, the room fading behind her and blue footprints pointing east.
- `dark_turn/03-travel-step.png` shows the adjacent corridor outlined in gold and teal, with the minimap confirming one step.
- `dark_turn/04-travel-dark.png` shows a muted cursor over darkness and a legible warning that the unexplored area has no travel path.
- `dark_turn/05-travel-end.png` shows Vale one square farther east, with a readable gold message explaining why travel stopped short.

### `death_screen`

- `death_screen/01-dying.png` shows two hostile ants flanking the hero, a red border and a warning of three remaining hit points.
- `death_screen/02-death-screen.png` shows a single soldier ant epitaph, grayscale portrait and readable final log with the danger overlay cleared.

### `descent`

- `descent/01-level-1.png` shows Indy holding a bullwhip on the first floor, with a white kitten and green creature clearly distinguished.
- `descent/02-dig-direction.png` shows the equipped pick-axe and a digging prompt offering Floor and Cancel above the unobstructed room.
- `descent/03-dig-refused-click.png` shows a red outline on the refused square and readable Direction unavailable feedback beside the map target.
- `descent/04-pad-down.png` shows the digging prompt with RB assigned to Floor and B assigned to Cancel, clear of the stairs.
- `descent/05-level-2-arrival.png` shows Indy arriving at depth two with one lost hit point reported both overhead and in the feed.
- `descent/06-level-2.png` shows the settled room with a glowing fountain, two wooden doors, upstairs and 14 of 15 health.
- `descent/07-level-2-explored.png` shows Indy between a hostile creature and a closed door, with matching directional actions above the dock.
- `descent/08-level-2-overview.png` shows both rooms and connecting passages at reduced scale, with distinct controls for passages, doors and stairs.
- `descent/09-feed-scrolled-back.png` shows earlier digging and fall messages below the overview, plus a readable reminder about two newer entries.
- `descent/10-history-from-feed.png` shows Message history grouping the fall, health loss and five separate door refusals under clearly marked turns.

### `direct_search`

- `direct_search/01-try-again.png` shows Vale beside the resistant closed door with matching Try door again prompts on the map and dock.
- `direct_search/02-tried-search.png` shows eight highlighted neighbors around Vale with the illustrated Hidden doors hint and Walk to wall available.
- `direct_search/03-repeat-here.png` shows three ×3 wall markers, a readable suggestion to try another wall and separate repeat and movement actions.

### `distant_book`

- `distant_book/01-from-a-distance.png` shows a six-step dotted route to a gray spellbook marked with a question mark and separate pickup guidance.
- `distant_book/02-up-close.png` shows the adjacent parchment spellbook with matching tan artwork on the highlighted floor square and inspection panel.
- `distant_book/03-at-feet.png` shows the parchment icon beside Jill’s boot and on Pick up, with the book named in the log.
- `distant_book/04-in-pack.png` shows the same parchment cover in the pack and detail panel with the unknown effect explicitly labeled.

### `documents`

- `documents/01-character-sheet.png` shows Probe's Valkyrie portrait, all six labeled characteristic bars and readable background and status cards in separate columns.
- `documents/02-discoveries.png` shows All selected for 43 known objects, with three columns of crisp weapon icons, appearances and gold stars.
- `documents/03-discoveries-next-tab.png` shows Weapons outlined in teal beside the illustrated grid, with a footer count of 25 out of 43 objects.
- `documents/04-discoveries-appearance.png` shows the focused “runed dagger” query and one starred Elven dagger result with matching artwork and appearance text.
- `documents/05-overview.png` shows the Dungeons of Doom with level one marked “You are here” in a gold frame above Close.
- `documents/06-conduct.png` shows two columns of starred conduct entries with longer challenges wrapping within their cards beside a scrollbar.
- `documents/07-chronicle.png` shows one readable timeline entry recording Probe entering the dungeon on turn one, clear of the Close button.

### `door_junction`

- `door_junction/01-junction.png` shows Kestrel at a junction with a closed door southwest and distinct controls for opening it or running north.
- `door_junction/02-locked.png` shows a clear lock message and Locked door in the previous Open door position, beside the unchanged Run straight control.
- `door_junction/03-door-options.png` shows the outlined southwest door beside a compact menu with Kick it open focused above Look closely.
- `door_junction/04-kick.png` shows the doorway open after the kick, with newly visible floor tiles, a matching message and Kestrel still at the junction.

### `doorways`

- `doorways/01-hero-in-open-door.png` shows Brunhild framed by the doorway masonry, with distinct sleep and trap markers beside the newt.
- `doorways/02-open-door-empty.png` shows the exposed stone arch above Brunhild and a clear line of sight to the gold beyond.

### `drag_cancel`

- `drag_cancel/01-pack-intact.png` shows Dawn’s bow in hand and all twelve arrows still quivered, with distinct Fire and Fire one controls.
- `drag_cancel/02-aim-preview.png` shows a teal firing line two tiles east, an arrow at the target and a clear right-click cancellation hint.
- `drag_cancel/03-map-intact.png` shows the stair badge beside Dawn after cancellation, with twelve arrows on F3 and the counter still at turn one.

### `dungeon_art`

- `dungeon_art/01-mines.png` shows the Gnomish Mines at depth ten, with lanterns and scaffolds framing Lark and a clear white gem badge.
- `dungeon_art/02-mines-overview.png` shows the circled hero and gem in a compact overview, with Pick up, No landmarks yet and Back neatly separated.
- `dungeon_art/03-underworld.png` shows the Gehennom depth banner and illuminated stone tiles against lava cliffs, with the arrival messages readable below.
- `dungeon_art/04-underworld-overview.png` shows the smaller Gehennom overview with Lark centered, the nearby wall visible and the landmark message clear of Back.

### `engrave_word`

- `engrave_word/01-floor.png` shows Isolde’s tile menu beside her sprite, with Engrave here directly below the highlighted Look here action.
- `engrave_word/02-fingertip.png` shows the writing tool prompt with Use bare hands, two list options and a distinct Cancel button.
- `engrave_word/03-suggestion.png` shows an empty inscription field with a visible caret and a separate Elbereth suggestion below.
- `engrave_word/04-ready.png` shows Elbereth in the focused text field with both Cancel and OK clearly visible.
- `engrave_word/05-read-back.png` shows the actual altered inscription in blue above the dock and Isolde still on the same square.

### `equipment_swaps`

- `equipment_swaps/01-compare.png` shows leather armor beside worn splint mail, with aligned protection values, an unknown total and a readable cloak warning.
- `equipment_swaps/02-body-slot.png` shows the selected body slot, six protection from splint mail and a clearly separated leather armor replacement.
- `equipment_swaps/03-swapped.png` shows leather armor equipped under the cloak and an amber warning that armor class weakened from one to five.
- `equipment_swaps/04-dragging-onto-hero.png` shows splint mail over Brunhild’s shoulder, with the body slot outlined and both protection totals visible.
- `equipment_swaps/05-restored-armor.png` shows splint mail restored under the blue cloak and a green armor improvement from five to one.
- `equipment_swaps/06-two-handed-blocked.png` shows a sword and shield equipped, with a clear warning that wielding the quarterstaff requires both hands.
- `equipment_swaps/07-dragging-to-quiver.png` shows the quarterstaff hovering beside the arrow icon in the highlighted quiver, with the destination repeated below.

### `first_adventure`

- `first_adventure/01-fresh-install.png` shows the gold title against a torchlit cavern, with New Adventure focused above Quick Start.
- `first_adventure/02-recommended-hero.png` shows the checked human Valkyrie, a centered portrait and readable first game advice above the equipment preview.
- `first_adventure/03-dwarven-valkyrie.png` shows Elspeth with Dwarf and Lawful highlighted, a distinct portrait and a labeled dwarvish spear.
- `first_adventure/04-arrival.png` shows the illustrated Amulet of Yendor beside the stair objective, with Enter the dungeon clearly focused.
- `first_adventure/05-first-step.png` shows Elspeth west of the stairs, a white kitten and an enemy matching the northeast Attack arrow.
- `first_adventure/06-pack.png` shows four illustrated stacks and legible spear damage, with the next action partly visible below Drop in the scrolling pane.

### `first_spell`

- `first_spell/01-before.png` shows the unarmed Ranger below the gold pile with Cast and Spells both visibly dimmed.
- `first_spell/02-compact.png` shows a compact dock retaining dimmed Cast between Rest and Commands while the greeting wraps cleanly.
- `first_spell/03-book.png` shows the selected blessed spellbook of healing with matching heart icons and a prominent Study button.
- `first_spell/04-learned.png` shows the blue healing confirmation and an active Cast button in its original compact position.
- `first_spell/05-ready.png` shows both spell controls illuminated on the wider dock with the learning message still legible.
- `first_spell/06-cast.png` shows Healing in the casting menu with three available power, five required and a visible 60% failure rate.

### `floor_shortcuts`

- `floor_shortcuts/01-pick-and-pin.png` shows the ration icon over F4, with all three floor stacks and the pinning instructions still visible.
- `floor_shortcuts/02-ready-to-eat.png` shows both rations on F4 with Eat underneath and only the dagger and three arrows remaining on the floor.
- `floor_shortcuts/03-pick-and-equip.png` shows the floor dagger over Main hand and a footer explaining that pickup and equipping take separate actions.
- `floor_shortcuts/04-wielded.png` shows the dagger in Main hand at letter h, with matching artwork in the slot, card and details pane.
- `floor_shortcuts/05-hero-decides-slot.png` shows the arrow icon over the portrait and a readable preview identifying the quiver as the destination.
- `floor_shortcuts/06-quivered.png` shows three arrows in the selected quiver, an empty floor area and separate buttons for single and multiple shots.
- `floor_shortcuts/07-guarded-dagger.png` shows the dagger poised over Main hand, with pickup and equipping clearly distinguished beneath the quick slots.
- `floor_shortcuts/08-stopped-after-pickup.png` shows Nyx still unarmed beside a sleeping creature, with the message explaining why equipping stopped after pickup.

### `follow_passage`

- `follow_passage/01-at-door.png` shows a dotted three-step route through the open arch with Walk to passage beside the footprints.
- `follow_passage/02-passage-actions.png` shows the eastern corridor menu offering Walk to passage and Look closely while leaving the target marker visible.
- `follow_passage/03-choice.png` shows Lark on the threshold with eastern footprints and a clearly labeled Run straight action above the dock.
- `follow_passage/04-stop.png` shows Lark stopped before the second doorway with the winding corridor and cyan descent marker fully visible.

### `food_pickup`

- `food_pickup/01-dagger.png` shows separate dagger and stair markers at Lyra’s feet, with Pick up directly beside My tile.
- `food_pickup/02-ration.png` shows the ration underfoot and Eat from the floor added to the left of the unchanged Pick up button.
- `food_pickup/03-eat-choice.png` shows the outlined ration square above a clear Eat, Skip or Cancel prompt with Skip selected by default.
- `food_pickup/04-picked-up.png` shows the ration recorded under letter h, an empty square beneath Lyra and both floor actions gone.

### `fountain_choice`

- `fountain_choice/01-risk.png` shows the fountain question and a gold monster warning with No clearly marked as the default.
- `fountain_choice/02-declined.png` shows the fountain badge at Liriel’s feet and a readable cancellation message on turn one.
- `fountain_choice/03-native-choice.png` shows the native drink prompt with a red healing potion, its letter and a highlighted Cancel button.
- `fountain_choice/04-bottle.png` shows the selected healing potion with matching art in both panels and Drink highlighted among the actions.
- `fountain_choice/05-drank-potion.png` shows a green health gain above Liriel, full health at fifteen and the fountain action still available.
- `fountain_choice/06-threat.png` shows the adjacent hostile outlined in red, its minimap diamond and an eastward Attack button.
- `fountain_choice/07-all-options.png` shows the fountain menu offering both Drink and Dip while the adjacent hostile remains visible.

### `fresh_loot`

- `fresh_loot/01-from-here.png` shows a highlighted apple pile beside Rune with two known stacks listed clearly as an apple and eleven arrows.
- `fresh_loot/02-on-arrival.png` shows a three-stack badge at Rune’s feet and a matching panel listing the apple, eleven arrows and five newly revealed daggers.
- `fresh_loot/03-picked-up.png` shows five daggers pinned to F6, a readable pickup message and two stacks remaining beneath Rune.

### `gamepad_play`

- `gamepad_play/01-pad-menu.png` shows Resume outlined in teal on the pause menu, with seed 1001 and distinct save and quit buttons.
- `gamepad_play/02-pad-inventory.png` shows the equipped spear selected beside Brunhild’s portrait, with readable damage values and a complete action list.
- `gamepad_play/03-pad-palette.png` shows Look here outlined in teal under Available here, with browsing, selection and cancellation instructions below.
- `gamepad_play/04-pad-safe-stairs.png` shows Brunhild on the up stairs beside a kitten, with A assigned to Search and L3 to My tile.
- `gamepad_play/05-stairs-menu.png` shows Look here focused beside the stair tile, with a separate red warning that leaving ends the run.
- `gamepad_play/06-pad-confirm-leave.png` shows a centered warning about ending the run, with Cancel focused and Save and exit explained.
- `gamepad_play/07-pad-keyboard.png` shows the dust writing prompt with an empty field, Elbereth suggestion, focused q key and clear controller hints.
- `gamepad_play/08-engrave-add-default.png` shows the engraving question with Yes highlighted and explicitly marked Default beside No and Cancel.

### `gray_stones`

- `gray_stones/01-gray-stones-in-pack.png` shows four identical gray stone icons with distinct inventory letters and no hidden identities exposed in the detail pane.
- `gray_stones/02-gray-stone-under-hero.png` shows the dropped gray stone beside Brunhild’s boot, clear of the stair arrow and matching the pickup icon.
- `gray_stones/03-gray-stone-on-floor.png` shows the stone under warm lighting one tile left of Brunhild, with the upward stair arrow still legible.

### `guide_controls`

- `guide_controls/01-trigger.png` shows Nila and her dog under torchlight with Guide RT+X readable and the Inventory X prompt hidden.
- `guide_controls/02-pack.png` shows the focused Pack tab with six illustrated controller tips in two columns and Close B clearly separated.
- `guide_controls/03-controller.png` shows three aligned columns of controller shortcuts with separate prompts for searching ten turns and following a route.
- `guide_controls/04-map.png` shows nine distinct map symbols including the searched wall and colored creature rings above readable controller navigation instructions.
- `guide_controls/05-survival.png` shows eight illustrated Survival tips, with both final descriptions fitting above the Close B button.
- `guide_controls/06-keyboard.png` shows Everyday keyboard and mouse shortcuts in three readable columns with Close Esc in the lower corner.
- `guide_controls/07-classic-keys.png` shows Items and magic selected with every equipment and dungeon command visible through the bottom row.
- `guide_controls/08-list-keys.png` shows separate Look, In a list and Classic columns with legible movement letters and search shortcuts.
- `guide_controls/09-mouse-pack.png` shows mouse instructions for equipping, aiming and swapping letters alongside six crisp item illustrations.

### `guide_photos`

- `guide_photos/01-wall.png` shows Lark beside three marked wall tiles with the illustrated Hidden doors hint and Search again action clearly visible.
- `guide_photos/02-discovery.png` shows the newly revealed wooden door, a matching discovery message and a rightward Open door action.
- `guide_photos/03-doorway.png` shows Lark west of the open arch, with the cyan stair marker and door confirmation both visible.
- `guide_photos/04-crossing.png` shows Lark through the arch in a torchlit alcove with the previous room fading into shadow.
- `guide_photos/05-stairs.png` shows the cyan descent marker beside Lark in the alcove and its matching minimap location.
- `guide_photos/crossing.png` shows the open arch on the left and Lark fully framed on the right beneath warm light.
- `guide_photos/discovery.png` shows a close view of Lark beside the closed wooden door with its dark hinges visible.
- `guide_photos/doorway.png` shows the hero to the left of the open stone arch with the passage clearly visible.
- `guide_photos/stairs.png` shows Lark beside the descending staircase with the complete turquoise arrow visible inside the crop.
- `guide_photos/wall.png` shows Lark facing a gold search stroke on the adjacent wall with no neighboring strokes visible.

### `hero_gear`

- `hero_gear/01-barbarian-weapons.png` shows a selected orc Barbarian beside a full portrait, with both possible starting weapons clearly labeled below.
- `hero_gear/02-wizard.png` shows the human Wizard highlighted, with violet spell art above distinct quarterstaff and magic marker icons.
- `hero_gear/03-gnome-crossbow.png` shows a neutral gnome Ranger with the crossbow and dagger listed beneath the unobstructed portrait.

### `hero_lineup`

- `hero_lineup/01-heroes-01.png` shows Samurai, Barbarians, Monks and a Knight with clearly labeled held items beside matching empty hands.
- `hero_lineup/02-heroes-10.png` shows the Knight and Priests holding shields opposite their weapons, with Wizard staves visible in four comparisons.
- `hero_lineup/03-heroes-19.png` shows gnome and orc Wizards gripping staves beside Rangers with distinguishable standard and elven daggers.
- `hero_lineup/04-heroes-28.png` shows Rangers holding daggers, Rogues wielding short swords and Archeologists carrying coiled whips beside clear empty poses.
- `hero_lineup/05-heroes-37.png` shows four labeled bullwhip comparisons and five club comparisons, with the item art clear of every face.
- `hero_lineup/06-heroes-46.png` shows seven comparisons with a club, four scalpels and two brightly colored slime molds beside empty hands.

### `hero_stances`

- `hero_stances/01-human-armed.png` shows Lark holding a spear and small shield on the stairs, matching the spear named beside the human portrait.
- `hero_stances/02-human-guard.png` shows the spear gone from Lark’s hand, with a round shield still visible and Shield only beside the portrait.
- `hero_stances/03-human-free.png` shows Lark empty handed below the kitten, with Unarmed beside the portrait and a clear warning about weaker armor.
- `hero_stances/04-human-left.png` shows Lark facing left beside the exposed stairs, with a bright dagger aligned to her hand below the kitten.
- `hero_stances/05-human-dagger.png` shows Lark back on the stairs facing right, the dagger clearly visible above the stair arrow and matching Throw icon.
- `hero_stances/06-human-restored.png` shows the shield restored alongside Lark’s dagger, with a green notice reporting armor improvement from ten to six.
- `hero_stances/07-dwarf-armed.png` shows Rowan carrying a round shield and upright spear, with the full Dwarvish spear label visible beside her portrait.
- `hero_stances/08-dwarf-guard.png` shows Rowan holding only a shield above the kitten, with her empty weapon hand clearly visible beside the stair marker.
- `hero_stances/09-dwarf-free.png` shows Rowan without spear or shield and a yellow notice explaining the armor change from six to ten.
- `hero_stances/10-dwarf-left.png` shows Rowan facing left with a silver dagger, leaving the neighboring stair illustration and upward arrow clearly visible.
- `hero_stances/11-dwarf-dagger.png` shows the dagger aligned with Rowan’s hand on the right, its hilt clear of the stair marker below.
- `hero_stances/12-dwarf-restored.png` shows Rowan carrying dagger and shield again, a green armor improvement notice and a separate book badge beneath the kitten.

### `hidden_exit`

- `hidden_exit/01-no-spoilers.png` shows Lark on the only marked staircase, with uninterrupted walls on both maps and only Stairs up listed.
- `hidden_exit/02-walk-to-wall.png` shows a six-step dotted walk ending beside the eastern wall, with the tooltip clear of the route.
- `hidden_exit/03-picture-hint.png` shows a dismissible illustrated Hidden doors hint above the room and three outlined wall tiles beside Lark.
- `hidden_exit/04-search-area.png` shows eight outlined neighbors and a readable one-turn search tooltip beside the targeted wall square.
- `hidden_exit/05-door-found.png` shows a newly visible wooden door, a matching minimap marker and a separate Open door button.
- `hidden_exit/06-extra-search.png` shows two clear ×2 search marks flanking the closed door and another one-turn search in the log.
- `hidden_exit/07-stairs-revealed.png` shows a three-step path through the open doorway to highlighted down stairs with a readable tooltip.
- `hidden_exit/08-go-down.png` shows Lark standing on the down stairs in a lit alcove with the descent button above the dock.
- `hidden_exit/09-next-floor.png` shows the depth two banner, Lark on the up stairs and a yellow creature marked red on the minimap.

### `hint_preferences`

- `hint_preferences/01-muted-action.png` shows Echo in a fully framed room with Walk to wall available and no picture hint displayed.
- `hint_preferences/02-first-hint.png` shows the illustrated Hidden doors hint fitting between the hero card and large minimap, clear of the room.
- `hint_preferences/03-muted.png` shows the Play settings with First-time picture hints set to Off and the adjacent Show again button available.

### `history_search`

- `history_search/01-latest.png` shows the latest turn with teal questions alternating with white replies and 13 entries reported below the scroll area.
- `history_search/02-prologue.png` shows the complete italic prologue above the first welcome message, with the scrollbar at the top.
- `history_search/03-found-phrase.png` shows one matching prologue paragraph with “most powerful” highlighted in gold across a line break.
- `history_search/04-empty-questions.png` shows the Questions filter and retained search phrase, with zero matches, helpful instructions and a disabled Copy shown button.
- `history_search/05-question.png` shows the cleared search field and four teal questions about direction, dropping and wielding under turn one.

### `hud_pickup`

- `hud_pickup/01-at-your-feet.png` shows four illustrated stacks beside the room, matching the count by Lotte’s boot without obscuring the stairs.
- `hud_pickup/02-pick-and-pin.png` shows eleven arrows in a floating card above the highlighted quick slots, with F6 outlined in gold.
- `hud_pickup/03-pinned.png` shows eleven arrows pinned to F6 with Ready visible and three stacks left beneath Lotte.
- `hud_pickup/04-readied.png` shows the same eleven arrows under Fire on F6, with a legible quiver confirmation above the dock.
- `hud_pickup/05-pick-into-pack.png` shows the five daggers hovering above Inventory while three illustrated entries remain visible in the floor panel.
- `hud_pickup/06-single-stack.png` shows a single apple underfoot, a matching drag preview and separate Eat from the floor and Pick up controls.
- `hud_pickup/07-apple-ready.png` shows the red apple pinned to F7 for eating beside the arrows, with the floor marker cleared.

### `hud_sizes`

- `hud_sizes/01-width-1067.png` shows the expanded character panel, door question and large minimap fitting separately above the compact dock.
- `hud_sizes/02-width-1201.png` shows clear gaps on both sides of the door prompt and unobstructed direction arrows around Wilhelmina.
- `hud_sizes/03-width-1391.png` shows Look and Map fitting beside Cast while the full attribute list and prompt remain readable.
- `hud_sizes/04-width-1600.png` shows the complete dock including Spells, a single welcome line and a clear dungeon name above the minimap.
- `hud_sizes/05-compact-status.png` shows the restored keyboard hints and stair badge after cancellation, with My tile and Guide above the dock.
- `hud_sizes/06-resized-pack.png` shows the resized inventory with three pack columns, a selected quarterstaff and its readable damage comparison and actions.

### `identify_pick`

- `identify_pick/01-unknown-effect.png` shows a milky potion marked Effect unknown, with Show identify scroll highlighted above the unaccented Drink action.
- `identify_pick/02-found-scroll.png` shows two uncursed identify scrolls selected, with the Read action highlighted and a separate quantity control for dropping.
- `identify_pick/03-identify-picked.png` shows the emerald potion highlighted among six illustrated choices, with its description and confirmation controls clear below.
- `identify_pick/04-identified.png` shows the unobstructed dungeon and a gold message identifying item h as an uncursed potion of sleeping.

### `inventory_equipment`

- `inventory_equipment/01-inventory.png` shows Brunhild’s portrait beside four stacks, with her equipped spear selected and both damage columns readable.
- `inventory_equipment/02-dagger-selected.png` shows the alternate dagger selected alongside a comparison with the spear and a highlighted swap action.
- `inventory_equipment/03-equipment.png` shows the dagger in the main hand and the spear as alternate, with matching icons in both panels.
- `inventory_equipment/04-shield-slot.png` shows the selected small shield with distinct blessing, enchantment and protection badges above the Take off button.
- `inventory_equipment/05-after-takeoff.png` shows the empty shield slot highlighted and a clear warning that armor class weakened from 6 to 10.
- `inventory_equipment/06-alternate-slot.png` shows the empty alternate slot offering the spare spear while the main hand still displays the dagger.
- `inventory_equipment/07-alternate-set.png` shows the spear filling the alternate slot, the dagger still equipped and a separate Use both weapons action.
- `inventory_equipment/08-spear-selected.png` shows the selected spear above the equipped dagger in the damage comparison, with Read lore visible below.
- `inventory_equipment/09-lookup.png` shows the complete spear lore passage and Mark Twain attribution clear of the focused Back to inventory button.
- `inventory_equipment/10-back-to-spear.png` shows the restored spear selection with its comparison, alternate slot highlight and weapon actions intact.

### `inventory_places`

- `inventory_places/01-inventory-places.png` shows thirteen illustrated stacks with legible equipment locations matching the slots around Brunhild’s portrait.
- `inventory_places/02-chain-mail-detail.png` shows chain mail selected as body armor, with protection values and a readable warning about removing the cloak.
- `inventory_places/03-lamp-actions.png` shows the wielded oil lamp with Light highlighted and Rub clearly separated from the other actions.
- `inventory_places/04-after-rub.png` shows Brunhild holding the lamp above the stair marker, with the result “Nothing happens” visible above the dock.

### `invisibility`

- `invisibility/01-invisible.png` shows a faint portrait and turquoise outline around Ghost, with the stairs visible through the transparent figure.
- `invisibility/02-visible-again.png` shows Ghost and the portrait fully visible again, with the stair badge and the recovery message intact.

### `item_appearances`

- `item_appearances/01-gems-in-pack.png` shows matching green gem artwork alongside distinct red, blue and yellow gems, with the selected gem enlarged at right.

### `item_picks`

- `item_picks/01-look-which-item.png` shows the spear outlined in teal with its right-hand description below the grouped weapon, armor and food icons.
- `item_picks/02-eat-which-item.png` shows the full pack under the eat question, with ration d clearly grouped under Comestibles and Cancel highlighted.
- `item_picks/03-wield-which-item.png` shows two weapon cards labeled Main hand and Alternate, with a separate bare hands shortcut beside Cancel.

### `known_shaft`

- `known_shaft/01-step-choice.png` shows the selected trap door beside Lyra, with Look closely focused and the hazardous step in red.
- `known_shaft/02-native.png` shows a single native warning below both traps, with highlighted Cancel on the left and a readable fall warning.
- `known_shaft/03-my-tile.png` shows Lyra’s tile identified as a hole and a red jump option beneath five clearly separated alternatives.
- `known_shaft/04-risk.png` shows the jump confirmation below the highlighted hero, with the health risk and both buttons fully visible.
- `known_shaft/05-landing.png` shows Lyra near gold at depth two, with nine health remaining and five lost in the feed.
- `known_shaft/06-step-choice.png` shows the trap door outlined beside a compact menu, keeping the stair arrow and orange warnings distinct.
- `known_shaft/07-fallback.png` shows the fallback warning beneath the outlined trap door, with Cancel focused and the risky step in red.
- `known_shaft/08-my-tile.png` shows the hole under Lyra identified again, with Look here selected and Jump down the hole last.
- `known_shaft/09-risk.png` shows the jump warning below Lyra, leaving the selected square and both nearby hazards visible.
- `known_shaft/10-landing.png` shows the depth two banner above the lit room and a five point health loss above the dock.

### `large_documents`

- `large_documents/01-attributes.png` shows Tala's Wizard portrait and six aligned bars, with background and status text in a scrollable right column.
- `large_documents/02-discoveries.png` shows distinct artwork for force bolt, confuse monster, magic missile and sleep beside clearly labeled spellbook appearances.
- `large_documents/03-skills.png` shows three skill columns with illustrated entries, gold diamonds for basic training and separate weapon and spell scrollbars.
- `large_documents/04-conduct.png` shows large starred conduct cards in two columns with wrapped text, a visible scrollbar and an unobstructed Close button.
- `large_documents/05-overview.png` shows an enlarged dungeon overview with the current level clearly marked and the Close shortcut inside the frame.
- `large_documents/06-options.png` shows two columns of labeled options and switches, with Show descriptions and Done below the scrollable settings.
- `large_documents/07-name.png` shows six illustrated naming choices with distinct shortcut letters, readable wrapped captions and a separate Cancel button.
- `large_documents/08-look.png` shows two full rows of illustrated lookup choices above a partially visible third row in the scroll area.
- `large_documents/09-guides.png` shows twelve illustrated help topics in four columns, with readable keyboard letters and Cancel below the grid.
- `large_documents/10-last-guide.png` shows the final Support information card fully outlined in teal beside the license, with Cancel still visible.

### `large_interface`

- `large_interface/01-introduction.png` shows Tala’s quest beside a glowing blue amulet, with readable stair guidance and a clear Enter the dungeon button.
- `large_interface/02-playing.png` shows the wizard and white cat beside the stair badge, with room for the greeting and enlarged Cast button.
- `large_interface/03-inventory.png` shows the selected quarterstaff, both damage columns and the complete action panel beside a scrollable grid of thirteen stacks.
- `large_interface/04-help.png` shows illustrated stair and wall instructions in the scrollable Basics tab, with the search field and Close button unobstructed.
- `large_interface/05-history.png` shows the Book of Thoth prologue wrapping neatly above Tala’s greeting, with all eight message filters legible.
- `large_interface/06-palette.png` shows a focused search field above the illustrated category list, with the warning about leaving the dungeon in red.
- `large_interface/07-settings.png` shows the Play tab with picture hints enabled and clearly separated settings for the current and next game.
- `large_interface/08-game_menu.png` shows Resume outlined above two columns of illustrated actions, with dungeon seed 1001 and distinct save and quit buttons.
- `large_interface/09-transfers.png` shows an empty floor pane opposite eleven pack stacks, with six complete illustrated rows above the fixed controls.
- `large_interface/10-spells.png` shows separate Force bolt and Confuse monster cards with clear Aim and Cast labels, power costs and pin buttons.

### `last_room`

- `last_room/01-ordinary-door.png` shows the first closed door east of Vale with a clear Open door tooltip and matching dock action.
- `last_room/02-ordinary-door.png` shows the second wooden door highlighted across the corridor with an Open door prompt and no search hint.
- `last_room/03-out-of-options.png` shows the Hidden doors illustration above the last room with three wall tiles outlined and Search 10 turns available.
- `last_room/04-the-way-down.png` shows the newly opened third doorway revealing cyan stairs on both maps, with the search hint dismissed.

### `lichen_room`

- `lichen_room/01-no-doors.png` shows Liv on the upstairs square in a sealed room with bright green lichen across the floor.
- `lichen_room/02-first-try.png` shows an illustrated hidden door tip above three first-attempt marks with Next wall available and no counted search.
- `lichen_room/03-new-wall.png` shows three clear ×3 markers, a reminder that doors can remain hidden and the highlighted Next wall button.
- `lichen_room/04-nearby-threat.png` shows Liv beside the lichen with a rightward Attack arrow and matching creature icon replacing search guidance.

### `life_saving`

- `life_saving/01-before-the-lava.png` shows bright lava immediately east of the Valkyrie and a message confirming the life saving amulet is worn.

### `lighten_load`

- `lighten_load/01-loaded.png` shows the yellow burden warning above Brunhild and four illustrated floor stacks in a separate readable panel.
- `lighten_load/02-compare.png` shows three armor choices in the pack opposite four floor items, with the first pack row outlined in turquoise.
- `lighten_load/03-drop-one.png` shows one checked suit of splint mail, a matching selection count and a clearly enabled Drop button.
- `lighten_load/04-lighter.png` shows a green recovery message, five floor stacks and a clear path toward the passage beside Brunhild.

### `locked_door`

- `locked_door/01-locked-door-actions.png` shows Brunhild beside the closed wooden door, with the lock message and separate unlock and kick actions clearly visible.
- `locked_door/02-known-lock.png` shows the outlined door beside a readable three-choice menu with Unlock with lock pick highlighted in teal.
- `locked_door/03-palette-lock-actions.png` shows the Commands panel listing both lock actions under Available here, with the first row clearly focused.
- `locked_door/04-pad-kick-in-palette.png` shows teal focus on Kick it open, with controller navigation instructions and the Cancel button visible below.
- `locked_door/05-unlock-question.png` shows the Unlock it? question beneath the door, with Cancel marked as default and all three answer keys legible.
- `locked_door/06-hero-card-ground.png` shows the expanded hero card identifying the upward staircase while the feed confirms success and Open door becomes available.
- `locked_door/07-pick-dropped.png` shows the dropped lock pick beside Brunhild’s boot, clear of the stair arrow, with Pick up available.
- `locked_door/08-pick-returned.png` shows the recovered lock pick in the feed and the unlock action restored, with only the stair badge remaining.

### `look_and_minimap`

- `look_and_minimap/01-hover-pet.png` shows the highlighted white kitten above a readable tooltip describing its temperament, size and Swap places action.
- `look_and_minimap/02-look-target.png` shows gold brackets framing Brunhild and an unobstructed Look prompt with selection and cancellation controls above the room.
- `look_and_minimap/03-look-result.png` shows the Tame kitten label directly below the pet, matching the feed without obscuring the sprite.
- `look_and_minimap/04-pet-context-menu.png` shows the kitten beside its menu with Swap places selected and the risky Kick it action distinguished in red.
- `look_and_minimap/05-preview-travel.png` shows a four-step teal route west on both maps, leaving the kitten and its stair marker visible.
- `look_and_minimap/06-after-minimap-travel.png` shows Brunhild at the marked destination on turn six, with the route cleared and the kitten beside the stairs.

### `loot_redirect`

- `loot_redirect/01-loot-redirected.png` shows the large box with two distinct scroll icons opposite an empty pack and a clear drag instruction.
- `loot_redirect/02-scroll-taken.png` shows the XOR OTA scroll at letter f while the uncursed identify scroll remains highlighted in the box.
- `loot_redirect/03-carried-sack.png` shows a ration and identify scroll inside the bag, with only the dagger and three apples listed alongside.
- `loot_redirect/04-carried-sack-after.png` shows the dagger alone in the bag and three clearly labeled pack rows for apples, scroll and ration.

### `lost_after_fall`

- `lost_after_fall/01-before-jump.png` shows a white kitten across the room from Liv and a clearly marked red Jump down the hole action.
- `lost_after_fall/02-landing.png` shows Liv on depth two with four health lost and the kitten’s last sighting on depth one clearly recorded.

### `map_gestures`

- `map_gestures/01-survey.png` shows the room panned toward the lower left with Center hero visible and the neighboring newt still asleep.
- `map_gestures/02-zoom.png` shows the enlarged room with a distinct sleeping newt, gold pile and highlighted minimap zoom button.
- `map_gestures/03-overview.png` shows the full known room and western passage above separate Find, Passage, Stairs up and Back controls.
- `map_gestures/04-hero-menu.png` shows Rin’s action menu with the exit warning in red, leaving the newt and minimap unobstructed.

### `map_in_play`

- `map_in_play/01-caught-on-map.png` shows six damage above Sigrun and a one-turn Struggle button beside the landmark controls on the full map.
- `map_in_play/02-pad-struggle.png` shows a controller tooltip naming the bear trap and ration, with matching A prompts for one struggle attempt.
- `map_in_play/03-pickup-on-map.png` shows the escape message and a ration pickup button replacing Struggle, with the map still open.
- `map_in_play/04-collected.png` shows the ration assigned to letter g in the feed, the pickup button gone and the warning triangle intact.

### `map_landmarks`

- `map_landmarks/01-places.png` shows both stair arrows, eastern footprints and two closed doors matching the landmark buttons and minimap.
- `map_landmarks/02-first-door.png` shows teal brackets around the north door and a two-step route ending one square short.
- `map_landmarks/03-passage.png` shows a nine-step dotted path through the eastern arch to the selected footprints, clear of the stair arrow.
- `map_landmarks/04-down.png` shows a five-step route to the down stairs with matching teal arrows on the map and selected button.
- `map_landmarks/05-on-stairs.png` shows Ada on the down stairs at turn six, with the arrow visible and descent offered separately.
- `map_landmarks/06-already-here.png` shows the controller highlighting Stairs down under Ada and a dimmed “You’re here” replacing Travel.
- `map_landmarks/07-pad-return.png` shows the eight-step return route to the gold up arrow and the controller’s separate A travel prompt.
- `map_landmarks/08-walk-to-door.png` shows Ada on the up stairs with a three-step approach to Door 1/2 and keyboard controls restored.
- `map_landmarks/09-beside-door.png` shows Ada directly below the still-closed door with a readable northward Open door action beside My tile.

### `melee_click`

- `melee_click/01-approach.png` shows a sleeping hostile kobold and a dotted two-step approach ending beside it, with the tooltip clear of both sprites.
- `melee_click/02-stick-attack.png` shows Aster beside the sleeping kobold and a leftward Attack prompt with a legible Left stick badge.
- `melee_click/03-attack-command.png` shows the Commands panel listing Attack unarmed with a left arrow under Available here, above the item commands.
- `melee_click/04-attack-action.png` shows the sleeping kobold’s westward action menu beside both sprites, with Attack unarmed highlighted above three alternatives.
- `melee_click/05-blow-1.png` shows a clear Hit label above the awakened kobold, with its sleep marker gone and its missed counterattack logged.
- `melee_click/06-blow-2.png` shows separate Miss and red damage labels above the combatants, with Aster’s health reduced to fifteen.
- `melee_click/07-blow-3.png` shows a gold Hit over the kobold and a green healing number above Aster, matching her restored full health.
- `melee_click/08-afterwards.png` shows the awakened kobold still adjacent after the floating labels clear, with the attack direction and combat messages visible.

### `melee_quiver`

- `melee_quiver/01-friendly-lane.png` shows a confirmation over the dimmed room identifying the peaceful western newt, with Cancel visibly focused.
- `melee_quiver/02-dagger-ready.png` shows Ash holding a dagger, a clear melee tooltip beside the southern newt and twelve arrows still available.
- `melee_quiver/03-attack-options.png` shows a readable action menu prioritizing the dagger attack and stating the turn cost to equip the bow.
- `melee_quiver/04-swap-to-dagger.png` shows Ash wielding the bow and a separate dagger swap option beneath the two firing choices.
- `melee_quiver/05-after-swap.png` shows a dagger in Ash’s hand and status panel, with the bow listed as the alternate weapon.
- `melee_quiver/06-dagger-strike.png` shows a visible Miss label under the southern newt, two directional attack buttons and an unchanged arrow count.

### `mixed_controls`

- `mixed_controls/01-repeat-23.png` shows Repeat 23 above the lit room, with Search, Wait and Cancel shortcuts clearly separated.
- `mixed_controls/02-devices-switched.png` shows the edited count of two, controller cancellation and a readable reminder to finish the current prompt.
- `mixed_controls/03-commands-key.png` shows the focused Commands search field, illustrated categories and a red warning that leaving ends the run.
- `mixed_controls/04-keep-direction.png` shows the Open direction prompt with controller hints and arrows around Kit, leaving the kitten visible.
- `mixed_controls/05-number-pad-12.png` shows Repeat 12 above Num’s starting room, with keyboard shortcuts beside each available choice.
- `mixed_controls/06-pad-step.png` shows Num one square west of the stairs on turn two, with the full keyboard dock restored.

### `mold_room`

- `mold_room/01-no-doors.png` shows a distant rounded green mold with a red ring and matching minimap diamond in the sealed room.
- `mold_room/02-first-try.png` shows the illustrated search hint, fresh wall marks and a distinct ten-turn Search again action beside Next wall.
- `mold_room/03-new-wall.png` shows three ×3 counters below the updated hint with Next wall emphasized and the ten-turn retry still available.
- `mold_room/04-nearby-threat.png` shows Liv facing the adjacent mold with Attack pointing right and the search hint cleared.

### `movement_menu`

- `movement_menu/01-choose.png` shows Walk highlighted in the map menu above Long run and Fight once, with all three lower buttons visible.
- `movement_menu/02-too-far.png` shows a distant square outlined beside a warning that Fight requires a neighboring square.
- `movement_menu/03-guard-kitten.png` shows the kitten highlighted west of Aya, with Cancel focused above the unobstructed target.
- `movement_menu/04-guard-peaceful.png` shows the sleeping lichen outlined north of Aya and a separate confirmation naming it as peaceful.
- `movement_menu/05-hostile.png` shows a red ring under the goblin and a tooltip identifying the hostile target and equipped dagger.
- `movement_menu/06-back-to-walk.png` shows Walk restored on turn two, with Hit above the goblin and confirmation in the message log.
- `movement_menu/07-look.png` shows gold brackets framing Aya under the Look prompt, with readable selection and cancellation keys.
- `movement_menu/08-travel.png` shows the Travel prompt above the highlighted hero, leaving the nearby kitten, lichen and goblin visible.

### `moving_click`

- `moving_click/01-walk.png` shows a teal two-step walking preview from Liv’s stair square to the floor adjoining the eastern wall.
- `moving_click/02-wall-under-pointer.png` shows the newly targeted wall, all eight neighboring squares outlined and a one-turn search preview at turn three.
- `moving_click/03-two-searches.png` shows three wall counters marked ×2, a two-turn search result and the illustrated hidden door hint above the room.

### `music`

- `music/01-oracle.png` shows the Oracle amid four bright fountains, with the adjacent Valkyrie and southeast Chat action clearly visible.
- `music/02-mines-calm.png` shows a lit patch in the Gnomish Mines with matching white gem icons underfoot and beside Pick up.
- `music/03-sokoban.png` shows Sokoban’s boulders, a line of marked pits, and separate east and south push controls beneath the board.
- `music/04-medusa.png` shows Medusa beside the Valkyrie, with distinct statue and stair badges below her and a southeast Attack button.
- `music/05-now-playing.png` shows the Audio tab with readable volume levels, enabled sound switches and dungeon-calm-t2-s30488 beside Reject this take.
- `music/06-rejected.png` shows dungeon-calm-t1-s29479 in gold above the previous take, now clearly labeled Last rejected in a separate row.
- `music/07-tense.png` shows two hostile ants flanking the hero beneath a prominent red warning with three hit points remaining.
- `music/08-tombstone.png` shows Music’s grayscale portrait beside the soldier ant death summary, six statistics and a readable Last moments transcript.

### `native_pickup`

- `native_pickup/01-pickup-list.png` shows the unchecked arrow, dagger and ration rows, with controller instructions above and Pick up disabled below.
- `native_pickup/02-two-arrows.png` shows the checked arrow stack set to two, matching the footer count and enabled Pick up button.
- `native_pickup/03-another-stack.png` shows two rations selected beneath one remaining arrow and a dagger, with mouse and keyboard instructions.
- `native_pickup/04-picked-up.png` shows the dagger pickup message and two remaining stacks marked beside the hero and above the dock.

### `natural_exit`

- `natural_exit/01-depth-three.png` shows Indy on depth three beside gold and an unknown bottle, with four lost health points reported below.
- `natural_exit/02-natural-hint.png` shows the illustrated hidden door hint above five outlined wall tiles, leaving the potion and trap warning visible.
- `natural_exit/03-working-around.png` shows five legible ten-attempt tallies around Indy, an updated hint explaining retries and a highlighted Next wall button.
- `natural_exit/04-outcome.png` shows a newly discovered closed door above Indy, matching the minimap marker, discovery message and northward Open door action.

### `object_art`

- `object_art/01-scale-and-alpha.png` shows eight labeled sprites over stone and checkerboard backgrounds, with clean edges and three smaller sizes beneath each pair.

### `options_page`

- `options_page/01-options.png` shows General, Behavior and Map sections in two columns, with autopickup enabled and Show descriptions visible below.
- `options_page/02-options-described.png` shows autopickup switched off and separate help lines for automatic pickup and its exceptions beneath the respective labels.

### `oracle`

- `oracle/01-oracle.png` shows the Oracle’s cockatrice advice in four legible lines on pale parchment, with Continue clearly highlighted below.

### `overview_branches`

- `overview_branches/01-overview-branches.png` shows separate columns for the Dungeons of Doom and Gnomish Mines, with the current level highlighted at depth ten.

### `pack_amounts`

- `pack_amounts/01-choose-four.png` shows a drop quantity of four while the quiver card and F3 shortcut both still show twelve arrows.
- `pack_amounts/02-drag-four.png` shows the arrow over the highlighted floor area, with matching Drop 4 labels and twelve arrows in the original stack.
- `pack_amounts/03-eight-left.png` shows four arrows on the floor and eight remaining on the quiver card, in the details pane and on F3.
- `pack_amounts/04-one-ready.png` shows Ari holding the bow, with one arrow on F3 and separate arrow and stair badges at her feet.

### `pack_positions`

- `pack_positions/01-before.png` shows six distinct inventory cards, with two arrows between the equipped bow and dagger and two rations fourth.
- `pack_positions/02-empty-quiver.png` shows Quiver empty in the feed and a vacant quick slot beside the two remaining rations.
- `pack_positions/03-vacancy.png` shows the empty second slot between bow and dagger, with both potions still in the second row.
- `pack_positions/04-skip-gap.png` shows the dagger outlined across the gap, Wield highlighted and the matching dagger name in the footer.
- `pack_positions/05-in-hand.png` shows the dagger in Lyra’s hand and portrait panel, with two rations still pinned below.

### `pack_scrolling`

- `pack_scrolling/01-top.png` shows the top of a two-column pack, with a selected quarterstaff and the full cloak name across two lines.
- `pack_scrolling/02-holding-at-bottom.png` shows the dragged quarterstaff over the final magic marker card and an unobstructed hint to swap letters a and m.
- `pack_scrolling/03-holding-at-top.png` shows the marker at the top in slot a, with the held quarterstaff and reverse swap hint visible.
- `pack_scrolling/04-pointer-menu.png` shows the magic marker menu fully inside the window, beside the details panel and above the bottom instructions.
- `pack_scrolling/05-filter.png` shows a single matching cloak, its burgundy icon and full protection details beside the focused search field.
- `pack_scrolling/06-no-results.png` shows zero matches for cloakx, an empty grid and a visible Show all items button to restore the pack.

### `pack_workflow`

- `pack_workflow/01-one-workspace.png` shows Kit’s portrait, equipment, quick slots, floor stacks and selected identify scroll together with clearly separated item actions.
- `pack_workflow/02-floor-to-pack.png` shows a dragged dagger above the teal pack area while the scroll filter and eligible gear slots remain visible.
- `pack_workflow/03-pin-dagger.png` shows the selected dagger hovering over F6, with its base damage and weapon actions clearly separated on the right.
- `pack_workflow/04-equip-in-hand.png` shows the dagger over Main hand with a matching equip instruction and its Wield shortcut now on F3.
- `pack_workflow/05-equipped.png` shows the dagger marked Main hand in both equipment and pack, with Put away and Inspect item available.
- `pack_workflow/06-hand-to-pack.png` shows the equipped dagger dragged over the highlighted pack, with a footer explaining how to remove equipment.
- `pack_workflow/07-hud-ready.png` shows unarmed Kit beside separate pile and stair badges, with the dagger shortcut offering Wield on F3.
- `pack_workflow/08-hud-verb-changed.png` shows Kit holding the dagger on the map, matching the hero card and updated F3 Throw action.
- `pack_workflow/09-reorder-on-hud.png` shows the dagger shortcut being dragged from F3 toward F6 with other available slots highlighted and cancellation instructions visible.
- `pack_workflow/10-aim.png` shows a clear eastward throwing line and highlighted target beneath separate Ceiling, Floor and Cancel controls.
- `pack_workflow/11-drop-on-floor.png` shows the dagger drag preview above the arrows icon in the highlighted floor strip, with the quantity still readable.
- `pack_workflow/12-back-on-floor.png` shows the dagger restored to the floor beside rations and arrows, an empty hand and five empty shortcuts.

### `pad_actions`

- `pad_actions/01-box-actions.png` shows separate chest and stair markers at Morwen’s feet, with A assigned to the locked chest.
- `pad_actions/02-use-key.png` shows Unlock with skeleton key highlighted beside Morwen, with the melee weapon requirement visible on the disabled row.
- `pad_actions/03-confirm.png` shows the full unlock question above three distinct answers, with Cancel marked as the default and controller hints below.
- `pad_actions/04-unlocked.png` shows the success message on turn two and a clearly labeled Open container button carrying the A badge.
- `pad_actions/05-contents.png` shows a focused dagger above a gunyoki, three illustrated pack rows and legible controller instructions for taking items.
- `pad_actions/06-taken.png` shows the dagger in pack slot i and teal focus on the sole gunyoki remaining in the chest.

### `pad_alignment`

- `pad_alignment/01-monk.png` shows Elspeth as a human Monk with Female focused in teal and Neutral selected in gold.
- `pad_alignment/02-alignment.png` shows teal controller focus on Chaotic while Neutral retains its gold selection beside the Monk portrait.
- `pad_alignment/03-arrival.png` shows Elspeth’s Monk introduction with glowing amulet art, a clear stair objective and Enter the dungeon focused.

### `pad_door`

- `pad_door/01-two-choices.png` shows Rowan beside a closed wooden door, with the lock message and Unlock or kick shortcut visible above the dock.
- `pad_door/02-pick-or-kick.png` shows the outlined doorway beside a menu highlighting Unlock with lock pick above the separate kick option.
- `pad_door/03-kick-ready.png` shows the dropped lock pick beside the stair marker, with A offering a kick and L3 offering pickup.
- `pad_door/04-choose-kick.png` shows Kick it open highlighted in teal beside the intact door, with Look closely and Close still available.
- `pad_door/05-result.png` shows the intact door on turn three, a gold Still locked notice and the kick shortcut ready again.

### `pad_first_run`

- `pad_first_run/01-guide-return.png` shows the title screen with teal focus returned to Field guide against a blue cavern and illuminated castle.
- `pad_first_run/02-hero-chooser.png` shows the checked Valkyrie role, Morwen’s portrait, neutral alignment and distinct spear and shield previews.
- `pad_first_run/03-role-focus.png` shows the teal focus outline on Samurai while the gold check and central portrait still identify Valkyrie.
- `pad_first_run/04-samurai.png` shows Samurai selected with a matching armored portrait, lawful alignment and labeled katana and yumi previews.
- `pad_first_run/05-introduction.png` shows Anwen’s illustrated introduction with the Amulet of Yendor, the stairs objective and Enter the dungeon focused.
- `pad_first_run/06-overview.png` shows Anwen selected on the stairs, with a readable action tooltip beside the room and three marked passages.
- `pad_first_run/07-history-focus.png` shows Message history outlined in teal on the pause menu, with the complete dungeon seed visible below.
- `pad_first_run/08-history.png` shows the full prologue and first welcome message beneath the history filters, with Close B clearly focused.

### `pad_fountain`

- `pad_fountain/01-fountain.png` shows matching fountain artwork at Astrid’s feet and on the L3 button, with A still assigned to Search.
- `pad_fountain/02-options.png` shows Drink from fountain highlighted above Dip into fountain in a menu that leaves Astrid’s entire square visible.
- `pad_fountain/03-travel.png` shows a destination one step east on both maps, with clear D-pad instructions and separate Travel and Cancel buttons.

### `pad_gear`

- `pad_gear/01-shield.png` shows teal focus on the worn shield, with its matching pack icon and three readable protection and enchantment badges.
- `pad_gear/02-take-off.png` shows Take off outlined in teal, matching the controller hint below the inventory and leaving Inspect item visible.
- `pad_gear/03-replace.png` shows an empty shield slot, the weaker armor rating in amber and the same shield ready to equip.
- `pad_gear/04-equipped.png` shows the shield back in its focused slot, a green armor improvement from ten to six and confirmation below.

### `pad_lore`

- `pad_lore/01-amulet.png` shows distinct oval and hexagonal amulets, the oval selected and controller focus on Put on.
- `pad_lore/02-lore.png` shows the teal focus frame on Read lore and a matching controller hint beneath the inventory.
- `pad_lore/03-reader.png` shows the full amulet passage and attribution with generous spacing above the Back to inventory button.
- `pad_lore/04-return.png` shows focus restored to Read lore for the oval amulet with its effect still unknown.
- `pad_lore/05-risk.png` shows the choking and curse warning over dimmed inventory, with Cancel focused beside the red Put on action.

### `pad_magic`

- `pad_magic/01-cast-key.png` shows the RT+RB Cast shortcut above a clear wand icon, with full power and the kitten nearby.
- `pad_magic/02-effect.png` shows teal focus around Force bolt, its damage description and the separate Protection card with a shield icon.
- `pad_magic/03-spellbook.png` shows the spell reordering instruction above two illustrated spells with Sort and highlighted Close buttons below.
- `pad_magic/04-point.png` shows eight direction markers around the wizard and readable gamepad controls for vertical aim, self and cancellation.

### `pad_map`

- `pad_map/01-browse.png` shows a highlighted wall with the controller’s search preview, three passage markers and a separate landmark row.
- `pad_map/02-walk-here.png` shows the controller’s three-step Walk here prompt beside a clear dotted route west from Brunhild.
- `pad_map/03-arrival.png` shows Brunhild and her cat side by side at turn four, with normal movement controls restored.
- `pad_map/04-swap-back.png` shows the spear highlighted in Quick Items and Swap to spear while the status panel lists the dagger.
- `pad_map/05-inspect-weapon.png` shows the alternate spear selected, with readable base damage comparisons against the equipped dagger and a dedicated swap action.

### `pad_pickup`

- `pad_pickup/01-floor-options.png` shows separate L3 Food options and A Pick up prompts, with the stack count distinct from the stair badge.
- `pad_pickup/02-food-focus.png` shows a teal border and A prompt on Eat from the floor, above the red exit warning.
- `pad_pickup/03-two-arrows.png` shows two of three arrows selected on the floor, matching the controller hint and Pick up button.
- `pad_pickup/04-one-left.png` shows one arrow focused on the left and two beside the scroll in the pack, with matching icons.

### `pad_ranger`

- `pad_ranger/01-enabled.png` shows the checked Ranger role, human portrait and teal focus on Male while Female remains selected in gold.
- `pad_ranger/02-elf.png` shows the elven Ranger portrait, matching bow and dagger labels, and Chaotic selected with other alignments dimmed.
- `pad_ranger/03-gno.png` shows the gnome portrait and crossbow preview, with Gnome clearly focused and Neutral selected in gold.
- `pad_ranger/04-neutral.png` shows teal focus on Neutral between disabled alignments, with the Ranger description and both equipment previews fully visible.

### `pad_search`

- `pad_search/01-sealed.png` shows an illustrated Hidden doors hint, a two-step route north and the RT+Y shortcut for Walk to wall.
- `pad_search/02-walk.png` shows Walk to wall focused first in Commands, with the red dungeon exit warning and controller instructions clearly separated.
- `pad_search/03-beside-wall.png` shows Aster beside three outlined wall tiles and a highlighted Search 10 turns button with the RT+A shortcut.
- `pad_search/04-confirm-search.png` shows Search 10 turns focused at the top of Commands, with Next wall directly beneath and Cancel visible.
- `pad_search/05-marked.png` shows three ten-attempt marks, a dotted route east and an illustrated reminder that a door can still be hidden.
- `pad_search/06-effort.png` shows a wall inspection label reporting ten turns searched between the illustrated hint and the marked wall.
- `pad_search/07-door.png` shows a newly revealed door northeast of Aster, a matching Open door arrow and a clear discovery message.
- `pad_search/08-route-ended.png` shows No route here below the discovery message while the door stays closed and Aster remains on turn 44.

### `pad_shortcuts`

- `pad_shortcuts/01-fire.png` shows the Fire slot outlined in turquoise, a distinct arrow icon and a readable warning about firing several arrows.
- `pad_shortcuts/02-wand.png` shows the selected wand of digging with its colorful icon, remaining charges and cost clearly visible below.
- `pad_shortcuts/03-inspect.png` shows the inventory focused on the digging wand, with separate icons for both wands and readable action choices.
- `pad_shortcuts/04-action.png` shows the Zap action outlined in turquoise while a gold border preserves the selected wand in the inventory grid.
- `pad_shortcuts/05-repinned.png` shows the digging wand restored to the second slot, with the focused Unpin button matching the controller hint.
- `pad_shortcuts/06-empty.png` shows the empty third slot selected, a centered assignment instruction and a visibly disabled Inspect button.
- `pad_shortcuts/07-assign.png` shows the light wand selected and previewed in slot three, with the pin and cancellation controls clearly separated.
- `pad_shortcuts/08-pinned.png` shows the light wand at full brightness beside the digging wand, with a legible confirmation below both shortcuts.
- `pad_shortcuts/09-aim.png` shows controller aiming directions around Ari with twelve arrows remaining and four unobstructed options above the room.
- `pad_shortcuts/10-fired.png` shows an arrow on the eastern floor and eleven remaining in the shortcut, with normal controller prompts restored.

### `pad_small_pack`

- `pad_small_pack/01-floor-control.png` shows teal focus on Pick up & drop below the single pack row while bow details remain readable.
- `pad_small_pack/02-back-in-pack.png` shows focus on the middle arrow stack, with the matching quiver icon, twelve arrows and legible item actions.

### `paired_weapons`

- `paired_weapons/01-spare.png` shows Hiro holding only his katana beside the stair badge, with the spare blade in Swap.
- `paired_weapons/02-use-both.png` shows the alternate wakizashi selected in equipment, with Use both weapons clearly separated from Swap and Inspect.
- `paired_weapons/03-paired.png` shows both blades in Hiro’s hands, paired icons in the status panel and a matching combat message.
- `paired_weapons/04-off-hand.png` shows the wakizashi labeled Off hand, with separate choices to swap hands or use the main weapon alone.
- `paired_weapons/05-one-blade.png` shows Hiro holding only the katana again, with a matching status icon and a readable confirmation message.

### `partial_pickup`

- `partial_pickup/01-floor-before.png` shows three suits of splint mail and a dagger underfoot, with Burdened highlighted above three carried suits.
- `partial_pickup/02-lifting-question.png` shows the full lifting question beneath Brunhild, with separate Yes and No options and Cancel marked as default.
- `partial_pickup/03-after-partial-pickup.png` shows two suits remaining underfoot, the dagger and another suit in the pack, and a readable Stressed warning.
- `partial_pickup/04-stopped-pickup.png` shows both remaining suits untouched and a gold message distinguishing the declined pickup from the unattempted one.

### `passage_choices`

- `passage_choices/01-two-ways.png` shows blue footprints at both corridor ends and separate buttons to run east or step west.
- `passage_choices/02-forward-1.png` shows Lyra facing west on turn two, with Turn back pointing east beside the unchanged westward step.
- `passage_choices/03-forward-2.png` shows the extended corridor on turn three, with both footprints visible and the leftward step still beside My tile.
- `passage_choices/04-turn-around.png` shows the newly revealed bend and a single rightward Turn back button on turn four.
- `passage_choices/05-choose-direction.png` shows the eastern footprints outlined beside a readable route menu with Walk to passage focused.
- `passage_choices/06-return.png` shows Lyra facing the eastern footprints on turn ten, with the rightward step available again.

### `passage_limit`

- `passage_limit/01-ordinary.png` shows Vale outside the doorway, with blue footprints down the corridor and Walk to bend pointing southeast.
- `passage_limit/02-bend-route.png` shows a dotted teal route ending around the footprints and a two step preview on the minimap.
- `passage_limit/03-bend-end.png` shows Vale at the bend on turn eight with the previous route cleared and footprints by the next doorway.
- `passage_limit/04-number-pad.png` shows Walk to bend pointing south along the lit passage, with blue footprints visible near the lower corner.

### `paused_exit`

- `paused_exit/01-before.png` shows Vale in the second room on turn thirteen with both doorways open and no hint displayed.
- `paused_exit/02-idle-help.png` shows the illustrated search hint and Walk to wall action while Vale remains still on turn thirteen.
- `paused_exit/03-one-time.png` shows the same room after dismissal with Walk to wall still available and no repeated illustration.

### `pet_dead_end`

- `pet_dead_end/01-end.png` shows Lyra at a narrow dead end, with a clearly visible white kitten between her and the stairs.
- `pet_dead_end/02-search-or-swap.png` shows a search preview extending into darkness, an illustrated hint and separate Swap places and Search 10 turns choices.
- `pet_dead_end/03-back-to-room.png` shows Lyra on the room side of the kitten, with a swap confirmation and updated minimap positions.
- `pet_dead_end/04-kitten-asleep.png` shows a visible sleep marker beside the kitten and the ten-turn search option without a swap action.
- `pet_dead_end/05-search-on-map.png` shows one mark on each of seven stone squares and a tooltip explaining a passage could still be hidden.
- `pet_dead_end/06-counted-misses.png` shows eleven attempts on each stone square, the awakened kitten and a suggestion to try a room wall.
- `pet_dead_end/07-swap-kitten.png` shows a highlighted kitten and readable tooltip identifying it as tame and offering to swap places.
- `pet_dead_end/08-swapped.png` shows Lyra west of the kitten on both maps and a clear swap confirmation above the dock.

### `pet_separated`

- `pet_separated/01-last-floor.png` shows Lark on depth two with a gold notice identifying depth one as the kitten’s last known floor.
- `pet_separated/02-return.png` shows the kitten visible again across the room, with Wait for kitten and Go down alone clearly separated.

### `pet_sight`

- `pet_sight/01-beside.png` shows a sleeping white dog immediately west of Sigrun, with its green ring distinct from the hero’s marker.
- `pet_sight/02-infravision.png` shows the dog visible through infravision two squares away, with a clear green ring and no duplicate paw.

### `pet_stairs`

- `pet_stairs/01-downstairs.png` shows Brunhild on the downward stairs across from a white kitten, with separate wait and solo descent choices.
- `pet_stairs/02-pad-wait.png` shows controller hints assigning L3 to Wait for kitten and A to Go down alone, both clearly legible.
- `pet_stairs/03-wait-selected.png` shows Wait for kitten highlighted in teal on the staircase menu, leaving the hero and kitten fully visible.
- `pet_stairs/04-pet-actions.png` shows the selected kitten beside a menu offering Walk alongside, Name pet and Look closely on turn two.
- `pet_stairs/05-name-kitten.png` shows Miso in the focused naming field with a kitten icon, clear Cancel and OK buttons and the selected pet above.
- `pet_stairs/06-miso.png` shows a dotted four-step route ending beside Miso, whose new name appears in both the tooltip and wait action.
- `pet_stairs/07-together.png` shows Miso beside Brunhild on turn four and a single Go down the stairs action without the separation warning.
- `pet_stairs/08-waiting-below.png` shows the kitten just north of Brunhild at depth two, with matching upward arrows on the stairs and dock.

### `pickup_drag`

- `pickup_drag/01-floor.png` shows two rations, a dagger and three arrows opposite the identify scroll, with each quantity control clear of the artwork.
- `pickup_drag/02-all-picked-up.png` shows an empty floor pane and four distinct pack rows, with the original icons and counts intact.

### `polymorph`

- `polymorph/01-polymorphed.png` shows matching fire elemental artwork on the dim map and portrait, with Blind and Flying badges.
- `polymorph/02-without-legs.png` shows the remembered floor menu offering Step here and Look closely, with Kick absent for the elemental.
- `polymorph/03-character-sheet.png` shows the elemental portrait beside readable attributes and a scrollable status list confirming flight and innate blindness.
- `polymorph/04-own-form.png` shows the restored Valkyrie portrait and sprite, a lit room and separate notices for sight and weaker armor.
- `polymorph/05-legs-restored.png` shows Kick restored beneath Look closely in the adjacent floor menu, clear of the human sprite.

### `portrait_gallery`

- `portrait_gallery/01-portraits-01.png` shows five dwarves and four elves with clean edges on stone and checks, including fine bows and pickaxes.
- `portrait_gallery/02-portraits-10.png` shows two elf wizards and seven gnomes, with distinct purple effects and clean silhouettes against both backgrounds.
- `portrait_gallery/03-portraits-19.png` shows three gnomes and six humans with legible labels and clear outlines around books, axes and clubs.
- `portrait_gallery/04-portraits-28.png` shows nine human portraits with intact sword tips, flowing robes and bowstrings above separate caption bands.
- `portrait_gallery/05-portraits-37.png` shows human rogues, samurai and tourists among nine figures, with dark cloaks clearly outlined on both backgrounds.
- `portrait_gallery/06-portraits-46.png` shows a human wizard and eight orcs, with axes, bows and magical flames contained within each labeled pair.
- `portrait_gallery/07-gear-medallions.png` shows all 54 faces framed in six evenly spaced rows of gold medallions against a dark background.
- `portrait_gallery/08-hero-cards.png` shows 54 distinct upper body portraits in separate cells, with each face visible above the card crop.

### `potion_stack`

- `potion_stack/01-two-unknown.png` shows two cursed yellow potions in slot h with matching bottle art, an unknown effect and an unhighlighted Drink action.
- `potion_stack/02-discovered.png` shows the healing discovery beneath You feel better in the message feed, clear of the dock and map.
- `potion_stack/03-one-known.png` shows one cursed Potion of healing in slot h, with matching red bottle icons and a readable Heals less warning.

### `prayer_choice`

- `prayer_choice/01-prayer.png` shows the prayer warning, full health and prayer history above Yes and the clearly marked default No.
- `prayer_choice/02-prayer-fallback.png` shows a compact prayer confirmation with the three-turn risk legible above outlined Cancel and red Pray buttons.

### `prompt_search`

- `prompt_search/01-choose-item.png` shows a searchable drop list with six complete illustrated rows and three accessible buttons along the bottom.
- `prompt_search/02-no-match.png` shows the focused search term typo, a clear field button and a Show all option below the empty result.
- `prompt_search/03-marker.png` shows one teal outlined magic marker result retaining its purple icon, original inventory letter m and twenty charges.
- `prompt_search/04-dropped.png` shows the dropped marker beside the hero’s boot, separate from the stair arrow and matching the pickup icon.

### `push_boulder`

- `push_boulder/01-approach.png` shows a two-step dotted route stopping short of the highlighted boulder, with a walking prompt beside the rock.
- `push_boulder/02-beside.png` shows Aster beside the boulder, with an eastward push arrow and the tooltip placed below the attempted path.
- `push_boulder/03-push-action.png` shows the boulder menu highlighting Push boulder above Kick and Look closely, with the eastward arrow unobstructed.
- `push_boulder/04-moving.png` shows the displaced boulder beneath a floating Pushed label, with Aster alongside and the movement confirmed in the feed.
- `push_boulder/05-pushed.png` shows the boulder farther east, a fresh push preview above the newly visible down stairs and an unobstructed tooltip.

### `quick_aim`

- `quick_aim/01-pet-protected.png` shows the kitten outlined in red with a clear warning that releasing the dagger here cancels.
- `quick_aim/02-off-axis.png` shows a red square beyond the goblin and explicit instructions to aim straight or diagonally.
- `quick_aim/03-throw-east.png` shows the goblin highlighted in teal and a matching prompt to release the dagger eastward.
- `quick_aim/04-thrown.png` shows Aya unarmed on turn two, F7 empty and the dagger hit confirmed in the feed.

### `quick_items`

- `quick_items/01-choose-quick-item.png` shows the selected oil lamp and an F7 preview, with clear options to pin Light or cancel selection.
- `quick_items/02-lamp-pinned.png` shows the lamp pinned to F7, confirmed by the footer, the Light shortcut and the available Unpin button.
- `quick_items/03-lamp-on.png` shows a lit lamp icon above Snuff on F7, a brighter western passage and a readable confirmation message.
- `quick_items/04-lamp-off.png` shows the passage dimmed again with blue footprints visible, the lamp off message and Light restored on F7.

### `quick_start`

- `quick_start/01-guide-before-play.png` shows the Field guide over the dimmed title screen, with three illustrated lessons and the permanent death warning visible.
- `quick_start/02-quick-start.png` shows Ysolde’s introductory quest card, placing the stair objective beside the glowing amulet and highlighting Enter the dungeon.
- `quick_start/03-ready-to-play.png` shows Ysolde and her white kitten on depth one, with three passage markers and a leftward step suggestion.

### `ranged_actions`

- `ranged_actions/01-close-choice.png` shows the sleeping newt directly south highlighted beside a tooltip offering fire or strike.
- `ranged_actions/02-vertical-targets.png` shows separate Ceiling and Floor buttons above the room, with twelve arrows ready and direction markers around Ash.
- `ranged_actions/03-close-quarters.png` shows the southern newt outlined beside a menu with distinct Fire arrows, Fire one and Bash with bow options.
- `ranged_actions/04-line-of-fire.png` shows a dashed line reaching the eastern newt and a tooltip positioned beyond the highlighted target.
- `ranged_actions/05-choose-attack.png` shows the target and firing line unobstructed beside the eastern attack menu with Fire arrows focused.
- `ranged_actions/06-shot.png` shows ten arrows remaining and an awake eastern newt after the feed reports one hit and one miss.
- `ranged_actions/07-swapped.png` shows the bow back in hand, dagger on the Swap button and two directional Fight choices.
- `ranged_actions/08-multiple-targets.png` shows the nearer eastern newt highlighted under a matching tooltip, with separate east and south Fight buttons.
- `ranged_actions/09-one-arrow.png` shows the compact room and a visible eastern firing line beside separate Fire arrows and Fire one options.
- `ranged_actions/10-one-spent.png` shows eleven arrows left on turn two, with a wake message and the eastern newt’s sleep marker gone.

### `ranged_preview`

- `ranged_preview/01-blocked-by-friend.png` shows a gold line stopping at the marked friendly newt, with a warning beside the distant hostile target.
- `ranged_preview/02-approach.png` shows Move closer to attack highlighted beside the western target, leaving the intervening creature and gold cross visible.
- `ranged_preview/03-move-into-line.png` shows an eastward step arrow and a dashed diagonal preview from that square to the highlighted sleeping newt.
- `ranged_preview/04-bad-angle.png` shows an Out of line warning beside the upper newt and clear aiming instructions with one arrow left.
- `ranged_preview/05-blocked-shot.png` shows the Shot blocked warning with a gold cross marking the friendly creature between Ash and the target.
- `ranged_preview/06-protect-ally.png` shows Cancel focused beside Attack in a confirmation identifying the outlined western newt as peaceful.
- `ranged_preview/07-clear-shot.png` shows an unobstructed teal line east to the sleeping newt, with the cancellation hint beside the target.
- `ranged_preview/08-empty.png` shows the missed shot and gold Quiver empty notice above the vacant F3 slot, with pickup still available.
- `ranged_preview/09-arrows-back.png` shows eleven arrows restored to the Fire slot, matching the quiver message and clearing the empty warning.
- `ranged_preview/10-line-up.png` shows the highlighted sidestep option beside a matching east arrow and unobstructed diagonal preview toward the sleeping newt.
- `ranged_preview/11-in-line.png` shows Ash east of the stairs with a direct northeast firing line and all eleven arrows still ready.

### `rest_feedback`

- `rest_feedback/01-recovered.png` shows five recovered health points above Aria and a matching twenty-turn rest summary, clear of the action dock.
- `rest_feedback/02-interrupted.png` shows Aria surrounded by four hostiles, with two jackal bites and the interrupted rest count legible above the dock.

### `revisit_walls`

- `revisit_walls/01-marked-walls.png` shows search marks around the entire room, with ten and twenty attempts readable beside Lark and both retry choices visible.
- `revisit_walls/02-second-pass.png` shows Lark farther down the west wall beside three ten-attempt marks, with Search again highlighted above the dock.
- `revisit_walls/03-repeat-tally.png` shows a one-turn search tooltip beside three twenty-attempt counts, clearly distinguishing the separate ten-turn search button.
- `revisit_walls/04-look-at-wall.png` shows a concise inspection label reporting twenty turns beside the selected wall, leaving Lark and the search counts unobstructed.
- `revisit_walls/05-try-again.png` shows three counts advancing to twenty-one and a clear reminder that marked walls can still hide doors.

### `ring_finger`

- `ring_finger/01-ring-finger-question.png` shows a readable ring question with separate right and left hand shortcuts and a teal outline around Cancel.

### `route_hints`

- `route_hints/01-open-passage.png` shows a six-step dotted route through the open doorway to blue footprints, with its label clear of the passage.
- `route_hints/02-diagonal-doorway.png` shows the illustrated straight-step instruction between the corner panels while Lark stands diagonally beside the open doorway.
- `route_hints/03-known-descent.png` shows teal stairs in the lit chamber and gold stairs in the dimmer room, with corresponding minimap arrows.
- `route_hints/04-minimap-stairs.png` shows a three-step stair preview on both maps, with the destination ring leaving the downward arrow legible.
- `route_hints/05-compact-guide.png` shows the compact Field guide with stair and search illustrations beside readable instructions and Close below the scroll area.
- `route_hints/06-map-key.png` shows nine clearly labeled map symbols in three columns, with travel instructions and the remembered terrain explanation underneath.
- `route_hints/07-two-by-two.png` shows Piper in a centered four-square room, with 222 gold in the portrait panel and a readable pickup message.

### `run_boulder`

- `run_boulder/01-straight.png` shows eastward chevrons beside Sig and a tooltip explaining the run will stop before the outlined rock.
- `run_boulder/02-straight-stop.png` shows Sig standing west of the stationary boulder with Push boulder available as a separate action.
- `run_boulder/03-long.png` shows Long run selected on the dock and a clear stopping warning beneath the highlighted boulder.
- `run_boulder/04-long-stop.png` shows the long run ending alongside the boulder on turn three, with the upstairs marker visible behind Sig.
- `run_boulder/05-push-choice.png` shows Look closely selected above separate kick and push choices, leaving both Sig and the boulder visible.
- `run_boulder/06-numpad.png` shows the number pad run preview with paired eastward chevrons and the same warning below the rock.
- `run_boulder/07-numpad-stop.png` shows Sig beside the unmoved boulder, with the normal movement controls restored and an eastward push available.

### `run_button`

- `run_button/01-mouse-aim.png` shows the highlighted eastward step and a clear Run east tooltip below the corridor with Cancel available.
- `run_button/02-mouse-stop.png` shows Liv stopped just before the southern fork with two visible footprint markers and Walk restored.
- `run_button/03-numpad-aim.png` shows the eastward run preview below the corridor while the separate numpad travel action reads Walk to passage.
- `run_button/04-numpad-stop.png` shows Liv at the fork on turn nine with Walk to passage still available and the preview cleared.
- `run_button/05-arrow-aim.png` shows gold chevrons pointing east and the stopping rule beneath the passage, leaving the distant footprints visible.
- `run_button/06-arrow-stop.png` shows Liv west of the newly revealed branch with Walk restored and both passage ends marked on the minimap.
- `run_button/07-controller-aim.png` shows the controller scenario’s first eastward tile highlighted with Run and Cancel stacked neatly in the dock.
- `run_button/08-controller-stop.png` shows Liv stopped before the side passage with clear footprint markers east and south and normal movement controls restored.

### `run_fork`

- `run_fork/01-before.png` shows Aster at a long eastern corridor with Run straight available and the passage endpoint visible on the minimap.
- `run_fork/02-preview.png` shows turquoise route dots along the corridor and a complete minimap preview labeled Up to 10 steps.
- `run_fork/03-stop.png` shows Aster stopped just before the southern branch with both passage markers visible and the preview cleared.

### `run_lifecycle`

- `run_lifecycle/01-title.png` shows New adventure outlined in teal above Quick start, with the gold title clear against a distant castle.
- `run_lifecycle/02-creation-wizard.png` shows a checked Wizard role, chaotic elf selection, seed 4242 and two labeled items beneath the purple portrait.
- `run_lifecycle/03-playing.png` shows the Wizard beside a white cat below the stairs, with Write clearly visible in the F7 slot.
- `run_lifecycle/04-save-question.png` shows the save prompt over the dimmed dungeon, with Keep playing outlined and marked as the default.
- `run_lifecycle/05-saved.png` shows the Wizard beside a campfire illustration, with depth one, turn three and full health and power clearly labeled.
- `run_lifecycle/06-saved-log.png` shows the Full log tab selected, with the prologue, greeting and save question readable beside the Wizard portrait.
- `run_lifecycle/07-saved-compact.png` shows the compact camp scene with clearly separated health bars, character details and both footer actions entirely visible.
- `run_lifecycle/08-title-continue.png` shows Continue selected for GodotLifeTest, one saved hero and the matching Wizard portrait beside the menu.
- `run_lifecycle/09-saved-heroes.png` shows one focused Wizard save with a readable timestamp, a separate Delete button and a controller hint for Cancel.
- `run_lifecycle/10-delete-question.png` shows the permanent deletion warning above the dimmed picker, with Cancel highlighted beside the red Delete action.
- `run_lifecycle/11-continued.png` shows the restored Wizard and cat, a wrapped welcome message, an abbreviated hero name and Write still on F7.
- `run_lifecycle/12-quit-question.png` shows the warning about quitting without saving, with Keep playing highlighted and End run clearly distinguished in red.
- `run_lifecycle/13-quit-end.png` shows a monochrome Wizard beside six statistics and scrollable possessions, with the footer clear of the spellbook entries.
- `run_lifecycle/14-quit-full-log.png` shows the complete restoration greeting and turn three quit question in the compact Full log panel.
- `run_lifecycle/15-quit-wide.png` shows the wider quit screen with a grayscale portrait, aligned statistics and three readable lines in Full log.

### `safe_supplies`

- `safe_supplies/01-no-remedy.png` shows Tess at three health with separate Satiated and low health notices, neither offering a supply shortcut.
- `safe_supplies/02-no-potion-suggested.png` shows the long sword selected while a fizzy potion and red-marked cursed healing potion remain unselected.
- `safe_supplies/03-full.png` shows a readable warning about choking on food while full, with Cancel focused beneath the compact health alert.

### `safety`

- `safety/01-options-menu-rest_on_space-0.png` shows the rest_on_space row selected with its current value false and the confirmation controls fully visible.
- `safety/02-options-menu-rest_on_space-0.png` shows the same setting reading true on turn two, with one selection and a clearly labeled Cancel button.
- `safety/03-drop-question-with-q.png` shows four illustrated drop choices, including a ration labeled q, with keyboard focus on Cancel.
- `safety/04-saved-from-prompt.png` shows the prompt dismissed and the messages “Never mind.” and “Saving...” clearly visible below the Samurai’s room.

### `sealed_arrival`

- `sealed_arrival/01-first-look.png` shows Aster on the upstairs tile in a fully framed sealed room with no picture hint yet.
- `sealed_arrival/02-sealed-room.png` shows the Hidden doors illustration above the room and Walk to wall available on turn one.
- `sealed_arrival/03-beside-wall.png` shows Aster beneath three outlined northern wall tiles with Next wall and Search 10 turns clearly separated.
- `sealed_arrival/04-larger-window.png` shows the enlarged room with all four walls visible and ample space between the illustrated hint and search targets.
- `sealed_arrival/05-manual-zoom.png` shows the closer manual view with Aster, three highlighted wall tiles and the illustrated hint still clear.

### `search_after_pickup`

- `search_after_pickup/01-before.png` shows a potion at Indy’s feet, the illustrated wall hint and separate pickup and search buttons.
- `search_after_pickup/02-after.png` shows the yellow potion pickup in the feed while Search 10 turns remains beside My tile.
- `search_after_pickup/03-counted.png` shows three ×10 wall markers, a readable reminder about hidden doors and Next wall highlighted.

### `search_circuit`

- `search_circuit/01-next-wall.png` shows a two-step route from Aster to the north wall, with the illustrated search tip above the target tiles.
- `search_circuit/02-ready-to-search.png` shows Aster beside three highlighted wall tiles, with Search 10 turns emphasized and Next wall available separately.
- `search_circuit/03-coverage.png` shows earlier search marks along the north wall and five readable ten-attempt counts around the northeast corner.
- `search_circuit/04-end-of-circuit.png` shows Aster beside the newly revealed eastern door, with search overlays cleared and Open door pointing right.

### `second_dead_end`

- `second_dead_end/01-route-ended.png` shows Lyra one square from the passage end with only My tile and Guide above the dock.
- `second_dead_end/02-other-route.png` shows the closed door and stairs behind Lyra at the dead end, with no search hint obscuring play.
- `second_dead_end/03-try-again.png` shows single search marks around Lyra, a readable unsuccessful result and a highlighted ten turn retry.
- `second_dead_end/04-eleven.png` shows seven legible ×11 markers around Lyra and a teal ring around the door under Other routes.
- `second_dead_end/05-away.png` shows Lyra stepping west, the ordinary minimap heading restored and the temporary search marks cleared.

### `settings_pages`

- `settings_pages/01-play.png` shows distinct icons beside each tab, with Useful items, Number pad and the Space wait switch selected.
- `settings_pages/02-display.png` shows 150% interface size, automatic zoom and a small minimap selected above three evenly spaced display switches.
- `settings_pages/03-accessibility.png` shows both visibility switches enabled, with focus around classic symbols and legible explanations above the motion controls.
- `settings_pages/04-audio.png` shows master volume at 70% and music at 24%, with the current track clearly separated from Reject this take.
- `settings_pages/05-advanced.png` shows the cat preference in a focused input field above readable instructions and a disabled diagnostics setting.
- `settings_pages/06-reset.png` shows the smaller default dialog over a dim dungeon, with Undo reset and the focused Close button fully visible.
- `settings_pages/07-restored.png` shows the larger Advanced panel again, with the cat preference restored and Close outlined in teal.
- `settings_pages/08-saved-in-play.png` shows classic symbols over the high contrast room, with the hero and cat clear of the enlarged controls.

### `share_seed`

- `share_seed/01-random-start.png` shows Vale carrying a spear on the southeast stairs, a kitten immediately north and a yellow newt near the room center.
- `share_seed/02-copied.png` shows the pause menu with the complete dungeon seed and a distinct Copied confirmation above the save and quit controls.
- `share_seed/03-same-room.png` shows the same opening room with matching passages, torches, kitten, newt and spear-bearing Vale on the southeast stairs.

### `shop_ledger`

- `shop_ledger/01-inventory-bill.png` shows an 87 gold bill matching the unpaid ration and yellow potion, separate from the dagger underfoot.
- `shop_ledger/02-ledger.png` shows the illustrated ration and potion in separate categories with aligned prices totaling 87 gold against 2000 available.
- `shop_ledger/03-paying.png` shows two unchecked items and zero gold selected, with the ration focused and Pay visibly disabled.
- `shop_ledger/04-one-item.png` shows only the yellow potion checked, with the running total and enabled Pay button both reading 27 gold.

### `shopping`

- `shopping/01-in-the-shop.png` shows Brunhild amid distinct merchandise sprites, with the existing bill and dagger pickup cost shown on separate buttons.
- `shopping/02-price-on-map.png` shows two blue gems priced at 8000 gold total and a two-step route with separate pickup instructions.
- `shopping/03-before-choosing.png` shows unchecked ration and potion rows with individual prices, zero selected gold and a disabled Pay button.
- `shopping/04-bill.png` shows the ration checked for 60 gold, the potion unchecked and the matching payment button enabled.
- `shopping/05-after-paying.png` shows purchase confirmation in the feed, 1940 gold on the hero card and a remaining bill of 27 gold.
- `shopping/06-sell-offer.png` shows a two-gold offer for the dropped dagger with four distinct responses and Don’t sell marked as default.
- `shopping/07-kept-dagger.png` shows two stacks beneath Brunhild after declining the sale, with her purse unchanged at 1940 gold.

### `single_shot`

- `single_shot/01-shot-choice.png` shows twelve selected arrows in the quiver and separate buttons for a possible volley and a single shot.
- `single_shot/02-aim.png` shows the single shot prompt with twelve arrows left, a teal eastern target and distinct aiming controls.
- `single_shot/03-eleven-left.png` shows an arrow on the eastern floor, eleven remaining in the shortcut and a message confirming one shot.
- `single_shot/04-bow.png` shows the selected bow with matching equipment art, both firing actions and a separately labeled Throw bow option.
- `single_shot/05-bow-controls.png` shows the Main hand panel with the equipped bow and separate buttons for firing one or several arrows.
- `single_shot/06-empty-quiver.png` shows the empty quiver slot, Choose ammo in the bow panel and Ready beneath the arrow shortcut.
- `single_shot/07-choose-ammo.png` shows the ammunition prompt with eleven uncursed arrows, quantity controls and a clearly highlighted Cancel button.
- `single_shot/08-larger-buttons.png` shows the enlarged arrow card beside a complete action list with both firing options legible.
- `single_shot/09-number-pad-shot.png` shows one arrow on the floor and eleven remaining, with the shot confirmation clear above the enlarged dock.
- `single_shot/10-bow-large.png` shows the enlarged Main hand panel with both firing buttons and the complete message about alternative weapons.

### `skills_ready`

- `skills_ready/01-skill-ready-card.png` shows a gold Skill ready badge and a matching notice below the room offering Open skills and Later.
- `skills_ready/02-skills-screen.png` shows three skill groups and a highlighted Long sword upgrade from Unskilled to Basic costing the single free slot.
- `skills_ready/03-skills-after.png` shows Long sword at Basic with one filled diamond, zero free slots and no remaining upgrade badge.

### `small_window`

- `small_window/01-playing.png` shows Brunhild on the stairs beside a white cat, with the whole room framed between the upper panels and dock.
- `small_window/02-inventory.png` shows four distinct pack icons and the selected spear’s damage table above a fully visible list of item actions.
- `small_window/03-equipment.png` shows the main hand outlined in teal and the alternate dagger clearly listed below the spear controls.
- `small_window/04-help.png` shows three illustrated lessons on stairs, searching and doorways with short instructions aligned beside each picture.
- `small_window/05-history.png` shows the complete italic prologue and first turn greeting beneath eight filters, with search and footer buttons visible.
- `small_window/06-settings.png` shows the compact Play panel over the dimmed room, with Gold only and arrow movement highlighted in separate rows.

### `spell_bar`

- `spell_bar/01-replace.png` shows five illustrated choices for replacing a quick slot with Force bolt, with F3 Write initially focused.
- `spell_bar/02-quick-spell.png` shows Bolt selected in Quick Items, its five power cost and the controller prompts for aiming, inspecting and closing.
- `spell_bar/03-pad-aim.png` shows Force bolt aiming controls above the room, seven available power and the pinned spell in the first slot.
- `spell_bar/04-pad-cast.png` shows the aiming controls dismissed, two power remaining and a dimmed Bolt icon with its cost in red.
- `spell_bar/05-power-recovered.png` shows two power regained after twenty turns, bringing Rune to four and leaving Bolt visibly unaffordable.

### `spell_pins`

- `spell_pins/01-pinned.png` shows Unpin F5 on the Force bolt card, with a matching blue spell icon in the dock below.
- `spell_pins/02-bolt-on-bar.png` shows the blue Bolt icon and five power cost beside F5, distinct from adjacent quick slots.
- `spell_pins/03-new-letter.png` shows Protection assigned to a and Force bolt reassigned to b while retaining its F5 pin.
- `spell_pins/04-aim.png` shows the highlighted Bolt slot, straight or diagonal aiming guidance and all seven power still available.
- `spell_pins/05-restored.png` shows Elva’s welcome back message and the restored F5 Bolt shortcut with its five power cost.
- `spell_pins/06-low-power.png` shows only two power remaining on turn two and the dimmed Bolt icon with a red cost.
- `spell_pins/07-need-power.png` shows both spells dimmed with readable red Need 5 Power warnings and the F5 pin still attached.

### `spells_and_skills`

- `spells_and_skills/01-spellbook.png` shows the centered spellbook with two illustrated cards, readable casting failure rates and separate sorting and closing controls.
- `spells_and_skills/02-cast-choose.png` shows the letter key warning, seven available power and distinct Aim and Cast labels on the spell cards.
- `spells_and_skills/03-cast-direction.png` shows a teal arrow pointing east to the highlighted chest beside instructions for casting and cancelling.
- `spells_and_skills/04-extended-palette.png` shows the focused command search field above a readable scrollable list with adjust highlighted and Cancel below.
- `spells_and_skills/05-skills.png` shows three aligned skill columns, clear weapon icons and gold diamonds marking Basic training in three visible skills.

### `split_stacks`

- `split_stacks/01-choose-amounts.png` shows one ration and two arrows selected in separate rows, with the dagger unchecked and the pickup count visible.
- `split_stacks/02-drag-selected.png` shows the two selected stacks over the highlighted pack, with the floating arrow badge clear of the scroll row.
- `split_stacks/03-split-pickup.png` shows two arrows and a ration beside the scroll in the pack, leaving one of each and the dagger underfoot.
- `split_stacks/04-split-drop.png` shows one arrow in the pack and two separate arrow rows on the floor, with consistent icons throughout.
- `split_stacks/05-counted-single-pile.png` shows a single arrow remaining on the floor opposite four pack rows, including two arrows and two rations.

### `status_onset`

- `status_onset/01-hungry-announced.png` shows a yellow Hungry announcement with a bowl icon, eating advice and a matching character badge.
- `status_onset/02-blind-announced.png` shows the Blind notice above a darkened room, with Brunhild still visible beside the stair marker.
- `status_onset/03-blind-resized.png` shows the blindness explanation wrapped between the expanded character panel and minimap without covering the hero.
- `status_onset/04-confused-announced.png` shows a purple confusion icon beside a readable warning about movement above the dim room.
- `status_onset/05-badges.png` shows Blind, Confused and Hungry badges arranged across two rows above the unobstructed character statistics.
- `status_onset/06-pray-question.png` shows the prayer confirmation with full health, all three conditions, a three-turn warning and No selected.

### `stone_mold`

- `stone_mold/01-stone-and-living.png` shows a pale mold statue on a pedestal beside a vivid red living mold, with an unobstructed identification tooltip.
- `stone_mold/02-stone-in-pack.png` shows the same gray statue selected in Lyra’s pack, with matching artwork in the item details.

### `stowed_bow`

- `stowed_bow/01-quiver.png` shows twelve arrows selected beside the dagger and bow, with the extra equip turn clearly labeled.
- `stowed_bow/02-before-shot.png` shows the firing line to the sleeping eastern newt and the equip cost above both firing choices.
- `stowed_bow/03-one-arrow.png` shows Ash holding the bow, eleven arrows remaining and a missed shot reported above the dock.

### `struggle`

- `struggle/01-approach.png` shows the bear trap menu beside a marked ration, with Look closely highlighted and Step onto trap in red.
- `struggle/02-danger.png` shows a readable bear trap confirmation below the danger squares, with Cancel selected by default and Step in red.
- `struggle/03-caught.png` shows Sigrun at eight health after the trap closes, with distinct Struggle, Eat from the floor and Pick up buttons.
- `struggle/04-my-tile.png` shows the current square menu naming the bear trap and prioritizing a single struggle attempt above pickup.
- `struggle/05-still-caught.png` shows the failed bear trap attempt in the feed and another one-turn Struggle available at turn three.
- `struggle/06-free.png` shows the escape confirmation and remaining ration actions after Struggle disappears, with the trap marker still visible.
- `struggle/07-walk-away.png` shows Sigrun one square west with a green health gain, leaving the marked ration behind.
- `struggle/08-web-caught.png` shows Sigrun caught beside the up stairs and a one-turn Struggle button illustrated with a spider web.
- `struggle/09-web-again.png` shows the failed web escape in the feed with the controller’s A badge still assigned to Struggle.
- `struggle/10-web-free.png` shows a successful disentanglement message after two failed attempts, with A restored to Search.
- `struggle/11-pit-caught.png` shows a darkened room after the fall, six damage in red and a pit icon beside Struggle.
- `struggle/12-pit-again.png` shows a green health gain above Sigrun while the feed confirms another turn in the pit.
- `struggle/13-pit-free.png` shows restored room lighting, the pit escape message and the controller’s Search action after four unsuccessful attempts.

### `supplies`

- `supplies/01-two-needs.png` shows 3 of 16 health and a separate hunger notice above Liv, with the jackal corpse visible at her feet.
- `supplies/02-inspect-healing.png` shows the blessed healing potion selected beside a distinct milky bottle, with Drink prominent below the item details.
- `supplies/03-drink-choice.png` shows teal focus around Drink, a gold outline on the healing potion and matching controller instructions below.
- `supplies/04-healed.png` shows full health at 17 of 17 and a recovery message, while the yellow hunger status remains.
- `supplies/05-choose-food.png` shows three uncursed food rations selected alongside the newt, with the jackal separately listed on the floor.
- `supplies/06-fallen-newt.png` shows the selected newt corpse and its skull icon repeated in the details pane above Eat.
- `supplies/07-corpse-risk.png` shows a centered spoilage warning over the dimmed pack, with Cancel focused to the left of Eat.
- `supplies/08-classic-choice.png` shows the jackal corpse question above the outlined square, with Skip clearly marked as the default.
- `supplies/09-ate-ration.png` shows a green No longer hungry notice, two remaining rations and the jackal still at Liv’s feet.

### `tight_corner`

- `tight_corner/01-travel.png` shows Vale stopped at a diagonal gap, with a message suggesting a single step when travel fails.
- `tight_corner/02-corner.png` shows the southeast passage square outlined in gold and a Step here prompt clear of the intended destination.
- `tight_corner/03-too-heavy.png` shows Vale still at the corner with the weight restriction explained below the blocked square and in the feed.
- `tight_corner/04-through.png` shows Vale beyond the gap, the dropped battle-axe behind her and blue footprints ahead along the newly visible passage.

### `trail_companion`

- `trail_companion/01-blocked.png` shows a legible travel interruption with a southwest Swap button above the room, clear of Liriel and the white dog.
- `trail_companion/02-together.png` shows the dog in the doorway behind Liriel, a clear swap confirmation and leftward passage footprints.
- `trail_companion/03-last-seen.png` shows a paw at the remembered doorway, with the dog’s last sighting on turn twelve and a three-step route.
- `trail_companion/04-choose-push.png` shows a westward boulder menu with Look closely selected and Push boulder listed separately, leaving the rock visible.
- `trail_companion/05-reunited.png` shows the white dog beside Liriel again, a hostile jackal and a readable Pushed label below the boulder.
- `trail_companion/06-swap-choice.png` shows the enlarged Swap prompt between status and minimap, leaving both the dog and adjacent movement squares clear.
- `trail_companion/07-swapped.png` shows Liriel on the dog’s former square and a swap confirmation in the feed after the prompt closes.

### `trap_redraw`

- `trap_redraw/01-unknown-potion.png` shows a question mark on the distant potion, with a three-step route and a separate pickup instruction.
- `trap_redraw/02-corpse.png` shows a gnome corpse beside Indy, with a skull, pile marker and readable instructions for stepping or inspecting.
- `trap_redraw/03-after-redraw.png` shows the intact room after discovery, with an orange warning over the pile and a matching minimap triangle.
- `trap_redraw/04-revealed-hazard.png` shows the dart trap named above the gnome corpse, with the warning triangle still visible beside the tooltip.
- `trap_redraw/05-trap-options.png` shows Look closely selected above disarming and a red Step onto trap option, clear of the highlighted square.
- `trap_redraw/06-still-visible.png` shows the dotted potion route bending around the marked trap while the room and minimap remain visible.
- `trap_redraw/07-approach-trap.png` shows a teal destination ring one square short of the dart trap and a matching Walk beside trap tooltip.
- `trap_redraw/08-fast-rest.png` shows the completed twenty-turn rest in the message feed, with the trap and pile markers still distinct.

### `travel_and_transfer`

- `travel_and_transfer/01-after-travel.png` shows Brunhild north of the kitten, with a yellow book, three passage markers and the stairs visible.
- `travel_and_transfer/02-drop-categories.png` shows an unchecked category list with a readable automatic selection caveat and keyboard controls along the bottom.
- `travel_and_transfer/03-drop-screen.png` shows the alternate dagger and one ration checked for dropping, while the equipped spear retains its focus outline.
- `travel_and_transfer/04-pickup-screen.png` shows the dropped dagger and single ration with matching artwork, both unchecked above a disabled pickup button.
- `travel_and_transfer/05-pickup-keyboard.png` shows both items checked, arrow and Space instructions, and an active Pick up button labeled Enter.
- `travel_and_transfer/06-after-pickup.png` shows the dagger and ration pickup messages in gold, with two rations again visible in the quick slot.
- `travel_and_transfer/07-drop-count.png` shows the drop question with one of two rations specified, visible item letters and a focused Cancel button.
- `travel_and_transfer/08-floor-screen.png` shows the dagger and ration under At your feet, with a matching ration icon in the pack.
- `travel_and_transfer/09-dragging-to-floor.png` shows the dragged ration label inside the highlighted floor pane, clear of both existing item rows.
- `travel_and_transfer/10-after-floor-drop.png` shows the merged pair of rations and dagger on the floor, with an equipment reminder in the empty pack pane.
- `travel_and_transfer/11-floor-picked-up.png` shows an empty floor with a drop instruction, and two pack rows for the dagger and both rations.
- `travel_and_transfer/12-floor-dropped-two.png` shows both stacks returned to the floor on turn eleven, with the ration count and Pick up all legible.

### `travel_picker`

- `travel_picker/01-travel-where.png` shows Up stairs beside Travel and Cancel, with the destination visible two squares west of Probe.
- `travel_picker/02-back-on-stairs.png` shows Probe back on the marked stairs beside the dog, with matching positions on the minimap.
- `travel_picker/03-pet-in-way.png` shows the tame dog framed in gold while the minimap warns that a pet blocks travel.
- `travel_picker/04-pardon.png` shows the dog south of Probe and a readable pardon message above both sprites.
- `travel_picker/05-clear.png` shows a teal destination ring on the vacated floor and a matching one-step preview on the minimap.
- `travel_picker/06-arrived.png` shows Probe east of the stairs on turn seven, with the route overlay gone and the dog still visible.

### `ui_panels`

- `ui_panels/01-hero-card-expanded.png` shows Brunhild’s expanded attributes and staircase description in the corner, clear of the room and kitten.
- `ui_panels/02-help.png` shows the Basics tab with three illustrated lessons covering stairs, wall searches and walking through doorways.
- `ui_panels/03-manual-search.png` shows one highlighted Elbereth match in Commands, with part of an earlier line at the top scroll boundary.
- `ui_panels/04-settings.png` shows the Play settings with picture hints enabled and current options separated from choices for the next game.
- `ui_panels/05-settings-150.png` shows the enlarged Display panel at 150%, with every slider, toggle and footer button fitting inside the frame.
- `ui_panels/06-settings-after-reset.png` shows the interface restored to 100%, automatic zoom and a distinct Undo reset button beside the other footer actions.
- `ui_panels/07-accessibility-map.png` shows high contrast symbols over the tiles, with distinct hero, pet, book and wall markers against a plain background.
- `ui_panels/08-leave-confirm.png` shows the warning that ascending ends the run, with Cancel focused beside the red Leave the dungeon button.
- `ui_panels/09-palette-sections.png` shows a focused search field above category icons and distinct sections for available actions, recent commands and items.
- `ui_panels/10-history.png` shows an italic prologue followed by distinct welcome and search messages, with filters above and six entries reported below.
- `ui_panels/11-character-sheet.png` shows Brunhild’s portrait beside six labeled attribute bars, complete background text and current spear status.
- `ui_panels/12-inventory-search-popup.png` shows one stack matching the food search, with its action menu fully visible between the item and details pane.
- `ui_panels/13-pile-peek.png` shows a compact preview of two rations and a dagger above the dock, clear of the hero and kitten.
- `ui_panels/14-pile-peek-floor-screen.png` shows the same illustrated stacks in the floor pane, an empty pack and keyboard focus on Close.

### `underfoot`

- `underfoot/01-sink.png` shows a sink marker beside Liv’s boot matching the illustrated Drink from sink button above the dock.
- `underfoot/02-scald.png` shows the scald warning in gold, with No clearly marked as the default and Drink separately available.
- `underfoot/03-sink-options.png` shows the controller menu beside Liv’s highlighted tile, with the A badge on Drink from sink and B on Close.
- `underfoot/04-altar-and-corpse.png` shows separate altar and corpse markers beside Liv, with the tooltip naming Moloch and the uncursed goblin corpse.
- `underfoot/05-left-altar.png` shows Liv one square east, leaving the corpse on the altar and clearing both markers from her feet.

### `unseen_mark`

- `unseen_mark/01-silhouette.png` shows a gray silhouette beside blind Aster and a tooltip identifying the creature’s last known position.
- `unseen_mark/02-last-position.png` shows the Last known position menu alongside the silhouette, with Step or attack selected above Look closely.
- `unseen_mark/03-result.png` shows a floating one-point health loss, the Blind explanation and the remembered silhouette against dim stone.

### `walk_to_gold`

- `walk_to_gold/01-nearby.png` shows two distinct coin piles and a tooltip identifying seven pieces beside Lark with a Step onto gold action.
- `walk_to_gold/02-collected-and-travel.png` shows a floating +7 and a four-step route to 34 gold, with the separate pickup requirement clearly stated.
- `walk_to_gold/03-after-travel.png` shows 34 gold underfoot and a Pick up prompt above Lark while the purse still reads seven.
- `walk_to_gold/04-no-keys.png` shows both pickup buttons readable without shortcut labels and the coin badge clear of the neighboring down arrow.
- `walk_to_gold/05-both-piles.png` shows a floating +34, two pickup messages and 41 gold in the purse, with both floor piles gone.
- `walk_to_gold/06-purse.png` shows 41 gold in the inventory heading and final pack slot, with the floor panel empty.
- `walk_to_gold/07-at-your-feet.png` shows 34 floor coins identified in the hero tooltip and pickup controls, while Lark’s purse reads zero.
- `walk_to_gold/08-pocketed.png` shows the +34 gain above Lark and matching purse and feed totals, with the western pile still visible.
- `walk_to_gold/09-next-step.png` shows the down stairs highlighted with a Step onto stairs tooltip after the pickup controls disappear.

### `wand_cost`

- `wand_cost/01-covered-boots.png` shows a boots badge beside the sleeping kitten, separate from the upward stair arrow at Liriel’s feet.
- `wand_cost/02-no-charge-yet.png` shows the highlighted Zap slot, eight aiming arrows and a clear warning that zapping costs one charge.
- `wand_cost/03-guard-kitten.png` shows a gold square around the kitten and a confirmation dialog with Cancel focused beside the red Attack action.
- `wand_cost/04-free-cancel.png` shows the normal controller dock restored on turn one, a cancellation message and the kitten still asleep.
- `wand_cost/05-inventory-aim.png` shows aiming arrows after inventory closes, with visible shortcuts for ceiling, self, floor and cancellation.
- `wand_cost/06-pad-or-mouse.png` shows Zap selected on turn two, with the aiming instructions clear between the portrait and minimap.
- `wand_cost/07-after-light.png` shows the kitten awake without its sleep marker, a matching message and a bright yellow wand icon.
- `wand_cost/08-classic.png` shows the classic wand prompt stating a charge was used, with Stop and the Escape shortcut clearly visible.

### `wide_passage`

- `wide_passage/01-edge.png` shows blue footprints east of Vale in the upper lane and a matching passage prompt for the controller.
- `wide_passage/02-change-lane.png` shows Vale in the lower lane with the footprints aligned eastward on both maps.
- `wide_passage/03-further.png` shows more of the broad corridor revealed, with clear footprints ahead and the stair arrow still visible behind.

### `wish_close`

- `wish_close/01-close-during-wish.png` shows the blank wish warning above a dimmed entry form, with Cancel focused beside Save and quit anyway.
- `wish_close/02-wish-resumed.png` shows the restored wish field containing “blessed” with the caret at its end and both keyboard shortcuts visible.

### `world_first_look`

- `world_first_look/01-start.png` shows the illustrated Amulet of Yendor introduction, with the stair objective and both entry and backstory controls clearly readable.
- `world_first_look/02-after-walk.png` shows the spear carrier below the kitten, with a gold book, upward staircase and three distinct passage markers.
- `world_first_look/03-overview.png` shows the whole room with Brunhild circled in gold and clearly separated controls for three passages and the staircase.
- `world_first_look/04-palette.png` shows a focused command search field above categorized actions with aligned keyboard shortcuts and clear navigation instructions.
- `world_first_look/05-movement-menu.png` shows the Map clicks panel explaining Walk, Long run and Fight once while keeping the hero and kitten visible.
- `world_first_look/06-run-mode.png` shows Long run highlighted above Cancel, with a direction prompt and Escape hint beside the unobstructed board.
- `world_first_look/07-newt.png` shows a sleeping yellow newt east of Brunhild, with a clear sleep marker, red minimap diamond and matching attack arrow.
- `world_first_look/08-corpses.png` shows the jackal corpse badge beside the stair arrow, another corpse to the east and distinct eating and pickup controls.
- `world_first_look/09-pile.png` shows a four-stack badge beside a readable tooltip listing a bag, an apple, eleven arrows and five daggers.

### `worn_text`

- `worn_text/01-inscription.png` shows Aster beside the upward staircase, with damaged lettering and the blue Partly legible label visible in the feed.
- `worn_text/02-reread.png` shows the worn inscription in the feed again and a distinct Reread inscription button beside My tile.

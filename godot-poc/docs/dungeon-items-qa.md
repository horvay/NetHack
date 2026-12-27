# Dungeon items and the controls around them

The [art record](../tools/art/dungeon-items.md) lists the selected sprites, their prompts, the alpha checks and the sync procedure. The notes below describe the screenshots captured in the Godot client. [Earlier playtests](landmarks-and-supplies-qa.md) cover the route to a hidden exit and the first visit to a new floor.

## What the player can see

| Situation | Expected result |
| --- | --- |
| Three containers in a storeroom | The chest has a round lid, the large box has flat wooden braces, and the ice box has a blue handle. The same shapes appear in the room, the hover card and the open container. |
| Deciding whether to return | A known empty box dims and gains a check. Putting a dagger back clears the check. A gold pickup offer avoids the visible containers. An unknown count stays unknown. Personal names cannot create a lock or an empty marker. |
| Standing on a chest | **Open chest** and **Pick up chest** sit next to each other. The inventory backpack is distinct from a sack the player can open. |
| Using a key | **Unlock** waits for confirmation. A key and **Unlocked** appear on success. **Cancel** leaves the lock and turn unchanged. **Skip box** appears only while another box remains. The keyboard still accepts all native answers. |
| Picking up an item | The feed names the pickup when the event and new stack agree. History retains the original lettered line. Picking up a dropped shortcut restores the same object to its vacant slot, even after a save. Replacing the shortcut wins. |
| Comparing two identical bags | Only the pinned bag carries a brass pin. Selecting it highlights the matching shortcut. Identifying the second bag changes its picture without moving the pin. |
| Identifying something | A check signals a choice. Keyboard focus alone leaves the confirmation inactive. The compact inventory keeps three full rows at the tested 1280 × 720 layout. |
| Approaching a diagonal doorway | Hovering previews a single legal step along the visible route. A click takes that step. Manual direction keys keep NetHack’s own refusal and illustrated hint. |
| Receiving an item | Taking 12 bolts in a crowded pack brings the row fully into view. It leaves the stack unselected so a second press cannot put it back. |
| Searching several wall sections | Search and Next wall keep their positions when the suggested action changes. Repeated clicks on Search still work until the door appears. |
| Reading the first hint | Walking to loot and opening Inventory leave the hidden-door pictures available. Attempt counts at the next wall appear on hover. At a distance, a second chalk stroke appears after 20 turns of searching and a third after 30. Dismissal and the setting to hide pictures still work. |
| Aiming and confirming an attack | The volley controls stay on one row. At 1280 × 720 the confirmation keeps both creatures, the hero’s health and the minimap visible. |
| Viewing a wizard’s portrait | Small rectangular cards and circular equipment portraits keep the face in view and leave stray slivers of spell effects outside the frame. The full paintings are unchanged. |
| Entering the Mines | If the engine describes a gem on both sides of the greeting, the live feed shows it once. History keeps both descriptions. |
| Changing floors | A quick second click on the stairs leaves the player on the new floor. Repeating a click after a pickup or a successful search also leaves the new action alone. Moving the pointer or changing input method ends the brief guard. |
| Changing rest duration | Minus and plus adjust by one. The wheel adjusts by five. The count opens presets from 1 to 999. Choosing a duration costs no turn. |
| Distinguishing a trap from loot | The trap card uses the revealed hazard art, including when an object covers a trap. A bolt in flight leaves no item dots on the minimap. Its dot and the floor sprite appear together on landing. |

## First impressions

Fresh AI players used the running game without a walkthrough. The storeroom trials combined a key, containers and a hidden exit in an isolated game. These are observations from individual runs.

- One player opened all three containers, found a dagger and equipped it by mouse. They could not tell which boxes were empty or whether the key had been picked up. They found the search tip but did not reach the stairs during the trial.
- A second player found the hidden door after searching four locations and reached depth 2 with a dagger equipped. They hesitated at the lock question, clicked a diagonal step the engine could not take, mistook focus for selection in Identify and could not adjust Rest. Those interactions now have direct checks below.
- In another trial at 1280 × 720 with 150% UI scale, a player acquired 12 bolts, found the door on the eighth search and reached depth 2 on turn 112. The loot row was partially hidden, search targets shifted, and the return stair was directly under the pointer. All three became regression tests. This trial used a local launcher experiment. The tests here run without it.
- The next player collected 36 gold, equipped and identified a dagger, and tried 13 counted searches without finding the door by turn 184. Walking to the loot used up the first hint before the player tried a wall. The timer now starts after a search. A mark shows effort and never reveals whether that wall holds a door.
- In a follow-up at 1366 × 768 with key hints off, the pictures were still there after a visit to the ice box. The player chose a wall, found the door on their fourth counted search and reached depth 2 on turn 75. They also saw a gold pickup offer over the chest. Opening and unlocking are still separate decisions.

## Verification

Across the full run and focused reruns, all **182 scenarios** passed. Reviewers opened all **995 screenshots** from the 180 scenarios that produced images. The remaining 2 scenarios produced logs only. SHA-256 checks verified that the 2,134 tracked test inputs, scripts, assets, tools and binaries stayed unchanged within each pass.

The first full pass caught an aiming control that wrapped when switching between a volley and a single shot. A confirmation also clipped the edge of the health panel. The narrow layout now fits all four aiming controls and uses the space between the corner panels for a confirmation when possible. Both scenarios passed on the next full run. In a separate control run with the previous button behavior, a second click after picking up the key moved the hero east and a second click after a successful search opened the newly discovered door. The corrected build leaves both decisions to the player.

The next pass caught a one-frame delay between a bolt landing and its minimap dot. The test now checks the first frame after the flight ends. The minimap updates on the same signal as the floor, even when the animation ends after the regular map update.

The portrait gallery showed disconnected purple slivers beside several wizards. Seven rectangular crops were adjusted. The eight circular wizard portraits have their own framing. Flames attached to books and equipment remain visible at the edge of a few portraits. The gallery covers all 54 character combinations. The interface and spell checks exercise the new crops during play.

The fixture core accepts longer checkout paths after checking the runtime gate and the resolved path. The tests also cover known arrow, dart, rock and board traps. Release games keep the ordinary NetHack core. Visual tests ran on isolated X11 displays with the NVIDIA OpenGL renderer and dummy audio. Sound quality was outside this check.

To repeat the focused checks from a fresh checkout, build the two cores in sequence and run the scenarios.

```sh
python3 godot-poc/tools/sync_tiles.py
godot-poc/extension/build.sh
godot-poc/extension/build.sh --fixtures
godot-poc/tests/run.sh container_art hazard_art scout_kit chest_key pad_actions locked_door
godot-poc/tests/run.sh quick_items identify_pick rest_feedback pack_scrolling route_hints trap_redraw
godot-poc/tests/run.sh movement_menu aimed_volley hint_preferences revisit_walls dungeon_art
godot-poc/tests/run.sh scout_kit animation_beats spell_bar single_shot ranged_preview look_and_minimap trap_redraw
godot-poc/tests/run.sh portrait_gallery hud_sizes large_interface spells_and_skills hero_gear
```

Run `godot-poc/tests/run.sh` without names for the full suite. Open each image under `godot-poc/test-output` and compare it with the corresponding note.

## Inspected captures

### `adjust_drag`

- `adjust_drag/01-dragging.png` shows the ration over the highlighted spear, with the footer previewing a swap between letters d and a.
- `adjust_drag/02-swapped.png` shows the ration selected at letter a and the spear in fourth position, with the main hand still equipped.

### `aimed_shortcuts`

- `aimed_shortcuts/01-quiver-and-wands.png` shows the bow, twelve quivered arrows and two pinned wands, with the selected light wand’s three charges and Zap cost visible.
- `aimed_shortcuts/02-light.png` shows the wand cursor beside Rei, a clear release prompt to light the area and a separate cancellation hint.
- `aimed_shortcuts/03-diagonal.png` shows the northeast target tile and turquoise arrows aligned with the firing prompt, with twelve arrows remaining on F3.
- `aimed_shortcuts/04-dig-east.png` shows an eastward dashed line crossing three tiles to the digging wand cursor under a matching release prompt.
- `aimed_shortcuts/05-after-zap.png` shows the new eastern opening and footprint marker, with the aiming overlay dismissed and normal movement hints restored.

### `aimed_volley`

- `aimed_volley/01-fire.png` shows the ranger aiming with twelve arrows and clear Fire one, Ceiling, Floor and Cancel controls.
- `aimed_volley/02-limit.png` shows Fire one selected with Volley available and the full quiver count still visible on turn one.
- `aimed_volley/03-shot.png` shows a single arrow by the east wall, eleven remaining and a matching message above the dock.
- `aimed_volley/04-keypad-fire.png` shows the keypad targeting prompt framed neatly between the ranger’s health panel and the minimap.
- `aimed_volley/05-pad-limit.png` shows single shot targeting with X for Volley, both bumper shortcuts and B for Cancel clearly legible.
- `aimed_volley/06-pad-volley.png` shows the volley warning restored with twelve arrows left and X now labeled Fire one.
- `aimed_volley/07-pad-shot.png` shows one arrow on the floor and eleven in the quiver alongside the restored controller shortcuts.

### `animation_beats`

- `animation_beats/01-dagger-in-flight.png` shows Brunhild facing a glowing dagger flying west, with the western doorway and corresponding minimap location still empty.
- `animation_beats/02-travel-mid-walk.png` shows Brunhild halfway across the room, her minimap marker aligned and the dagger resting in the western doorway.
- `animation_beats/03-travel-arrived.png` shows Brunhild three squares east of the grounded dagger, with the minimap ring at the same destination.
- `animation_beats/04-changed-destination.png` shows Brunhild facing east one square back from the previous destination, with the minimap ring shifted accordingly.

### `art_gallery`

- `art_gallery/01-art-monsters-1.png` shows sleeping dragons, angels and slimes around Brunhild, with visible sleep markers and unobstructed chat controls.
- `art_gallery/02-art-monsters-2.png` shows a ghost, mammoth and glowing blue creature beside the hero, with both stair markers and minimap visible.
- `art_gallery/03-art-monsters-3.png` shows four sleeping creatures along the north wall and gold above Brunhild, with clear movement hints below.
- `art_gallery/04-art-monsters-4.png` shows an orange vortex, blue jellyfish and purple spider on separate tiles above three legible directional Chat buttons.
- `art_gallery/05-art-monsters-5.png` shows robed figures, two blue vortices and a red dragon surrounding the hero, with unobstructed sleep indicators.
- `art_gallery/06-art-monsters-6.png` shows a kitten and puppy beside Brunhild, distinct insect silhouettes to the west and readable minimap controls.
- `art_gallery/07-art-objects-1.png` shows colored cloaks, scrolls, armor and a wizard hat with a pile marker, all distinct against stone.
- `art_gallery/08-art-objects-2.png` shows scrolls, a whistle, a stone and two bright splashes above the coins, with corresponding gold minimap dots.

### `bestiary`

- `bestiary/01-bestiary.png` shows four vanquished creatures across three illustrated cards, including two jackals, with Close and Esc clearly marked.

### `blind_step`

- `blind_step/01-unseen-neighbor.png` shows the Blind warning over dim remembered tiles, with an unexplored western square outlined beside a legible step hint.
- `blind_step/02-unseen-actions.png` shows Try a step highlighted above Search around in the Unexplored menu, leaving the outlined western square visible.
- `blind_step/03-one-step.png` shows Runa west of the doorway on turn four, with separate Blind and Hungry badges beneath the health panel.

### `blocked_boulder`

- `blocked_boulder/01-before.png` shows a highlighted boulder with an eastward arrow, matching Push boulder text in the tooltip and action button.
- `blocked_boulder/02-beside.png` shows Liriel sharing the boulder tile beside a hostile creature, with a squeeze message and eastward Attack button.
- `blocked_boulder/03-actions.png` shows Liriel’s menu offering Try to lift boulder while leaving the adjacent hostile creature visible.

### `blocked_landmark`

- `blocked_landmark/01-small-map.png` shows Ray between the up staircase and a red creature with a visible down arrow by its feet.
- `blocked_landmark/02-occupied.png` shows the occupied stairs framed in teal with No clear route disabled and Back still available.
- `blocked_landmark/03-clear-way.png` shows a dotted path to the empty up staircase with Travel offering two steps.

### `boulder_tools`

- `boulder_tools/01-choices.png` shows an eastward push arrow and separate options to push or spend one turn wielding the pick-axe.
- `boulder_tools/02-blocked.png` shows the monster silhouette beyond the rock, a Dig or push tooltip and the equipped pick-axe.
- `boulder_tools/03-dig-first.png` shows Last push blocked above the focused digging option, with the obstructing silhouette still visible.
- `boulder_tools/04-retry.png` shows the push arrow pointing toward the silhouette when Try pushing again receives its gold outline.
- `boulder_tools/05-broken.png` shows the open passage, an adjacent hostile and the message confirming that the boulder fell apart.
- `boulder_tools/06-pick-in-hand.png` shows the jackal outlined in red beside an Attack with pick-axe tooltip matching Indy’s equipped tool.
- `boulder_tools/07-strike.png` shows separate Miss and damage labels above the combatants, with Indy down to fourteen health.

### `break_loot`

- `break_loot/01-risk.png` shows the locked chest warning with Bash open, Skip and the highlighted default Cancel button.
- `break_loot/02-broken.png` shows the destroyed chest message and a clearly labeled Check debris action beside the passage option.
- `break_loot/03-survivor.png` shows a surviving dagger marked at Ari’s feet with a matching Pick up button above the dock.
- `break_loot/04-recovered.png` shows the dagger pickup confirmation on turn eight with the item marker and pickup action cleared.

### `cast_cost`

- `cast_cost/01-creature-actions.png` shows the hostile lichen outlined beside separate options to approach, cast or inspect it.
- `cast_cost/02-spells.png` shows Force bolt and Protection with distinct Aim and Cast actions and equal Power costs.
- `cast_cost/03-out-of-line.png` shows a red frame around the lichen and a readable explanation of valid aiming directions.
- `cast_cost/04-guard-kitten.png` shows the kitten marked west of Anwen and Cancel focused in the attack confirmation.
- `cast_cost/05-guard-self.png` shows Anwen outlined above a warning about injury with the full casting action visible.
- `cast_cost/06-free-cancel.png` shows the room and keyboard controls restored with all seven Power intact on turn one.
- `cast_cost/07-classic-aim.png` shows the committed spell warning, two remaining Power and the eastward aim preview over the chest.
- `cast_cost/08-cast.png` shows the aiming panel cleared on turn two with two Power remaining and normal controls restored.

### `check_box`

- `check_box/01-box-actions.png` shows Disarm box selected, a disabled Force lock row and two red warnings in the fully visible menu.
- `check_box/02-check-traps.png` shows the large box disarm prompt with Disarm, Skip and Cancel choices, defaulting to Cancel.
- `check_box/03-cancelled.png` shows the restored command bar and box actions after cancellation, with Lark still on turn one.
- `check_box/04-sack.png` shows an empty bag under Lark and container actions including Tip it out, without lock or trap options.

### `check_health`

- `check_health/01-listen-newt.png` shows the sleeping eastern newt outlined beside a menu offering Check health without revealing its hit points.
- `check_health/02-reading-newt.png` shows the newt’s two hit points, armor class eight and sleeping status clearly above the dock.
- `check_health/03-listen-kitten.png` shows the tame sleeping kitten outlined with Check health selected and the stethoscope explicitly named.
- `check_health/04-reading-kitten.png` shows the kitten’s five hit points, armor class six and tame status below the earlier newt reading.

### `check_one_box`

- `check_one_box/01-result.png` shows the negative trap check in the feed, chest underfoot and separate opening and pickup actions.
- `check_one_box/02-manual.png` shows a manual prompt describing the unlocked chest and clearly separated Check for traps, Skip and Cancel choices.
- `check_one_box/03-two-boxes.png` shows the two-object badge at Lark’s feet and a check prompt for the chest containing one item.
- `check_one_box/04-trap-found.png` shows the disarm decision with Try to disarm in red and Leave it marked as default.
- `check_one_box/05-trap-still-armed.png` shows the trapped locked box menu with Disarm box selected and the risky opening choice in red.

### `chest_key`

- `chest_key/01-use-key.png` shows Unlock with skeleton key highlighted first in the enlarged menu beside Reyna and the locked chest.
- `chest_key/02-confirm.png` shows the two-item chest confirmation wrapped cleanly above Unlock and the highlighted default Cancel choice.
- `chest_key/03-unlocked.png` shows an Unlocked banner, matching success message and an Open chest button above the toolbar.
- `chest_key/04-contents.png` shows a dagger and food ration opposite three pack items, with transfer instructions and controls fully visible.
- `chest_key/05-first-lock.png` shows the empty large box confirmation with distinct Unlock, Skip box and Cancel buttons.
- `chest_key/06-second-lock.png` shows the empty chest confirmation after skipping the box, with only Unlock and Cancel available.

### `chest_tools`

- `chest_tools/01-untried.png` shows unarmed Aster standing over a chest with Open chest and Pick up chest clearly available.
- `chest_tools/02-discovered.png` shows the newly discovered lock in the message log and a matching Locked chest action.
- `chest_tools/03-empty-hands.png` shows Check for traps selected and a disabled lock action explaining the melee weapon requirement.
- `chest_tools/04-sling.png` shows Aster wielding a sling while Force lock remains disabled in the full chest menu.
- `chest_tools/05-dagger.png` shows the equipped dagger in the HUD and Force its lock enabled below Check for traps.
- `chest_tools/06-pry.png` shows a legible blade breakage warning above Pry open, Skip and the highlighted default Cancel button.
- `chest_tools/07-known-lock.png` shows a gold padlock badge beside the chest and a tooltip confirming its contents and staircase location.

### `choice_menus`

- `choice_menus/01-name-choices.png` shows six illustrated naming choices with legible letter shortcuts and the Cancel button outlined below.
- `choice_menus/02-terrain-choices.png` shows three terrain choices, with the first tile highlighted and every visibility option fully labeled.
- `choice_menus/03-terrain-view.png` shows the known room with stair and passage markers beneath a terrain banner offering Return with Esc.
- `choice_menus/04-look-choices.png` shows eleven illustrated Look at choices, including carried items on i and distinct shortcuts for nearby and remembered traps.
- `choice_menus/05-look-carrying.png` shows the item lookup prompt with four lettered cards grouped under Weapons, Armor and Comestibles.
- `choice_menus/06-help-choices.png` shows fifteen illustrated help topics in four columns, with keyboard shortcuts below each description and Cancel clearly accessible.
- `choice_menus/07-help-page.png` shows a searchable command reference with aligned movement diagrams, a scrollbar, paging instructions and a separate Close button.

### `classic_keys_screens`

- `classic_keys_screens/01-comma-floor-screen.png` shows four floor items opposite three carried suits of splint mail, with Burdened visible beside the pack heading.
- `classic_keys_screens/02-drop-several.png` shows five suits of splint mail and a dagger on the floor, one suit carried and the burden warning cleared.
- `classic_keys_screens/03-key-I.png` shows the inventory class prompt with Weapons highlighted, Armor below and a separate unknown blessing status option.
- `classic_keys_screens/04-key-star.png` shows Inventory focused on Main hand, showing the long sword, its available actions and six floor stacks.
- `classic_keys_screens/05-drop-star-list.png` shows the original drop question over the lettered long sword and splint mail cards, with Cancel highlighted.

### `combat_feedback`

- `combat_feedback/01-fight-1.png` shows Brunhild lunging toward a flashing enemy while the lower left log reports the newt missing and dying.
- `combat_feedback/02-victory.png` shows the cleared enemy tile revealing a scroll, with the victory message and spear status still readable.

### `commands_mouse`

- `commands_mouse/01-pile-on-stairs.png` shows Kit on the upstairs tile with a three-stack badge, a matching preview and clearly separated action buttons.
- `commands_mouse/02-equipment.png` shows Equipment selected in Commands with the complete list of gear actions and their aligned keyboard shortcuts.
- `commands_mouse/03-gear.png` shows Kit’s empty Main hand selected beside a single scroll in the pack and three floor stacks below.
- `commands_mouse/04-search-by-alias.png` shows the search term “grab” yielding just the highlighted Pick up action with its comma shortcut.
- `commands_mouse/05-choose-stack.png` shows both food rations checked as one stack, with Pick up enabled and the dagger and arrows unchecked.
- `commands_mouse/06-picked-up.png` shows both rations in the pack beneath the scroll, leaving the dagger and three arrows on the floor.

### `compare_gear`

- `compare_gear/01-spear.png` shows the orcish spear selected, with clear small and large damage columns beside the equipped long sword’s values.
- `compare_gear/02-extra-dice.png` shows the two-handed sword’s 3–18 large-target damage above the long sword’s 1–12 range in the comparison table.
- `compare_gear/03-protection.png` shows four versus six protection and a clear cloak warning, with naming buttons partly below the scroll viewport.
- `compare_gear/04-unknown.png` shows unidentified buckled boots with a complete Wear action and no protection values disclosed in the details pane.
- `compare_gear/05-worn-cloak.png` shows the equipped orcish cloak with zero protection and clear Take off and Inspect item actions.
- `compare_gear/06-newt-entry.png` shows the complete newt corpse lore entry, including both attributions and a focused Back to inventory button.

### `container_amounts`

- `container_amounts/01-three-stacks.png` shows the scroll, four arrows and two apples selected, with Take out 3 stacks clearly labeled.
- `container_amounts/02-take-selected.png` shows the three-stack drag preview in the highlighted pack pane, clear of the darts and cursed loadstones.
- `container_amounts/03-remaining.png` shows two arrows and one apple left inside while the pack holds four arrows, two apples and the scroll.
- `container_amounts/04-stash-and-merge.png` shows four stored darts and five merged arrows, leaving one dart ready and one arrow in the pack.
- `container_amounts/05-refused-and-restored.png` shows both cursed loadstones still in the pack and a clear refusal message above the transfer controls.

### `container_art`

- `container_art/01-storeroom.png` shows Miri below three distinct containers, with coins and a key below her and five matching minimap dots.
- `container_art/02-chest.png` shows the unlocked chest beside its matching card with one item inside and a dotted two-step route.
- `container_art/03-large-box.png` shows the unlocked large box under a readable card listing one item and the “Walk to box” action.
- `container_art/04-ice-box.png` shows the ice box beside a “Contents unknown” label and a two-step route that leaves all three lids visible.
- `container_art/05-on-chest.png` shows Miri standing over the chest badge with adjacent “Open chest” and “Pick up chest” buttons above the toolbar.
- `container_art/06-inside-chest.png` shows a single dagger opposite four pack stacks, with “Take all” available and “Close” highlighted.
- `container_art/07-on-large-box.png` shows the box badge at Miri’s feet, the checked chest to her left and both box actions below.
- `container_art/08-inside-large-box.png` shows an apple in the large box and the recovered dagger at the bottom of the five-stack pack.
- `container_art/09-looted.png` shows the chest’s green check beside an “Empty” label, with the dagger pickup message still visible.
- `container_art/10-refilled.png` shows one item in the chest again, its check gone and the “Hidden doors” tip clear of the card.
- `container_art/11-ice-contents.png` shows zero ice box stacks, a drop instruction, four pack rows and disabled removal controls.
- `container_art/12-key.png` shows the key pickup message and the checked ice box beneath its “Empty” label, two steps from Miri.
- `container_art/13-pack.png` shows identical empty bags f and g with a gold pin only on f and Unpin in its detail panel.
- `container_art/14-identified.png` shows the selected uncursed bag of holding g with its own icon and the gold pin still on bag f.
- `container_art/15-gold-beside-chest.png` shows the 36 gold pickup prompt below Miri, leaving the chest, crate and checked ice box unobstructed.

### `container_cases`

- `container_cases/01-loot-which.png` shows the container checklist with distinct icons and counts for the unlocked chest and large box.
- `container_cases/02-box-emptied.png` shows the emptied large box with a dagger, ration and scroll now listed in the pack.
- `container_cases/03-partial-native.png` shows NetHack’s empty box menu with Look inside focused, five readable choices and a separate Cancel button.
- `container_cases/04-both-boxes.png` shows a tooltip naming both containers under the pile marker, leaving the hero and stair arrow visible.
- `container_cases/05-confused-loot.png` shows the Confused badge beside the open box containing a ration and scroll opposite an empty pack.
- `container_cases/06-cursed-bag-after.png` shows three remaining bag stacks opposite the recovered tripe ration, eight arrows and knife in the pack.
- `container_cases/07-bag-exploded.png` shows the map after the bag explosion, with a purple message, a nearby apple and 37 of 60 health remaining.
- `container_cases/08-heavy-take-all.png` shows one splint mail left inside, a Stressed pack and a warning explaining why only two stacks moved.
- `container_cases/09-second-container.png` shows the second container open with three distinct stacks, an empty pack and Take all available.

### `containers`

- `containers/01-box-underfoot.png` shows distinct box and stair markers at Brunhild’s feet, with separate Open box and Pick up box actions.
- `containers/02-container-screen.png` shows four box contents including a red cursed dagger opposite the carried tin opener and scroll of identify.
- `containers/03-after-take-out.png` shows the dagger and ration in the pack while the yellow potion and apple remain inside the box.
- `containers/04-after-put-in.png` shows three stacks on each side, with the tin opener now inside and the carried scroll outlined.
- `containers/05-dragging-scroll.png` shows the floating scroll of identify label below existing items in the highlighted box pane.
- `containers/06-after-drag.png` shows the scroll above the tin opener inside the box, leaving only the dagger and ration in the pack.
- `containers/07-box-emptied.png` shows all six stacks in the pack, an empty box target and disabled Take out and Take all buttons.
- `containers/08-closed.png` shows the unobstructed room and four pickup messages, with the box and stair badges still distinct.
- `containers/09-known-lock.png` shows the nearby locked chest menu offering a skeleton key and explaining the weapon requirement for forcing the lock.
- `containers/10-locked-chest.png` shows the skeleton key confirmation beneath the chest, with Unlock and the highlighted default Cancel choice clearly labeled.
- `containers/11-single-class-box-emptied.png` shows an empty box opposite two scrolls with distinct icons, one labeled XOR OTA and one identified.
- `containers/12-received-bolts.png` shows the empty chest beside a scrolled pack, with twelve crossbow bolts and their full quantity control visible.

### `crash_recovery`

- `crash_recovery/01-title-with-crash.png` shows Recover Crashy highlighted above Crashed runs and New adventure beside a large Wizard portrait.
- `crash_recovery/02-crashed-runs.png` shows both copies of the same checkpoint with matching timestamps, separate Recover and Discard buttons and a visible Close control.
- `crash_recovery/03-replace-save-question.png` shows the replacement warning comparing today’s save with the older crash, with Cancel highlighted beside Recover anyway.
- `crash_recovery/04-recovered.png` shows Continue highlighted for Crashy, one saved hero and a recovery confirmation below the title menu.
- `crash_recovery/05-resumed.png` shows Crashy restored on the stairs at depth two, with a welcome message and visible ascent action.
- `crash_recovery/06-settings-unreadable.png` shows a readable amber notice below the title controls explaining that unreadable settings triggered the defaults.

### `creature_spell`

- `creature_spell/01-starting-room.png` shows Kestrel with a sleeping newt to the west, a friendly kitten to the north and a visible Cast shortcut.
- `creature_spell/02-selected-newt.png` shows the sleeping newt highlighted for a westward force bolt, with the five-power cost and cancellation controls visible.
- `creature_spell/03-small-aim.png` shows the hovered kitten and its northward casting tooltip clear of the enlarged aiming controls and minimap.
- `creature_spell/04-confirmed.png` shows the newt’s corpse west of Kestrel, the kitten unharmed and power reduced to two after casting.

### `creature_status`

- `creature_status/01-asleep.png` shows a sleep marker over the newt east of Lyra and a matching asleep label beside the targeting line.
- `creature_status/02-awake.png` shows the same newt without its sleep marker or asleep label after the log announces it woke up.
- `creature_status/03-target.png` shows the awake newt’s menu identifying it as hostile and tiny, with Fire arrows selected above Fire one.

### `danger_alerts`

- `danger_alerts/01-fainting-alert.png` shows a red hunger warning and edge glow, with the Eat shortcut and pinned ration visible.
- `danger_alerts/02-narrow-alert.png` shows the hunger warning wrapping cleanly between the expanded HUD and minimap, leaving Eat accessible.
- `danger_alerts/03-alert-over-direction.png` shows a compact warning above the door direction prompt, preserving Here, Cancel and the arrows around Brunhild.
- `danger_alerts/04-alert-over-inventory.png` shows the hunger warning above Inventory, with the pinned ration selected and Eat highlighted in the action panel.
- `danger_alerts/05-after-eating.png` shows a green recovery banner, an empty F3 slot and the meal completion message after the red glow clears.

### `dark_search`

- `dark_search/01-first-try.png` shows single gold search marks on five dark squares around Liriel, with a first miss reported above the dock.
- `dark_search/02-three-tries.png` shows five unexplored squares marked ×3, matching the single three-turn search result in the message feed.
- `dark_search/03-after-search.png` shows the search overlay cleared and the southeast footprints outlined beside a readable Step into passage label.

### `dark_turn`

- `dark_turn/01-elbow.png` shows Vale at the corridor elbow, southeast footprints and a left stick prompt for stepping into the passage.
- `dark_turn/02-around-corner.png` shows Vale around the corner with footprints immediately east, matching the direction of the passage control.
- `dark_turn/03-travel-step.png` shows a one-step corridor target outlined beside Vale, with gamepad travel and cancel controls above.
- `dark_turn/04-travel-dark.png` shows a cursor in darkness, an unexplored minimap label and a clear warning that no travel path exists.
- `dark_turn/05-travel-end.png` shows Vale in the lit passage with the travel overlay dismissed and a message explaining the unexplored destination.

### `death_screen`

- `death_screen/01-dying.png` shows two soldier ants flanking the hero, a red vignette and a warning matching the HUD’s 3/40 health.
- `death_screen/02-death-screen.png` shows one soldier ant epitaph, readable final messages and three exit controls, with the damage glow gone.

### `descent`

- `descent/01-level-1.png` shows Indy holding a bullwhip on depth one, with distinct pet and enemy markers and clearly labeled quick slots.
- `descent/02-dig-direction.png` shows the pick-axe equipped, Dig in the toolbar and the floor and cancel shortcuts beneath the direction prompt.
- `descent/03-dig-refused-click.png` shows a red outline around the rejected tile and a Direction unavailable tooltip while the floor prompt remains visible.
- `descent/04-pad-down.png` shows the controller shortcuts RB for Floor and B for Cancel beneath the unobstructed digging question.
- `descent/05-level-2-arrival.png` shows the depth two banner, floating damage above Indy and a matching drop to fourteen health beside the portrait.
- `descent/06-level-2.png` shows the fountain, newt, two doors and stairs clearly after the arrival banner and damage indicator disappear.
- `descent/07-level-2-explored.png` shows Indy between a monster and a closed door, matching the directions on Attack and Open door.
- `descent/08-level-2-overview.png` shows both explored rooms and connecting corridors above controls for finding three passages, two doors and the stairs.
- `descent/09-feed-scrolled-back.png` shows the earlier fall and food messages above a gold hint to scroll down for two newer entries.
- `descent/10-history-from-feed.png` shows the 28-entry Message history panel with turn headings, category filters, a search field and three unobstructed footer controls.

### `direct_search`

- `direct_search/01-try-again.png` shows the highlighted closed door and matching Try door again labels in the tooltip and action row.
- `direct_search/02-tried-search.png` shows eight outlined squares around Vale after an unsuccessful search with the illustrated wall hint above.
- `direct_search/03-repeat-here.png` shows three eastern wall tiles marked ×3 with a retry explanation and separate Next wall and Search again actions.

### `distant_book`

- `distant_book/01-from-a-distance.png` shows a neutral spellbook marked with a question mark and a dotted six-step approach with pickup listed separately.
- `distant_book/02-up-close.png` shows the brown parchment spellbook beside Jill with matching artwork and a readable Walk to item tooltip.
- `distant_book/03-at-feet.png` shows the parchment badge beside Jill’s boot and the matching book icon on the separate Pick up action.
- `distant_book/04-in-pack.png` shows the selected parchment spellbook retaining its brown icon, unknown effect label and clearly readable Study action.

### `documents`

- `documents/01-character-sheet.png` shows Probe’s Valkyrie portrait beside six characteristic bars, four summary tiles and clearly separated background and status cards.
- `documents/02-discoveries.png` shows All selected for 43 known objects, with illustrated cards pairing names and appearances above the fixed footer.
- `documents/03-discoveries-next-tab.png` shows Weapons highlighted with 25 of 43 known objects, distinct weapon icons and an unobstructed search field.
- `documents/04-discoveries-appearance.png` shows the runed dagger search returning one illustrated Elven dagger card, with matching appearance and discovery count.
- `documents/05-overview.png` shows the Dungeon overview highlighting level 1 of the Dungeons of Doom with a readable You are here marker.
- `documents/06-conduct.png` shows two columns of starred challenges with wrapped descriptions, a scrollbar and a separate Close Esc control.
- `documents/07-chronicle.png` shows the Chronicle recording Probe’s dungeon entry on turn one, with clear spacing around the timeline and Close button.

### `door_junction`

- `door_junction/01-junction.png` shows Kestrel at a junction with separate southwest Open door and northward Run straight shortcuts.
- `door_junction/02-locked.png` shows Kestrel still at the junction, a locked door message and a matching shortcut beside Run straight.
- `door_junction/03-door-options.png` shows an outlined door and a compact menu with Kick it open focused above Look closely.
- `door_junction/04-kick.png` shows the door kicked open, a newly visible room to the southwest and the kick confirmation above the toolbar.

### `doorways`

- `doorways/01-hero-in-open-door.png` shows Brunhild unobstructed between the doorway walls, with a sleeping newt and a warning symbol to the southwest.
- `doorways/02-step-out.png` shows a diagonal tile outlined in gold and the legal step south marked beneath Brunhild beside a directional tooltip.
- `doorways/03-open-door-empty.png` shows the empty arch above Brunhild after stepping south, with Run straight pointing down the corridor.

### `drag_cancel`

- `drag_cancel/01-pack-intact.png` shows Dawn’s four stacks intact, with twelve quivered arrows selected and both firing options fully visible.
- `drag_cancel/02-aim-preview.png` shows an eastward aiming line, highlighted destination tile and release prompt above the unobstructed map and action bar.
- `drag_cancel/03-map-intact.png` shows Dawn still on the stairs at turn one, with twelve arrows and no remaining aim overlay.

### `dungeon_art`

- `dungeon_art/01-mines.png` shows Lark over a white gem in the Gnomish Mines, with the depth banner and Pick up control clearly visible.
- `dungeon_art/02-mines-overview.png` shows the circled hero and gem against mine scaffolding, with Center hero and Back legible above the toolbar.
- `dungeon_art/03-underworld.png` shows Gehennom at depth 26 between lava falls, with unobstructed arrival messages and movement hints.
- `dungeon_art/04-underworld-overview.png` shows the hero ring on lit tiles, a matching minimap marker and readable landmark status against the volcanic backdrop.

### `engrave_word`

- `engrave_word/01-floor.png` shows Isolde’s highlighted square beside a numbered menu with Engrave here directly below the focused Look here action.
- `engrave_word/02-fingertip.png` shows the writing tool prompt with Use bare hands above List choices, Show everything and the focused Cancel button.
- `engrave_word/03-suggestion.png` shows an empty inscription field, a separate Elbereth suggestion and clear Escape and Enter controls over the dimmed map.
- `engrave_word/04-ready.png` shows Elbereth in the focused text field with the suggestion button still visible and confirmation pending.
- `engrave_word/05-read-back.png` shows the map restored on turn three and the altered inscription in blue above the empty floor message.

### `equipment_swaps`

- `equipment_swaps/01-compare.png` shows leather armor compared with worn splint mail, including a readable warning about removing and replacing the cloak.
- `equipment_swaps/02-body-slot.png` shows the selected Body armor slot, six protection from splint mail and leather armor available from the pack.
- `equipment_swaps/03-swapped.png` shows leather armor under the restored cloak and an amber warning that armor class worsened from one to five.
- `equipment_swaps/04-dragging-onto-hero.png` shows splint mail hovering over Brunhild, with Body armor highlighted and protection totals of six and two.
- `equipment_swaps/05-restored-armor.png` shows splint mail and cloak equipped again, with a green improvement indicator from armor class five to one.
- `equipment_swaps/06-two-handed-blocked.png` shows the disabled quarterstaff option and a clear explanation that wielding it requires removing the shield.
- `equipment_swaps/07-dragging-to-quiver.png` shows the quarterstaff over the highlighted Quiver slot, with the equipment destination confirmed in the footer.

### `first_adventure`

- `first_adventure/01-fresh-install.png` shows the castle title scene with New adventure focused and the Human Valkyrie quick start underneath.
- `first_adventure/02-recommended-hero.png` shows Brunhild as the recommended Human Valkyrie with neutral alignment, spear and small shield.
- `first_adventure/03-dwarven-valkyrie.png` shows Thora with the Dwarf and Lawful choices highlighted beside her portrait and dwarvish spear.
- `first_adventure/04-arrival.png` shows Thora’s illustrated Amulet quest with a clear stairs objective and two distinct entry controls.
- `first_adventure/05-first-step.png` shows Thora on turn two near her dog and the upstairs marker with keyboard shortcuts visible.
- `first_adventure/06-pack.png` shows the equipped dwarvish spear and five stacks, with Name item partially visible in the scrollable actions.

### `first_spell`

- `first_spell/01-before.png` shows Sigrun beside gold with Cast and Spells dimmed between Rest and Look and no magic shortcuts displayed.
- `first_spell/02-compact.png` shows the enlarged compact dock keeping a disabled Cast button between Rest and Commands below the wrapped greeting.
- `first_spell/03-book.png` shows the blessed spellbook of healing selected in inventory with Study highlighted and its keyboard hints fully visible.
- `first_spell/04-learned.png` shows the blue healing message and newly lit Cast button with its Z shortcut in the same compact slot.
- `first_spell/05-ready.png` shows both Cast and Spells active in their original positions on the wide dock above the screen edge.
- `first_spell/06-cast.png` shows Healing requiring five power against three available, a 60% casting failure rate and a focused Close button.

### `floor_shortcuts`

- `floor_shortcuts/01-pick-and-pin.png` shows two floor rations hovering over F4, with highlighted quick slots and pinning guidance along the bottom.
- `floor_shortcuts/02-ready-to-eat.png` shows two rations selected in the pack, the F4 Eat shortcut and a clear pin confirmation.
- `floor_shortcuts/03-pick-and-equip.png` shows a dagger hovering over Main hand, with the footer explaining that pickup and equipping require separate actions.
- `floor_shortcuts/04-wielded.png` shows the dagger equipped in Main hand, three arrows remaining on the floor and readable controls for stowing the weapon.
- `floor_shortcuts/05-hero-decides-slot.png` shows three arrows dragged onto the hero portrait, with the footer naming Quiver as the intended destination.
- `floor_shortcuts/06-quivered.png` shows three arrows in the selected quiver, two firing choices and an empty floor strip.
- `floor_shortcuts/07-guarded-dagger.png` shows the only floor dagger above Main hand, with the pinned ration and separate action guidance still visible.
- `floor_shortcuts/08-stopped-after-pickup.png` shows Nyx unarmed beside a sleeping creature, with a clear message explaining why equipping stopped after pickup.

### `follow_passage`

- `follow_passage/01-at-door.png` shows a dotted three step route through the open doorway to the highlighted blue footprints.
- `follow_passage/02-passage-actions.png` shows the lit corridor menu with Walk to passage focused while the eastern target remains visible.
- `follow_passage/03-choice.png` shows Lark in the doorway with Run straight pointing east toward the remaining passage marker.
- `follow_passage/04-stop.png` shows Lark stopped beside the next doorway with the winding corridor and descending stairs visible on both maps.

### `food_pickup`

- `food_pickup/01-dagger.png` shows separate dagger and stair badges at Lyra’s feet with Pick up immediately beside My tile.
- `food_pickup/02-ration.png` shows the ration underfoot and Eat from the floor added to the left of the unchanged pickup control.
- `food_pickup/03-eat-choice.png` shows the highlighted ration square above a clear eating prompt with Skip selected and keyboard choices visible.
- `food_pickup/04-picked-up.png` shows the ration pickup message with the floor badge and both item actions cleared.

### `fountain_choice`

- `fountain_choice/01-risk.png` shows the fountain confirmation below Liriel, with a monster warning in gold and No selected by default.
- `fountain_choice/02-declined.png` shows the unchanged first turn, Never mind in the feed and the fountain action still available.
- `fountain_choice/03-native-choice.png` shows the native drink question with a healing potion in slot g and Cancel focused beneath the item row.
- `fountain_choice/04-bottle.png` shows the healing potion selected beside a dagger, with Drink highlighted and matching bottle artwork in the details pane.
- `fountain_choice/05-drank-potion.png` shows a green +1 HP above Liriel, health at 15/15 and the fountain still available on turn two.
- `fountain_choice/06-threat.png` shows an adjacent hostile marked red on both maps, with an eastward Attack action above the dock.
- `fountain_choice/07-all-options.png` shows the fountain menu left of Liriel, keeping both drinking and dipping visible alongside the unobscured hostile.

### `fresh_loot`

- `fresh_loot/01-from-here.png` shows an apple and eleven arrows in the pile tooltip, with both the stairs and hostile creature visible.
- `fresh_loot/02-on-arrival.png` shows the At your feet panel listing an apple, eleven arrows and five daggers above pickup controls.
- `fresh_loot/03-picked-up.png` shows five daggers pinned to F6, two stacks remaining and separate pickup and pinning messages.

### `gamepad_play`

- `gamepad_play/01-pad-menu.png` shows the centered pause menu with Resume B focused, readable seed details and distinct save and quit buttons.
- `gamepad_play/02-pad-inventory.png` shows the wielded spear selected among four stacks, with a readable damage table, gamepad navigation hints and Close B.
- `gamepad_play/03-pad-palette.png` shows Look here highlighted in Commands, with category icons, search field, scrollbar and gamepad instructions clearly separated.
- `gamepad_play/04-pad-safe-stairs.png` shows Brunhild on the upstairs beneath her kitten, with A assigned to Search and the unsuccessful search message visible.
- `gamepad_play/05-stairs-menu.png` shows the upstairs menu beside Brunhild, with Look here focused and the red warning about ending the run fully visible.
- `gamepad_play/06-pad-confirm-leave.png` shows the dungeon exit warning over a dimmed map, with Cancel B focused beside the red Leave the dungeon button.
- `gamepad_play/07-pad-keyboard.png` shows the dust writing keyboard with q focused, an Elbereth shortcut and readable Select, Cancel and OK controls.
- `gamepad_play/08-engrave-add-default.png` shows the engraving prompt with Yes marked Default and the y, n and q choices clearly separated.

### `gray_stones`

- `gray_stones/01-gray-stones-in-pack.png` shows four identical gray stone icons in the pack and matching enlarged artwork beside the selected stone’s actions.
- `gray_stones/02-gray-stone-under-hero.png` shows the gray stone badge beside Brunhild’s feet and matching artwork on the Pick up control.
- `gray_stones/03-gray-stone-on-floor.png` shows the dropped stone on the lit stairs west of Brunhild, with the stair marker visible above it.

### `guide_controls`

- `guide_controls/01-trigger.png` shows Nila beside her dog with Guide RT+X, My tile L3 and the A badge on Search.
- `guide_controls/02-pack.png` shows the focused Pack tab with six illustrated controller tips and Close B in the corner.
- `guide_controls/03-controller.png` shows three aligned columns of controller shortcuts with conditional search and route controls beneath them.
- `guide_controls/04-map.png` shows the Map tab with nine distinct legend entries and readable controller instructions for browsing and choosing.
- `guide_controls/05-survival.png` shows eight illustrated Survival entries in two columns with wrapped text clear of the Close button.
- `guide_controls/06-keyboard.png` shows the Everyday keyboard and mouse controls grouped under Explore, Interact and Menus with Close Esc.
- `guide_controls/07-classic-keys.png` shows the Items and magic reference with distinct lowercase and uppercase shortcuts and complete extended command labels.
- `guide_controls/08-list-keys.png` shows the Lists and other keys page with map shortcuts, list navigation and classic diagonal movement.
- `guide_controls/09-mouse-pack.png` shows the Pack tab explaining mouse clicks, equipment dragging and shortcut aiming in two readable columns.

### `guide_photos`

- `guide_photos/01-wall.png` shows Lark beside three marked wall sections with the illustrated hint and Search again action visible.
- `guide_photos/02-discovery.png` shows the newly discovered wooden door alongside Lark with the discovery message and Open door action.
- `guide_photos/03-doorway.png` shows the open arch beside Lark with the down staircase and its teal arrow visible beyond.
- `guide_photos/04-crossing.png` shows Lark through the doorway with the illuminated arch on her left and stairs on her right.
- `guide_photos/05-stairs.png` shows the teal down arrow beside Lark with the matching stair symbol on the depth one minimap.
- `guide_photos/crossing.png` shows a close view of Lark to the right of the open arch without interface overlays.
- `guide_photos/discovery.png` shows a tight crop of the complete wooden door and Lark standing immediately to its left.
- `guide_photos/doorway.png` shows Lark clearly framed beside the open stone arch with the illuminated threshold visible.
- `guide_photos/stairs.png` shows the descending steps and complete teal arrow to Lark’s right in the guide crop.
- `guide_photos/wall.png` shows the single gold search mark framed beside Lark without other marks entering the crop.

### `hazard_art`

- `hazard_art/01-hazards.png` shows Hild between a friendly dog and hostile rat, with two marked traps above and an amulet below.
- `hazard_art/02-closer.png` shows the enlarged arrow launcher and steel jaws beneath warning triangles, clear of the status panel and minimap.
- `hazard_art/03-arrow-trap.png` shows the highlighted arrow trap beside a matching icon and a single “Trap options” prompt above the dog.
- `hazard_art/04-bear-trap.png` shows the outlined bear trap with a matching card to its right and both warning triangles visible.
- `hazard_art/05-rat.png` shows the red outline around the hostile sewer rat and a dotted two-step approach ending beside it.

### `hero_gear`

- `hero_gear/01-barbarian-weapons.png` shows the selected orc Barbarian holding an axe, with both starting weapon choices legible beneath her portrait.
- `hero_gear/02-wizard.png` shows the full human Wizard from hat to boots, with glowing staff, quarterstaff label and magic marker unobstructed.
- `hero_gear/03-gnome-crossbow.png` shows the neutral gnome Ranger above clearly labeled crossbow and dagger icons, with the descent button fully visible.

### `hero_lineup`

- `hero_lineup/01-heroes-01.png` shows nine labeled comparisons including samurai with katanas, barbarians with swords or axes and monks holding rations.
- `hero_lineup/02-heroes-10.png` shows the knight and priests losing their shields and weapons together, and four wizard pairs with quarterstaves removed.
- `hero_lineup/03-heroes-19.png` shows gnome and orc wizards with quarterstaves beside ranger comparisons that distinguish regular and elven daggers.
- `hero_lineup/04-heroes-28.png` shows rangers, rogues and archeologists with labeled daggers, short swords and bullwhips beside their empty-handed poses.
- `hero_lineup/05-heroes-37.png` shows four archeologists with coiled bullwhips and five club wielders, each paired with a clear empty-handed view.
- `hero_lineup/06-heroes-46.png` shows seven final comparisons with a club, four healer scalpels and two tourists holding slime mold, all clearly labeled.

### `hero_stances`

- `hero_stances/01-human-armed.png` shows human Valkyrie Lark holding spear and shield above the cat, with Spear in the equipment panel.
- `hero_stances/02-human-guard.png` shows Lark holding only the shield, matching the Shield only label and bare hands message.
- `hero_stances/03-human-free.png` shows empty hands below the cat and a readable warning that armor worsened from six to ten.
- `hero_stances/04-human-left.png` shows Lark facing left with the dagger visible and the stair marker on the adjacent tile.
- `hero_stances/05-human-dagger.png` shows the human turning right with dagger raised above the stair marker and Throw in the dock.
- `hero_stances/06-human-restored.png` shows the shield beside Lark’s dagger again, with green armor feedback and a clear equipment confirmation.
- `hero_stances/07-dwarf-armed.png` shows Rowan carrying a round shield and spear, with the full Dwarvish spear label visible.
- `hero_stances/08-dwarf-guard.png` shows Rowan guarding with a shield and empty weapon hand while the HUD reads Shield only.
- `hero_stances/09-dwarf-free.png` shows the unarmed dwarf below the pet and a gold armor warning beneath the portrait panel.
- `hero_stances/10-dwarf-left.png` shows Rowan facing left with a bright dagger, exposed stairs to the right and Throw available.
- `hero_stances/11-dwarf-dagger.png` shows the dwarf facing right on the stairs with a raised dagger and an empty shield hand.
- `hero_stances/12-dwarf-restored.png` shows Rowan holding both dagger and shield while the green armor notice confirms improvement to six.

### `hidden_exit`

- `hidden_exit/01-no-spoilers.png` shows Lark on the only known staircase in a sealed room with just Stairs up under Find.
- `hidden_exit/02-walk-to-wall.png` shows the eastern wall outlined in gold and a dotted path ending six steps from Lark.
- `hidden_exit/03-picture-hint.png` shows the illustrated Hidden doors hint above the room with three wall sections highlighted beside Lark.
- `hidden_exit/04-search-area.png` shows eight neighboring squares outlined around Lark with a one turn tooltip and separate ten turn search button.
- `hidden_exit/05-door-found.png` shows a closed door in the eastern wall with the discovery message and Open door pointing right.
- `hidden_exit/06-extra-search.png` shows two search marks above and below the closed door with the repeated search logged.
- `hidden_exit/07-stairs-revealed.png` shows the open doorway and a dotted path through it to the newly visible down staircase.
- `hidden_exit/08-go-down.png` shows Lark inside the smaller room on the stairs with Go down the stairs available.
- `hidden_exit/09-next-floor.png` shows the depth two banner, Lark on the up staircase and a yellow creature marked on the minimap.

### `hint_preferences`

- `hint_preferences/01-muted-action.png` shows Echo in a sealed room with Walk to wall available and the picture hint absent.
- `hint_preferences/02-first-hint.png` shows the Hidden doors picture hint fitting between the character panel and minimap with an accessible close button.
- `hint_preferences/03-muted.png` shows the Play settings with First-time picture hints switched Off and Show again beside the toggle.
- `hint_preferences/04-after-pack.png` shows the restored Hidden doors hint above Echo’s room with Inventory highlighted and Walk to wall available.

### `history_search`

- `history_search/01-latest.png` shows the latest turn with teal questions and white responses, all category filters and a count of 13 entries.
- `history_search/02-prologue.png` shows the complete italic prologue wrapping inside the history panel, followed by a distinct turn one heading.
- `history_search/03-found-phrase.png` shows one matching paragraph with both words of “most powerful” highlighted across a line break.
- `history_search/04-empty-questions.png` shows Questions selected with zero matches, a readable hint to clear the search and a disabled Copy shown button.
- `history_search/05-question.png` shows four teal questions under turn one after clearing the search, with all three footer actions visible.

### `hud_pickup`

- `hud_pickup/01-at-your-feet.png` shows four labeled stacks beneath the enlarged minimap and clear instructions for dragging items into quick slots.
- `hud_pickup/02-pick-and-pin.png` shows the eleven-arrow drag preview and highlighted quick slots with F6 outlined in gold.
- `hud_pickup/03-pinned.png` shows eleven arrows pinned to F6 with Ready visible and three stacks remaining under Lotte.
- `hud_pickup/04-readied.png` shows the quiver confirmation and F6 updated from Ready to Fire with all eleven arrows.
- `hud_pickup/05-pick-into-pack.png` shows five daggers being dragged toward Inventory while the remaining three ground stacks stay readable.
- `hud_pickup/06-single-stack.png` shows a single apple drag preview, separate floor actions and the highlighted F7 destination.
- `hud_pickup/07-apple-ready.png` shows the apple pinned to F7 with Eat beside Fire and both pickup messages unobstructed.

### `hud_sizes`

- `hud_sizes/01-width-1067.png` shows Wilhelmina’s hat fully inside the rectangular frame, readable Health and Power values, and both door prompt buttons.
- `hud_sizes/02-width-1201.png` shows a clear gap between Gear and the door prompt, with the wizard’s shoulders contained and no stray magic.
- `hud_sizes/03-width-1391.png` shows Look and Map fitting beside Cast while the wizard portrait and the two door choices remain clear.
- `hud_sizes/04-width-1600.png` shows the complete Spells shortcut, a single line of welcome text, and a clean wizard portrait beside the quarterstaff label.
- `hud_sizes/05-compact-status.png` shows the up staircase indicator, unobstructed My tile and Guide buttons, and readable shortcut badges after cancelling.
- `hud_sizes/06-resized-pack.png` shows Wilhelmina centered inside the gold medallion without magic fragments, with quarterstaff actions readable beside the scrolling item grid.

### `identify_pick`

- `identify_pick/01-unknown-effect.png` shows the selected milky potion with an unknown effect badge and a prominent Show identify scroll button.
- `identify_pick/02-found-scroll.png` shows both uncursed identify scrolls selected as one stack, with Read highlighted and quantity controls visible.
- `identify_pick/03-choose.png` shows six unchecked choices grouped by type, focus on the milky potion and the Identify button disabled.
- `identify_pick/04-identify-picked.png` shows the emerald potion checked in gold, its name below the grid and the Identify button enabled.
- `identify_pick/05-identified.png` shows the restored dungeon HUD and a clear log entry identifying item h as an uncursed potion of sleeping.

### `inventory_equipment`

- `inventory_equipment/01-inventory.png` shows four pack stacks, the main hand spear selected and separate panels for equipment, actions and ground items.
- `inventory_equipment/02-dagger-selected.png` shows the alternate dagger highlighted beside a readable damage comparison and Swap to this weapon action.
- `inventory_equipment/03-equipment.png` shows the dagger in Brunhild’s main hand and the spear listed as the alternate weapon.
- `inventory_equipment/04-shield-slot.png` shows the selected shield slot, four protection points and visible Take off and Inspect item controls.
- `inventory_equipment/05-after-takeoff.png` shows the emptied shield slot, the shield available to equip again and armor weakening from 6 to 10.
- `inventory_equipment/06-alternate-slot.png` shows an empty Alternate slot with the spare spear and currently wielded dagger listed as options.
- `inventory_equipment/07-alternate-set.png` shows the spear restored to Alternate, the dagger retained in Main hand and dual wielding available.
- `inventory_equipment/08-spear-selected.png` shows the alternate spear selected with a dagger damage comparison and a clearly labeled Read lore shortcut.
- `inventory_equipment/09-lookup.png` shows the spear lore in a centered panel with the full attribution and Back to inventory button visible.
- `inventory_equipment/10-back-to-spear.png` shows the inventory reopened with the spear selection, damage comparison and weapon controls preserved.

### `inventory_places`

- `inventory_places/01-inventory-places.png` shows eleven equipped items with gold placement labels, a cursed long sword and blessed food rations.
- `inventory_places/02-chain-mail-detail.png` shows chain mail labeled Worn as body armor, with protection values and a readable cloak removal warning.
- `inventory_places/03-lamp-actions.png` shows the wielded lamp selected with Light highlighted, plus Put away and Rub controls.
- `inventory_places/04-after-rub.png` shows Brunhild back on the map holding the oil lamp, with Nothing happens in the log.

### `invisibility`

- `invisibility/01-invisible.png` shows Ghost as a cyan outline over the stairs with a faded portrait and a clear invisibility message.
- `invisibility/02-visible-again.png` shows Ghost’s solid sprite and fully colored portrait restored on turn 442 as the feed confirms visibility.

### `item_appearances`

- `item_appearances/01-gems-in-pack.png` shows identical green gem icons in f and g, distinct red, blue and yellow gems, and a plain gray stone.

### `item_picks`

- `item_picks/01-look-which-item.png` shows the selected spear in the lookup grid, with a readable description below the four item cards.
- `item_picks/02-eat-which-item.png` shows the full pack under the eating question, including the ration labeled d and a focused Cancel button.
- `item_picks/03-wield-which-item.png` shows the spear and dagger under the wield question, with separate bare hands and Cancel controls.

### `known_shaft`

- `known_shaft/01-step-choice.png` shows the outlined trap door beside Lyra, with Look closely focused above the red step option.
- `known_shaft/02-native.png` shows one warning below the traps explaining fall damage, with Cancel marked as the default beside Step.
- `known_shaft/03-my-tile.png` shows Lyra’s tile menu identifying a hole and offering Jump down the hole below Pack & equipment.
- `known_shaft/04-risk.png` shows a jump confirmation beneath the highlighted hero with a readable health warning and Cancel focused on the left.
- `known_shaft/05-landing.png` shows Lyra beside gold on depth 2 with 9/14 health and a five-point loss in the feed.
- `known_shaft/06-step-choice.png` shows the trap door selected again at full health, with a numbered step option and visible Close control.
- `known_shaft/07-fallback.png` shows the fallback warning below the outlined trap door, with Cancel Esc highlighted beside the red step button.
- `known_shaft/08-my-tile.png` shows the hole under Lyra identified above six actions, with Look here focused and the jump marked red.
- `known_shaft/09-risk.png` shows the jump warning clear of Lyra and the dock, with Cancel and the full descent label visible.
- `known_shaft/10-landing.png` shows the depth 2 banner, matching minimap and five lost health points above the restored movement controls.

### `large_documents`

- `large_documents/01-attributes.png` shows Tala’s Wizard portrait, all six characteristics and a scrollable status section above the fixed Close button.
- `large_documents/02-discoveries.png` shows 24 discoveries with separate category and item scrollbars, partial spellbook cards at the scroll boundary and an intact footer.
- `large_documents/03-skills.png` shows three skill columns with readable rank markers and separate scrollbars for weapons and spells above Close Esc.
- `large_documents/04-conduct.png` shows two large columns of starred conduct entries, with longer descriptions wrapping neatly and the Close button clear.
- `large_documents/05-overview.png` shows a centered overview with level 1 marked You are here, leaving the dimmed HUD and action bar visible.
- `large_documents/06-options.png` shows General and Behavior settings with aligned toggle controls, plus Show descriptions and Done Esc below the scrolling area.
- `large_documents/07-name.png` shows six illustrated naming choices with readable shortcuts and wrapped labels, leaving Cancel Esc unobstructed below.
- `large_documents/08-look.png` shows a scrollable grid of lookup choices with two complete rows, visible shortcuts and a fixed Cancel Esc button.
- `large_documents/09-guides.png` shows the first twelve help choices with legible descriptions and keyboard shortcuts across four columns above Cancel Esc.
- `large_documents/10-last-guide.png` shows the help list scrolled to the bottom with Support information fully visible and outlined for keyboard focus.

### `large_interface`

- `large_interface/01-introduction.png` shows Tala’s Amulet of Yendor introduction, the stairs objective and both footer buttons clear of the artwork.
- `large_interface/02-playing.png` shows Tala’s hat and face inside the portrait frame, with quarterstaff, health, power and all action labels readable.
- `large_interface/03-inventory.png` shows the Wizard’s face and hat centered between equipment slots, with the selected quarterstaff and its actions readable.
- `large_interface/04-help.png` shows the Basics tab with illustrated stairs and hidden door instructions above the scrollable guide’s separate Close button.
- `large_interface/05-history.png` shows the full prologue and first turn greeting beneath the search field and eight readable filter tabs.
- `large_interface/06-palette.png` shows the focused command search, highlighted Look here action and red dungeon exit warning above keyboard navigation hints.
- `large_interface/07-settings.png` shows Play settings with Gold only and Arrows & hjkl selected, leaving room for reset and close controls.
- `large_interface/08-game_menu.png` shows Tala’s pause menu with Resume highlighted, seed 1001 visible and separate save and quit buttons.
- `large_interface/09-transfers.png` shows an empty floor beside eleven pack stacks, with the scrollbar and bottom transfer controls clearly separated.
- `large_interface/10-spells.png` shows Force bolt and Confuse monster side by side with readable power costs, failure rates and pin buttons.

### `last_room`

- `last_room/01-ordinary-door.png` shows Vale beside the first closed door with its Open door tooltip and matching eastward action.
- `last_room/02-ordinary-door.png` shows the second closed door highlighted across the corridor with the first doorway open behind Vale.
- `last_room/03-out-of-options.png` shows the illustrated search hint and three highlighted wall tiles beside Vale in the eastern room.
- `last_room/04-the-way-down.png` shows the discovered doorway open toward the descending stairs and the discovery message above the dock.

### `lichen_room`

- `lichen_room/01-no-doors.png` shows Liv on the stairs in a sealed room, with a distant green lichen matching the red minimap marker.
- `lichen_room/02-first-try.png` shows three marks on the northern wall below the illustrated hidden doors tip, with the distant lichen unobscured.
- `lichen_room/03-new-wall.png` shows three attempts on each highlighted wall tile, a readable retry explanation and the emphasized Next wall button.
- `lichen_room/04-nearby-threat.png` shows Liv beside the lichen, with an eastward Attack button and the illustrated wall hint dismissed.

### `life_saving`

- `life_saving/01-before-the-lava.png` shows the Valkyrie immediately west of lava at full health, with the worn amulet confirmed in the log.

### `lighten_load`

- `lighten_load/01-loaded.png` shows the Burdened notice, Drop shortcut and four floor stacks listed separately beside Brunhild.
- `lighten_load/02-compare.png` shows four ground stacks opposite three carried suits of splint mail with focus on the first carried suit.
- `lighten_load/03-drop-one.png` shows a check beside item g, one selected in the header and the enabled Drop button below.
- `lighten_load/04-lighter.png` shows the green recovery message and five stacks indicated both under Brunhild and on Pick up.

### `locked_door`

- `locked_door/01-locked-door-actions.png` shows Brunhild beside the closed door with separate buttons to unlock it, kick it open or walk west.
- `locked_door/02-known-lock.png` shows the outlined door beside a numbered Locked door menu with Unlock with lock pick highlighted.
- `locked_door/03-palette-lock-actions.png` shows the Commands panel with unlocking and kicking listed first under Available here, above other local actions.
- `locked_door/04-pad-kick-in-palette.png` shows Kick it open highlighted in the palette, with D-pad navigation and A and B controls below.
- `locked_door/05-unlock-question.png` shows the Unlock it question below the door, with Cancel marked as default and both shortcuts legible.
- `locked_door/06-hero-card-ground.png` shows the expanded hero card identifying the staircase, a successful lock picking message and the Open door action.
- `locked_door/07-pick-dropped.png` shows the dropped pick beside the staircase marker, an empty F3 slot and a clear Pick up button.
- `locked_door/08-pick-returned.png` shows the pickup confirmation, restored F3 pick icon and Unlock with lock pick action beside Kick it open.

### `look_and_minimap`

- `look_and_minimap/01-hover-pet.png` shows the highlighted kitten below Brunhild with a readable card describing its size, temperament and Swap places action.
- `look_and_minimap/02-look-target.png` shows gold brackets around Brunhild and a Look banner explaining mouse selection, arrow movement and cancellation.
- `look_and_minimap/03-look-result.png` shows the Tame kitten callout directly below the pet, leaving both sprites unobstructed and matching the message log.
- `look_and_minimap/04-pet-context-menu.png` shows the kitten menu with Swap places highlighted, four alternatives and a red warning for Kick it.
- `look_and_minimap/05-preview-travel.png` shows a four-step dotted route west on both maps after Brunhild swaps places with the kitten.
- `look_and_minimap/06-after-minimap-travel.png` shows Brunhild at the destination on turn six, both routes cleared and the kitten beside the stairs.

### `loot_redirect`

- `loot_redirect/01-loot-redirected.png` shows two distinctly illustrated scrolls inside the large box, an empty pack and an enabled Take all button.
- `loot_redirect/02-scroll-taken.png` shows the XOR OTA scroll at pack letter f and the uncursed identify scroll remaining in the box.
- `loot_redirect/03-carried-sack.png` shows a ration and identify scroll inside the bag, with only the dagger and apples in the pack.
- `loot_redirect/04-carried-sack-after.png` shows the dagger alone inside the bag and three clearly separated rows for apples, scroll and ration in the pack.

### `lost_after_fall`

- `lost_after_fall/01-before-jump.png` shows a warning by Liv, the kitten across the room and a red Jump down the hole action.
- `lost_after_fall/02-landing.png` shows Liv beside a lichen at depth two, four health lost and the kitten last seen at depth one.

### `map_gestures`

- `map_gestures/01-survey.png` shows Rin and the sleeping creature in the lower left with Center hero and Attack still visible.
- `map_gestures/02-zoom.png` shows the enlarged room with the sleeping creature, gold pile and highlighted zoom button clearly visible.
- `map_gestures/03-overview.png` shows the entire known room centered above the Find controls for Passage and Stairs up.
- `map_gestures/04-hero-menu.png` shows Rin’s staircase menu with Look here selected and the warning about leaving the dungeon in red.

### `map_in_play`

- `map_in_play/01-caught-on-map.png` shows the overview with six damage above Sigrun, the bear trap message and a separate one-turn Struggle button.
- `map_in_play/02-pad-struggle.png` shows the bear trap and ration in Sigrun’s tooltip, with A assigned to Struggle in both places.
- `map_in_play/03-pickup-on-map.png` shows the escape message and ration pickup control alongside both stair choices while the overview stays open.
- `map_in_play/04-collected.png` shows the food ration pickup message, the cleared item badge and a green health gain above Sigrun.

### `map_landmarks`

- `map_landmarks/01-places.png` shows both stair arrows, two closed doors and the passage footprints matching the Find controls.
- `map_landmarks/02-first-door.png` shows the northern door selected with the two step route ending on the adjacent floor.
- `map_landmarks/03-passage.png` shows a dotted route across the stairs to the eastern footprints with nine steps shown.
- `map_landmarks/04-down.png` shows the down staircase framed in teal with five steps and the matching Find button selected.
- `map_landmarks/05-on-stairs.png` shows Ada on the down staircase at depth one with descent offered separately above the dock.
- `map_landmarks/06-already-here.png` shows the controller overview marking Ada’s current staircase with You’re here replacing the travel action.
- `map_landmarks/07-pad-return.png` shows eight steps to the up staircase with A for Travel and both bumper hints readable.
- `map_landmarks/08-walk-to-door.png` shows a three step approach from the stairs to the tile below the highlighted northern door.
- `map_landmarks/09-beside-door.png` shows Ada directly beneath the closed door with Open door pointing upward beside My tile.

### `melee_click`

- `melee_click/01-approach.png` shows a dotted two-step approach ending beside the sleeping kobold and a clear movement tooltip.
- `melee_click/02-stick-attack.png` shows Aster beside the sleeping kobold with a westward Attack button and Left stick hint.
- `melee_click/03-attack-command.png` shows Attack unarmed pointing west under Available here, with controller navigation and cancellation hints visible.
- `melee_click/04-attack-action.png` shows Attack unarmed selected in the western kobold’s action menu, leaving both combatants visible.
- `melee_click/05-blow-1.png` shows a floating Hit above the flashing kobold and a log reporting its awakening and failed counterattack.
- `melee_click/06-blow-2.png` shows separate Miss and red damage labels above the combatants, with Aster’s health reduced to 15.
- `melee_click/07-blow-3.png` shows another Hit over the kobold and a green healing label matching Aster’s restored health.
- `melee_click/08-afterwards.png` shows both combatants still adjacent after the effects clear, with the attack control and recent log visible.

### `melee_quiver`

- `melee_quiver/01-friendly-lane.png` shows the western peaceful newt outlined in gold, with Cancel B focused over the dimmed targeting screen.
- `melee_quiver/02-dagger-ready.png` shows the dagger in Ash’s hand and the attack tooltip while the Fire shortcut still lists twelve arrows.
- `melee_quiver/03-attack-options.png` shows Attack with dagger selected above both firing choices and a clearly labeled one-turn bow swap.
- `melee_quiver/04-swap-to-dagger.png` shows Fire arrows selected with the bow equipped and the one-turn dagger swap listed above Bash with bow.
- `melee_quiver/05-after-swap.png` shows the dagger back in hand, the bow listed as alternate and the southward Attack button restored.
- `melee_quiver/06-dagger-strike.png` shows floating Miss text below the southern newt, matching the combat log, with twelve arrows still available.

### `mixed_controls`

- `mixed_controls/01-repeat-23.png` shows Repeat 23 centered between the hero panel and minimap, with keyboard hints for Search, Wait and Cancel.
- `mixed_controls/02-devices-switched.png` shows Repeat 2 with the controller cancellation button and a readable reminder to finish the current prompt.
- `mixed_controls/03-commands-key.png` shows the Commands search field focused above a scrollable list with shortcuts, category icons and a red exit warning.
- `mixed_controls/04-keep-direction.png` shows the Open prompt with stick and D-pad instructions, directional markers around Kit and separate A and B choices.
- `mixed_controls/05-number-pad-12.png` shows Repeat 12 above the room with Search, Wait and Cancel shortcuts clear of both corner panels.
- `mixed_controls/06-pad-step.png` shows Num one step west of the stairs, turn two on the hero panel and keyboard shortcuts in the dock.

### `mold_room`

- `mold_room/01-no-doors.png` shows Liv near the north wall of a room without doors and green mold marked as hostile across the floor.
- `mold_room/02-first-try.png` shows one mark on each nearby wall tile, the illustrated tip and a ten-turn search option beside Next wall.
- `mold_room/03-new-wall.png` shows three attempts per marked wall tile, highlighted Next wall and an available ten-turn retry beside it.
- `mold_room/04-nearby-threat.png` shows the adjacent mold with an eastward Attack button replacing both wall suggestions and no remaining tip.

### `movement_menu`

- `movement_menu/01-choose.png` shows Walk focused above Long run and Fight once, with Travel, Look and Map available below.
- `movement_menu/02-too-far.png` shows the distant square outlined beside a warning about fight range, with Cancel still visible beneath Fight.
- `movement_menu/03-guard-kitten.png` shows the kitten highlighted west of Aya beneath a confirmation dialog with Cancel focused to the left of Attack.
- `movement_menu/04-guard-peaceful.png` shows the sleeping lichen highlighted north of Aya and a confirmation below identifying the target as peaceful.
- `movement_menu/05-hostile.png` shows the highlighted goblin beside a tooltip identifying it as hostile and offering an attack with the dagger.
- `movement_menu/06-back-to-walk.png` shows the hit message above the goblin and in the feed, with Walk and Run restored to the dock.
- `movement_menu/07-look.png` shows Look instructions between the corner panels and a gold cursor framing Aya beneath Select and Cancel.
- `movement_menu/08-travel.png` shows travel instructions wrapping neatly above the Travel and Cancel controls, with the cursor still on Aya.

### `moving_click`

- `moving_click/01-walk.png` shows Liv on the up staircase with a two step route ending beside the eastern wall.
- `moving_click/02-wall-under-pointer.png` shows Liv at the eastern wall on turn three with an unmarked search preview covering eight neighbors.
- `moving_click/03-two-searches.png` shows three wall sections marked twice with a two turn search result and the Hidden doors hint.

### `music`

- `music/01-oracle.png` shows the Oracle between four fountains at depth six, with Chat and the full action bar visible.
- `music/02-mines-calm.png` shows a white gem beneath the hero in the Gnomish Mines, matching the log and Pick up button.
- `music/03-sokoban.png` shows Sokoban boulders and a row of pits, with separate east and south push controls.
- `music/04-medusa.png` shows Medusa beside the hero at depth 24, with separate Attack and Open door controls above the toolbar.
- `music/05-now-playing.png` shows Audio settings with both volume sliders, the current dungeon track and an unobstructed Reject this take button.
- `music/06-rejected.png` shows a new track under Now playing and the previous track clearly listed under Last rejected.
- `music/07-tense.png` shows two soldier ants flanking the hero, a red warning at three health and both attack directions.
- `music/08-tombstone.png` shows Music’s death after two turns, the soldier ant combat log and three unobstructed navigation buttons.

### `native_pickup`

- `native_pickup/01-pickup-list.png` shows an unchecked list of arrows, a dagger and rations under controller instructions, with Pick up disabled.
- `native_pickup/02-two-arrows.png` shows two of three arrows selected, a two-item total and an enabled Pick up button.
- `native_pickup/03-another-stack.png` shows both rations checked while the remaining arrow and dagger stay unchecked under mouse instructions.
- `native_pickup/04-picked-up.png` shows the dagger pickup message and matching two-stack indicators at Liriel’s feet and above the dock.

### `natural_exit`

- `natural_exit/01-depth-three.png` shows Indy on depth three beside gold and a potion with the fall damage logged.
- `natural_exit/02-natural-hint.png` shows the illustrated hidden door hint above highlighted corner walls and a ten-turn search button.
- `natural_exit/03-working-around.png` shows five wall tiles marked with ten attempts each and Next wall highlighted for Indy.
- `natural_exit/04-outcome.png` shows a newly discovered door north of Indy with matching minimap marker, message and Open door action.

### `object_art`

- `object_art/01-scale-and-alpha.png` shows eight labeled sprites on stone and checkerboards, including a distinct newt and corpse, without visible matte residue.

### `options_page`

- `options_page/01-options.png` shows NetHack’s General and Behavior settings with autopickup enabled and Show descriptions visible beneath the scrolling list.
- `options_page/02-options-described.png` shows autopickup switched off and readable descriptions beneath option names, with Hide descriptions available beside Done.

### `oracle`

- `oracle/01-oracle.png` shows the Oracle’s cockatrice advice wrapped fully inside the parchment, with Continue and Esc below.

### `overview_branches`

- `overview_branches/01-overview-branches.png` shows two branch columns with depth 10 highlighted in the Gnomish Mines and Close focused below.

### `pack_amounts`

- `pack_amounts/01-choose-four.png` shows twelve quivered arrows selected, Drop 4 beside the quantity controls and both firing choices fully readable.
- `pack_amounts/02-drag-four.png` shows the arrow over the highlighted floor target, with Drop 4 of 12 above and a matching drop button.
- `pack_amounts/03-eight-left.png` shows eight arrows in both the quiver and F3, four on the floor and the confirmed drop below.
- `pack_amounts/04-one-ready.png` shows Ari holding a bow, one arrow on F3 and the pickup action above the compact dock.

### `pack_positions`

- `pack_positions/01-before.png` shows the bow selected, two arrows in the next slot and the dagger immediately to their right.
- `pack_positions/02-empty-quiver.png` shows Lyra holding her bow, the Quiver empty message and a vacant Fire shortcut beside Eat.
- `pack_positions/03-vacancy.png` shows five stacks with a vacant slot between bow and dagger, plus the Choose ammo action.
- `pack_positions/04-skip-gap.png` shows teal focus on the dagger beyond the empty slot and Wield highlighted beside the comparison.
- `pack_positions/05-in-hand.png` shows the dagger in Lyra’s hand and status panel, with Attack aimed at the southern newt.

### `pack_scrolling`

- `pack_scrolling/01-top.png` shows the first six items in a thirteen-stack pack, with the quarterstaff selected and damage figures aligned.
- `pack_scrolling/02-holding-at-bottom.png` shows the scrollbar at the bottom and the dragged quarterstaff over the magic marker, with a letter swap preview.
- `pack_scrolling/03-holding-at-top.png` shows the magic marker highlighted at the top and the reverse swap between m and a in the footer.
- `pack_scrolling/04-pointer-menu.png` shows a seven-action magic marker menu fully contained within the inventory, alongside the marker’s charge count.
- `pack_scrolling/05-filter.png` shows the cloak search returning one equipped item, with its protection values and Take off action visible.
- `pack_scrolling/06-no-results.png` shows zero matches for cloakx, an empty grid with explanatory text and a visible Show all items button.

### `pack_workflow`

- `pack_workflow/01-one-workspace.png` shows the selected identify scroll, empty equipment and quick slots, and three floor stacks together in Inventory.
- `pack_workflow/02-floor-to-pack.png` shows the dragged dagger over the highlighted pack while the scroll filter and valid equipment targets remain visible.
- `pack_workflow/03-pin-dagger.png` shows the dagger over F6 with base damage, Wield and alternative actions fully visible in the details panel.
- `pack_workflow/04-equip-in-hand.png` shows the pinned dagger over Main hand, the equip instruction below and Wield assigned to F3.
- `pack_workflow/05-equipped.png` shows the dagger in Main hand, a matching pack badge, Put away and Inspect item controls, and F3 Throw.
- `pack_workflow/06-hand-to-pack.png` shows the dagger over the highlighted pack, with the removal hint below and its Main hand badge still visible.
- `pack_workflow/07-hud-ready.png` shows Kit unarmed on the stairs with two stacks underfoot, the bare hands message and Wield on F3.
- `pack_workflow/08-hud-verb-changed.png` shows Kit holding the dagger on the map, the same weapon on the hero card and Throw on F3.
- `pack_workflow/09-reorder-on-hud.png` shows the dagger dragged from F3 onto F6, highlighted quick slots and a clear right-click cancellation hint.
- `pack_workflow/10-aim.png` shows an eastward throw preview across two squares, a clear target outline and separate Ceiling, Floor and Cancel controls.
- `pack_workflow/11-drop-on-floor.png` shows the wielded dagger dragged over the highlighted floor strip, with Drop and the F6 Throw shortcut visible.
- `pack_workflow/12-back-on-floor.png` shows the dagger returned to the floor, empty Main hand and shortcut slots, and the drop confirmation.

### `pad_actions`

- `pad_actions/01-box-actions.png` shows the locked chest assigned to A, a key in quick items and separate chest and stair markers.
- `pad_actions/02-use-key.png` shows the skeleton key action focused above trap inspection, with the melee weapon requirement visible on the disabled row.
- `pad_actions/03-confirm.png` shows an unlock confirmation over the dimmed board with Cancel selected by default and both controller hints legible.
- `pad_actions/04-unlocked.png` shows the success message above the dock and the A shortcut updated to Open chest on turn two.
- `pad_actions/05-contents.png` shows the dagger focused above a gunyoki, three pack entries and readable controller instructions below the two panes.
- `pad_actions/06-taken.png` shows the dagger in pack slot i and the remaining gunyoki focused, with both stack counts updated.

### `pad_alignment`

- `pad_alignment/01-monk.png` shows Kestrel as a human monk with the Female button focused and Neutral selected in the alignment row.
- `pad_alignment/02-alignment.png` shows the focus outline on Chaotic while Neutral remains selected, with the Start and Back prompts visible.
- `pad_alignment/03-arrival.png` shows Kestrel’s monk introduction over the dimmed dungeon, with the stairs objective and Enter the dungeon button unobstructed.

### `pad_door`

- `pad_door/01-two-choices.png` shows Rowan beside the closed door, a locked message in the feed and Unlock or kick assigned to A.
- `pad_door/02-pick-or-kick.png` shows the outlined door beside a menu focused on unlocking with the lock pick, above kicking and inspection.
- `pad_door/03-kick-ready.png` shows the dropped lock pick beside the stair marker, with separate A kick and L3 pickup shortcuts.
- `pad_door/04-choose-kick.png` shows Kick it open focused in the shorter door menu with Look closely and Close B beneath it.
- `pad_door/05-result.png` shows the door still shut on turn three, with Still locked beneath the impact message and kicking available again.

### `pad_first_run`

- `pad_first_run/01-guide-return.png` shows the castle title screen with focus restored to Field guide beneath the clearly labeled start options.
- `pad_first_run/02-hero-chooser.png` shows Valkyrie selected and focused, Brunhild’s portrait centered and the character choices, seed field and Start prompt visible.
- `pad_first_run/03-role-focus.png` shows Samurai outlined in turquoise while Valkyrie retains its gold checkmark, portrait and equipment description.
- `pad_first_run/04-samurai.png` shows the checked Samurai role with matching portrait, lawful human settings and clearly visible katana and yumi labels.
- `pad_first_run/05-introduction.png` shows Elspeth’s Valkyrie introduction, the illustrated Amulet of Yendor, the stairs objective and a focused Enter the dungeon button.
- `pad_first_run/06-overview.png` shows Elspeth highlighted on the stairs, with a readable inspection panel and separate gamepad shortcuts for finding landmarks.
- `pad_first_run/07-history-focus.png` shows Message history outlined on the pause menu, with the long dungeon seed fully visible beside Copy seed.
- `pad_first_run/08-history.png` shows a wrapped prologue and turn one greeting beneath the history filters, with Close B clearly focused.

### `pad_fountain`

- `pad_fountain/01-fountain.png` shows Astrid standing above a blue fountain badge, with L3 offering fountain options and A assigned to Search.
- `pad_fountain/02-options.png` shows the current square menu beside Astrid, with Drink from fountain focused and Close B fully visible.
- `pad_fountain/03-travel.png` shows a one-step destination east of the fountain, matching the minimap cursor and the Travel and Cancel prompt.

### `pad_gear`

- `pad_gear/01-shield.png` shows the worn shield focused in teal, its protection and enchantment readable above Take off and Inspect item.
- `pad_gear/02-take-off.png` shows Take off highlighted below the shield details, with matching A and B prompts along the bottom.
- `pad_gear/03-replace.png` shows the empty shield slot and a focused replacement beside the amber armor change from 6 to 10.
- `pad_gear/04-equipped.png` shows the shield equipped again, improved armor in green and a confirmation below the quick slots.

### `pad_lore`

- `pad_lore/01-amulet.png` shows the oval amulet selected beside the cursed hexagonal amulet, with Effect unknown visible and Put on focused.
- `pad_lore/02-lore.png` shows Read lore outlined in teal and the matching A button instruction at the bottom of Inventory.
- `pad_lore/03-reader.png` shows the complete oval amulet passage, its Edith Nesbit attribution and a focused Back to inventory button.
- `pad_lore/04-return.png` shows the oval amulet still selected, its effect unknown and focus restored to Read lore.
- `pad_lore/05-risk.png` shows the choking and curse warning centered over Inventory with Cancel B highlighted beside the red Put on action.

### `pad_magic`

- `pad_magic/01-cast-key.png` shows Liriel between the kitten and chest, with RT+RB displayed above Cast in the compact toolbar.
- `pad_magic/02-effect.png` shows Force bolt selected beside Protection, each with readable effects, a cost of five power and zero percent casting failure.
- `pad_magic/03-spellbook.png` shows both spell cards in the Spellbook, with reordering instructions, pin controls, Sort and focused Close.
- `pad_magic/04-point.png` shows directional arrows around Liriel and the Force bolt prompt listing five power and gamepad targeting controls.

### `pad_map`

- `pad_map/01-browse.png` shows a wall selected northeast of Brunhild with the one turn search area and controller prompt visible.
- `pad_map/02-walk-here.png` shows the controller cursor three squares west of Brunhild with a dotted route and A Walk here prompt.
- `pad_map/03-arrival.png` shows Brunhild alongside the cat on turn four with the normal controller dock and minimap restored.
- `pad_map/04-swap-back.png` shows Quick items highlighting the spear under Swap with the dagger in hand and Inspect X available.
- `pad_map/05-inspect-weapon.png` shows the alternate spear selected in Inventory with a damage comparison against the dagger marked In hand.

### `pad_pickup`

- `pad_pickup/01-floor-options.png` shows Liriel standing on three stacks, with distinct L3 Food options and A Pick up prompts.
- `pad_pickup/02-food-focus.png` shows Eat from the floor focused above the red exit warning, with Liriel’s tile still visible beside the menu.
- `pad_pickup/03-two-arrows.png` shows two of three arrows selected for pickup, with matching quantity controls and an X Pick up 2 prompt.
- `pad_pickup/04-one-left.png` shows one arrow remaining on the floor and two in the pack, with all selection boxes cleared.

### `pad_ranger`

- `pad_ranger/01-enabled.png` shows the human Ranger selected, controller focus on Male and disabled Dwarf and Lawful choices visibly dimmed.
- `pad_ranger/02-elf.png` shows Elf focused, Chaotic selected and the matching Ranger portrait above the elven bow and dagger previews.
- `pad_ranger/03-gno.png` shows Gnome focused, Neutral selected and the shorter Ranger portrait above crossbow and dagger labels.
- `pad_ranger/04-neutral.png` shows the teal focus outline on Neutral with both unavailable alignments muted and the gnome description fully visible.

### `pad_search`

- `pad_search/01-sealed.png` shows a two-step route to the north wall, illustrated hidden-door guidance and the RT+Y Walk to wall prompt.
- `pad_search/02-walk.png` shows Walk to wall focused first in Commands, with controller navigation instructions and the exit warning clearly separated.
- `pad_search/03-beside-wall.png` shows Aster beside the highlighted wall, with separate RT+Y Next wall and RT+A Search 10 turns shortcuts.
- `pad_search/04-confirm-search.png` shows Search 10 turns highlighted above Next wall, with the D-pad, A and B instructions fully visible.
- `pad_search/05-marked.png` shows three wall tiles marked ×10, a dotted path east and guidance explaining the search counts.
- `pad_search/06-effort.png` shows a ten-turn search tooltip below the tutorial, leaving the wall marks and controller shortcuts visible.
- `pad_search/07-door.png` shows a newly revealed door on the east wall, the discovery message and a directional Open door prompt.
- `pad_search/08-route-ended.png` shows the No route here message below the discovery confirmation, with the door and opening shortcut still visible.

### `pad_shortcuts`

- `pad_shortcuts/01-fire.png` shows Fire focused in Quick items, with twelve quivered arrows, the volley warning and Inspect X clearly legible.
- `pad_shortcuts/02-wand.png` shows the digging wand highlighted under Zap, with the A Aim hint and charge cost fully visible.
- `pad_shortcuts/03-inspect.png` shows the pinned digging wand selected in inventory, with three charges, matching quick slot and readable navigation hints.
- `pad_shortcuts/04-action.png` shows focus on Zap in the wand action panel, with matching A Zap and B Back hints below.
- `pad_shortcuts/05-repinned.png` shows the restored digging wand shortcut beside Fire and focus on Unpin, matching the footer’s controller prompt.
- `pad_shortcuts/06-empty.png` shows the third empty slot focused for assignment, a matching slot number in the prompt and Inspect X disabled.
- `pad_shortcuts/07-assign.png` shows the light wand selected for slot three, with a dim preview and clearly labeled pin and cancel controls.
- `pad_shortcuts/08-pinned.png` shows the light wand pinned to the third slot, with a confirmation line and three charges still visible.
- `pad_shortcuts/09-aim.png` shows direction markers around Ari and a compact aiming panel listing ammunition, single shot, ceiling, floor and cancel controls.
- `pad_shortcuts/10-fired.png` shows an arrow by the east wall, eleven remaining on Fire and the regular controller shortcuts restored on turn two.

### `pad_small_pack`

- `pad_small_pack/01-floor-control.png` shows controller focus on Pick up & drop below the three inventory cards, with bow actions visible on the right.
- `pad_small_pack/02-back-in-pack.png` shows the arrows selected in the pack, twelve ready in the quiver and controller hints beneath the quick slots.

### `paired_weapons`

- `paired_weapons/01-spare.png` shows Hiro holding a single katana, with the spare blade on the Swap shortcut and 36 arrows on Fire.
- `paired_weapons/02-use-both.png` shows the wakizashi labeled Alternate and separate choices to swap weapons or use both.
- `paired_weapons/03-paired.png` shows Hiro holding both blades, two weapon icons in the status panel and a message confirming two-weapon combat.
- `paired_weapons/04-off-hand.png` shows the wakizashi labeled Off hand in both inventory panels, with Swap hands and Use main weapon only available.
- `paired_weapons/05-one-blade.png` shows Hiro holding only the katana again, with a matching status icon and confirmation of the switch.

### `partial_pickup`

- `partial_pickup/01-floor-before.png` shows Brunhild burdened with three armor stacks while three more suits and a dagger await pickup.
- `partial_pickup/02-lifting-question.png` shows a readable lifting warning over the dimmed dungeon, with Yes, No and the highlighted Cancel default.
- `partial_pickup/03-after-partial-pickup.png` shows two suits remaining on the floor, five carried stacks and a clear message confirming two transfers.
- `partial_pickup/04-stopped-pickup.png` shows both remaining suits still on the floor, with the full explanation of the stopped pickup above the controls.

### `passage_choices`

- `passage_choices/01-two-ways.png` shows blue footprints at both corridor ends and separate buttons to run east or step west.
- `passage_choices/02-forward-1.png` shows Lyra one tile west on turn 2, with Turn back pointing east beside the unchanged westward step.
- `passage_choices/03-forward-2.png` shows the westward step still available on turn 3, matching the footprints immediately left of Lyra.
- `passage_choices/04-turn-around.png` shows the newly visible bend west of Lyra, with only Turn back pointing toward the distant eastern footprints.
- `passage_choices/05-choose-direction.png` shows the eastern footprints outlined beside a menu with Walk to passage focused above two running options.
- `passage_choices/06-return.png` shows Lyra next to the eastern footprints on turn 10, with Step into passage now pointing right.

### `passage_limit`

- `passage_limit/01-ordinary.png` shows Vale outside the doorway on turn six, with footprints and a southeast Walk to bend prompt.
- `passage_limit/02-bend-route.png` shows a dotted two-step route to outlined footprints, mirrored on the minimap with the RT+Y shortcut visible.
- `passage_limit/03-bend-end.png` shows Vale at the lower bend on turn eight, with route dots cleared and another doorway visible.
- `passage_limit/04-number-pad.png` shows Vale at the upper corner on turn seven with keyboard shortcuts and a southward Walk to bend action.

### `paused_exit`

- `paused_exit/01-before.png` shows Vale in the eastern room on turn thirteen with both doors open and no search hint.
- `paused_exit/02-idle-help.png` shows the illustrated search hint and Walk to wall appearing while Vale remains on turn thirteen.
- `paused_exit/03-one-time.png` shows the dismissed tip leaving Walk to wall available beside My tile with the room unobstructed.

### `pet_dead_end`

- `pet_dead_end/01-end.png` shows Lyra at the corridor’s eastern end with the kitten between her and the visible stairs.
- `pet_dead_end/02-search-or-swap.png` shows outlined search tiles around Lyra beneath the Hidden doors hint, with Swap places and Search 10 turns available.
- `pet_dead_end/03-back-to-room.png` shows Lyra west of the kitten after swapping, with Next wall and Search 10 turns above the dock.
- `pet_dead_end/04-kitten-asleep.png` shows the kitten marked asleep beside Lyra, with Search 10 turns available and the swap control absent.
- `pet_dead_end/05-search-on-map.png` shows seven marked stone tiles and an eastward tooltip offering another one-turn search beside the sleeping kitten.
- `pet_dead_end/06-counted-misses.png` shows eleven searches marked on each surrounding stone, the kitten awake and Step back beside Search again.
- `pet_dead_end/07-swap-kitten.png` shows the highlighted tame kitten beside Lyra with a clear Swap places tooltip and right-click hint.
- `pet_dead_end/08-swapped.png` shows Lyra closer to the stairs, the kitten at the eastern end and the log confirming their swap.

### `pet_separated`

- `pet_separated/01-last-floor.png` shows Lark on depth two, a notice placing the kitten’s last sighting on depth one and an upstairs shortcut.
- `pet_separated/02-return.png` shows Lark back on depth one with the kitten across the room and separate Wait for kitten and Go down alone controls.

### `pet_sight`

- `pet_sight/01-beside.png` shows Sigrun beside a sleeping dog with a green ring and a clear shortcut into the passage.
- `pet_sight/02-infravision.png` shows the dog visible in darkness two squares west of Sigrun, with one minimap marker and no duplicate paw.

### `pet_stairs`

- `pet_stairs/01-downstairs.png` shows Brunhild on the stairs across from a kitten, with Wait for kitten and Go down alone available.
- `pet_stairs/02-pad-wait.png` shows gamepad hints assigning L3 to waiting for the kitten and A to descending alone.
- `pet_stairs/03-wait-selected.png` shows Wait for kitten highlighted in the staircase menu with A to confirm and B to close.
- `pet_stairs/04-pet-actions.png` shows the highlighted kitten beside a numbered menu for walking alongside, naming and inspecting the pet.
- `pet_stairs/05-name-kitten.png` shows Miso in the focused naming field, the outlined kitten and separate Cancel and OK buttons.
- `pet_stairs/06-miso.png` shows a four-step route beside Miso, with the kitten’s name repeated in the waiting action.
- `pet_stairs/07-together.png` shows Miso beside Brunhild on turn four and the standard Go down the stairs action restored.
- `pet_stairs/08-waiting-below.png` shows the kitten directly north of Brunhild at depth two, with the ascent control and descent message visible.

### `pickup_drag`

- `pickup_drag/01-floor.png` shows two rations, a dagger and three arrows opposite the lone identify scroll, with count controls aligned.
- `pickup_drag/02-all-picked-up.png` shows an empty floor and four clearly labeled pack rows, with both pickup buttons disabled.

### `polymorph`

- `polymorph/01-polymorphed.png` shows a fire elemental on the darkened map and HUD, with distinct Blind and Flying indicators.
- `polymorph/02-without-legs.png` shows the remembered floor menu beside the elemental, offering Step here and Look closely without a Kick action.
- `polymorph/03-character-sheet.png` shows Poly’s elemental portrait, six characteristic bars and readable status text confirming flight and innate blindness.
- `polymorph/04-own-form.png` shows the restored Valkyrie portrait and map sprite, with a green No longer blind notice above the lit room.
- `polymorph/05-legs-restored.png` shows Kick restored as the third floor action beside the Valkyrie, with Close Esc fully visible.

### `portrait_gallery`

- `portrait_gallery/01-portraits-01.png` shows the dwarves’ pickaxes and elven bows intact against both backgrounds, with all nine captions fully visible.
- `portrait_gallery/02-portraits-10.png` shows both elf wizards’ purple effects visible around their staffs and spellbook, clear of the caption strip.
- `portrait_gallery/03-portraits-19.png` shows a distinct purple wisp beside the male gnome wizard’s hat and blue flames rising from his book.
- `portrait_gallery/04-portraits-28.png` shows the knights’ sword tips and monks’ trailing robes within their panels, with legible labels beneath both backgrounds.
- `portrait_gallery/05-portraits-37.png` shows the human wizard’s glowing staff and floating orb entirely visible beside her cloak, clear of the adjacent Valkyrie.
- `portrait_gallery/06-portraits-46.png` shows the human and orc wizards’ staff flames within bounds, with clear silhouettes and readable captions on all three rows.
- `portrait_gallery/07-gear-medallions.png` shows all 54 faces inside gold rings, with blue book fire at the male gnome wizard’s lower left edge.
- `portrait_gallery/08-hero-cards.png` shows purple spellbook flames cropped at the right edges of the female elf and orc wizards’ rectangular portraits.

### `potion_stack`

- `potion_stack/01-two-unknown.png` shows two cursed yellow potions selected in inventory, with unknown effect and a drop quantity of two.
- `potion_stack/02-discovered.png` shows the yellow potion identified as Healing beneath the recovery message, clear of the action bar.
- `potion_stack/03-one-known.png` shows one remaining cursed potion of healing, with Heals less in the details and Drink highlighted.

### `prayer_choice`

- `prayer_choice/01-prayer.png` shows the prayer duration, danger warning, hit points and empty prayer history with No selected.
- `prayer_choice/02-prayer-fallback.png` shows the compact prayer warning above separate Cancel and Pray buttons with Cancel focused.

### `prompt_search`

- `prompt_search/01-choose-item.png` shows the searchable drop list with six readable item rows, a scrollbar and all three footer buttons visible.
- `prompt_search/02-no-match.png` shows the focused search field containing typo, a clear button and a No matching items message offering Show all.
- `prompt_search/03-marker.png` shows one highlighted magic marker under the marker search, retaining its inventory letter m and visible charge count.
- `prompt_search/04-dropped.png` shows the dropped marker beside Tala’s stair badge, a matching pickup icon and the drop message above the dock.

### `push_boulder`

- `push_boulder/01-approach.png` shows a two-step dotted route ending just before the highlighted boulder and a Walk to boulder tooltip.
- `push_boulder/02-beside.png` shows Aster beside the boulder with an eastward arrow and matching Push boulder tooltip and action.
- `push_boulder/03-push-action.png` shows Push boulder highlighted above kick and inspection options, with the eastward arrow unobscured.
- `push_boulder/04-moving.png` shows a floating Pushed label above the relocated boulder, with the movement confirmation and another push available.
- `push_boulder/05-pushed.png` shows the boulder farther east beside newly visible descending stairs, with the push preview above the dock.

### `quick_aim`

- `quick_aim/01-pet-protected.png` shows a red outline around the kitten and a readable warning that releasing here cancels the throw.
- `quick_aim/02-off-axis.png` shows a red square above the goblin and guidance to aim straight or diagonally, with cancellation instructions visible.
- `quick_aim/03-throw-east.png` shows the goblin highlighted in teal beside an eastward arrow, matching the release prompt above the dungeon.
- `quick_aim/04-thrown.png` shows the dagger hit in the message log, an unarmed hero on turn two and an empty F7 slot.

### `quick_items`

- `quick_items/01-choose-quick-item.png` shows the selected oil lamp, a preview in F7 and clear Pin Light to F7 and Cancel selection buttons.
- `quick_items/02-lamp-pinned.png` shows the lamp marked with a pin, Light assigned to F7, an Unpin control and the confirmation below.
- `quick_items/03-lamp-on.png` shows the illuminated passage west of the hero, a lamp activation message and the lit F7 icon labeled Snuff.
- `quick_items/04-lamp-off.png` shows the darkened passage, a message confirming the lamp is off and the F7 action restored to Light.
- `quick_items/05-lamp-recovered.png` shows the restored first floor, an oil lamp pickup confirmation and the recovered Light shortcut in F7.
- `quick_items/06-kept-pin.png` shows ten arrows still pinned to F7 for Fire after the log records dropping and recovering the oil lamp.

### `quick_start`

- `quick_start/01-guide-before-play.png` shows the field guide over the title screen with three illustrated lessons and a visible Close button.
- `quick_start/02-quick-start.png` shows Sigrun’s Amulet introduction with Find the stairs down and Enter the dungeon highlighted.
- `quick_start/03-ready-to-play.png` shows Sigrun on the upstairs beside her kitten with a hostile marker and the full keyboard dock.

### `ranged_actions`

- `ranged_actions/01-close-choice.png` shows a sleeping newt highlighted directly below Ash with a tooltip offering fire or strike.
- `ranged_actions/02-vertical-targets.png` shows the targeting reticle and twelve arrows remaining, with Fire one, Ceiling, Floor and Cancel readable.
- `ranged_actions/03-close-quarters.png` shows the southern newt selected beside a complete menu offering volley, single shot and bow bash.
- `ranged_actions/04-line-of-fire.png` shows a dashed line east to a sleeping newt with the fire or approach tooltip alongside.
- `ranged_actions/05-choose-attack.png` shows the eastern target and trajectory beside separate options to fire arrows, fire once or move closer.
- `ranged_actions/06-shot.png` shows ten arrows left and a combat log describing a hit, the newt awakening and a miss.
- `ranged_actions/07-swapped.png` shows the bow back in hand, a dagger Swap shortcut and two directional Fight buttons.
- `ranged_actions/08-multiple-targets.png` shows the nearer eastern newt highlighted beneath a tooltip, with distinct south and east Fight controls.
- `ranged_actions/09-one-arrow.png` shows the compact eastern newt menu with separate Fire arrows and Fire one rows and visible trajectory.
- `ranged_actions/10-one-spent.png` shows the awakened eastern newt, eleven arrows on the Fire shortcut and turn two in the HUD.

### `ranged_preview`

- `ranged_preview/01-blocked-by-friend.png` shows an amber cross at the friendly newt, separate blue and red minimap markers and one arrow remaining.
- `ranged_preview/02-approach.png` shows the western target menu explaining the obstruction and highlighting Move closer to attack above Look closely.
- `ranged_preview/03-move-into-line.png` shows a turquoise arrow one tile east of Ash and a diagonal guide from there to the sleeping newt.
- `ranged_preview/04-bad-angle.png` shows the red Out of line warning, no projected path and one arrow remaining in the Fire banner.
- `ranged_preview/05-blocked-shot.png` shows the Shot blocked warning beside the distant newt and an amber path ending at the friendly creature.
- `ranged_preview/06-protect-ally.png` shows the peaceful western newt outlined in gold while the attack confirmation defaults to Cancel.
- `ranged_preview/07-clear-shot.png` shows a clear turquoise path east to the highlighted newt and a readable reminder to right-click to cancel.
- `ranged_preview/08-empty.png` shows the missed shot in the log, a gold Quiver empty notice and a vacant F3 slot on turn three.
- `ranged_preview/09-arrows-back.png` shows the restored Fire shortcut with eleven arrows and matching pickup and quiver messages above the dock.
- `ranged_preview/10-line-up.png` shows the highlighted sidestep action alongside a rightward map arrow and unobstructed diagonal guide to the target.
- `ranged_preview/11-in-line.png` shows Ash east of the stairs with eleven arrows, a diagonal path and a choice to fire or approach.

### `rest_feedback`

- `rest_feedback/01-longer.png` shows injured Aria at nine health on turn one with the Rest duration increased to 21 turns.
- `rest_feedback/02-durations.png` shows all nine rest presets from one to 999 turns in a readable menu above the dock.
- `rest_feedback/03-recovered.png` shows green healing feedback above Aria and a matching five-point recovery after twenty turns in the log.
- `rest_feedback/04-maximum.png` shows the full 999 turns label and disabled plus button while four monsters surround Aria.
- `rest_feedback/05-interrupted.png` shows two jackal bites, a two-point damage indicator and the rest interruption after two of twenty turns.

### `revisit_walls`

- `revisit_walls/01-fresh-wall.png` shows three highlighted northern wall tiles above Lark with Next wall and Search 10 turns clearly visible.
- `revisit_walls/02-search-again.png` shows three wall counts of ten and an unsuccessful search message beside Next wall and Search again.
- `revisit_walls/03-marked-walls.png` shows perimeter search marks, a dotted route south and a matching three-step minimap preview for Revisit wall.
- `revisit_walls/04-second-pass.png` shows Lark beside three previously searched western wall tiles with Search again highlighted for ten turns.
- `revisit_walls/05-repeat-tally.png` shows three counts of twenty and a wall tooltip offering another turn while explaining possible hidden doors.
- `revisit_walls/06-look-at-wall.png` shows an unobstructed wall inspection label confirming twenty searches, matching all three adjacent tile counts.
- `revisit_walls/07-try-again.png` shows the western counts increasing to twenty-one with a reminder that marked walls can still hide doors.

### `ring_finger`

- `ring_finger/01-ring-finger-question.png` shows the ring prompt over the dimmed map, with separate hand choices, keyboard hints and Cancel highlighted.

### `route_hints`

- `route_hints/01-open-passage.png` shows a dotted route six steps east from Lark toward blue footprints at the passage.
- `route_hints/02-diagonal-doorway.png` shows Lark diagonal to the doorway beneath illustrated guidance to step straight through it.
- `route_hints/03-line-up.png` shows a teal circle north of Lark matching the door tooltip’s upward alignment arrow.
- `route_hints/04-straight-on.png` shows Lark directly west of the doorway with Walk to passage pointing east above the dock.
- `route_hints/05-known-descent.png` shows the dim remembered upstairs and bright downstairs with distinct matching markers on the minimap.
- `route_hints/06-minimap-stairs.png` shows the minimap counting three steps to the downstairs with a matching dotted route across the room.
- `route_hints/07-compact-guide.png` shows the scrollable Basics tab with illustrated directions for descending stairs and searching beside walls.
- `route_hints/08-map-key.png` shows nine labeled map symbols and readable instructions for panning, zooming and following a route.
- `route_hints/09-two-by-two.png` shows Piper in a small sealed room with the gold pickup message and no suggested route.

### `run_boulder`

- `run_boulder/01-straight.png` shows eastward run arrows beside Sig and a tooltip explaining that movement stops before the outlined boulder.
- `run_boulder/02-straight-stop.png` shows Sig immediately west of the stationary boulder on turn three, with Push boulder available.
- `run_boulder/03-long.png` shows Long run selected in the toolbar and an eastward preview explicitly stopping before the boulder.
- `run_boulder/04-long-stop.png` shows the long run ending beside the boulder with the Walk control restored and the push action visible.
- `run_boulder/05-push-choice.png` shows a numbered menu beside the outlined boulder with separate options to inspect, kick or push it.
- `run_boulder/06-numpad.png` shows the eastward run preview from the stairs, with a visible stopping warning and Esc cancellation hint.
- `run_boulder/07-numpad-stop.png` shows Sig stopped west of the boulder after two steps, with Push boulder available above the keyboard toolbar.

### `run_button`

- `run_button/01-mouse-aim.png` shows gold chevrons east of Liv, a tooltip explaining stops at forks and bends, and Cancel below Run.
- `run_button/02-mouse-stop.png` shows Liv stopped just west of the fork, both passage markers visible and the Walk control restored.
- `run_button/03-numpad-aim.png` shows an eastward run preview at the doorway, Cancel beneath Run and the distinct Walk to passage action.
- `run_button/04-numpad-stop.png` shows Liv on turn nine before the south branch with both blue footprint markers and Walk to passage visible.
- `run_button/05-arrow-aim.png` shows the first eastern corridor square highlighted with Run east instructions below and an accessible Cancel button.
- `run_button/06-arrow-stop.png` shows Liv just before the fork on turn nine, with aiming cleared and the passage choices visible.
- `run_button/07-controller-aim.png` shows a clearly outlined eastward step, the Run straight action and a legible explanation of when running stops.
- `run_button/08-controller-stop.png` shows Liv stopped west of the south branch, both passage endpoints on the minimap and normal movement controls restored.

### `run_fork`

- `run_fork/01-before.png` shows Aster at the corridor entrance with Run straight pointing east and footprints marked on the minimap.
- `run_fork/02-preview.png` shows the dotted eastward route with its full length and ten step limit on the minimap.
- `run_fork/03-stop.png` shows Aster stopped just before the southern fork with both passage markers visible and the preview cleared.

### `run_lifecycle`

- `run_lifecycle/01-title.png` shows New adventure selected above Quick start on the castle title screen, with Settings, Field guide and Quit visible.
- `run_lifecycle/02-creation-wizard.png` shows GodotLifeTest configured as a chaotic female elf Wizard, with seed 4242 and the descent button fully visible.
- `run_lifecycle/03-playing.png` shows the Wizard beside a kitten and stairs on turn three, with Zap and Write visible in the dock.
- `run_lifecycle/04-save-question.png` shows a save confirmation over the dimmed dungeon with Keep playing highlighted and the continuation instructions fully legible.
- `run_lifecycle/05-saved.png` shows the campfire summary confirming a turn three save at depth one, with portrait, statistics and navigation visible.
- `run_lifecycle/06-saved-log.png` shows the selected Full log tab, with the opening story and save messages wrapping inside the panel.
- `run_lifecycle/07-saved-compact.png` shows a compact save summary with the entire Wizard portrait, health and power bars, and both navigation buttons visible.
- `run_lifecycle/08-title-continue.png` shows Continue highlighted for GodotLifeTest beside the Wizard portrait, with one saved hero listed below.
- `run_lifecycle/09-saved-heroes.png` shows the selected Wizard save with a readable timestamp and separate Delete and Cancel controls.
- `run_lifecycle/10-delete-question.png` shows a permanent deletion warning for GodotLifeTest over the dimmed save list, with Cancel clearly focused.
- `run_lifecycle/11-continued.png` shows the returning Wizard beside the kitten on turn three, with a readable welcome message and restored quick slots.
- `run_lifecycle/12-quit-question.png` shows the quit warning explaining how to return and save, with Keep playing selected beside End run.
- `run_lifecycle/13-quit-end.png` shows the abandoned quest summary and a scrollable possessions list with the next spellbook partially visible at the bottom.
- `run_lifecycle/14-quit-full-log.png` shows the selected Full log tab with restoration, welcome and quit messages fully visible above the navigation buttons.
- `run_lifecycle/15-quit-wide.png` shows the wide abandoned quest screen with six aligned statistics, a grayscale Wizard portrait and readable log entries.

### `safe_supplies`

- `safe_supplies/01-no-remedy.png` shows Tess at three hit points with Satiated visible and no healing shortcut in the warning.
- `safe_supplies/02-no-potion-suggested.png` shows the long sword selected while the fizzy potion and cursed healing potion remain unselected.
- `safe_supplies/03-full.png` shows a readable choking warning over the dimmed map with Cancel focused beside Eat.

### `safety`

- `safety/01-options-menu-rest_on_space-0.png` shows rest_on_space selected with its current value false, a clear search field and unobstructed confirmation buttons.
- `safety/02-options-menu-rest_on_space-0.png` shows rest_on_space set to true, with the toggle message visible below the menu and the footer intact.
- `safety/03-drop-question-with-q.png` shows the drop prompt listing the food ration under q, with a separate highlighted Cancel Esc button.
- `safety/04-saved-from-prompt.png` shows the Samurai and pet on the map, the prompt dismissed and Saving visible above the action bar.

### `scout_kit`

- `scout_kit/01-scout.png` shows Pip holding a crossbow between three marked traps and two sleeping fungi, with the ration directly south.
- `scout_kit/02-dart-trap.png` shows the highlighted dart trap beside a matching icon, a readable Walk beside trap prompt and a turquoise destination.
- `scout_kit/03-falling-rock-trap.png` shows the outlined falling rock directly above Pip, with matching artwork and a fully visible Trap options prompt.
- `scout_kit/04-squeaky-board.png` shows the board’s matching icon and A known trap caption above Walk beside trap, with a clear adjacent destination.
- `scout_kit/05-shrieker.png` shows the sleeping hostile shrieker, a northwest step prompt and a dashed diagonal connecting the proposed square to the target.
- `scout_kit/06-violet-fungus.png` shows the sleeping violet fungus beside a matching portrait, with a northeast step recommendation and unobstructed diagonal aiming guide.
- `scout_kit/07-cram-ration.png` shows the outlined cram ration below Pip, with matching artwork and readable walking and right-click instructions.
- `scout_kit/08-wand.png` shows the selected wand of magic missile with three charges, consistent purple artwork, highlighted Zap and a red break warning.
- `scout_kit/09-bolts.png` shows twelve quivered bolts with distinct Fire and Fire one actions, plus visible Empty quiver, Throw and Drop controls.
- `scout_kit/10-one-bolt.png` shows one glowing bolt flying east above the fungus, eleven remaining and no eastern item dot on the minimap.
- `scout_kit/11-eleven-left.png` shows the grounded bolt beside the east wall, its new gold minimap dot and eleven bolts remaining on turn two.

### `sealed_arrival`

- `sealed_arrival/01-first-look.png` shows Aster on the upstairs tile in a fully framed sealed room before any hint appears.
- `sealed_arrival/02-sealed-room.png` shows the illustrated Hidden doors hint and Walk to wall while Aster remains on turn one.
- `sealed_arrival/03-beside-wall.png` shows Aster beside three outlined wall tiles with Search 10 turns and Next wall clearly separated.
- `sealed_arrival/04-larger-window.png` shows the enlarged room comfortably framed below the illustrated tip with the same three wall tiles highlighted.
- `sealed_arrival/05-manual-zoom.png` shows a closer view keeping Aster, the highlighted wall and the stair marker clear of the controls.

### `search_after_pickup`

- `search_after_pickup/01-before.png` shows a potion at Indy’s feet, three highlighted wall tiles and separate pickup and search buttons.
- `search_after_pickup/02-after.png` shows the yellow potion pickup message while Search 10 turns remains aligned directly beside My tile.
- `search_after_pickup/03-counted.png` shows three wall marks of ten attempts, the updated retry tip and the highlighted Next wall action.

### `search_circuit`

- `search_circuit/01-next-wall.png` shows a dotted path two steps north to the highlighted wall beneath a hidden door hint.
- `search_circuit/02-ready-to-search.png` shows Aster beside three highlighted wall tiles with Search 10 turns emphasized beside Next wall.
- `search_circuit/03-coverage.png` shows gold marks across the north wall and five explicit search counts at the northeast corner.
- `search_circuit/04-more-than-once.png` shows ten and twenty attempts near Aster with single and double marks around the room.
- `search_circuit/05-end-of-circuit.png` shows Aster beside the newly revealed eastern door with search marks gone and Open door highlighted.

### `second_dead_end`

- `second_dead_end/01-route-ended.png` shows Lyra approaching the corridor end with the passage button gone and the door and upstairs still marked.
- `second_dead_end/02-other-route.png` shows Lyra at the final square on turn 4 with the closed door visible and no search suggestion.
- `second_dead_end/03-try-again.png` shows seven gold search marks around the dead end and a highlighted ten-turn retry after the unsuccessful search.
- `second_dead_end/04-eleven.png` shows seven ×11 counters and an Other routes minimap circling the door while the search button remains available.
- `second_dead_end/05-away.png` shows Lyra one tile west, the Full map heading restored and the search counters and retry button gone.

### `settings_pages`

- `settings_pages/01-play.png` shows Play selected with number pad movement, useful item pickup and the save reminder clearly visible.
- `settings_pages/02-display.png` shows interface size at 150%, automatic zoom and the small minimap selected without crowding the toggles.
- `settings_pages/03-accessibility.png` shows high contrast and classic symbols enabled, with the focused switch clear above the motion settings.
- `settings_pages/04-audio.png` shows master volume at 70% and music at 24%, with the track name clear beside Reject this take.
- `settings_pages/05-advanced.png` shows the focused pet option field above two readable lines of guidance and a separate diagnostics switch.
- `settings_pages/06-reset.png` shows the smaller default settings panel over the dimmed dungeon, with Undo reset beside the footer actions.
- `settings_pages/07-restored.png` shows the restored cat preference at larger scale, with Close focused and the settings guidance fully visible.
- `settings_pages/08-saved-in-play.png` shows classic symbols over the high contrast room, with a compact minimap and enlarged controls fitting the dock.

### `share_seed`

- `share_seed/01-random-start.png` shows Vale and a kitten in the southwest, a helmet near one of two eastern passages and a southern door.
- `share_seed/02-copied.png` shows the pause menu displaying the full dungeon seed alongside Copied, with the surrounding controls clearly separated.
- `share_seed/03-same-room.png` shows the same room, helmet, kitten and door positions as the random start, with Vale again on turn one.

### `shop_ledger`

- `shop_ledger/01-inventory-bill.png` shows eight inventory stacks, two clearly marked unpaid prices and an 87 gold bill button beside Close.
- `shop_ledger/02-ledger.png` shows the ration and potion under separate categories with aligned prices, an 87 gold total and visible Pay control.
- `shop_ledger/03-paying.png` shows both bill items unchecked with focus on the ration, zero gold selected and the payment control disabled.
- `shop_ledger/04-one-item.png` shows the yellow potion alone selected, with 27 gold displayed in both the subtotal and enabled Pay button.

### `shopping`

- `shopping/01-in-the-shop.png` shows Brunhild beside the shopkeeper with separate offers to pay 87 gold and pick up a dagger owing five.
- `shopping/02-price-on-map.png` shows two blue gems highlighted beside a tooltip quoting 4000 gold total and a two-step walking route.
- `shopping/03-before-choosing.png` shows an unchecked ration and yellow potion priced at 60 and 27 gold, with the Pay button disabled.
- `shopping/04-bill.png` shows only the ration checked, with the subtotal and enabled Pay button both displaying 60 gold.
- `shopping/05-after-paying.png` shows the ration purchase confirmation, 1940 gold in the HUD and a remaining debt of 27 gold.
- `shopping/06-sell-offer.png` shows the shopkeeper’s offer of two gold for the dagger, with Don’t sell highlighted among four readable options.
- `shopping/07-kept-dagger.png` shows the sale prompt dismissed, a two-stack floor marker and unchanged balances of 1940 gold held and 27 owed.

### `single_shot`

- `single_shot/01-shot-choice.png` shows Liriel’s selected stack of twelve arrows with Fire one directly beneath the warning that Fire may use several.
- `single_shot/02-aim.png` shows the Fire one banner with twelve left, a turquoise square east of Liriel and clear cancellation instructions.
- `single_shot/03-eleven-left.png` shows the arrow resting near the eastern wall, a matching minimap dot and eleven arrows remaining on turn two.
- `single_shot/04-bow.png` shows the selected bow with distinct actions for regular fire, a single shot and throwing the bow itself.
- `single_shot/05-bow-controls.png` shows the Main hand panel with separate firing options, Put away and Inspect item for the equipped bow.
- `single_shot/06-empty-quiver.png` shows the empty quiver slot, Choose ammo on the bow and a Ready shortcut for the eleven loose arrows.
- `single_shot/07-choose-ammo.png` shows the centered ammunition prompt offering eleven uncursed arrows with a quantity selector and highlighted Cancel button.
- `single_shot/08-larger-buttons.png` shows the enlarged inventory with twelve arrows selected and both firing options fully visible in the right panel.
- `single_shot/09-number-pad-shot.png` shows the enlarged dock counting eleven arrows, the single-shot message and the landed arrow east of Liriel.
- `single_shot/10-bow-large.png` shows the enlarged Main hand panel with readable firing controls and eleven arrows still marked for the quiver.

### `skills_ready`

- `skills_ready/01-skill-ready-card.png` shows the Skill ready badge and card below the hero with Open skills and Later clearly available.
- `skills_ready/02-skills-screen.png` shows Long sword highlighted for advancement to Basic, one free slot and a scrollable weapon list.
- `skills_ready/03-skills-after.png` shows Long sword at Basic, zero free slots and a confirmation message behind the Skills panel.

### `small_window`

- `small_window/01-playing.png` shows Brunhild and her kitten below the depth banner, with the welcome message clear of the complete dock.
- `small_window/02-inventory.png` shows all four pack stacks, spear damage and item actions alongside the portrait and five quick slots.
- `small_window/03-equipment.png` shows Main hand outlined in teal and the alternate dagger description wrapping neatly below three equipment actions.
- `small_window/04-help.png` shows the Basics tab with three illustrated lessons, search and Close all visible over the dimmed dungeon.
- `small_window/05-history.png` shows the full prologue and first turn greeting beneath the filters, with the message count and footer controls visible.
- `small_window/06-settings.png` shows the Play panel centered above the dock with all five categories and the focused Close button visible.

### `spell_bar`

- `spell_bar/01-replace.png` shows five occupied replacement slots beneath Force bolt and Protection, with Write highlighted in the first slot.
- `spell_bar/02-quick-spell.png` shows Bolt selected in the first Quick items slot, its five Power cost and clear Aim, Inspect and Close controls.
- `spell_bar/03-pad-aim.png` shows direction arrows around Rune and readable controller prompts for casting, ceiling, self, floor and cancel at full Power.
- `spell_bar/04-pad-cast.png` shows Rune beside the chest on turn two with two Power remaining and the dimmed Bolt shortcut displaying its red cost.
- `spell_bar/05-power-recovered.png` shows the kitten over the chest with a small chest badge, four Power available and a readable +2 Power rest notice.

### `spell_pins`

- `spell_pins/01-pinned.png` shows Force bolt pinned to F5 and Protection available to pin in the casting panel.
- `spell_pins/02-bolt-on-bar.png` shows the blue Bolt icon on F5 next to Zap with two slots still open.
- `spell_pins/03-new-letter.png` shows Force bolt reordered to letter b while its Unpin F5 control remains intact.
- `spell_pins/04-aim.png` shows Elva surrounded by aiming arrows beneath clear instructions for straight and diagonal shots.
- `spell_pins/05-restored.png` shows the welcome back message and Bolt still assigned to F5 with full Power.
- `spell_pins/06-low-power.png` shows two Power remaining and a red cost above the dimmed F5 spell icon.
- `spell_pins/07-need-power.png` shows both unavailable spells with readable red Power requirements, memory estimates and pin controls.

### `spells_and_skills`

- `spells_and_skills/01-spellbook.png` shows Morwen’s spellbook with complete Force bolt and Protection cards above the Sort and Close controls.
- `spells_and_skills/02-cast-choose.png` shows seven available power and distinct Aim and Cast labels for Force bolt and Protection.
- `spells_and_skills/03-cast-direction.png` shows Morwen aiming Force bolt east at a highlighted chest, with the tooltip clear of her portrait and target.
- `spells_and_skills/04-extended-palette.png` shows the focused extended command search with adjust highlighted and unobstructed keyboard instructions below the list.
- `spells_and_skills/05-skills.png` shows three distinct skill columns with Basic ranks for quarterstaff, attack spells and enchantment spells clearly marked.

### `split_stacks`

- `split_stacks/01-choose-amounts.png` shows one ration and two arrows selected, with separate quantity controls and an enabled Pick up 2 stacks button.
- `split_stacks/02-drag-selected.png` shows an arrow badge marked 2 stacks over the highlighted pack, leaving both selected quantities visible.
- `split_stacks/03-split-pickup.png` shows two arrows and a ration in the pack, leaving one arrow, a ration and the dagger on the floor.
- `split_stacks/04-split-drop.png` shows two separate arrow rows on the floor and a single arrow remaining in pack slot g.
- `split_stacks/05-counted-single-pile.png` shows one arrow left underfoot and two in the pack, with the single item pickup action visible behind the panel.

### `status_onset`

- `status_onset/01-hungry-announced.png` shows a yellow Hungry banner advising the hero to eat, matching the HUD badge and interrupted search message.
- `status_onset/02-blind-announced.png` shows a Blind warning above the darkened room, with both Hungry and Blind badges clearly visible.
- `status_onset/03-blind-resized.png` shows the Blind explanation wrapping between the expanded character panel and minimap without crowding the dungeon or dock.
- `status_onset/04-confused-announced.png` shows a Confused announcement with a purple spiral and a complete warning about unintended movement.
- `status_onset/05-badges.png` shows Blind and Confused together with Hungry on a second row, leaving the character statistics fully readable.
- `status_onset/06-pray-question.png` shows the prayer confirmation listing all three conditions, the three-turn risk and No as the highlighted default.

### `stone_mold`

- `stone_mold/01-stone-and-living.png` shows a gray mold statue next to a living red mold with the statue tooltip below both.
- `stone_mold/02-stone-in-pack.png` shows the same gray statue in the selected pack slot and detail panel with its full name readable.

### `stowed_bow`

- `stowed_bow/01-quiver.png` shows 12 selected arrows, a dagger in hand and a one-turn bow equip warning above both firing options.
- `stowed_bow/02-before-shot.png` shows a clear eastward line to a sleeping newt, with the bow equip cost above Fire arrows and Fire one.
- `stowed_bow/03-one-arrow.png` shows the bow equipped on turn 5, eleven arrows left and the missed shot recorded in the feed.

### `struggle`

- `struggle/01-approach.png` shows the bear trap menu naming a food ration and offering inspection, disarming and a red step option.
- `struggle/02-danger.png` shows a single bear trap confirmation below Sigrun, with Cancel marked as the default beside Step.
- `struggle/03-caught.png` shows six health points lost, matching one-turn Struggle labels on the map and dock, and both food actions.
- `struggle/04-my-tile.png` shows the bear trap identified under Sigrun with Struggle focused above Pick up and all menu choices visible.
- `struggle/05-still-caught.png` shows Sigrun still trapped on turn 3, with another one-turn attempt and the ration controls available.
- `struggle/06-free.png` shows the release message on turn 8, with Struggle gone and both ration actions still in place.
- `struggle/07-walk-away.png` shows Sigrun back between the web and ration as a green health gain appears above her.
- `struggle/08-web-caught.png` shows Sigrun caught in a web beside the stairs, with full health and a one-turn Struggle button.
- `struggle/09-web-again.png` shows the feed reporting Sigrun stuck on turn 3 and the controller A badge attached to Struggle.
- `struggle/10-web-free.png` shows the disentanglement message and controller A reassigned to Search while Sigrun remains beside the stairs.
- `struggle/11-pit-caught.png` shows the darkened room around the pit, six points of damage and a Struggle button with a pit icon.
- `struggle/12-pit-again.png` shows Sigrun still in the pit at 9/14 health, with another one-turn escape attempt available.
- `struggle/13-pit-free.png` shows the room bright again after climbing out, with the escape message visible and controller A assigned to Search.

### `supplies`

- `supplies/01-two-needs.png` shows separate low health and hunger alerts above Liv with Healing and Food shortcuts visible.
- `supplies/02-inspect-healing.png` shows the blessed healing potion selected below a compact health warning with Drink prominently displayed.
- `supplies/03-drink-choice.png` shows controller focus on Drink and matching A and B hints along the inventory footer.
- `supplies/04-healed.png` shows Liv at full health on turn two with hunger still marked and Food options available.
- `supplies/05-choose-food.png` shows three selected food rations beside the newt corpse, separate from the jackal corpse underfoot.
- `supplies/06-fallen-newt.png` shows the selected newt corpse with matching skull artwork and distinct Eat and Drop actions.
- `supplies/07-corpse-risk.png` shows a centered warning about the newt meat with Cancel focused and Eat colored red.
- `supplies/08-classic-choice.png` shows the jackal corpse prompt below Liv with Skip marked as the default between Eat and Cancel.
- `supplies/09-ate-ration.png` shows the hunger recovery notice, two remaining rations and the untouched jackal corpse at Liv’s feet.

### `tight_corner`

- `tight_corner/01-travel.png` shows Vale stopped beside the diagonal gap with the single step suggestion legible above the dock.
- `tight_corner/02-corner.png` shows a gold outline on the southeast square and a clear Step here label to its right.
- `tight_corner/03-too-heavy.png` shows the load warning below the blocked corner with the same message readable in the feed.
- `tight_corner/04-through.png` shows Vale beyond the corner with the dropped axe behind her and blue footprints ahead.

### `trail_companion`

- `trail_companion/01-blocked.png` shows Liriel on the stairs beside her dog, with a clear Swap prompt and matching movement warning.
- `trail_companion/02-together.png` shows the dog following Liriel through the doorway, with a passage shortcut and readable swap confirmation.
- `trail_companion/03-last-seen.png` shows a paw at the doorway, its turn 12 sighting tooltip and a dotted three-step path.
- `trail_companion/04-choose-push.png` shows the western boulder outlined beside Liriel and separate Look closely, Kick and Push options.
- `trail_companion/05-reunited.png` shows the dog beside Liriel again, a jackal beyond the boulder and distinct Attack and Push controls.
- `trail_companion/06-swap-choice.png` shows the enlarged Swap prompt fitting between Liriel’s status panel and the minimap without obscuring the dog.
- `trail_companion/07-swapped.png` shows Liriel on the dog’s former square, an unobstructed stairway and the swap confirmation above the toolbar.

### `trap_redraw`

- `trap_redraw/01-unknown-potion.png` shows the unidentified Potion card with a question mark and a three-step route across the unmarked pile.
- `trap_redraw/02-corpse.png` shows the adjacent gnome corpse with a Step here action and an ordinary item dot on the minimap.
- `trap_redraw/03-after-redraw.png` shows the room still lit after collecting two gold, with orange warning triangles on both maps and the potion visible.
- `trap_redraw/04-revealed-hazard.png` shows the Dart trap heading above the corpse description and Trap options, leaving the nearby potion unobstructed.
- `trap_redraw/05-trap-options.png` shows the trap menu with Look closely selected, Try to disarm available and Step onto trap marked red.
- `trap_redraw/06-still-visible.png` shows the visible potion with a three-step dotted route passing north of the marked dart trap.
- `trap_redraw/07-approach-trap.png` shows Indy over the potion and a turquoise destination ring one square short of the dart trap.
- `trap_redraw/08-fast-rest.png` shows the potion pickup, lamp activation and Rested 20 turns in the log while both trap markers remain visible.

### `travel_and_transfer`

- `travel_and_transfer/01-after-travel.png` shows Brunhild near the north wall on turn four, her cat directly below and the upstairs marker clearly visible.
- `travel_and_transfer/02-drop-categories.png` shows the drop category checklist with Auto-select focused, no selections and all three footer buttons visible.
- `travel_and_transfer/03-drop-screen.png` shows the blessed dagger and one of two food rations checked for dropping, with the quantity control clearly visible.
- `travel_and_transfer/04-pickup-screen.png` shows the dropped dagger and ration under separate headings, with both boxes clear and Pick up disabled.
- `travel_and_transfer/05-pickup-keyboard.png` shows both items checked, the dagger focused and the keyboard hints visible above the enabled Pick up button.
- `travel_and_transfer/06-after-pickup.png` shows both pickup messages above the dock, where Eat displays two rations and Wield displays the dagger.
- `travel_and_transfer/07-drop-count.png` shows the drop prompt with four lettered items, the ration count set to one and Cancel highlighted.
- `travel_and_transfer/08-floor-screen.png` shows the dagger and one ration underfoot opposite one carried ration, with Pick up all available.
- `travel_and_transfer/09-dragging-to-floor.png` shows the floating ration label over the teal floor target without covering the existing item rows.
- `travel_and_transfer/10-after-floor-drop.png` shows two rations merged on the floor above the dagger and a reminder to remove equipped gear.
- `travel_and_transfer/11-floor-picked-up.png` shows the empty floor target and both recovered stacks in the pack, with pickup controls dimmed.
- `travel_and_transfer/12-floor-dropped-two.png` shows the dagger and two rations back on the floor at turn eleven, with Pick up all enabled.

### `travel_picker`

- `travel_picker/01-travel-where.png` shows a gold cursor around the hero beneath the destination prompt, with stairs, travel and cancellation controls visible.
- `travel_picker/02-back-on-stairs.png` shows the hero beside the dog on turn five, with a clear stair badge and restored keyboard shortcuts.
- `travel_picker/03-pet-in-way.png` shows the dog framed by the cursor, the prompt identifying it and the minimap warning that it blocks travel.
- `travel_picker/04-pardon.png` shows the pardon message above the hero and in the feed, with the dog now below the stairs.
- `travel_picker/05-clear.png` shows an open floor tile highlighted east of the hero and a matching one step preview on the minimap.
- `travel_picker/06-arrived.png` shows the hero east of the staircase on turn seven, with the travel cursor cleared and dock shortcuts restored.

### `ui_panels`

- `ui_panels/01-hero-card-expanded.png` shows Brunhild’s expanded card with attributes and staircase information clear of the map, minimap and hotbar.
- `ui_panels/02-help.png` shows the Field Guide with Basics selected, three illustrated lessons, a search field and a visible Close button.
- `ui_panels/03-manual-search.png` shows one highlighted Elbereth match centered in the scrollable Commands text, with the search field still focused.
- `ui_panels/04-settings.png` shows Play settings with Gold only and arrow movement selected, plus clearly separated reset and close controls.
- `ui_panels/05-settings-150.png` shows the enlarged Display panel at 150% with every slider, toggle and footer button inside the frame.
- `ui_panels/06-settings-after-reset.png` shows interface size restored to 100% with Medium minimap selected and Undo reset alongside the other footer buttons.
- `ui_panels/07-accessibility-map.png` shows high contrast symbols over the room, distinct hero and cat markers, and unobstructed HUD controls.
- `ui_panels/08-leave-confirm.png` shows the centered warning about ending the run with Cancel focused beside the red Leave the dungeon action.
- `ui_panels/09-palette-sections.png` shows the Commands search field above available actions, recent searches and item commands with readable keyboard shortcuts.
- `ui_panels/10-history.png` shows a wrapped prologue and two numbered turns beneath the message filters, with all three footer controls visible.
- `ui_panels/11-character-sheet.png` shows Brunhild’s portrait, six characteristic bars and readable background and status panels above the focused Close button.
- `ui_panels/12-inventory-search-popup.png` shows one matching stack of two food rations with six popup actions clear of the item details.
- `ui_panels/13-pile-peek.png` shows the dagger and rations preview above the pickup controls, with matching stack and stair markers beside Brunhild.
- `ui_panels/14-pile-peek-floor-screen.png` shows two selectable floor stacks opposite an empty pack, with quantity controls and the Pick up all button visible.

### `underfoot`

- `underfoot/01-sink.png` shows Liv standing over a sink marker beside the passage, with Drink from sink available above the dock.
- `underfoot/02-scald.png` shows a readable scalding warning above Drink and No, with No highlighted and marked as the default.
- `underfoot/03-sink-options.png` shows Liv’s sink menu with Drink from sink focused, an A prompt and a fully visible Close B button.
- `underfoot/04-altar-and-corpse.png` shows separate altar and corpse markers beneath Liv, with the tooltip naming Moloch and an uncursed goblin corpse.
- `underfoot/05-left-altar.png` shows Liv one square east of the exposed altar and corpse, with the pickup action gone.

### `unseen_mark`

- `unseen_mark/01-silhouette.png` shows a gray silhouette beside blind Aster with Last known position and Step or attack clearly legible.
- `unseen_mark/02-last-position.png` shows the unseen creature menu beside the outlined silhouette with Step or attack selected and Close visible.
- `unseen_mark/03-result.png` shows the Blind warning and one point of damage above Aster while the silhouette remains visible.

### `walk_to_gold`

- `walk_to_gold/01-nearby.png` shows two piles and a Step onto gold tooltip identifying seven pieces immediately east of Lark.
- `walk_to_gold/02-collected-and-travel.png` shows seven gold collected and a dotted route to 34 more, with separate pickup clearly explained.
- `walk_to_gold/03-after-travel.png` shows Lark standing over 34 uncollected gold beside the stairs, with pickup actions above and below the room.
- `walk_to_gold/04-no-keys.png` shows both pickup controls and the 34 gold floor notice still readable with keyboard hints hidden.
- `walk_to_gold/05-both-piles.png` shows 41 gold in the HUD, a floating gain of 34 and both pickup messages in the log.
- `walk_to_gold/06-purse.png` shows the inventory header and coin stack agreeing on 41 gold with an empty floor panel.
- `walk_to_gold/07-at-your-feet.png` shows the hero tooltip listing 34 gold pieces alongside separate pickup controls, while carried gold remains zero.
- `walk_to_gold/08-pocketed.png` shows 34 gold added to the HUD and a floating coin gain above Lark while the other pile remains.
- `walk_to_gold/09-next-step.png` shows the highlighted descending staircase with a Step onto stairs tooltip clear of the hero and dock.
- `walk_to_gold/10-two-digits.png` shows the complete Gold 34 and Turn 12 readouts within the compact HUD while Wait is highlighted.

### `wand_cost`

- `wand_cost/01-covered-boots.png` shows a sleeping kitten over the boots marker beside Liriel, with the wand assigned to F3.
- `wand_cost/02-no-charge-yet.png` shows the Zap prompt explaining its one charge cost, with eight aiming arrows and keyboard controls.
- `wand_cost/03-guard-kitten.png` shows the kitten outlined east of Liriel and a confirmation dialog with Cancel focused beside Attack.
- `wand_cost/04-free-cancel.png` shows the normal gamepad toolbar restored on turn one, the kitten still sleeping and Never mind in the log.
- `wand_cost/05-inventory-aim.png` shows the wand aiming prompt above the room, with Ceiling, Self, Floor and Cancel shortcuts fully visible.
- `wand_cost/06-pad-or-mouse.png` shows the highlighted Zap shortcut on turn two with the charge cost and aiming instructions clearly wrapped.
- `wand_cost/07-after-light.png` shows the awake kitten on turn three, a matching log message and a glowing wand icon on F3.
- `wand_cost/08-classic.png` shows the classic Charge used prompt with Ceiling, Here, Floor and Stop shortcuts above the aiming arrows.

### `wide_passage`

- `wide_passage/01-edge.png` shows Vale in the upper lane of a continuous two-square passage with blue footprints and an eastward step prompt.
- `wide_passage/02-change-lane.png` shows Vale in the lower lane on turn eight, with footprints aligned to the new row on both maps.
- `wide_passage/03-further.png` shows the passage extending east on turn nine, with footprints ahead and keyboard shortcuts visible along the dock.

### `wish_close`

- `wish_close/01-close-during-wish.png` shows a warning that saving before completing the wish grants a random object, with Cancel focused above the dimmed wish form.
- `wish_close/02-wish-resumed.png` shows the restored wish form with “blessed” preserved at the caret and clear Cancel and OK shortcuts.

### `world_first_look`

- `world_first_look/01-start.png` shows the illustrated Amulet of Yendor introduction, the stairs objective and separate Read backstory and Enter the dungeon buttons.
- `world_first_look/02-after-walk.png` shows Brunhild southwest of the stairs, her kitten below a book and a swap confirmation above the toolbar.
- `world_first_look/03-overview.png` shows the complete starting room, three marked passages and the Stairs up and Back controls above the toolbar.
- `world_first_look/04-palette.png` shows the Commands search field in focus, category filters at left and aligned keyboard shortcuts beside each visible action.
- `world_first_look/05-movement-menu.png` shows the Map clicks menu with Walk selected, readable movement descriptions and separate Travel, Look and Map buttons.
- `world_first_look/06-run-mode.png` shows Long run highlighted above Cancel and a direction prompt with the Escape shortcut beside My tile.
- `world_first_look/07-newt.png` shows a sleeping yellow newt with a red ring, a matching minimap marker and an eastward Attack button.
- `world_first_look/08-corpses.png` shows a skull above the adjacent corpse, a jackal corpse at Brunhild’s feet and separate eating and pickup actions.
- `world_first_look/09-pile.png` shows a highlighted pile marked four beside a tooltip listing a bag, an apple, eleven arrows and five daggers.

### `worn_text`

- `worn_text/01-inscription.png` shows Aster beside the upstairs and a blue Partly legible inscription line above the intact action bar.
- `worn_text/02-reread.png` shows the worn message repeated with missing letters and a clearly separated Reread inscription button beside My tile.

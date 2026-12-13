# NetHack interface review

The rendered tests covered **78 scenarios** and **403 screenshots**. The full run passed 77 scenarios. After visual and input refinements, 15 scenarios passed again alongside a new controller equipment test. Each entry describes the latest captures for that scenario. The headings are the directory names under `godot-poc/test-output/`. Use the scenario name with `godot-poc/tests/run.sh` to regenerate its log and images. Re-running a scenario replaces its images. The output directory is local and excluded from version control.

## What was checked

Godot 4.7.2 ran on an isolated X11 display in compatibility mode with dummy audio. The runner created a fresh user directory and playground per scenario. Games used the release core or the fixture core to reach a specific starting position. Interactions then went through the real game. Controller checks used Godot input events. These checks cover playback events and controller actions. Sound quality and the feel of a physical controller still need hands-on testing.

The suite covered 1920 × 1080 and 1280 × 720 windows, including 150% interface scale. The recovery test intentionally opened a damaged settings file and checked fallback behavior. The isolated X11 display reported an input method warning. Keyboard input was exercised through Godot.

Each image below was opened to check the scene, the visible controls and the space around text, art and panels. The test logs separately check engine events, turns, positions, item identities and quantities.

## What to try

- Start with [Quick start](#quick_start) or build a hero in [New adventure](#first_adventure). The guide is available before starting.
- In [Inventory](#pack_workflow), drag to the portrait, a specific slot, the floor or a quick slot. [Reassign a letter](#adjust_drag) without changing what a shortcut uses.
- [Pick up from the map](#hud_pickup), [choose quantities in a bag](#container_amounts) or [keep some arrows in the quiver](#pack_amounts). The engine can refuse a move or interrupt an equipment change.
- [Aim a shortcut](#aimed_shortcuts), [pan over a creature](#map_gestures) or [try a step in darkness](#blind_step). The tests check that browsing, cancelling and invalid gestures spend no turns.
- [Use a controller to change gear](#pad_gear). In [Quick items](#pad_shortcuts), inspect an item before using it or pin another item from the pack.
- [Resume a partly typed wish](#wish_close) after cancelling a window close. [Continue a saved game](#run_lifecycle) with the same quick items.
- Check the larger layouts in [Inventory search](#pack_scrolling), [item questions](#prompt_search), [urgent warnings](#danger_alerts) and [the field guide](#large_documents).

## Captures by scenario

### `adjust_drag`

- `01-dragging.png` shows a food ration over the spear, with the destination outlined and both letters in the footer.
- `02-swapped.png` shows the ration at a and spear at d in the still-open pack, with the hand slot unchanged.

### `aimed_shortcuts`

- `01-quiver-and-wands.png` shows Rei’s bow, 12 readied arrows and two separate wand shortcuts.
- `02-light.png` shows the light wand held east with a teal square and a release hint.
- `03-diagonal.png` shows a northeast target with the quiver stack in hand.
- `04-dig-east.png` shows the digging wand over a three-square ray, with the spent arrow above it.
- `05-after-zap.png` shows the opened passage to the east with the aim cleared and 11 arrows left.

### `animation_beats`

- `01-dagger-in-flight.png` shows one bright dagger in flight west of Brunhild.
- `02-travel-mid-walk.png` shows Brunhild crossing the room with the dagger landed and the kitten near the stairs.
- `03-travel-arrived.png` shows the hero settled west of the stairs with no second sprite or stray trail.

### `art_gallery`

The six monster rooms contained 106 creatures in total. The resolver reported no mismatches. The gallery places sprites next to each other to make edges and silhouettes easy to compare.

- `01-art-monsters-1.png` shows the illuminated hero amid dragons, angels, a floating eye and slimes.
- `02-art-monsters-2.png` shows a blue sphere between the hero and the stairs with crowded creature rows above.
- `03-art-monsters-3.png` shows four distinct creatures and a pile of coins in an open room.
- `04-art-monsters-4.png` shows a fiery vortex, a jellyfish and several humans in adjacent cells.
- `05-art-monsters-5.png` shows armored figures, casters and contrasting red and icy blue creatures around the hero.
- `06-art-monsters-6.png` shows a light cat and dog with distinct silhouettes next to the hero.
- `07-art-objects-1.png` shows cloaks, clothing, a bow, scrolls and a gold indicator on a pile.
- `08-art-objects-2.png` shows two scrolls, tools, a rock and splashes above a gold pile.

### `bestiary`

- `01-bestiary.png` shows four kills across three illustrated entries including two jackals.

### `blind_step`

- `01-unseen-neighbor.png` shows the Unexplored hint offering one step west of the visible hero.
- `02-unseen-actions.png` shows only Try a step and Search around in the menu for the dark square.
- `03-one-step.png` shows Runa beyond the doorway still blind after a single step.

### `choice_menus`

- `01-name-choices.png` shows six illustrated ways to name or annotate something.
- `02-terrain-choices.png` shows three terrain visibility choices with the first outlined.
- `03-terrain-view.png` shows the known room and a Return control above the map.
- `04-look-choices.png` shows the eleven Look at choices including traps and engravings.
- `05-look-carrying.png` shows the carried item picker with weapons, armor and food.
- `06-help-choices.png` shows fifteen help topics with their native letters.
- `07-help-page.png` shows the searchable command list with the direction diagram aligned.

### `classic_keys_screens`

- `01-comma-floor-screen.png` shows the comma transfer screen with four floor stacks and three pack stacks while burdened.
- `02-drop-several.png` shows six stacks on the floor and one loose armor stack in the pack after dropping two.
- `03-key-I.png` shows the uppercase I category question with three choices.
- `04-key-star.png` shows the main hand selected beside the hero in the equipment view.
- `05-drop-star-list.png` shows a drop prompt listing only the sword and armor.

### `combat_feedback`

The newt fell on the first exchange. Both frames show the outcome.

- `01-fight-0.png` shows the newt kill message below the hero and an adjacent pet.
- `02-victory.png` shows the cleared fight at turn four with full health and the victory message retained.

### `commands_mouse`

- `01-pile-on-stairs.png` shows the At your feet list with three stacks and the full description of the stairs in the feed.
- `02-equipment.png` shows Equipment highlighted beside the other categories with native keys in a separate column.
- `03-gear.png` shows the empty main hand with a scroll in the pack and three items on the ground.
- `04-search-by-alias.png` shows the search term grab narrowing the palette to Pick up.
- `05-choose-stack.png` shows the two rations selected together with the pickup button active.
- `06-picked-up.png` shows the rations under Your pack and the remaining two stacks at the left.

### `container_amounts`

- `01-three-stacks.png` shows an identify scroll, four of six arrows and two of three apples selected in a bag.
- `02-take-selected.png` shows the three selected stacks held above the highlighted pack.
- `03-remaining.png` shows two arrows and one apple remaining after the take.
- `04-stash-and-merge.png` shows four darts and five arrows in the bag, one dart still readied and one arrow in the pack.
- `05-refused-and-restored.png` shows both cursed loadstones restored together with the refusal in gold.

### `container_cases`

- `01-loot-which.png` shows the choice between an unlocked chest and a large box.
- `02-box-emptied.png` shows the emptied box with its three former items in the pack.
- `03-partial-native.png` shows the native empty box menu with its original choices.
- `04-confused-loot.png` shows a confused hero with two items still in the large box.
- `05-cursed-bag-after.png` shows the bag and pack holding three rows apiece after opening.
- `06-bag-exploded.png` shows the returned dungeon with 37 of 60 health and an explosion message.
- `07-heavy-take-all.png` shows the Stressed marker and notice that only two of three stacks moved.
- `08-second-container.png` shows a second large box with dagger, ration and identify scroll.

### `containers`

- `01-box-underfoot.png` shows an unlocked box under the hero and the Open container action.
- `02-container-screen.png` shows the two columns with the cursed dagger colored red.
- `03-after-take-out.png` shows the dagger and ration now in the pack.
- `04-after-put-in.png` shows the tin opener on the box side and three items per column.
- `05-dragging-scroll.png` shows a floating scroll label over the highlighted contents pane.
- `06-after-drag.png` shows the identify scroll in the box with the opener, potion and apple.
- `07-box-emptied.png` shows a drag hint in the emptied box and six pack stacks.
- `08-closed.png` shows the dungeon with updated pickup messages and the hero still by the door.
- `09-locked-chest.png` shows the skeleton key question with Cancel as default.
- `10-single-class-box-emptied.png` shows two distinct scrolls in the pack and an empty contents pane.

### `crash_recovery`

This scenario deliberately loads an invalid settings file to check the fallback.

- `01-title-with-crash.png` shows Recover Crashy ahead of New adventure beside the wizard.
- `02-crashed-runs.png` shows two dated checkpoints with separate Recover and Discard buttons.
- `03-replace-save-question.png` shows the confirmation and safe cancel choice before replacing a matching save.
- `04-recovered.png` shows the recovered wizard offered under Continue.
- `05-resumed.png` shows the restored Wizard on depth two with the stair action, closed doors and an engraving in view.
- `06-settings-unreadable.png` shows a fresh title over the citadel with a readable settings warning below the links.

### `danger_alerts`

- `01-fainting-alert.png` shows a single urgent hunger warning with Eat.
- `02-narrow-alert.png` shows the two-line warning between expanded stats and the large map.
- `03-alert-over-direction.png` shows the slim warning above the direction choices for Open.
- `04-alert-over-inventory.png` shows the compact alert above an unobstructed pack.
- `05-after-eating.png` shows the green No longer fainting message and a clear HUD after eating.

### `death_screen`

- `01-dying.png` shows a hero down to three hit points flanked by two soldier ants.
- `02-death-screen.png` shows the cause of death above Last moments and the grayscale Valkyrie.

### `descent`

- `01-level-1.png` shows Indy, a pet and a lichen in a lit first room.
- `02-dig-direction.png` shows a Down button for the dig direction prompt.
- `03-dig-refused-click.png` shows a red square and Direction unavailable on an invalid choice.
- `04-pad-down.png` shows the same prompt with RB for Down and B for Cancel.
- `05-level-2-arrival.png` shows the depth two arrival banner and a single point of damage over the hero.
- `06-level-2.png` shows a fountain, stairs and newt after the fall.
- `07-level-2-explored.png` shows a closed door at the edge of the lit area with remembered tiles in blue.
- `08-level-2-overview.png` shows a zoomed overview of the connected rooms.
- `09-feed-scrolled-back.png` shows earlier events with a count of newer messages under the feed.
- `10-history-from-feed.png` shows the searchable history with dig questions grouped by turn.

### `documents`

- `01-character-sheet.png` shows the Valkyrie portrait beside six attribute bars and background text.
- `02-discoveries.png` shows 43 known objects organized by category with names and descriptions.
- `03-discoveries-next-tab.png` shows 25 known weapons under the selected tab.
- `04-discoveries-appearance.png` shows a search for runed dagger returning one Elven dagger.
- `05-overview.png` shows depth one marked You are here.
- `06-conduct.png` shows a scrollable two-column conduct list with a fixed Close button.
- `07-chronicle.png` shows the hero’s arrival as the first event in the chronicle.

### `doorways`

- `01-hero-in-open-door.png` shows the hero clearly in front of a doorway between the stones.
- `02-open-door-empty.png` shows the arch visible again and the hero standing in the torchlit room below.

### `drag_cancel`

- `01-pack-intact.png` shows the open inventory with bow selected and all twelve arrows in the quiver.
- `02-aim-preview.png` shows the arrow preview aimed east on the dungeon floor.
- `03-map-intact.png` shows the same turn and arrow count after cancel with the aiming marks cleared.

### `engine_lifecycle`

No images were produced. The log confirms eight moves and a clean quit, then two Wizard starts, stops and lock cleanups in the same process.

### `equipment_swaps`

- `01-compare.png` shows a leather armor comparison and a yellow warning about changing layers.
- `02-body-slot.png` shows the occupied body slot with the cloak warning and replacement choice.
- `03-swapped.png` shows Body armor still selected with the leather armor worn, the cloak back on and splint mail available again.
- `04-dragging-onto-hero.png` shows splint mail over the portrait with the compatible slot lit.
- `05-two-handed-blocked.png` shows a disabled quarterstaff choice with a reason about the shield.
- `06-dragging-to-quiver.png` shows the staff held over the highlighted quiver and the target named in the footer.

### `first_adventure`

- `01-fresh-install.png` shows the gold title, New adventure and Quick start beside the moonlit citadel.
- `02-recommended-hero.png` shows the recommended human Valkyrie with legal options highlighted.
- `03-dwarven-valkyrie.png` shows Ysolde with the dwarf portrait and lawful alignment selected.
- `04-arrival.png` shows the chosen portrait next to the opening story with Continue visible.
- `05-first-step.png` shows the first step beside a kitten and stairs, with Eat and Swap already on the dock.
- `06-pack.png` shows the Dwarvish spear selected and scrollable actions at the largest interface size.

### `floor_shortcuts`

- `01-pick-and-pin.png` shows two food rations held above the highlighted quick slots.
- `02-ready-to-eat.png` shows the two intact rations assigned to F4 with Eat available.
- `03-pick-and-equip.png` shows a floor dagger over Main hand with the two actions spelled out.
- `04-wielded.png` shows the dagger in hand and three arrows left on the floor.
- `05-hero-decides-slot.png` shows arrows over the portrait with Quiver named as the target.
- `06-quivered.png` shows three arrows ready in the selected quiver and an empty floor strip.
- `07-guarded-dagger.png` shows a dagger over Main hand and an explicit note that picking up and equipping are separate actions.
- `08-stopped-after-pickup.png` shows a lichen beside Nyx and a message explaining why the action stopped after picking up the dagger.

### `gamepad_play`

- `01-pad-menu.png` shows Resume with the B prompt and the save and quit choices separated.
- `02-pad-inventory.png` shows pack focus on the spear with D-pad guidance below.
- `03-pad-palette.png` shows Look here highlighted in the command list with controller hints.
- `04-pad-safe-stairs.png` shows the hero on the exit stairs without leaving the dungeon.
- `05-stairs-menu.png` shows Leave the dungeon in red at the bottom of the square menu.
- `06-pad-confirm-leave.png` shows the leave confirmation with Cancel focused.
- `07-pad-keyboard.png` shows the engraving keyboard with Shift, Space, Del and a suggested word.
- `08-engrave-add-default.png` shows the follow-up question with Yes marked as the default.

### `gray_stones`

- `01-gray-stones-in-pack.png` shows four visually identical gray stones with different letters.
- `02-gray-stone-under-hero.png` shows a gray stone on the pickup action after dropping it.
- `03-gray-stone-on-floor.png` shows the same gray sprite over the stairs after the hero moves away.

### `history_search`

- `01-latest.png` shows the latest questions, responses and welcome grouped under turn one.
- `02-prologue.png` shows the readable prologue paragraphs above turn one.
- `03-found-phrase.png` shows both words of most powerful highlighted across a line break.
- `04-empty-questions.png` shows zero matching questions and a hint to clear the search.
- `05-question.png` shows four question entries including both direction prompts.

### `hud_pickup`

- `01-at-your-feet.png` shows four floor stacks between the large minimap and the action row.
- `02-pick-and-pin.png` shows eleven arrows held over the dock with valid drop targets lit.
- `03-pinned.png` shows eleven arrows on F6 labelled Ready with three stacks left on the floor.
- `04-readied.png` shows the same F6 stack labelled Fire after readying it.
- `05-pick-into-pack.png` shows five daggers being dragged to Inventory from the shorter list.
- `06-single-stack.png` shows a lone apple being dragged from the Pick up button.
- `07-apple-ready.png` shows the apple pinned to F7 with Eat available beside Fire.

### `hud_sizes`

- `01-width-1067.png` shows the direction question wrapped between the expanded wizard card and large minimap at 1067 units.
- `02-width-1201.png` shows the same four controls on one row at 1201 units.
- `03-width-1391.png` shows the prompt on a single text line with room for Look and Map below at 1391 units.
- `04-width-1600.png` shows the wide prompt, both spell actions and expanded attributes at 1600 units.
- `05-compact-status.png` shows the compact map with the targeting marks removed after canceling.
- `06-resized-pack.png` shows the resized pack in three columns with a blessed quarterstaff selected.

### `identify_pick`

- `01-identify-picked.png` shows one milky potion selected among potions, a ring, a wand and gems.
- `02-identified.png` shows the resulting uncursed potion of speed named in the feed.

### `inventory_equipment`

- `01-inventory.png` shows four pack stacks and a spear in the main hand.
- `02-dagger-selected.png` shows the alternate dagger selected with Swap as its first action.
- `03-equipment.png` shows the dagger wielded and the spear available as a replacement.
- `04-shield-slot.png` shows the equipped small shield and a Take off button.
- `05-after-takeoff.png` shows the empty Shield slot still selected, a small shield ready to put back on, and armor class ten.
- `06-alternate-slot.png` shows the empty alternate slot offering two choices.
- `07-alternate-set.png` shows the selected Alternate slot holding the spear with the wielded dagger offered below.
- `08-spear-selected.png` shows the alternate spear with its own actions listed.
- `09-lookup.png` shows the spear’s encyclopedia text and a Close button.

### `inventory_places`

- `01-inventory-places.png` shows thirteen stacks with matching equipped labels including both ring hands and the quiver.
- `02-chain-mail-detail.png` shows chain mail selected with a notice that the cloak must be moved.
- `03-lamp-actions.png` shows the wielded lamp with separate Light and Rub choices.
- `04-after-rub.png` shows the Nothing happens response and the lamp still shown on the dock.

### `invisibility`

- `01-invisible.png` shows a faded portrait and nearly transparent hero inside a bright location ring.
- `02-visible-again.png` shows the same hero and portrait at full opacity after the condition ends.

### `item_appearances`

- `01-gems-in-pack.png` shows the same artwork for the two green gems and distinct known appearances for rings, potions, wands and books.

### `item_picks`

- `01-look-which-item.png` shows the carried item lookup with the spear described below the grid.
- `02-eat-which-item.png` shows the eat question with the full list including the ration.
- `03-wield-which-item.png` shows the wield question with two weapons and a separate bare hands choice.

### `large_documents`

- `01-attributes.png` shows Tala’s portrait, attributes and independently scrollable background at large scale.
- `02-discoveries.png` shows the discoveries search and two columns of known appearances.
- `03-skills.png` shows fighting, weapon and spell skills in separate scrolling groups.
- `04-conduct.png` shows the enlarged conduct list inside its frame.
- `05-overview.png` shows the current depth in a compact overview.
- `06-options.png` shows the native options with Show descriptions and Done below the scrolling body.
- `07-name.png` shows six large illustrated naming choices.
- `08-look.png` shows the Look grid with a scrollbar for further choices.
- `09-guides.png` shows the beginning of the help list in four columns.
- `10-last-guide.png` shows the final Support information topic brought into view and outlined.

### `large_interface`

- `01-introduction.png` shows the Book of Thoth beside the wizard and three starting hints.
- `02-playing.png` shows the wizard and pet above the compact dock with Cast.
- `03-inventory.png` shows a two-column pack and actions for a two-handed quarterstaff.
- `04-help.png` shows the Basics tab of the field guide with its search field and scrollbar.
- `05-history.png` shows a complete prologue and first turn in history.
- `06-palette.png` shows the command list distinguishing the red exit action.
- `07-settings.png` shows Play settings with current and next-game options grouped separately.
- `08-game_menu.png` shows the pause menu with Resume, Copy seed, Save and exit and Quit run.
- `09-transfers.png` shows an empty ground pane next to eleven eligible pack stacks.
- `10-spells.png` shows Force bolt and Confuse monster with costs and failure chances.

### `life_saving`

- `01-before-the-lava.png` shows the hero adjacent to glowing lava with the life saving amulet confirmed in the feed.

### `locked_door`

- `01-locked-door-actions.png` shows Unlock with lock pick and Kick it open above the dock after learning the door is locked.
- `02-palette-lock-actions.png` shows the same two actions at the top of Commands.
- `03-pad-kick-in-palette.png` shows the highlight on Kick it open after a pad step.
- `04-unlock-question.png` shows the Unlock it question with a marked default.
- `05-hero-card-ground.png` shows the lock picking success message, Open door action and the stairs named on the expanded hero card.

### `look_and_minimap`

- `01-hover-pet.png` shows a kitten tooltip describing the pet and click to swap places.
- `02-look-target.png` shows a gold targeting frame and the Select and Cancel controls.
- `03-look-result.png` shows the game’s feline description over the map.
- `04-pet-context-menu.png` shows a kitten context menu with Swap places first and Kick it in red.
- `05-after-minimap-travel.png` shows the hero west of the stairs after travel with the minimap marker in step.

### `loot_redirect`

- `01-loot-redirected.png` shows the large box opened through Loot with two different scrolls.
- `02-scroll-taken.png` shows the labelled scroll moved into the pack and the identified one still inside.
- `03-carried-sack.png` shows a carried bag with a ration and scroll opposite a dagger and three apples.
- `04-carried-sack-after.png` shows the dagger stashed and both former bag items beside the apples.

### `map_gestures`

- `01-survey.png` shows a panned room with Center hero on the minimap and the feed out of the way.
- `02-zoom.png` shows the enlarged dungeon with the zoom button highlighted.
- `03-overview.png` shows the entire known area in the overview with the hero still on turn one.
- `04-hero-menu.png` shows the hero’s own action menu including the warned dungeon exit.

### `mixed_controls`

- `01-repeat-23.png` shows a repeat count of 23 with Search, Wait and Cancel choices.
- `02-devices-switched.png` shows the edited count of two with B to cancel and a notice about finishing the prompt.
- `03-commands-key.png` shows the command palette with keyboard guidance in its footer.
- `04-keep-direction.png` shows the unanswered direction question with controller buttons and map arrows.
- `05-number-pad-12.png` shows a count of twelve with number pad mode enabled.
- `06-pad-step.png` shows a single step off the stairs after clearing the count.

### `movement_menu`

- `01-choose.png` shows Walk, Run and Fight once with descriptions and a row for Travel, Look and Map.
- `02-too-far.png` shows a neighboring square warning after pointing too far away in Fight.
- `03-guard-kitten.png` shows an attack confirmation with Cancel focused for the kitten.
- `04-guard-peaceful.png` shows the same protection for a peaceful creature.
- `05-hostile.png` shows the goblin marked Hostile with Attack here.
- `06-back-to-walk.png` shows the hit message and the mode returned to Walk on turn two.
- `07-look.png` shows the selection question and cursor for Look.
- `08-travel.png` shows the travel destination prompt and Cancel button.

### `music`

The log verifies music selection, rejection and transitions. This pass used dummy audio.

- `01-oracle.png` shows the Oracle among four blue fountains.
- `02-mines-calm.png` shows the small revealed patch of the Gnomish Mines.
- `03-sokoban.png` shows the boulder puzzle in Sokoban with nearby stones brightly lit.
- `04-medusa.png` shows the depth 24 room beside Medusa with a strip of water to the west.
- `05-now-playing.png` shows the audio settings and the current dungeon track.
- `06-rejected.png` shows a different track in the same panel after rejecting the first.
- `07-tense.png` shows the low health state during the tense track.
- `08-tombstone.png` shows the subsequent death record without the warning overlay.

### `options_page`

- `01-options.png` shows the General, Behavior and Map settings and their live controls.
- `02-options-described.png` shows the same options expanded with explanatory lines and autopickup switched off.

### `oracle`

- `01-oracle.png` shows the Oracle’s message on a light reading surface with a separate Continue action.

### `overview_branches`

- `01-overview-branches.png` shows the Dungeons of Doom and Gnomish Mines side by side with the hero on depth ten.

### `pack_amounts`

- `01-choose-four.png` shows four in the quantity field and Drop 4 beside twelve readied arrows.
- `02-drag-four.png` shows the preview spelling out Drop 4 of 12 above the highlighted floor.
- `03-eight-left.png` shows four arrows on the ground and eight in both the pack and Fire shortcut.
- `04-one-ready.png` shows the two drop messages for four and seven with Fire still available for the last arrow.

### `pack_scrolling`

The pack stayed open while a held item scrolled both directions. Keyboard checks with two matching rings also verified that the focus and selected item agree after moving from search to the results.

- `01-top.png` shows thirteen wizard stacks in the compact pack with the quarterstaff at a.
- `02-holding-at-bottom.png` shows the quarterstaff held over m after scrolling to the last row.
- `03-holding-at-top.png` shows the marker at a and the held staff at m after scrolling back up.
- `04-pointer-menu.png` shows the marker’s right-click menu including Write with and Engrave.
- `05-filter.png` shows the cloak as the only search result with its slot and Take off action highlighted.
- `06-no-results.png` shows an empty result with a Show all items button.

### `pack_workflow`

- `01-one-workspace.png` shows one carried scroll and three floor stacks in the combined pack view.
- `02-floor-to-pack.png` shows the dagger held over a pack filtered to scrolls with compatible destinations lit.
- `03-pin-dagger.png` shows the filter cleared and the newly collected dagger selected with its actions visible as it is dragged to a quick slot.
- `04-equip-in-hand.png` shows the dagger above Main hand with an equip hint and the Wield shortcut visible.
- `05-equipped.png` shows the equipped dagger with Throw in the first quick slot.
- `06-hand-to-pack.png` shows the dagger leaving the hand for the highlighted pack.
- `07-hud-ready.png` shows Wield on the dock after going bare-handed.
- `08-hud-verb-changed.png` shows Throw on the same shortcut after wielding.
- `09-reorder-on-hud.png` shows the dagger shortcut dragged across the dock.
- `10-aim.png` shows a preview aiming east with the shortcut now at F6.
- `11-drop-on-floor.png` shows the dagger held over the ground strip.
- `12-back-on-floor.png` shows the dagger on the floor, an empty hand and the shortcut cleared.

### `pad_first_run`

- `01-hero-chooser.png` shows Kestrel and the preselected human Valkyrie in the character screen.
- `02-introduction.png` shows Ysolde, the Book of Odin, and stick, A and X guidance on the second visit.
- `03-overview.png` shows the room overview with the pet, a chest and Center hero.
- `04-history-focus.png` shows Message history outlined in the paused menu.
- `05-history.png` shows the prologue and welcome message with B to close.

### `pad_gear`

At 1280 × 720 and 150% scale, X opened the pack. The D-pad reached the shield, A went directly to its actions, and B returned to the slot. Browsing and backing out spent no turns.

- `01-shield.png` shows controller focus on the currently worn shield in the right panel.
- `02-take-off.png` shows the Take off action outlined while the Shield slot remains selected.
- `03-replace.png` shows the empty slot and its matching shield focused under Equip from pack, with armor class ten.
- `04-equipped.png` shows the shield back in its slot with armor class six and the engine’s confirmation in the footer.

### `pad_shortcuts`

- `01-fire.png` shows the Fire shortcut selected and its twelve arrows described below.
- `02-wand.png` shows the Zap shortcut focused with the current digging wand charges.
- `03-inspect.png` shows the digging wand inspected in the pack with Break it marked as dangerous.
- `04-action.png` shows controller focus on Zap in the scrollable list of wand actions.
- `05-empty.png` shows the third empty slot selected and Inspect disabled.
- `06-assign.png` shows the wand of light highlighted for assignment to slot three.
- `07-pinned.png` shows the second wand on the quick bar and the pin confirmation below it.
- `08-aim.png` shows the direction question with the bumper, A and B labels.
- `09-fired.png` shows one arrow on the floor to the east and eleven remaining on turn two.

### `partial_pickup`

- `01-floor-before.png` shows a burdened hero facing three suits of armor and a dagger on the floor.
- `02-lifting-question.png` shows the interrupted pickup with a question about lifting splint mail.
- `03-after-partial-pickup.png` shows two stacks moved and two left behind with a Stressed indicator.
- `04-stopped-pickup.png` shows the stopped second attempt with both stacks still on the ground.

### `pickup_drag`

- `01-floor.png` shows two rations, a dagger and three arrows on the floor across from one scroll.
- `02-all-picked-up.png` shows four pack stacks with the floor empty and the pickup actions disabled.

### `polymorph`

An earlier capture showed rotating floor tiles when visibility changed. The replay now accepts airborne objects and effect symbols. This case checks for unexpected rotating sprites throughout the change back.

- `01-polymorphed.png` shows a fire elemental portrait and Blind notice above the darkened remembered map.
- `02-character-sheet.png` shows the transformed hero in the attributes sheet with hit dice and status text.
- `03-own-form.png` shows the original Valkyrie, No longer blind and an unobstructed floor as sight returns.

### `portrait_gallery`

All 54 portraits were viewed on stone and a light checkerboard. I checked the edges of the hair, capes, boots and magic effects for colored fringes or opaque backing.

- `01-portraits-01.png` shows dwarf adventurers and elven priests and rangers with clean outlines on both surfaces.
- `02-portraits-10.png` shows elven wizards and the first gnomes including their glowing staffs.
- `03-portraits-19.png` shows the gnome ranger and wizards followed by human archeologists, barbarians and cave dwellers.
- `04-portraits-28.png` shows human healers, knights, monks, priests and a ranger with distinct clothing and gear.
- `05-portraits-37.png` shows the remaining human ranger, rogues, samurai, tourists, Valkyrie and wizard.
- `06-portraits-46.png` shows the last human wizard and the orc portraits with green skin intact.

### `prompt_search`

- `01-choose-item.png` shows the Wizard’s scrollable Drop list, items a through f and a search field.
- `02-no-match.png` shows a misspelling with a Show all button and a clear icon.
- `03-marker.png` shows the focused magic marker at m as the only match.
- `04-dropped.png` shows the marker available to pick up, its shortcut cleared and the hero on turn two.

### `quick_aim`

- `01-pet-protected.png` shows a red target over the kitten and a friendly creature warning.
- `02-off-axis.png` shows a red square and straight or diagonal guidance for an invalid angle.
- `03-throw-east.png` shows a teal target on the goblin and a release to throw east hint.
- `04-thrown.png` shows the hit message on turn two and the used dagger’s shortcut cleared.

### `quick_items`

- `01-choose-quick-item.png` shows the empty F7 slot in Choose mode with the lamp’s proposed action shown.
- `02-lamp-pinned.png` shows the unlit lamp pinned to F7 and a separate Unpin action.
- `03-lamp-on.png` shows the confirmation that the lamp is on with Snuff on its shortcut.
- `04-lamp-off.png` shows the lamp off again with Light restored to its shortcut.

### `quick_start`

- `01-guide-before-play.png` shows the Basics guide opened over the title.
- `02-quick-start.png` shows Ysolde the Valkyrie beside her introductory story.
- `03-ready-to-play.png` shows a torchlit room with the hero, pet and a scroll, with Eat and Swap on the dock.

### `ring_finger`

- `01-ring-finger-question.png` shows the original hand choice with separate Right hand, Left hand and Cancel buttons.

### `run_lifecycle`

- `01-title.png` shows the illustrated title on a new profile.
- `02-creation-wizard.png` shows the selected elven wizard, alignment and seed.
- `03-playing.png` shows the wizard, kitten and stairs before saving.
- `04-save-question.png` shows Save and exit with Keep playing marked as default.
- `05-saved.png` shows the saved run summary and Back to title button.
- `06-title-continue.png` shows Continue with the saved wizard’s name and matching artwork.
- `07-saved-heroes.png` shows the save picker with a separate Delete button.
- `08-delete-question.png` shows the permanent deletion warning focused on Cancel.
- `09-continued.png` shows the wizard, pet, wand and marker shortcuts restored on turn three.
- `10-quit-question.png` shows the quit warning with Keep playing highlighted.
- `11-quit-end.png` shows the abandoned run record and the revealed possessions.
- `12-quit-full-log.png` shows the final log including the restore and quit question.
- `13-quit-wide.png` shows the complete record with the wider layout restored.

### `safety`

- `01-options-menu-rest_on_space-0.png` shows rest_on_space initially false and selected for change.
- `02-options-menu-rest_on_space-0.png` shows the same native option confirmed true.
- `03-drop-question-with-q.png` shows the drop prompt with the food ration on lowercase q still selectable.
- `04-saved-from-prompt.png` shows the samurai back on the map with Saving in the message feed.

### `settings_pages`

- `01-play.png` shows Play with dangerous actions, locked doors and next-game defaults.
- `02-display.png` shows Display at 150 percent with the small minimap.
- `03-accessibility.png` shows Accessibility with classic map symbols and high contrast both enabled.
- `04-audio.png` shows Audio with music set to 24 percent and the current track visible.
- `05-advanced.png` shows the pet type in the Advanced options field.
- `06-reset.png` shows Undo reset after returning to defaults.
- `07-restored.png` shows the restored custom options and larger controls.
- `08-saved-in-play.png` shows the high-contrast room with symbols and a compact minimap.

### `shop_ledger`

- `01-inventory-bill.png` shows the 87 zm bill beside Close in the pack.
- `02-ledger.png` shows the unpaid ration and potion with their prices and total.
- `03-paying.png` shows both items awaiting selection in the payment menu.

### `shopping`

- `01-in-the-shop.png` shows the stocked shop and an 87 zm payment action.
- `02-bill.png` shows the ration selected for a partial 60 zm payment.
- `03-after-paying.png` shows the purchase message and a remaining 27 zm bill.
- `04-sell-offer.png` shows a two-gold offer with Don’t sell as the default.
- `05-kept-dagger.png` shows the declined sale with the dagger still on the floor.

### `skills_ready`

- `01-skill-ready-card.png` shows the Skill ready card with Open skills and Later.
- `02-skills-screen.png` shows Long sword highlighted for advancement using the one free slot.
- `03-skills-after.png` shows Long sword at Basic with no skill slots left.

### `small_window`

- `01-playing.png` shows Brunhild and her kitten between the two HUD corners and the action bar.
- `02-inventory.png` shows the equipped spear and every pack section in the small window.
- `03-equipment.png` shows the Main hand detail with a dagger available as a replacement.
- `04-help.png` shows the Basics page with readable movement and targeting instructions.
- `05-history.png` shows the wrapped prologue and turn one together in history.
- `06-settings.png` shows all Play settings and the bottom reset and close buttons.

### `spells_and_skills`

- `01-spellbook.png` shows Force bolt and Protection with memory and failure rates.
- `02-cast-choose.png` shows the spell choice with current power and letter bindings.
- `03-cast-direction.png` shows a direction prompt over the wizard, kitten and chest.
- `04-extended-palette.png` shows the native extended command search with adjust highlighted.
- `05-skills.png` shows the wizard’s fighting, weapon and spellcasting skills.

### `split_stacks`

- `01-choose-amounts.png` shows one ration and two arrows chosen independently.
- `02-drag-selected.png` shows both partial stacks following the drag into the highlighted pack.
- `03-split-pickup.png` shows one ration and one arrow remaining beside the dagger.
- `04-split-drop.png` shows one arrow dropped from the pack.
- `05-counted-single-pile.png` shows two arrows in the pack and one left in the final pile.

### `status_onset`

- `01-hungry-announced.png` shows the hunger warning and a matching badge.
- `02-blind-announced.png` shows the blindness warning over remembered terrain.
- `03-blind-resized.png` shows the Blind notice reflowed between the larger hero card and minimap.
- `04-confused-announced.png` shows the confusion warning with three active conditions.
- `05-badges.png` shows the Blind, Confused and Hungry badges under the portrait.
- `06-pray-question.png` shows the prayer confirmation with the active conditions and No highlighted.

### `travel_and_transfer`

- `01-after-travel.png` shows the hero and kitten away from the stairs after travel.
- `02-drop-categories.png` shows the native category picker for multiple drops.
- `03-drop-screen.png` shows the dagger and one of two rations selected to drop.
- `04-pickup-screen.png` shows the two floor items in the pickup menu.
- `05-pickup-keyboard.png` shows both entries selected by keyboard.
- `06-after-pickup.png` shows the returned items in the message feed.
- `07-drop-count.png` shows a count of one for the stack of two rations.
- `08-floor-screen.png` shows the floor and the pack in adjacent columns.
- `09-dragging-to-floor.png` shows the ration preview over the highlighted floor.
- `10-after-floor-drop.png` shows two rations combined on the left with no loose pack items.
- `11-floor-picked-up.png` shows the empty floor after picking up both stacks.
- `12-floor-dropped-two.png` shows both stacks back on the floor after dropping together.

### `travel_picker`

- `01-travel-where.png` shows Travel where with Up stairs and Cancel above the map cursor.
- `02-back-on-stairs.png` shows the hero back on the up stairs beside the white dog.

### `ui_panels`

- `01-hero-card-expanded.png` shows the expanded portrait with attributes, experience and stairs.
- `02-help.png` shows the Field Guide’s Basics and search.
- `03-manual-search.png` shows the manual entry with Elbereth highlighted.
- `04-settings.png` shows the default Play preferences.
- `05-settings-150.png` shows the Display page scaled to 150 percent.
- `06-settings-after-reset.png` shows the interface back at 100 percent with Undo reset available.
- `07-accessibility-map.png` shows classic symbols and bright wall outlines.
- `08-leave-confirm.png` shows the exit confirmation with Cancel in focus after the command list closed.
- `09-palette-sections.png` shows local and recent actions under the focused search box in the reopened Commands panel.
- `10-history.png` shows the prologue, turn one and the history filters.
- `11-character-sheet.png` shows Brunhild’s portrait, abilities and status.
- `12-inventory-search-popup.png` shows the filtered rations and their context actions.
- `13-pile-peek.png` shows the rations and dagger at the hero’s feet by the stairs.
- `14-pile-peek-floor-screen.png` shows both floor items in the transfer window.

### `wish_close`

Tab and the arrow keys stayed on the confirmation. Cancelling restored the typing position. Confirming on the next attempt produced a save.

- `01-close-during-wish.png` shows a single exit warning over a partly typed wish with Cancel focused.
- `02-wish-resumed.png` shows the same wish field with the caret after “blessed” and the exit question gone.

### `world_first_look`

- `01-start.png` shows the illustrated Valkyrie introduction and Continue.
- `02-after-walk.png` shows a walk past the kitten with the stairs visible.
- `03-overview.png` shows the wider camera with Center hero in the minimap.
- `04-palette.png` shows the Commands categories and nearby actions.
- `05-movement-menu.png` shows the map click choices above the movement button.
- `06-run-mode.png` shows Run selected and the hint to return to walking.
- `07-newt.png` shows a newt next to the hero in a lit room.
- `08-corpses.png` shows a jackal corpse and the floor actions.
- `09-pile.png` shows the inspector listing all four objects in a pile.

# Ammunition and movement checks

All 12 scenarios passed in the Godot client. Reviewers opened all 69 screenshots below. The scenarios used the NVIDIA OpenGL renderer on Xvfb with dummy audio.

- A gnomish Ranger starts with two stacks of bolts. Emptying the quiver moves the ready count into the pack. Dropping both stacks removes them from the supply line. Canceling the projectile picker leaves the turn and quiver unchanged.
- A mapped corridor spans ten tiles. A fork comes into view before the hero reaches the end. One run command stops short of that fork using a mouse, arrow key, number pad or controller.
- Stepping through a doorway reveals splint mail below the minimap. The test checks that the entire tile clears the panel, stays still on hover and remains reachable by clicking its center.

## Repeating the checks

Build both cores as described in [the testing instructions](../../TESTING.md). From the repository root, run the following commands and open each capture in `godot-poc/test-output`.

```sh
godot-poc/tests/run.sh launcher_cues single_shot run_button doorway_armor
godot-poc/tests/run.sh run_boulder run_fork passage_limit map_gestures stowed_bow aimed_volley pack_amounts shopping
```

## Loading and firing

- `launcher_cues/01-ready.png` shows the wielded crossbow with 51 bolts ready, 32 spare and separate Fire, Fire one and Throw crossbow actions.
- `launcher_cues/02-in-pack.png` shows an empty quiver, 83 bolts in the pack, Choose ammo on the crossbow and Ready on the 51-bolt shortcut.
- `launcher_cues/03-choose-ammo.png` shows the 83-bolt total with Shoot beside the 51- and 32-bolt stacks and Throw beside the dagger.
- `launcher_cues/04-empty.png` shows the amber No bolts in pack warning and distinct floor stacks of 32 and 51 with counts clear of both icons.
- `launcher_cues/05-out-of-bolts.png` shows the crossbow warning and a single dagger choice labeled Throw.
- `launcher_cues/06-larger-type.png` shows the full crossbow action list and both floor counts fitting at 150% scale with key hints hidden.
- `launcher_cues/07-compact-no-bolts.png` shows the large projectile prompt with the warning, dagger Throw label and all three footer buttons fully visible.
- `launcher_cues/08-stowed.png` shows the dagger in hand and the alternate crossbow with No bolts in pack, Swap to this weapon and Throw crossbow.

- `single_shot/01-shot-choice.png` shows 12 quivered arrows with a warning that Fire may use several and separate Fire one and Throw actions.
- `single_shot/02-aim.png` shows the Fire one banner with 12 left, a Volley switch and an eastward target with cancellation instructions.
- `single_shot/03-eleven-left.png` shows the message “You shoot 1 arrow.” on turn 2 with 11 on the Fire shortcut and an arrow east of the hero.
- `single_shot/04-bow.png` shows the wielded bow reporting 11 arrows ready with separate Fire, Fire one and Throw bow actions.
- `single_shot/05-bow-controls.png` shows the main hand panel with 11 arrows ready and both firing options above the equipment controls.
- `single_shot/06-empty-quiver.png` shows an empty quiver with 11 arrows in the pack, Choose ammo on the bow and Ready on the shortcut.
- `single_shot/07-choose-ammo.png` shows the ready prompt identifying the bow and marking all 11 uncursed arrows as Fits.
- `single_shot/08-larger-buttons.png` shows all 12 quivered arrows and the enlarged Fire, Fire one, Empty quiver, Throw and Drop controls fitting the panel.
- `single_shot/09-number-pad-shot.png` shows the enlarged Fire shortcut with 11 arrows remaining and a single shot confirmed on turn 2.
- `single_shot/10-bow-large.png` shows the enlarged main hand panel with 11 arrows ready and both firing options fully visible.

- `stowed_bow/01-quiver.png` shows 12 quivered arrows, a dagger in hand and the one-turn bow equip warning above both fire options.
- `stowed_bow/02-before-shot.png` shows the aim line to the eastern newt and the one-turn warning above Fire arrows and Fire one.
- `stowed_bow/03-one-arrow.png` shows the bow in hand on turn 5, 11 arrows left and the missed arrow on the floor.

- `aimed_volley/01-fire.png` shows May fire several with 12 left and four controls in one row clear of the large minimap.
- `aimed_volley/02-limit.png` shows Fire one active with 12 left on turn 1 and Volley in the same button position.
- `aimed_volley/03-shot.png` shows one arrow on the floor east of Ash, 11 remaining and turn 2.
- `aimed_volley/04-keypad-fire.png` shows the initial 12-arrow aim prompt with Fire one, Ceiling, Floor and Cancel fully visible.
- `aimed_volley/05-pad-limit.png` shows Fire one with stick or D-pad instructions and all four controller shortcuts on one row.
- `aimed_volley/06-pad-volley.png` shows May fire several restored with Fire one on X and all 12 arrows still available.
- `aimed_volley/07-pad-shot.png` shows the controller HUD on turn 2, an arrow east of Ash and 11 left in Fire.

## Running to a fork or obstacle

- `run_button/01-mouse-aim.png` shows gold chevrons leading to a fully visible footprint, with the ten-tile hint below the corridor and Cancel in the dock.
- `run_button/02-mouse-stop.png` shows Liv one tile before the south fork, with the chevrons cleared and Walk, Run and Run straight visible.
- `run_button/03-numpad-aim.png` shows an unobstructed eastward preview, matching up arrows on the stairs and minimap, and a readable Cancel button.
- `run_button/04-numpad-stop.png` shows the newly revealed south passage beside Liv and the keypad shortcut Walk to passage → above the dock.
- `run_button/05-arrow-aim.png` shows the entire ten-tile line above the fork warning, with Cancel visible and the passage shortcut hidden.
- `run_button/06-arrow-stop.png` shows both passage markers beyond Liv, with Walk and Run restored and the preview gone.
- `run_button/07-controller-aim.png` shows the eastward chevrons and final footprint clear of the hint and the full dock inside the window.
- `run_button/08-controller-stop.png` shows Liv just west of the branching corridor with the route cleared and Run straight → available again.

- `run_boulder/01-straight.png` shows the outlined boulder above the Run east warning to stop before it, with Cancel and the Escape hint readable.
- `run_boulder/02-straight-stop.png` shows Sig immediately west of the rock with the up stairs behind her and Push boulder → available.
- `run_boulder/03-long.png` shows Long run selected and the warning to stop before the boulder directly below its highlighted tile.
- `run_boulder/04-long-stop.png` shows Sig stopped one square short of the rock with Walk restored and a separate Push boulder action.
- `run_boulder/05-push-choice.png` shows the highlighted rock beside a menu offering Look closely, Kick the boulder, Push boulder and Close.
- `run_boulder/06-numpad.png` shows the keypad run aimed east at the outlined rock, with the stop warning and Cancel plainly visible.
- `run_boulder/07-numpad-stop.png` shows Sig next to the unmoved boulder with the aim overlay cleared and Push boulder → above the dock.

- `run_fork/01-before.png` shows Aster at the east doorway, with Run straight → available and the up stairs marked on both maps.
- `run_fork/02-preview.png` shows turquoise dots continuing off the right edge and the full route on the minimap labeled Up to 10 steps.
- `run_fork/03-stop.png` shows Aster one tile west of the new south branch, with both footprints visible and the dotted route cleared.

- `passage_limit/01-ordinary.png` shows Vale just short of the corner with the newly visible south passage and Walk to bend ↘.
- `passage_limit/02-bend-route.png` shows a two-step dotted route to the outlined footprint, matching the minimap and the RT+Y prompt.
- `passage_limit/03-bend-end.png` shows Vale at the previewed destination with the next doorway visible and the route and bend prompt cleared.
- `passage_limit/04-number-pad.png` shows Vale on the corner with the passage below and Walk to bend ↓ pointing south.

## Entering a room and moving the camera

- `doorway_armor/01-first-room.png` shows Ysolde on the up stairs at the east exit, with a footprint beyond the open doorway.
- `doorway_armor/02-doorway.png` shows the full suit of armor below the minimap and the lit stairs visible behind Ysolde.
- `doorway_armor/03-point-at-armor.png` shows a five-step dotted route to the outlined splint mail, with the pickup note beside the tile and clear of the route.
- `doorway_armor/04-arrived.png` shows Ysolde on the armor square with an item badge, a separate Pick up button and no route dots.

- `map_gestures/01-survey.png` shows the room panned left and down, the newt still asleep and Center hero visible on turn 1.
- `map_gestures/02-zoom.png` shows the enlarged room with Rin, the adjacent newt and the gold clear of the HUD.
- `map_gestures/03-overview.png` shows the explored room and passage together above the Passage, Stairs up and Back controls.
- `map_gestures/04-hero-menu.png` shows all five hero actions and Close clear of the newt and minimap.

## Managing floor stacks and purchases

- `pack_amounts/01-choose-four.png` shows 12 quivered arrows, a quantity of 4 and Drop 4 with the final inventory actions fully visible.
- `pack_amounts/02-drag-four.png` shows Drop 4 of 12 beside Arrows and Drop 4 on the highlighted floor target.
- `pack_amounts/03-eight-left.png` shows 8 arrows in the quiver and Fire slot, with 4 in a single floor stack.
- `pack_amounts/04-one-ready.png` shows the seven-arrow drop message, one arrow ready and a floor arrow marker beside the stairs icon.

- `shopping/01-in-the-shop.png` shows the stocked shop, 2,000 gold in hand, an 87-gold bill and a 5-gold dagger pickup.
- `shopping/02-price-on-map.png` shows two blue gems priced at 8,000 gold total and a two-step path with pickup separate.
- `shopping/03-before-choosing.png` shows the unchecked 60-gold ration and 27-gold potion, zero selected and Pay disabled.
- `shopping/04-bill.png` shows only the ration checked, 60 of 87 gold selected and Pay 60 gold enabled.
- `shopping/05-after-paying.png` shows the ration purchase confirmation, 1,940 gold in hand and 27 gold outstanding.
- `shopping/06-sell-offer.png` shows the shopkeeper offering 2 gold for the dagger with Don’t sell marked as the default.
- `shopping/07-kept-dagger.png` shows two stacks at Brunhild’s feet, 1,940 gold in hand and the unchanged 27-gold bill.

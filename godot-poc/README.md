# Play NetHack in Godot

From the repository root, run `./godot-poc/play.sh`. If you have an older native build, run `./godot-poc/play.sh --rebuild` once. This checkout uses the Linux version of Godot 4.7.2. See [setup and layout](BIBLE.md#layout) for the local tools.

On a fresh installation, **Quick start** puts you in the dungeon as a human Valkyrie. **New adventure** lets you choose a hero. To stop for the day, choose **Menu → Save and exit** and use **Continue** next time. Death ends a run.

## Your first room

- **Point** at a square to learn what your hero knows about it. Right-click to see its actions. Click your hero or **Here** for actions on your square.
- **Click** next to your hero to step or attack. A click into adjacent darkness tries one step, even when blind. Click farther away to travel through known territory. **Walk** opens the movement menu with Run, Fight once and Travel.
- **Drag the map** to look around. The wheel and the minimap buttons zoom. Click the level name for an overview. **Center hero** returns to your hero. Moving the camera costs no turns.
- **Click the message feed** to search recent events. **Commands** finds actions by name, common words or key. Try typing `grab` to find Pick up.

## Try a drag

When standing over a pile, drag a row from **At your feet** to **Inventory**. For a lone object, drag **Pick up**. Drop on one of the five quick slots to pick the item up and pin it. The shortcut says what a click will do. Picking up an apple this way leaves it ready to **Eat**.

Open **Inventory** to see the floor, pack, equipment and quick slots together.

| To do this | Try this |
| --- | --- |
| See what an item does | Select it for a list of actions. Double-click to use the first action. |
| Change gear | Drag to a lit slot or the portrait. Select a slot to see what fits. The slot stays selected after a change. Drag gear back to the pack to remove and inspect it. |
| Find an item | Press `Ctrl+F` or use the category filter. Down or Enter focuses the first result. Hold a drag at the top or bottom of the grid to scroll. |
| Assign a shortcut | Drag an item onto a quick slot, or select a plus and choose an item. Right-click a filled shortcut in Inventory to unpin it. |
| Aim a shortcut | Drag **Throw**, **Zap** or **Fire** onto the map. Preview a horizontal, vertical or diagonal direction before releasing. |
| Move several stacks | Choose **Pick up & drop** or open a container. Select rows, type amounts or use − and +, then drag across or use the action button. Double-click moves a single row. |
| Change inventory letters | Drag one pack item onto another. Shortcuts follow the actual item through letter changes and a saved game. |
| Cancel a drag | Press `Esc`, right-click or press B on a controller. |

Browsing and pinning cost no turns. Picking up floor gear and putting it on are separate actions. A threat can interrupt the sequence. NetHack still decides what you can lift, what you know, what you owe and how long an action takes. **Pickup menu** and **Loot menu** open the original choices when you need them.

## Keys and controller

- `i` opens the pack, `I` asks for an inventory category and `*` opens equipment at the command prompt. Inside a question, use the letters or symbols NetHack offers. `#` still accepts an extended command. In a long item list, press `/` to search, then Down to highlight a match and Enter to choose it. Escape leaves the search.
- `F1` opens the Field guide, `F2` opens history, `F3` through `F7` use quick items and `F8` opens Commands. `Esc` backs out or opens the menu. `?` opens NetHack’s own help.
- Move with the left stick or D-pad. Hold RT to run. A acts or confirms, B backs out, X opens Inventory, Y opens Commands and LT opens quick items. Start opens the menu. In Inventory, select a gear slot and press A for its choices. Press B to return to that slot.
- **Settings** includes interface size, minimap size, motion, audio and confirmation options. The **Field guide** includes the full manual.

For development, see the [project guide](BIBLE.md), [test instructions](../TESTING.md) and [rendered interface review](docs/modern-interface-qa.md).

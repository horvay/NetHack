# Play NetHack in Godot

From the repository root, run `./godot-poc/play.sh`. If you have an older native build, run `./godot-poc/play.sh --rebuild` once. This checkout uses the Linux version of Godot 4.7.2. See [setup and layout](BIBLE.md#layout) for the local tools.

On a fresh installation, **Quick start** puts you in the dungeon as a human Valkyrie. **New adventure** lets you choose a hero. To stop for the day, choose **Menu → Save and exit** and use **Continue** next time. Death ends a run.

**Menu → Copy seed** lets you share a new adventure’s starting room. Enter it under **New adventure** with the same hero, options and game version. A seed does not include your progress.

## Your first room

- Point to preview a move. Click to step, walk or attack. Right-click for choices. Click your hero for **My tile**. When a pet stops your walk, **Swap** asks to trade places for one step.
- Follow blue footprints into unexplored passages. Choose **Run** and point to preview the mapped stretch in gold. Click or press a direction to run. Run stops at forks. **Walk → Long run** can follow bends and pass side paths.
- Walk onto the down arrow and choose **Go down**. **Go down alone** means a pet may stay behind. Going up from the first floor ends your run.
- Click a nearby wall to **Search** for one turn. Gold marks count attempts. A marked wall can still hide a door. **Next wall** and **Revisit wall** move you without searching.
- Open **Map** to find known stairs, doors and passages. Select a symbol again to cycle through matches. **Travel** walks to the mark. Opening a door or using stairs takes a separate action.
- Caught in a bear trap, pit or web? **Struggle** tries to escape for one turn.
- Click a distant boulder to approach it. The arrow shows the push direction. Right-click a nearby boulder to use a pick if you have one.
- Look for **Pick up** after walking to an item. Gold left on the floor can offer it beside your hero. A rising coin shows how much reached your purse.
- Choose **Food** beside Hungry, **Healing** at low health or **Drop** when overloaded to inspect what you have. You choose what to use.
- Click an adjacent enemy to strike. A bow can fire several arrows. Choose **Fire one** while aiming to limit the shot. **Step to line up** moves one square. A cross marks a blocker. **Ceiling** and **Floor** aim vertically.
- Right-click a pet to name it. A paw marks its last known location. A small **Z** means asleep. **Wait for kitten** spends one turn. A stethoscope lets you **Check health** up close.
- Click a locked door or chest to see your options. After breaking a chest, try **Check debris**.
- Drag to pan. Use the wheel or minimap buttons to zoom. Click the minimap title for the full map. **Center hero** returns to your hero.
- Click a message for history. **Commands** finds actions by name, common words or key. Try `grab` for Pick up.

## Try a drag

When standing over a pile, drag a row from **At your feet** to **Inventory**. For a lone object, drag **Pick up**. Drop on one of the five quick slots to pick the item up and pin it. The shortcut says what a click will do. Picking up an apple this way leaves it ready to **Eat**.

Open **Inventory** to see the floor, pack, equipment and quick slots together. **Show identify scroll** takes you to a known scroll without reading it. To pin a learned spell, choose **Pin to bar** in **Cast** or **Spells**. A spellbook in the pack is for studying.

| To do this | Try this |
| --- | --- |
| See what an item does | Select it for a list of actions. Double-click to use the first action. |
| Check ammunition | Select a bow, crossbow or sling to see what’s ready and what’s in reserve. When choosing a projectile, **Shoot** uses the weapon and **Throw** uses your hand. |
| Compare gear | Select a known weapon to see its base damage against small and large targets. Armor shows protection, including known wear and enchantment. |
| Change gear | Drag to a lit slot or the portrait. Select a slot to see what fits. The slot stays selected after a change. Drag gear back to the pack to remove and inspect it. |
| Use a second weapon | Select the main or alternate weapon in Gear. Choose **Use both weapons** when offered. The alternate slot changes to **Off hand** while you’re using it. |
| Find an item | Press `Ctrl+F` or use the category filter. Down or Enter focuses the first result. Hold a drag at the top or bottom of the grid to scroll. |
| Assign a shortcut | Drag an item onto a quick slot, or select a plus and choose an item. Right-click a filled shortcut in Inventory to unpin it. |
| Aim a shortcut | Drag **Throw**, **Zap** or **Fire** onto the map. Preview a horizontal, vertical or diagonal direction before releasing. |
| Move several stacks | Choose **Pick up & drop** or open a container. Select rows, type amounts or use − and +, then drag across or use the action button. Double-click moves a single row. |
| Change inventory letters | Drag one pack item onto another. Shortcuts follow the actual item through letter changes and a saved game. |
| Cancel a drag | Press `Esc`, right-click or press B on a controller. |

Browsing and pinning cost no turns. Picking up floor gear and putting it on are separate actions. A threat can interrupt the sequence. NetHack still decides what you can lift, what you know, what you owe and how long an action takes. **Pickup menu** and **Loot menu** open the original choices when you need them.

Right-click a creature to aim at it. Cards marked **Aim** and wands marked **Zap…** let you check the line before spending Power or a charge. Choose a direction to confirm. Right-click, Esc or B cancels the preview. An unknown wand may ignore the direction. A spell with 0% casting failure can still miss.

Classic spell and wand letters commit immediately. **Charge used** means you have already spent a charge. At **Spell committed**, choose a direction. Esc may release the spell at you.

## Keys and controller

- `i` opens the pack, `I` asks for an inventory category and `*` opens equipment at the command prompt. Inside a question, use the letters or symbols NetHack offers. `#` still accepts an extended command. In a long item list, press `/` to search, then Down to highlight a match and Enter to choose it. Escape leaves the search.
- `F1` opens the Field guide, `F2` opens history, `F3` through `F7` use quick items and `F8` opens Commands. `Esc` backs out or opens the menu. `?` opens NetHack’s own help.
- Move with the left stick or D-pad. Hold RT to run. When aiming a volley, X switches to one shot. A uses the marked action. At a lock, A opens the choices first. L3 opens **My tile** and B backs out. X opens Inventory, Y opens Commands, LT opens quick items and Start opens the menu.
- RT + X opens the guide. When offered, RT + A searches ten times and RT + Y follows the marked route. Spellcasters can use RT + RB to cast and RT + LB to open the spellbook.
- `Tab` or Back opens the map. Browse known places with `F9` or LB and RB. `Shift+F9` goes back. Walk with `F10` or A. Use the stick or D-pad to explore the map freely. B returns to your hero.
- In Inventory, press A on a slot for its choices. On the floor or in a chest, A marks items, LB and RB change the amount, and X moves them. Teal outlines show focus. Gold shows the selection.
- **Guide** shows pictures of stairs, searches and doorways. To hide or reset the automatic hints, open **Settings → Play → First-time picture hints**. The full manual is in Guide.

For development, see the [project guide](BIBLE.md), [test instructions](../TESTING.md), [interface review](docs/modern-interface-qa.md), [wayfinding playtests](docs/wayfinding-qa.md) and [map and supply playtests](docs/landmarks-and-supplies-qa.md).

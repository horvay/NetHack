# Equipment on the dungeon map

The two Valkyries use the [four specialized poses](scenery.md#valkyrie-equipment-poses). The remaining 52 playable heroes each have one free-handed map pose. The [role paintings](hero-portraits.md) and original resolver tiles stay available. The map places the existing item icon at each measured fist, including the second blade during two-weapon combat.

## Reproduction

Each entry below is a transparent hero map sprite in `project/assets/stances/`. Jobs ran on the B70 through the shared queue with the native Krea2 image batch tool at 1024 × 1024. For rows marked **Edit**, the input is `project/assets/tiles/<id>-avatar.png` on solid `#00ff00` enlarged to 1024 × 1024 with nearest-neighbor sampling. Rows marked **New** used text alone.

Join the following prefix, the complete subject from the table and the suffix with single spaces.

> A concept pixel art image in the style of a fantasy game asset of a

> Both arms end in two clearly visible EMPTY clenched fists, held apart at waist height in a ready combat pose with one fist extended toward the RIGHT edge of the screen. Empty hands. Facing slightly right, full body, both feet planted firmly apart, entire figure centered with clear margin on all sides on a solid green background, uniform bright flat chroma green matte. Hand-pixelled retro 16-bit fantasy roguelike, heroic chunky proportions, large expressive head, bold silhouette, deep navy outline, chunky pixel clusters, bright edge highlights, readable at 32px and 16px on dark stone. No weapons, no shields, no floating objects, no ground or shadows, no text, no UI badge, no card, no frame, no checkerboard.

Use the RMBG node from [the transparent workflow](../../../asset-generation/workflows/krea2_basic_rem-background.json) with RMBG-2.0 and Alpha. Use [the production resampling and alpha cleanup](scenery.md#valkyrie-map-sprites) to fit the trimmed color image into 30 × 30 centered at 32 × 32. The color and alpha exceptions below use the original normalized source channels before resampling.

- Preserve olive and teal details on orcs, Rangers and Healers. Cut pixels with `g - max(r,b) > .34` or all three of `g > .56`, `g > 1.75r`, `g > 1.6b`. Keep the normal alpha threshold of .6. Allow green up to `max(r,b) + .13` in the spill correction.
- For the female human Ranger, female elf Priest and both Tourists use thresholds .46, .72, 2 and 1.85 in that order, with the same spill correction. This keeps the hood, hair and shirts intact. Apply the original .025 excess limit to the bottom 13% of the male Tourist.
- On the male orc Barbarian remove green dominance above .012 in the bottom 23% of the frame. Use the bottom 10.5% for both orc Rangers and the female gnome Healer. For the latter, also discard the ground fragment from 39% to 56% of image width within that strip. For the female orc Ranger remove green dominance above .015 in the matte by the cuff, right of 73% and between 52% and 58% of frame height.
- For the female human Healer the model treated the mint robe stripe as background. Keep the original Krea color and opaque alpha inside the robe at `87x384+427+456` in the source. Retain the normal Healer mask elsewhere.
- Mirror the female gnome Wizard horizontally after resampling. The hand coordinates below are the installed orientation.

## Inspection

The raw color renders, alpha cutouts on dungeon stone, pale parchment and checker, reduced views at 32 and 16 pixels, and enlarged grip coordinates were reviewed separately. Each installed file has binary alpha, clear borders and zero color in transparent pixels. Rejected candidates included a floating fireball, a retained sword, a third leg, prayer beads held in a fist and opaque green bases.

`hero_lineup` starts one real game per row. Its sheets show the existing portrait beside the actual map actor carrying an item and with both hands empty. A hero who starts unarmed wields an item from the pack for this test. `hero_stances` covers the two Valkyries. `paired_weapons` checks a real Samurai drawing and sheathing the second blade through Gear and the classic command.

## Selected assets

Each row below passed generation, cutout checks and in-game review. Anchors give the weapon and off-hand pixel centers in the installed tile, measured from its upper left at (0, 0).

| Asset ID | Queue job | Seed | Method | Hands | SHA-256 |
| --- | --- | --- | --- | --- | --- |
| `dwarf-archeologist-female.png` | 14471 | 96800 | New | (25, 13), (5, 16) | `665739b23473676dc09ab2ffc83b156065cf1d2685995ac9b609f890520cb212` |
| `dwarf-archeologist-male.png` | 14471 | 96801 | New | (27, 13), (4, 15) | `de9df16bfe0213848d2a83ecba93277c694f1c1604fa5cd865c82824aca2b2c1` |
| `dwarf-caveman-female.png` | 14467 | 96600 | New | (28, 13), (4, 17) | `b38b1b297d814a16e9725ff1ac0965cff79648bc59fff44746c34702e1d3c5bb` |
| `dwarf-caveman-male.png` | 14467 | 96601 | New | (27, 13), (4, 17) | `4c63cb263553a58021a6eaa1a005f1d63e5d4a7d62f967e36e635cdde0a665bd` |
| `elf-priest-female.png` | 14469 | 96702 | New | (23, 10), (7, 14) | `ed26c8f73b17fe19be500b9ba7400a90192583ca65340fd25264055fef975c18` |
| `elf-priest-male.png` | 14469 | 96703 | New | (25, 10), (6, 14) | `e3269907dfa0d2f2cb797fa8582de1ae1aae24d10c8e1ed4f78945a23f20af50` |
| `elf-ranger-female.png` | 14465 | 96500 | New | (27, 12), (7, 16) | `5329b864ace3b33c2e5f141044d6b7dbf4cee0a6e863c80398c932b267e54b78` |
| `elf-ranger-male.png` | 14465 | 96501 | New | (26, 11), (6, 16) | `4c6d6d36347a19a7be8a182d8525cb5dd48f4582c208713e28a6117e326ebcb4` |
| `elf-wizard-female.png` | 14467 | 96607 | New | (24, 10), (8, 14) | `f8ed3333a10852bd5393fa8c87596dfbd18766d3fa1727e9994ee2d010b55ae7` |
| `elf-wizard-male.png` | 14461 | 96302 | Edit | (24, 10), (7, 15) | `acd8ebfbd5b0437b1572fd98d7432bc262bdaf9e5e4cdb1c5ee0876767537dd1` |
| `gnome-archeologist-female.png` | 14471 | 96802 | New | (24, 14), (6, 17) | `c9ba167685a48f7fa312c298c48ee907f4c925a4d19d418ed8717991b6cc90e3` |
| `gnome-archeologist-male.png` | 14471 | 96803 | New | (26, 14), (5, 16) | `8e1f5240caaf855ca4e1a275fcf4979d3dec27c71fcd59bc2d95aa63b23c5f62` |
| `gnome-caveman-female.png` | 14467 | 96602 | New | (23, 11), (6, 15) | `f916d9152b8ec1af128bf53817f56de15436a787c557945574273b6737a36a41` |
| `gnome-caveman-male.png` | 14467 | 96603 | New | (27, 15), (4, 16) | `852cca98c3f4edf59fa862313ba1b24e92f460c5779cb55934ed212caa185018` |
| `gnome-healer-female.png` | 14469 | 96706 | New | (25, 11), (7, 14) | `bb896c4d41b94f7090956a4eb1a724767f38c24395757d790753f090adc20f3a` |
| `gnome-healer-male.png` | 14469 | 96707 | New | (25, 13), (5, 16) | `7388f5bb790de0ed286b3de01d58a4d45830ff68e9d2bb270b58a984b3a79132` |
| `gnome-ranger-female.png` | 14465 | 96502 | New | (27, 12), (7, 16) | `b45daf7fb59846c0af452841b7ff0993ed92a4cf18dee0024e948cad5a8f0081` |
| `gnome-ranger-male.png` | 14465 | 96503 | New | (27, 12), (5, 15) | `6b3aca8722df0d4727b71e2ddf4b4fe5a4d47f73a2703afbe2ad1dbe012b1ad5` |
| `gnome-wizard-female.png` | 14461 | 96303 | Edit | (24, 18), (7, 17) | `d9ebe3323f54b87cddb65baefd88d9916f19e97e5317d4129269f8f1e93878f3` |
| `gnome-wizard-male.png` | 14467 | 96608 | New | (25, 12), (5, 16) | `8cab7efc10c1fa1148de7053467cf393f6b21b40c06dcd59ed41a0d61f6716e3` |
| `human-archeologist-female.png` | 14471 | 96804 | New | (23, 9), (7, 13) | `5e5abbea0a4e736902e35cfd7b330213ad7e06913b6f653f35b6c079ee77031f` |
| `human-archeologist-male.png` | 14471 | 96805 | New | (26, 12), (5, 15) | `f2150235c1070ea9bfee3c33049c396a51d8bd42f7ecc611c363c1064f0e701c` |
| `human-barbarian-female.png` | 14463 | 96400 | New | (26, 10), (5, 14) | `8a30c433f1ab68e8ab684a863108a00f2f04181a763810fcaa299401258376b9` |
| `human-barbarian-male.png` | 14459 | 96207 | New | (27, 13), (5, 16) | `a19352a23734b46d9e2fa2e09e6b96f42b69b9f3bb1af653f8c70164a3dc1923` |
| `human-caveman-female.png` | 14467 | 96604 | New | (24, 10), (6, 14) | `80c78823eb2fbadd431165d48718da1c29011d0f25a7644221b5fd3e89073294` |
| `human-caveman-male.png` | 14467 | 96605 | New | (26, 13), (4, 16) | `1888f769b5db73893c06d3582904e850140469831f72cce2012246b247edc6dd` |
| `human-healer-female.png` | 14469 | 96704 | New | (24, 9), (7, 14) | `2bec39e2b1fd5a587aaeb151a30b910cf93c65ebd7936d00768281da9a0084d5` |
| `human-healer-male.png` | 14469 | 96705 | New | (24, 9), (6, 13) | `b8c58ebee000f29f751118aeb13fa0523e15f29848e845808aec8f5684435e9a` |
| `human-knight-female.png` | 14459 | 96201 | New | (25, 11), (6, 13) | `641bec3b2c6efbb898f52e6ba2eccd57a656a99832d3c3fb731b17aa9d68a607` |
| `human-knight-male.png` | 14459 | 96203 | New | (27, 14), (3, 15) | `250bb7c9dbbe2c95c6067ad6db25b8da697313a7580e1953a042018890e99fd5` |
| `human-monk-female.png` | 14463 | 96406 | New | (25, 8), (6, 12) | `c647cf72cd653473b6d558d61effbb5a42140942a8408bd3d4535bd489236b4f` |
| `human-monk-male.png` | 14463 | 96407 | New | (26, 12), (5, 16) | `44c283948f217e539a3ec6c33fa8bc92d42d520d2a3136893e094dea17eff16d` |
| `human-priest-female.png` | 14469 | 96700 | New | (26, 9), (8, 14) | `86b4d77550be5c2f45c22a04a64339f52a61549bc20dcd1512b4304c9323d434` |
| `human-priest-male.png` | 14469 | 96701 | New | (26, 10), (6, 14) | `457530123f062a4b61cd00aa5f68106836a8321bec588c5a563586dee1d47bc7` |
| `human-ranger-female.png` | 14465 | 96504 | New | (27, 11), (6, 14) | `8a33f3ca39382c63a7a09e15e42071f9847ef8b476ad83f6ae50688c0209a989` |
| `human-ranger-male.png` | 14465 | 96505 | New | (26, 11), (13, 15) | `a8de629bdc5a4c46024b08b15b489b70549e6215741f7b5256ba3a62b6a270fe` |
| `human-rogue-female.png` | 14463 | 96403 | New | (26, 8), (8, 12) | `6bf81430b606aebc2f296ff5370c8975ecb636cca958b752c4f19dc37b8dc098` |
| `human-rogue-male.png` | 14463 | 96404 | New | (26, 11), (7, 15) | `f6d9f4ab6ea1681559a5ac738ae4559b6c77cc98b62e5e9f47f9142b05a15d7a` |
| `human-samurai-female.png` | 14476 | 97000 | New | (24, 10), (7, 15) | `6ec502e77f52fb6ef809acf1b841261f05e9fea56da20e566ff754c4a4a74707` |
| `human-samurai-male.png` | 14476 | 97003 | New | (27, 12), (5, 16) | `eedb6732e9e8a023d02bd570b975347f78d375d708749def775ad6d22b89702a` |
| `human-tourist-female.png` | 14471 | 96806 | New | (25, 10), (6, 15) | `999d904b2d19f5593c4fea7c5d85e5e74fadc1c6e193d5865e65ecad62c25f20` |
| `human-tourist-male.png` | 14471 | 96807 | New | (25, 13), (10, 16) | `749410a895afb2129a00d4eff89065a5fe0689fb527245a04fd5d2938d38d5a3` |
| `human-wizard-female.png` | 14467 | 96606 | New | (24, 10), (7, 14) | `1d15484f45654a748ce92be9c53dae6cb0147f680162b67adc98a64b9f66a673` |
| `human-wizard-male.png` | 14456 | 96100 | Edit | (24, 13), (6, 14) | `c2f3e362038f9f75817e80481362594d1e3acbdac8069d20d1a49e82f179ab35` |
| `orc-barbarian-female.png` | 14463 | 96401 | New | (26, 12), (6, 17) | `a4184a9eadf65be28b976b2bfcce2bb010400ea06342f2a557e8fd110da8a800` |
| `orc-barbarian-male.png` | 14463 | 96402 | New | (27, 13), (5, 17) | `85ec2944e577671a030814c19ba7bf6cd630480b181115daf485ac8758ba4ae2` |
| `orc-ranger-female.png` | 14465 | 96506 | New | (27, 14), (9, 18) | `cc3ae0f9f7eeead84e89713cb99d29ccde1188c7bc83294f518eb79de5753ef8` |
| `orc-ranger-male.png` | 14465 | 96507 | New | (26, 14), (10, 16) | `712982edf6990de0c9afb46c3eeaaabddc13b689f47a594a59a700279ecee158` |
| `orc-rogue-female.png` | 14459 | 96205 | New | (26, 12), (7, 15) | `4b25671cce3d579e4938d2a6e00fd324e39184092347f3ad701568ec3093d817` |
| `orc-rogue-male.png` | 14463 | 96405 | New | (26, 13), (5, 17) | `4057d92c573bdcb459cd4ffc7bdd3048858fe3b6148fa6d13a0da53acbf38cd9` |
| `orc-wizard-female.png` | 14461 | 96305 | Edit | (25, 14), (7, 16) | `01d8daa155d70e052ea79a84967c7a9863d689159ba501c0f6d24178002e7709` |
| `orc-wizard-male.png` | 14461 | 96306 | Edit | (26, 16), (4, 15) | `b37a2879f6e2831be2f54eddb5635c1f8d2e66d11f13fa76e44673df8b9f6e13` |

## Prompt subjects

| Asset ID | Subject |
| --- | --- |
| `dwarf-archeologist-female` | dwarven archeologist, a short stocky adult woman with a wide ochre fedora, dark braids, brown leather jacket with amber trim, cream shirt, russet trousers, leather satchel across body, leather boots. |
| `dwarf-archeologist-male` | dwarven archeologist, short stocky adult man with tawny fedora, thick copper beard, dark leather jacket over sand-colored shirt and trousers, thick brown leather boots and a side pouch. |
| `dwarf-caveman-female` | stocky adult dwarven cavewoman with thick rust-colored braids, bone shoulder armor over a tan hide tunic, chocolate belt, broad boots and wide stance. |
| `dwarf-caveman-male` | short stocky adult dwarven caveman with a mass of red beard, light fur shoulders, broad tan hide coat, animal tooth necklace, gray leather wraps and brown boots. |
| `elf-priest-female` | elven priestess, an adult elf woman with long pale hair, green eyes and long pointed ears, ivory ceremonial robes and gold chestpiece with split purple ribbons, dark leather boots with golden trim. |
| `elf-priest-male` | elven priest, an adult elf man with silver hair, long pointed ears, white and gold tunic under a flowing purple cape, dark leather boots with golden trim. |
| `elf-ranger-female` | ranger, an adult elven woman with green alpine peaked hat, blonde flowing hair, long sharp ears and bright forest cloak, ornate leather bracers, belt and warm brown walking boots, golden highlights, quiver of arrows strapped across back. |
| `elf-ranger-male` | ranger, an adult elven man with a green pointed cap, silver-blond fringe, long pointed ears and layered moss-green cloak, ornate leather bracers, belt and warm brown walking boots, golden highlights, quiver of arrows strapped across back. |
| `elf-wizard-female` | wizard, an adult elven woman with pointed ears, blonde hair, deep blue pointed hat and indigo split robe, golden trim, violet sash and dark leather boots. |
| `elf-wizard-male` | wizard, an adult elven man with pointed ears, silver hair, cobalt hat and cape, deep navy robe with silver edging, violet sash and dark leather boots. Edit Picture 1. Keep the exact face, hair, clothing, costume colors, proportions and sharp square pixel art from Picture 1. Remove every hand-held item, including any wand, staff, flame, magic, ball of light, book or spell. |
| `gnome-archeologist-female` | gnomish archeologist, tiny adult woman with an oversized tan fedora, copper hair to one side, brown explorer jacket and gold trousers, little brown backpack, sturdy boots. |
| `gnome-archeologist-male` | gnomish archeologist, small adult man with brown broad brimmed hat, bright white beard, leather pack over a burnt sienna leather jacket, khaki trousers, chocolate walking boots. |
| `gnome-caveman-female` | tiny adult gnomish cavewoman with wild auburn curls, long pointed ears, ochre fur strips over a brown leather vest, amber belt and tall tanned fur boots. |
| `gnome-caveman-male` | small adult gnomish caveman with ivory horned leather helmet, huge white beard, dark brown fur coat and bearskin boots, warm tan leather straps. |
| `gnome-healer-female` | gnome healer, a short adult woman with a white pointed hood, auburn hair, pale mint robe with dark forest green edging and gold belt, leather satchel, dark leather boots with golden trim. |
| `gnome-healer-male` | gnome healer, a short adult man with a great white beard, pointed mint cap and pale green coat with gold trim, satchel with colored glass vials, dark leather boots with golden trim. |
| `gnome-ranger-female` | ranger, an adult short gnomish woman with lime hood, auburn hair, leaf cape, dark red leather vest, ornate leather bracers, belt and warm brown walking boots, golden highlights, quiver of arrows strapped across back. |
| `gnome-ranger-male` | ranger, an adult short gnomish man with a white beard, bright pine hood, dark forest cape and caramel leather vest, ornate leather bracers, belt and warm brown walking boots, golden highlights, quiver of arrows strapped across back. |
| `gnome-wizard-female` | wizard, an adult short gnomish woman with copper hair, large cobalt bent hat, blue robe with gold piping, violet sash and dark leather boots. Edit Picture 1. Keep the exact face, hair, clothing, costume colors, proportions and sharp square pixel art from Picture 1. Remove every hand-held item, including any wand, staff, flame, magic, ball of light, book or spell. |
| `gnome-wizard-male` | wizard, an adult short gnomish man with a white beard, bright blue floppy hat, navy robe with yellow edging, violet sash and dark leather boots. |
| `human-archeologist-female` | human archeologist, an adult woman with russet fedora, long copper red hair, tan field jacket closed over ivory shirt, fitted brown explorer trousers and tall leather boots, russet belt and satchel. |
| `human-archeologist-male` | human archeologist, adult man with a tan brimmed fedora, short brown beard, dark brown leather jacket over cream shirt, khaki trousers, brown boots, broad belt and leather satchel. |
| `human-barbarian-female` | human barbarian, strong adult woman with long copper hair, white fur shoulder caps, gunmetal steel and brown leather armor, tan boots and ochre sash. |
| `human-barbarian-male` | human barbarian, muscular adult man with black hair in a topknot, bare head, bronze skin, fur-edged bright steel shoulder pauldrons, leather harness, bare arms, warm brown and ochre kilt over dark boots. |
| `human-caveman-female` | athletic adult human cavewoman with flowing red hair, ochre fur over a short bark-brown tunic, ivory shoulder clasp, bare knees and dark wraps around the calves, tan leather sandals. |
| `human-caveman-male` | muscular adult human caveman with short cropped dark hair, tawny yellow hide shoulder and brown fur wrap over a thick leather belt, sturdy boots and a bone necklace. |
| `human-healer-female` | healer, an adult human woman with bright orange hair, cream gown with a mint stripe and golden trim, belt of colorful glass vials, dark leather boots with golden trim. |
| `human-healer-male` | healer, an adult human man with short brown hair, ivory split robe with pale green vertical panels, apothecary satchel on belt, dark leather boots with golden trim. |
| `human-knight-female` | human knight, adult woman in gleaming silver plate mail with gold trim, cobalt tabard, long auburn ponytail and silver gauntlets, head uncovered. |
| `human-knight-male` | human knight, adult man with swept-back short dark brown hair and a chiseled face, silver plate mail with blue shadows, long royal blue tabard with a golden emblem, large steel gauntlets. |
| `human-monk-female` | human monk, athletic adult woman with long copper hair tied back, a flowing saffron split robe with vermilion hems, wide ochre sash, bandages wrapped around both forearms and chocolate sandals. |
| `human-monk-male` | human monk, adult man with short dark hair, thick black eyebrows, dressed in a bright orange Buddhist martial arts gi, brown belt, chocolate sandals and ivory bandages around forearms. |
| `human-priest-female` | priestess, an adult human woman with long copper hair, ivory and gold vestments, round golden sun medallion over her chest, rich purple split cape, dark leather boots with golden trim. |
| `human-priest-male` | priest, an adult human man with dark hair, cream and gold robes, amethyst collar, flowing purple cape, dark leather boots with golden trim. |
| `human-ranger-female` | ranger, an adult human woman with a bright green hood, chestnut brown hair, dark tanned leather armor and flowing emerald cape, ornate leather bracers, belt and warm brown walking boots, golden highlights, quiver of arrows strapped across back. |
| `human-ranger-male` | ranger, an adult human bearded man with brown hair, emerald shoulder guards and flowing moss-green cape, ornate leather bracers, belt and warm brown walking boots, golden highlights, quiver of arrows strapped across back. |
| `human-rogue-female` | human rogue, athletic adult woman with a black hood over a fair face, slim fitted leather armor with sharp silver-edge highlights, split wine red cape trailing behind, chocolate high boots and leather gloves. |
| `human-rogue-male` | human rogue, adult man with dark hair under a black hood, stern eyes above a burgundy scarf, slim charcoal leather and gunmetal armor, trailing burgundy cloak, warm leather boots, silver edges. |
| `human-samurai-female` | human samurai, athletic adult woman, visible proud face, shoulder-length brown hair under her helmet, white puffed sleeves, purple lacquered leg guards and tall boots, wearing an ornate black lacquer kabuto helmet with a large bright golden U-shaped crest and golden rim, vivid purple Japanese samurai lamellar armor with red lacing, violet battle skirt with black plates, gold edges, red and violet sash and dark steel gauntlets. |
| `human-samurai-male` | human samurai, broad-shouldered athletic adult man with dark hair under his helmet, strong jaw, white collar, dark teal sleeves and black boots, wearing an ornate black lacquer kabuto helmet with a large bright golden U-shaped crest and golden rim, vivid purple Japanese samurai lamellar armor with red lacing, violet battle skirt with black plates, gold edges, red and violet sash and dark steel gauntlets. |
| `human-tourist-female` | human tourist, cheerful adult woman with flowing red hair, yellow and teal floral tropical shirt, tan hiking shorts and brown walking sandals, small black camera hanging on a shoulder strap at her chest. |
| `human-tourist-male` | human tourist, cheerful adult man with a cream safari hat with a red feather, turquoise and gold floral shirt, tan walking shorts, brown boots and large leather backpack, a black camera hanging around neck. |
| `human-wizard-female` | wizard, an adult human woman with wavy brown hair, broad cobalt hat, blue-violet split robe and gold piping, violet sash and dark leather boots. |
| `human-wizard-male` | human wizard, an adult man in rich indigo, violet and gold robes, oversized broad pointed wizard hat, silver-blue rim highlights, sturdy brown boots. Edit Picture 1. Keep the exact face, hair, clothing, costume colors, proportions and sharp square pixel art from Picture 1. Remove every hand-held item, including any wand, staff, free-floating magic, book or spell. |
| `orc-barbarian-female` | orc barbarian, muscular adult woman with olive green skin, ivory tusks, swept-up black hair, pale fur pauldrons, silver steel breastplate, studded leather bracers, wine brown kilt over charcoal leggings and tall boots. |
| `orc-barbarian-male` | orc barbarian, muscular adult man with moss green skin, ivory tusks, a black topknot, white fur shoulder caps, dark brown armor and copper edging, war belt and leather boots. |
| `orc-ranger-female` | ranger, an adult orc woman with olive green skin, ivory tusks, bright green hood, dark forest cape, ornate leather bracers, belt and warm brown walking boots, golden highlights, quiver of arrows strapped across back. |
| `orc-ranger-male` | ranger, an adult orc man with a moss-green face, ivory tusks, dark topknot, bright leaf-green cape, ornate leather bracers, belt and warm brown walking boots, golden highlights, quiver of arrows strapped across back. |
| `orc-rogue-female` | orc rogue, adult woman with olive green skin, ivory tusks, long pointed ears, dark hood, bright scarlet scarf and trailing red cape over graphite leather armor with silver edges, boots and bracers. |
| `orc-rogue-male` | orc rogue, adult man with moss green face, long sharp ears, ivory tusks, short dark hair, steel plate over dark brown leathers and a long burgundy tabard with red cloak, boots and bracers. |
| `orc-wizard-female` | wizard, an adult orc woman with an olive green face and ivory tusks, broad blue hat, rich indigo robe and golden belt, violet sash and dark leather boots. Edit Picture 1. Keep the exact face, hair, clothing, costume colors, proportions and sharp square pixel art from Picture 1. Remove every hand-held item, including any wand, staff, flame, magic, ball of light, book or spell. |
| `orc-wizard-male` | wizard, an adult orc man with a broad blue pointed hat and a moss green face, ivory tusks, forest green fist, navy cloak trimmed in tan, violet sash and dark leather boots. Edit Picture 1. Keep the exact face, hair, clothing, costume colors, proportions and sharp square pixel art from Picture 1. Remove every hand-held item, including any wand, staff, flame, magic, ball of light, book or spell. |

## Gripping a heavy weapon

The four Barbarians have a second stance for the two-handed sword and battle-axe. Krea2 edited an earlier 1024 × 1024 color render from this set. Each input name includes that render's seed. Use the same conversion as above. For the female orc only, apply the male orc ground cleanup to the bottom 23% of this pose as well.

The first pair of hands carried a separate item icon over both fists. On the map the sprite now ends the icon at the upper fist, leaving the wrapped grip visible. The lineup checks both rolls. The inventory and the gear panel always show the full weapon.

### human-barbarian-male-braced.png

Queue job 14474 · Seed 96901 · Input `human-barbarian-male-96207.png` · Grip (15, 16)

> A concept pixel art image in the style of a fantasy game asset of a human barbarian, muscular adult man with black hair in a topknot, bare head, bronze skin, fur-edged bright steel shoulder pauldrons, leather harness, bare arms, warm brown and ochre kilt over dark boots. Edit Picture 1. Keep the exact face, colors, hairstyle, proportions, boots, armor and lighting of this same character in Picture 1. Change only the ARMS to a two-handed combat grip. Both hands are firmly clasped together on the same short dark brown leather hilt in front of the waist. Their grips touch. The hilt points diagonally up and to the right. Show no blade, only a short handle clenched by both hands. Center the hero standing with feet apart, facing slightly right, full body shown, clear empty border around the entire silhouette. Chunky hand-pixelled 16-bit RPG fantasy game sprite, deep navy outline, golden edge lighting, bright midtones, readable at 32px and 16px on dark dungeon stone. Isolated on a solid green background, bright flat green around and between the limbs. No shield, no second blade, no ground or shadow, no text, no UI badge, no square card, no fake checkerboard.

SHA-256 `cce00ffc10d634195c026b1ba8e1a11df649972dadfbf34ef59e4a1d62e86349`

### human-barbarian-female-braced.png

Queue job 14474 · Seed 96903 · Input `human-barbarian-female-96400.png` · Grip (17, 14)

> A concept pixel art image in the style of a fantasy game asset of a human barbarian, strong adult woman with long copper hair, white fur shoulder caps, gunmetal steel and brown leather armor, tan boots and ochre sash. Edit Picture 1. Keep the exact face, colors, hairstyle, proportions, boots, armor and lighting of this same character in Picture 1. Change only the ARMS to a two-handed combat grip. Both hands are firmly clasped together on the same short dark brown leather hilt in front of the waist. Their grips touch. The hilt points diagonally up and to the right. Show no blade, only a short handle clenched by both hands. Center the hero standing with feet apart, facing slightly right, full body shown, clear empty border around the entire silhouette. Chunky hand-pixelled 16-bit RPG fantasy game sprite, deep navy outline, golden edge lighting, bright midtones, readable at 32px and 16px on dark dungeon stone. Isolated on a solid green background, bright flat green around and between the limbs. No shield, no second blade, no ground or shadow, no text, no UI badge, no square card, no fake checkerboard.

SHA-256 `bfc7897bb374b77cb763d54b24ab4c1cc0ef1c979a071a194828168d17d07a8a`

### orc-barbarian-female-braced.png

Queue job 14478 · Seed 97100 · Input `human-barbarian-female-96903.png` · Grip (17, 14)

> A concept pixel art image in the style of a fantasy game asset of a orc barbarian, muscular adult woman with olive green skin, ivory tusks, swept-up black hair, pale fur pauldrons, silver steel breastplate, studded leather bracers, wine brown kilt over charcoal leggings and tall boots. Edit Picture 1. TRANSFORM THIS HUMAN INTO AN ORC as described above, with green skin, pointed ears, two white tusks and black hair. Copy exactly the arm positions, feet, scale, hand pose, framing and pixel art style from Picture 1. Both hands are firmly clasped together on the same short dark brown leather hilt in front of the waist. Their grips touch. The hilt points diagonally up and to the right. Show no blade, only a short handle clenched by both hands. Center the hero standing with feet apart, facing slightly right, full body shown, clear empty border around the entire silhouette. Chunky hand-pixelled 16-bit RPG fantasy game sprite, deep navy outline, golden edge lighting, bright midtones, readable at 32px and 16px on dark dungeon stone. Isolated on a solid green background, bright flat green around and between the limbs. No shield, no second blade, no ground or shadow, no text, no UI badge, no square card, no fake checkerboard.

SHA-256 `56f60c7e2907586b87f0f2454bdc1954d718191154e8ad1a0575b812891a22fe`

### orc-barbarian-male-braced.png

Queue job 14478 · Seed 97103 · Input `human-barbarian-male-96901.png` · Grip (15, 16)

> A concept pixel art image in the style of a fantasy game asset of a orc barbarian, muscular adult man with moss green skin, ivory tusks, a black topknot, white fur shoulder caps, dark brown armor and copper edging, war belt and leather boots. Edit Picture 1. TRANSFORM THIS HUMAN INTO AN ORC as described above, with green skin, pointed ears, two white tusks and black hair. Copy exactly the arm positions, feet, scale, hand pose, framing and pixel art style from Picture 1. Both hands are firmly clasped together on the same short dark brown leather hilt in front of the waist. Their grips touch. The hilt points diagonally up and to the right. Show no blade, only a short handle clenched by both hands. Center the hero standing with feet apart, facing slightly right, full body shown, clear empty border around the entire silhouette. Chunky hand-pixelled 16-bit RPG fantasy game sprite, deep navy outline, golden edge lighting, bright midtones, readable at 32px and 16px on dark dungeon stone. Isolated on a solid green background, bright flat green around and between the limbs. No shield, no second blade, no ground or shadow, no text, no UI badge, no square card, no fake checkerboard.

SHA-256 `c28fe968b9b8d99db6802d9b12bc1146061bb3fdc66941893a1c6628ac7eba46`

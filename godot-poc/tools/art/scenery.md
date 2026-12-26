# Scenery and hero art

The three original full-frame backgrounds live in `project/assets/scenery/`. Each is an opaque 1536 × 864 Krea2 image from a queued native SYCL batch. The entrance set ran as job 9263 and the cavern set as job 9266. Six candidates per set were reviewed before checking the selections inside Godot. Keep lettering, lighting that changes during play, and the cast of characters in the renderer.

On this workstation use the shared B70 queue and its image tool with `-m krea2 -W 1536 -H 864`. Use the seed and exact prompt under each image. Review any new output in the rendered game at both supported window sizes before updating the files.

## citadel.png

First visit. The bridge leads away from the title, with open, dark stone behind the buttons.

Seed 77821

> A concept pixel art image in the style of a fantasy game asset of a vast ancient underground castle inside a moonlit subterranean blue cavern. A breathtaking 16:9 panoramic full-bleed hand-pixeled fantasy adventure title background. On the right two thirds, tall broken stone arches and a crumbling high bridge lead into a far misty cyan and turquoise underground citadel of many towers and tiny warm golden window lights. Soft pale blue shafts of light pour down into a deep abyss. Large dark rocky arch, ancient stone pillars, delicate hanging vines frame the scene, burning warm amber fire brazier in the right foreground over uneven flagstones. Deep navy shadows. The left third of the image is very dark with ample empty negative space. Elegant painterly 16-bit pixel art, carefully clustered pixels, rich depth through layered atmospheric silhouettes, strong direction of light. An uninhabited landscape, no text, no characters, no UI.

SHA-256 `8a28a68bd2d9a544be6febc2012ffefecb0a88302de27820cd7d2e7b4185ee13`

## threshold.png

Returning hero, character creation and end of a run. The two warm lights leave the hero silhouette readable against the cooler opening.

Seed 1185

> A concept pixel art image in the style of a fantasy game asset of the torchlit entrance to a very deep ancient dungeon. A landscape establishing shot in detailed, moody 16 bit hand painted pixel art. On the right half, a tall carved stone gateway with two glowing golden braziers reveals a monumental stone staircase descending into cool luminous teal fog in a vaulted cathedral cavern. Soft cool turquoise light shafts fall between enormous dark stone columns, a receding series of broken arched bridges, moss and trailing vines. The left half is one big dark midnight blue stone wall in deep shadow close to the viewer. Tiny ember accents. Heavy atmospheric perspective. The foreground has a flat empty space of worn flagstones catching the warm firelight at the bottom. Cinematic 16:9, rich midnight blues and greens, luminous pale turquoise fog and copper orange. Beautifully detailed environment illustration, no characters, no lettering, full bleed.

SHA-256 `7d05f65c548fe21bc5302186b13c649fb98c4c2e05ae0dbc62b5efb3baf23981`

## chasm.png

Around the dungeon. The center stays empty. The shader darkens the rock at the edges and keeps it below the game board.

Seed 3022

> A concept pixel art image in the style of a fantasy game asset of an enormous dark underground chasm. Looking straight down between the rugged crags of an endless dark bottomless abyss. Almost the entire image is empty flat very deep inky blue-black shadows and faint mist. Visible ONLY on the far left and far right edges of the frame, subtle dark blue slate rocks, craggy ledges with thin hanging roots, tiny turquoise bioluminescent moss on a few of the distant rocks far below. Layered cavern walls descending into the dark on both sides. Very dark, muted midnight navy and petrol blue, faint teal rim light, moody minimalist ambiance. Retro 16-bit pixel art environment, elegant subtle pixel clusters and depth. Extra wide landscape, full bleed, no text or UI. No buildings or characters.

SHA-256 `9445b6033713581e5f35851d06882351ce899d3b5c182d7bb5e0b4fd869b0500`

## Hero art

The 54 playable combinations start with the paintings in `assets/tiles/generated/player-combo-portraits/` at the repository root. `tools/sync_tiles.py` installs 704 × 704 transparent portraits, including the [role-specific replacements](hero-portraits.md), and keeps the existing 32-pixel map sprites. Other portraits retain their existing resolution. The scenery lives outside the tile manifest.

Run `tests/run.sh portrait_gallery first_adventure run_lifecycle` from the Godot directory. Check the alpha edges against both dungeon stone and a light checkerboard in each gallery page. Check the figure and framing again in the chooser, story, title and run summary. The screenshot inventory is in [the interface QA report](../../docs/modern-interface-qa.md).

## Dungeon lighting and the amulet

The new opaque background plates are direct Krea2 renders from the B70 queue, using the opaque background settings of `asset-generation/workflows/krea2_basic.json`. The 1536 × 864 vault, mines and underworld plates came from job 14230. Job 14236 produced the 1536 × 768 illustration for the quest. Use the same batch tool as above. Godot controls the framing, lighting, particles, interface and all gameplay cues.

### vault.png

Seed 26816

> A concept pixel art image in the style of a fantasy game asset of a vast abandoned sunken gothic cathedral cavern framing a deep empty chasm. Widescreen 16:9 full bleed landscape. Looking down into an abyss. At the extreme left and right edges ONLY, enormous ornate ruined gothic buttresses of blue black stone and pointed arch galleries, silhouettes of iron chains and hanging ivy, delicate tiny copper gold lights in deep archways, occasional glistening teal water trickling far into the depths. In the distant lower corners, broken bridges fade away into beautiful luminous petrol blue fog. The center two thirds of the painting are empty uniform very dark midnight blue abyss, open at the top and bottom with subtle shafts of deep turquoise light breaking the darkness. Crisply clustered pixels, moody 16 bit fantasy pixel art, layered parallax, immense scale, bold readable silhouettes, restrained colors. Uninhabited environment alone, no characters, lettering, interface or border.

SHA-256 `189177eb6fd3f864252cbd6a3b78ec3a9961cf8f69f619b892e448add8bbe2dd`

### mines.png

Seed 27453

> A concept pixel art image in the style of a fantasy game asset of a colossal bottomless mine shaft in a lost underground dwarven kingdom. Looking down, full bleed wide 16:9 landscape. On the extreme left and right edges ONLY timeworn wooden scaffolding, crumbling carved basalt cliffs, heavy dangling chains, broken wooden trestle walkways, isolated pools of golden lantern light and tiny clusters of glowing turquoise crystal formations descending into the darkness. The middle two thirds of the image is a single great empty shadowy abyss full of deep dark petrol blue mist. Richly atmospheric, cinematic parallax depth, 16 bit hand pixeled game art with clear pixel clusters and hard silhouettes. Azure and viridian shadows, burnished bronze highlights. Uninhabited underground landscape only, no characters, lettering, interface or border.

SHA-256 `fa9a09ca80eff574c1105009992da7efd84c7f22b04170e48cc0dd79e7241363`

### underworld.png

Seed 27902

> A concept pixel art image in the style of a fantasy game asset of a view down into a volcanic chasm deep in a fantasy underworld. Widescreen 16:9 full bleed landscape. Jagged violet basalt outcrops on the far left and right edges ONLY with iron chains and distant silhouettes of broken towers, fine threads of molten copper orange lava pouring down from the ledges on the far sides. Layered silhouettes emerge from crimson smoke inside the deep abyss. Vast middle two thirds is empty, a featureless shadowy void of dark blue black and muted purple. Crisp hand pixeled 16 bit game art with beautiful angular pixel clusters, dramatic lighting, dark atmospheric palette. Uninhabited landscape, no characters, lettering, border or UI.

SHA-256 `e0754fdd58a41a23c0f6c9447d75fec58efa73a13d7f79d5e9b244e07a2fc849`

### amulet.png

Seed 81915

> A concept pixel art image in the style of a fantasy game asset of a legendary lost golden sun amulet with eight flared rays and a brilliant sapphire center, red rubies, filigree, and a fine golden chain. Cinematic widescreen environmental painting, an ancient torchlit treasure vault framed by crumbling Gothic arches, dust motes in shafts of turquoise light swallowed by inky blue night. Composition weighted far to the RIGHT. At three quarters of the image width the large luminous pendant floats vertically upright just above a carved stone pedestal, surrounded by an incandescent halo of soft golden magic and tiny sparks. Deep navy blue and dark teal on the empty left half, warm amber highlights at the far right. Rich atmospheric perspective, dark painterly 16 bit pixel art with carefully clustered sharp pixels, epic fantasy cover composition, lavish and restrained. Entire scene is uninhabited, no lettering, text, UI, border or characters.

SHA-256 `6f79d0f494cb38c3f1fc8b0f9cac68edf0f8cb3635c3d2d9514dc3e95c827e8f`

## Valkyrie map sprites

Two Godot-only hero overrides live in `tools/art/overrides/`. The tile sync copies these over the corresponding map sprites. Portrait paintings, gameplay identification and the shared tile manifest stay unchanged.

Job 14274 produced 1024 × 1024 Krea2 color renders on the B70. For each of the eight candidates, the ComfyUI RMBG node ran on the CPU with the inputs from `asset-generation/workflows/krea2_basic_rem-background.json` (RMBG-2.0, Alpha). The following ImageMagick step cleans green spill in these blue, gold and red costumes and fits the cutout inside a 32 × 32 tile. Do not use this green-channel rule on subjects that contain green.

```sh
magick "$rgba" -alpha set -channel A -fx 'g>max(r,b)+0.025 ? 0 : (a>0.6 ? 1 : 0)' +channel -background black -alpha background -trim +repage \
  -filter box -resize 120x120 -filter Lanczos -resize 30x30 -channel RGB -unsharp 0x0.65+1.1+0.02 +channel \
  -channel G -fx 'min(g,max(r,b))' +channel -channel A -threshold 44% +channel \
  -background none -gravity center -extent 32x32 -background black -alpha background -depth 8 "PNG32:$output"
```

Both selected tiles passed inspection at play size and enlarged against the rendered stone floor, pale parchment and a checkerboard. Each uses binary alpha with a transparent margin, zero opaque pixels with excess green and zero matte in transparent pixels. The human sprite has 375 opaque pixels and the dwarf has 506.

### human-valkyrie-female-avatar.png

Seed 50121

> A concept pixel art image in the style of a fantasy game asset of a human Valkyrie adventurer, an athletic adult woman with warm tan skin, long chestnut brown hair, a winged silver helmet, bright polished silver and gold shoulder armor, a cobalt blue scarf, a rich blue cape behind her, dark brown leather boots, carrying a round oak shield edged with silver on the left side and holding an upright spear with a silver leaf-shaped tip on the right. Hand-pixelled 16-bit fantasy roguelike character, heroic chunky proportions, compact and bold 3 heads tall, big readable helmet, individual larger square pixel clusters, rich dark outlines, clear light and shadow blocks. A single isolated full-body character facing slightly right, from the silver wings all the way down to her boots, centered on a solid green background, flat uniform bright green matte right through all the gaps. Feet planted apart in empty space, enough clear margin on all sides. Designed to be readable at 32px and 16px on dark dungeon stone. No shadow, no base, no scenery, no floor, no text or numbers, no UI badge, no square card, no checkerboard, no frame.

SHA-256 `90d5cf0ae968f77c2e3d2c00d54fd414b5ac8ee47a619901a793d94aae603963`

### dwarf-valkyrie-female-avatar.png

Seed 50813

> A concept pixel art image in the style of a fantasy game asset of a dwarven Valkyrie adventurer, a short and broad stocky adult dwarf woman with two vivid copper red braids, a winged silver helmet trimmed with gold, bright silver and brass plate armor, a sapphire blue cloak, brown boots, a broad round oak shield with a silver rim on the left and a spear with a silver tip on the right. An exact single old school 32 by 32 RPG character sprite scaled up with crisp hard blocky pixels, visible stair steps, 16 colors, bold navy outlines, large head and powerful stance, amber edge light on silver plate, strong contrast, tiny full body sprite. A single isolated full-body character facing slightly right, from the silver wings all the way down to her boots, centered on a solid green background, flat uniform bright green matte right through all the gaps. Feet planted apart in empty space, enough clear margin on all sides. Designed to be readable at 32px and 16px on dark dungeon stone. No shadow, no base, no scenery, no floor, no text or numbers, no UI badge, no square card, no checkerboard, no frame.

SHA-256 `4d6e414552bee62f7bc2f2b0813989e79adc108bcdd717adf9b5037d95aa0735`

## Field guide photographs

The five 288 × 216 pictures under `project/assets/guide/` are unannotated crops of the rendered test game. Run `godot-poc/tests/run.sh guide_photos` with graphics enabled. Inspect the before and after positions, the stair marker and all five full frames. Copy only `wall.png`, `discovery.png`, `doorway.png`, `crossing.png` and `stairs.png` from that test output. Run `hidden_exit`, `route_hints` and `ui_panels` to check the installed pictures at their actual display sizes.

## Existing samurai portrait

The full-size male human samurai painting has green background inside gaps between the scabbards, gauntlets, helmet and knees. The Godot sync removes green spill from this purple costume before resampling. It preserves the source art, the map tile and the other 53 portraits, which include green fabrics and gems. Check the samurai over the stone and checkerboard panels in `portrait_gallery` after syncing.

## Valkyrie equipment poses

The four Valkyrie poses in `project/assets/stances/` come from B70 queue job 14289. This Krea2 1024 × 1024 edit batch used the original color render of the matching Valkyrie as Picture 1, before background removal. Use `-r` with the human render from seed 50121 or the dwarf render from seed 50813. Run the same RMBG node and pixel cleanup described above. The seed, prompt and SHA-256 of each selected 32 × 32 tile follow.

All eight candidates were checked on the game's stone floor, pale parchment and a checker. Human 51121 and dwarf 51813 still carried shields and were rejected for empty hands. The four selected tiles have true alpha and clean edges. Use `hero_stances` to verify both races putting the weapon away, taking off the shield and drawing the dagger in a real game.

The map uses the original armed sprite with spear and shield. Other equipment uses the matching empty or shield pose and the public icon of the item in hand. [Equipment on the dungeon map](hero-poses.md) covers the other 52 heroes. Polymorph keeps the original monster sprite. The equipment display lists the items in use.

### human-unarmed.png

Seed 51122

> A concept pixel art image in the style of a fantasy game asset of an adult female human Valkyrie, chestnut hair, silver winged helm and cobalt blue cape. Edit Picture 1. Remove both the spear and the shield completely. Both arms end in empty clenched brown leather fists in a ready stance. Both hands are visible and empty. No weapons or equipment in her hands. Keep her exact head, stance, proportions, silver armor with gold trim, brown boots and all colors from Picture 1. Isolated single full-body 16-bit RPG sprite on a solid green background, uniform bright green visible between limbs, feet planted, whole figure inside the frame. Clearly readable at 32px and 16px on dark dungeon stone. Bold silhouette, no floor, no shadow, no text, no UI badge, no square card, no checkerboard.

SHA-256 `821c7eafc152be54bc31113dee5b35301b37592ec748d1ff3ebcfc09ee8a8808`

### human-guard.png

Seed 51132

> A concept pixel art image in the style of a fantasy game asset of an adult female human Valkyrie, chestnut hair, silver winged helm and cobalt blue cape. Edit Picture 1. Remove the spear completely. Show the freed hand as a small empty clenched brown leather fist at her side. Keep only the round oak shield on the other arm. Keep her exact head, stance, proportions, silver armor with gold trim, brown boots and all colors from Picture 1. Isolated single full-body 16-bit RPG sprite on a solid green background, uniform bright green visible between limbs, feet planted, whole figure inside the frame. Clearly readable at 32px and 16px on dark dungeon stone. Bold silhouette, no floor, no shadow, no text, no UI badge, no square card, no checkerboard.

SHA-256 `f08dd770d0f76d1401a937a85618dee16fac628ef88a4a1973692990b7631bdd`

### dwarf-unarmed.png

Seed 51814

> A concept pixel art image in the style of a fantasy game asset of an adult female short dwarven Valkyrie, copper red braids, silver winged helm and sapphire blue cloak. Edit Picture 1. Remove both the spear and the shield completely. Both arms end in empty clenched brown leather fists in a ready stance. Both hands are visible and empty. No weapons or equipment in her hands. Keep her exact head, stance, proportions, silver armor with gold trim, brown boots and all colors from Picture 1. Isolated single full-body 16-bit RPG sprite on a solid green background, uniform bright green visible between limbs, feet planted, whole figure inside the frame. Clearly readable at 32px and 16px on dark dungeon stone. Bold silhouette, no floor, no shadow, no text, no UI badge, no square card, no checkerboard.

SHA-256 `322e2e6d799ffc8f3a105a6fc723213213c8de4358620477daa4072c6cf5d70e`

### dwarf-guard.png

Seed 51824

> A concept pixel art image in the style of a fantasy game asset of an adult female short dwarven Valkyrie, copper red braids, silver winged helm and sapphire blue cloak. Edit Picture 1. Remove the spear completely. Show the freed hand as a small empty clenched brown leather fist at her side. Keep only the round oak shield on the other arm. Keep her exact head, stance, proportions, silver armor with gold trim, brown boots and all colors from Picture 1. Isolated single full-body 16-bit RPG sprite on a solid green background, uniform bright green visible between limbs, feet planted, whole figure inside the frame. Clearly readable at 32px and 16px on dark dungeon stone. Bold silhouette, no floor, no shadow, no text, no UI badge, no square card, no checkerboard.

SHA-256 `660a7aebe522acd56672cfa9f5c5228afcb99b23b4f90cf62e7ed26cc8a46d7a`

## Saved adventure

### camp.png

The summary uses this opaque 1536 × 768 Krea2 background from queued B70 job 14440. We reviewed six scenes. This one keeps the saved turn, location and meters clear of the light sources at both window sizes. Godot adds a little light from the fire and lantern when motion is enabled. The view of camp is an illustration. Saving leaves the hero on the actual dungeon square.

Seed 72413

> A concept pixel art image in the style of a fantasy game asset of a cozy adventurer's resting place in an immense ancient underground citadel. A warm orange campfire burning brightly in a ring of small stones on a ledge in the right half of the image, lighting a worn leather backpack, a folded dark blue blanket, an open book and a tiny brass lantern. Tall broken stone arches behind the camp reveal turquoise moonlit mist over a deep ravine, narrow arched bridges and a majestic distant castle with tiny gold windows. A thin column of fireflies and sparks. The left third is a deep navy column in shadow with sparse ivy, empty and dark. Dark painterly hand-pixelled 16 bit fantasy adventure environment, golden firelight and cool blue ambient light, gorgeous depth, elegant pixel clusters. Wide panoramic composition, full bleed from edge to edge, uninhabited. No people, no text, no lettering, no UI, no frame.

SHA-256 `9bc3736fb75b0da3fd8415a6a59745b6fcd837b70f8141b81351c604746ac5d0`

## Trail provisions

### food-ration.png

A player mistook the tied bundle for a pile of gold. Of six candidates in B70 job 14442, the cut loaf with a slice of meat and a wedge of cheese was the easiest to recognize on stone at 32 and 16 pixels. The tile sync copies the selected file from `tools/art/overrides/`.

Krea2 rendered the 1024 × 1024 source. The same ComfyUI RMBG-2.0 Alpha node and ImageMagick cleanup as for the Valkyrie tiles removed the green matte. Each candidate was checked against dungeon stone, pale parchment and a checkerboard. The installed PNG has 608 opaque pixels, 416 fully transparent pixels, no green fringe and no color in transparent pixels.

Seed 84525

> A concept pixel art image in the style of a fantasy game asset of a bundle of fresh trail rations for a medieval adventurer, one big sliced golden brown loaf of bread with a thick cream crumb, three pale scored slashes on top and a bright red cured ham steak with a pale round center and a lemon yellow cheese triangle beside the loaf. One single isolated compact group of food in three-quarter view from above, centered on a solid green background, flat uniform bright green matte. Bold and immediately recognizable chunky 16-bit fantasy roguelike inventory sprite with dark chestnut outline, crisp square clusters of hand-placed pixels, block highlights and shadows. Readable at 32px and 16px on dark dungeon stone. Clear green margin on all sides, no base, no shadow, no bag, no plate, no coins, no text, no numbers, no UI badge, no square card, no checkerboard, no frame.

SHA-256 `374979b16fb2df4c581c9242bad48afd9c45551cbffc45a833b99454a498b273`

## Oil lamp and white gem

Krea2 job 14444 on the B70 produced three pairs of lamps and three white gems at 1024 × 1024. All nine went through the same ComfyUI RMBG-2.0 Alpha node and cleanup as the Valkyrie sprites. Each was inspected at 32 and 16 pixels and enlarged over stone, parchment and a checkerboard. The three selected cutouts have binary alpha, transparent margins, no excess green and no color in transparent pixels. Their sources for the tile sync are in `tools/art/overrides/`.

The two lamps share a brass spout and handle. The empty blue chimney and dark wick give way to an orange flame only when NetHack reports light. Unidentified lamps look alike, regardless of what they turn out to be. The white stone has a broad pearl crown and a dark outline so it reads as white even against the cool light in the Mines.

### lamp.png

Seed 93155 · 433 opaque pixels

> A concept pixel art image in the style of a fantasy game asset of an ornate squat medieval oil lamp of rich polished golden brass with bright gold trim, squat base, loop handle on the right and a small pointed pouring spout on the left. Its bulbous thick pale blue glass chimney is completely dark and empty, the wick is cold black. This is a cold UNLIT lamp with an empty smoky slate blue interior, crisp silver and white reflections along the rounded glass edges, no flames, no fire, no glow. One single isolated object in side view, fully visible and centered on a solid green background, uniform bright flat chroma green matte with clear space on all sides. Retro 16-bit fantasy roguelike inventory sprite, strong chunky silhouette, polished hand-placed pixel art, oversized blocky clusters, deep navy outline, chocolate shadows, high contrast, readable at 32px and 16px. No cast shadow, no words, no UI badge, no square card, no frame, no checkerboard.

SHA-256 `b2affaea3cbdcefb10727804d07af78c1207732b211dff5965626d49d3511a0c`

### lamp-lit.png

Seed 93155 · 371 opaque pixels

> A concept pixel art image in the style of a fantasy game asset of an ornate squat medieval oil lamp of rich polished golden brass with bright gold trim, squat base, loop handle on the right and a small pointed pouring spout on the left. Its bulbous thick pale blue glass chimney is brilliantly lit from within by a single bold teardrop of blazing white gold fire with a bright orange edge, the fire covers most of the window, warm amber highlights. One single isolated object in side view, fully visible and centered on a solid green background, uniform bright flat chroma green matte with clear space on all sides. Retro 16-bit fantasy roguelike inventory sprite, strong chunky silhouette, polished hand-placed pixel art, oversized blocky clusters, deep navy outline, chocolate shadows, high contrast, readable at 32px and 16px. No cast shadow, no words, no UI badge, no square card, no frame, no checkerboard.

SHA-256 `466394c4d6190fb626155b91f9a8e5c30b65f9db84873a3fe94b4a51f23abd25`

### worthless-piece-of-white-glass.png

Seed 93157 · 498 opaque pixels

> A concept pixel art image in the style of a fantasy game asset of a white gem, a single large, wide, perfectly transparent brilliant cut diamond, big flat table at the top and angular facets tapering toward a single point at the bottom. Pure snowy white and brilliant pearl-white highlights cover most of its face, pale icy blue and light silvery lavender accent facets with a dark indigo outline. One single isolated object, fully visible and centered on a solid green background, uniform bright chroma green graphic matte, clear margin on all sides. Bold chunky silhouette, crisp retro 16-bit fantasy roguelike inventory sprite, perfectly readable white gem at 32px and 16px, blocky pixel clusters, rich light and shade. No setting, no gold, no base, no shadow, no text, no numbers, no UI badge, no square card, no checkerboard, no frame.

SHA-256 `7c6a1b90120cafa3a019c19aec99e998b4e3aa778fee8fa65b015048c73428f8`

## Dungeon wildlife

The five Godot map sprites below came from job 14446. The native B70 Krea2 batch rendered two 1024 × 1024 candidates per creature. Run the same RMBG-2.0 Alpha node as the Valkyrie workflow, then the same conversion with a 28 × 28 fit. Mirror the chosen cutouts horizontally and strip metadata before export. Right is the resting orientation for movement and combat.

All ten candidates were inspected on stone, pale parchment and a checkerboard. The final five have binary alpha, clear one-pixel margins, no excess green and black RGB under transparent pixels. The gallery test checks the final silhouettes over actual dungeon lighting. Compare the cream kitten's pointed ears and the dog's brown patches. Separate tamed pet art and the attitude rings stay in use.

### wraith.png

Seed 95110 · 281 opaque pixels

> A concept pixel art image in the style of a fantasy game asset of a single menacing hovering spectral wraith, midnight indigo and royal violet long torn hooded robes with sweeping pale lavender silvery rim highlights, luminous ice blue eyes in a deep navy empty hood, thin pale skeletal hands reaching out, tattered fabric tapering into a smoky curled tip, compact ragged silhouette. Three quarter view facing left. One full body isolated creature on a solid green background, uniform flat bright chroma green matte, centered with comfortable clear margin all around. Polished hand-pixelled retro 16-bit fantasy roguelike sprite, chunky pixel clusters, strong dark ink outline, expressive readable silhouette, high contrast with silver and warm cream highlights, readable at 32px and 16px. No ground, no scenery, no cast shadow, no words, no UI badge, no square card, no frame, no checkerboard.

SHA-256 `99f41436e27395686fc4b92f8de5a2527a645147c293fbb13dd3125c985a49a7`

### jackal.png

Seed 95113 · 292 opaque pixels

> A concept pixel art image in the style of a fantasy game asset of a single snarling wild black-backed jackal, a small lean wild desert canine with sandy ochre golden coat, ivory throat, long black stripe across the back, large tall pointed ears, pointed black snout, visible white fangs and a lowered bushy black-tipped tail. Crouching low and ready to spring, profile facing left. One full body isolated creature on a solid green background, uniform flat bright chroma green matte, centered with comfortable clear margin all around. Polished hand-pixelled retro 16-bit fantasy roguelike sprite, chunky pixel clusters, strong dark ink outline, expressive readable silhouette, high contrast with silver and warm cream highlights, readable at 32px and 16px. No ground, no scenery, no cast shadow, no words, no UI badge, no square card, no frame, no checkerboard.

SHA-256 `0f2e73305f01fceb374f8366394b95f144f623a79d98f9e362f81ff92e816d9c`

### rothe.png

Seed 95114 · 405 opaque pixels

> A concept pixel art image in the style of a fantasy game asset of a single fierce fantasy rothé, a stocky four legged prehistoric shaggy musk ox with two curled ivory horns jutting to the sides, long chocolate fur with chestnut copper highlights, amber eyes, thick creamy beige muzzle, sturdy black legs with broad split hooves. Short head held low in a charging stance, three quarter view facing left. One full body isolated creature on a solid green background, uniform flat bright chroma green matte, centered with comfortable clear margin all around. Polished hand-pixelled retro 16-bit fantasy roguelike sprite, chunky pixel clusters, strong dark ink outline, expressive readable silhouette, high contrast with silver and warm cream highlights, readable at 32px and 16px. No ground, no scenery, no cast shadow, no words, no UI badge, no square card, no frame, no checkerboard.

SHA-256 `b9b4bc2fa03a6c4d3cbcb0b7856b7db0445c8d532c32968148e350fcd1bc3d83`

### kitten.png

Seed 95117 · 495 opaque pixels

> A concept pixel art image in the style of a fantasy game asset of a single tiny adorable cream domestic kitten with pale apricot tabby stripes, ivory chest, oversized head, large pointy triangular ears with pink centers, glittering black eyes, four little padded feet and long striped tail curled upwards. Playful side view facing left, standing on four feet, clearly feline. One full body isolated creature on a solid green background, uniform flat bright chroma green matte, centered with comfortable clear margin all around. Polished hand-pixelled retro 16-bit fantasy roguelike sprite, chunky pixel clusters, strong dark ink outline, expressive readable silhouette, high contrast with silver and warm cream highlights, readable at 32px and 16px. No ground, no scenery, no cast shadow, no words, no UI badge, no square card, no frame, no checkerboard.

SHA-256 `1b3f691225bf1886b55a3216b8cb310e3db6f900b9e25132d3528b9f14404e19`

### little-dog.png

Seed 95119 · 470 opaque pixels

> A concept pixel art image in the style of a fantasy game asset of a single small friendly tan and white terrier dog with floppy cinnamon ears, brown patch across one eye, bright black nose, ivory chest, four short white legs, an eager expression and a wagging short upright tail with white tip. Standing alert on all four feet, three quarter side view facing left. One full body isolated creature on a solid green background, uniform flat bright chroma green matte, centered with comfortable clear margin all around. Polished hand-pixelled retro 16-bit fantasy roguelike sprite, chunky pixel clusters, strong dark ink outline, expressive readable silhouette, high contrast with silver and warm cream highlights, readable at 32px and 16px. No ground, no scenery, no cast shadow, no words, no UI badge, no square card, no frame, no checkerboard.

SHA-256 `7f8c279af7335639664b2c0145530ceadece4b4ae7e70ace5e0b346c6f33a2b0`

## Starting equipment in the hero portraits

The two Gnome Rangers start with a crossbow. Both Valkyries start with a spear and shield. These four Godot overrides remove the bows and swords from the earlier illustrations. The spears are slung across the Valkyries’ backs and the Rangers carry short bolts. The live map and Gear show the current weapon.

B70 queue jobs 14487 (Gnome Rangers) and 14494 (Valkyries) used the Krea2 edit preset at 1024 × 1024 with 8 Euler steps, CFG 1 and the simple scheduler. Each reference is the corresponding original from `assets/tiles/generated/player-combo-portraits/`. Resize it with Lanczos to fit in 870 × 870 for Rangers or 847 × 847 for Valkyries, remove alpha over #00ff00 and center on a 1024 × 1024 canvas of the same green. The native edit tool adds the general edit v2 LoRA with weight 1.

I rejected the first crossbows and hand-held spears because several weapons missed the hand or had extra blades. Each new render went through the same CPU RMBG-2.0 node as the spear sprites, using the Alpha workflow at 1024. After checking the art on stone, parchment and checkerboard, I applied the final green limit after resampling to protect fine hair and helmet edges. Use `limit=.07` for the Rangers’ green clothing and `limit=.01` for Valkyries.

```sh
magick "$rgba" -alpha set -channel A -fx '(g>max(r,b)+.33 || (g>.5 && g>1.55*r && g>1.75*b) || a<.1)?0:a' +channel \
  -channel G -fx 'min(g,max(r,b)+.09)' +channel -background black -alpha background -trim +repage \
  -filter Lanczos -resize 677x677 -background none -gravity south -extent 704x704+0-7 \
  -background black -alpha background -strip -depth 8 "PNG32:$cropped"
magick "$cropped" -channel G -fx "min(g,max(r,b)+a*a*$limit)" +channel \
  -background black -alpha background -strip -depth 8 "PNG32:$output"
```

Each finished painting has zero RGB in transparent pixels. No pixel above alpha 8 has green exceeding both other channels by more than 21. Compare the [hero picker](../../docs/wayfinding-qa.md#hero_gear), [controller selection](../../docs/wayfinding-qa.md#pad_ranger) and [full roster](../../docs/wayfinding-qa.md#portrait_gallery).

### Earlier gnome Ranger reference

The [current painting](hero-portraits.md#installed-portraits) matches the white beard in both map poses. The first pass below established the crossbow bolts.

Seed 97400

> A full body concept painting for a premium fantasy dungeon RPG of an adult gnome ranger, a short adult man with a lively smile and red hair. Edit Picture 1. Keep this exact character, face, bent pointed green hat, auburn curls, olive green cloak, layered brown leather hunting armor over a cream shirt, brown boots, arm guards, antique brass accents, leafy details and lighting as in Picture 1. Remove the entire bow, all strings and every curved bow limb completely. Both hands are free, relaxed at the sides. There is only a short dagger sheathed on the belt and a small quiver of short crossbow bolts. Keep the original clothing, unobstructed face and long cape flowing to the side. One confident, fully clothed adventurer standing, whole figure centered, elegant naturalistic brushwork, warm rim lighting and crisp silhouette on a solid green background. Even bright green around and between the limbs. The entire figure must fit within the inner 85 percent of the picture. Green empty border above the full hat and below the boot soles. No text, no UI, frame, decorative panel, ground, shadow, gradients in the green or checkerboard.

SHA-256 `2b01dc5a966cd8ad47785bfe2f5c0c3d9b029718bd08685c45b62c3c8806d26e`

### gnome-ranger-female-avatar.portrait.png

Seed 97403

> A full body concept painting for a premium fantasy dungeon RPG of an adult gnome ranger, a short adult woman with an alert gaze wearing a warm green long-sleeved tunic under her cloak. Edit Picture 1. Keep this exact character, face, bent pointed green hat, auburn curls, olive green cloak, layered brown leather hunting armor over a cream shirt, brown boots, arm guards, antique brass accents, leafy details and lighting as in Picture 1. Remove the entire bow, all strings and every curved bow limb completely. Both hands are free, relaxed at the sides. There is only a short dagger sheathed on the belt and a small quiver of short crossbow bolts. Keep the original clothing, unobstructed face and long cape flowing to the side. One confident, fully clothed adventurer standing, whole figure centered, elegant naturalistic brushwork, warm rim lighting and crisp silhouette on a solid green background. Even bright green around and between the limbs. The entire figure must fit within the inner 85 percent of the picture. Green empty border above the full hat and below the boot soles. No text, no UI, frame, decorative panel, ground, shadow, gradients in the green or checkerboard.

SHA-256 `b4af2cb38448aada3b043d489cf4c5df68e69e651b8e28c397948e3dddacec70`

### human-valkyrie-female-avatar.portrait.png

Seed 97603

> A full body concept painting of an adult human Valkyrie, a tall woman with chestnut hair and silver plate. Edit Picture 1 to remove every sword and blade completely. Her left arm hangs relaxed, an empty open gloved hand at her side. A spear with a single small steel tip is slung diagonally across her back. Keep her right arm braced against the shield. Both hands are free of weapons. Her shield is intact. Preserve her exact facial features, silver winged helmet, silver burnished plate armor, deep blue fabric, belt, boots, large cape and warm rim light. Centered naturalistic painterly illustration for a premium fantasy game, the entire body of one fully clothed adventurer on a flat solid bright green background. The tips of both metal helmet wings, all her equipment and both boots are inside the inner 85 percent of the canvas with plain green empty space all around. Flat solid green between the limbs and under the boot soles. No shadow, backdrop, frame, ground or text.

SHA-256 `3fbbe4ae534baa2e8b9d5acab10a65a2e105b00847fbbaef9524e8f95de66d57`

### dwarf-valkyrie-female-avatar.portrait.png

Seed 97607

> A full body concept painting of an adult dwarven Valkyrie, a powerfully built stocky woman with long thick flowing auburn hair, fur boots and silver plate. Edit Picture 1 to remove every sword and blade completely. Her left arm hangs relaxed, an empty open gloved hand at her side. A spear with a single small steel tip is slung diagonally across her back. Keep her right arm braced against the shield. Both hands are free of weapons. Her shield is intact. Preserve her exact facial features, silver winged helmet, silver burnished plate armor, deep blue fabric, belt, boots, large cape and warm rim light. Centered naturalistic painterly illustration for a premium fantasy game, the entire body of one fully clothed adventurer on a flat solid bright green background. The tips of both metal helmet wings, all her equipment and both boots are inside the inner 85 percent of the canvas with plain green empty space all around. Flat solid green between the limbs and under the boot soles. No shadow, backdrop, frame, ground or text.

SHA-256 `2d91d9f76e6ca5e3f1beff70d651f522c0e6a336489027f1a86065e9918c300d`

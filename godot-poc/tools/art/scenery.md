# Scenery and hero art

These three full-frame backgrounds live in `project/assets/scenery/`. Each is an opaque 1536 × 864 Krea2 image from a queued native SYCL batch. The entrance set ran as job 9263 and the cavern set as job 9266. Six candidates per set were reviewed before checking the selections inside Godot. Keep lettering, lighting that changes during play, and the cast of characters in the renderer.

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

The 54 playable combinations reuse the paintings in `assets/tiles/generated/player-combo-portraits/` at the repository root. `tools/sync_tiles.py` creates 704 × 704 transparent versions for the large figures and keeps the existing 32-pixel map sprites. Other portraits retain their existing resolution. The scenery lives outside the tile manifest.

Run `tests/run.sh portrait_gallery first_adventure run_lifecycle` from the Godot directory. Check the alpha edges against both dungeon stone and a light checkerboard in each gallery page. Check the figure and framing again in the chooser, story, title and run summary. The screenshot inventory is in [the interface QA report](../../docs/modern-interface-qa.md).

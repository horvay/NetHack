# Dungeon objects and creatures

These Godot sprites live in [overrides](overrides). Run `python3 godot-poc/tools/sync_tiles.py` at the repository root to copy them into the project. The shared tileset stays intact. The [room and inventory checks](../../docs/dungeon-items-qa.md) cover their appearance in play.

## Selected sprites

| Tile | Selection |
| --- | --- |
| `chest` | Curved mahogany lid, brass straps and a broad latch distinguish treasure from a shipping crate. |
| `large-box` | A flat top and crossed planks keep the crate square. Steel corners stay distinct from the chest’s gold bands. |
| `ice-box` | A frosted lid and blue side handle read as a cooler. It occupies the same space as the other large containers. |
| `bag-of-holding` | Removed the green edge near the blue opening and cord. Appears only after identification. |
| `bag-of-tricks` | Kept the ears and purple pouch. Unidentified bags still share their public appearance. |
| `little-dog-pet` | Removed the green strip below the belly. The friendly ring under the dog comes from the actor renderer. |
| `amulet-of-life-saving` | Kept the ruby and hanging loop. The green outline behind the gold rays is gone. |
| `sewer-rat` | The low muzzle, raised pink tail and feet separate cleanly from stone. The old sprite had a dark base and a floating strip. |
| `arrow-trap` | Two bright arrowheads emerge from a stone launcher instead of a flat arrow button. |
| `bear-trap` | Steel teeth and a bright pressure plate separate the jaws from dark flooring. |
| `wand-of-magic-missile` | Cleaned the variant for the full public label. The inventory’s shorter known name still resolves to `magic-missile`. |
| `spellbook-class-icon` | Desaturated the fringe and trimmed green edge pixels. Kept the cyan cover and brass corners. |
| `crossbow-bolt` | Recentered the upper of two bolts so one projectile flies per shot. Its tip faces left at zero rotation. |
| `dart-trap` | Replaced the gray square with a compact mechanism that leaves stone visible around the dart. |
| `falling-rock-trap` | A falling rock and impact marks distinguish this hazard from a stone the hero can pick up. |
| `squeaky-board` | A loose plank replaces pale parallel stripes that looked like a grate. |
| `cram-ration` | A stack of travel biscuits replaces the tied cube that looked like a crate on the Eat shortcut. |
| `shrieker` | Two pink trumpets against dark openings replace the cap with a black wedge along its edge. |
| `violet-fungus` | A spotted purple cap, lilac gills and curling tendrils distinguish this creature from the shrieker. The dark corner is gone. |
| `inventory-action-icon` | A leather hiking pack with a blue bedroll distinguishes Inventory from a usable sack in the next slot. This UI icon has no NetHack glyph. |

## New artwork

The shared B70 queue ran Krea2 batches at 1024 × 1024 with eight Euler steps, simple scheduling and CFG 1. Each job used the native SYCL image batch tool with `-m krea2 -W 1024 -H 1024`. Each prompt below gives the chosen seed and the queue ticket for the batch.

The cutouts use the RMBG node from [the transparent workflow](../../../asset-generation/workflows/krea2_basic_rem-background.json) on the original color images. RMBG-2.0 ran on CPU with Alpha output, sensitivity 1 and resolution 1024. Blur and offset were zero, with inversion and refinement off. ImageMagick finishes the 32 px tiles after removal of the green matte.

```sh
magick "$cutout" -alpha set -channel A -fx 'g>max(r,b)+0.025 ? 0 : (a>0.6 ? 1 : 0)' +channel \
  -background black -alpha background -trim +repage -filter box -resize 120x120 \
  -filter Lanczos -resize 30x30 -channel RGB -unsharp 0x0.65+1.1+0.02 +channel \
  -channel G -fx 'min(g,max(r,b))' +channel -channel A -threshold 44% +channel \
  -background none -gravity center -extent 32x32 -background black -alpha background \
  -strip -depth 8 "PNG32:tiles/$id.png"
```

### chest.png

Job 14847, seed 26704

> A concept pixel art image in the style of a fantasy game asset of a closed wooden pirate treasure chest, seen in a slightly elevated three-quarter view with front and right side visible. Copper red oak planks, two sturdy bright yellow-gold bands arch over a curved red lid. Thick bright gold clasp and dark central keyhole on the front. Dark violet iron details, warm saturated highlights. Classic chunky 32 pixel RPG treasure. One single isolated closed container, centered in full view with a generous clear margin on every side, on a solid green background, uniform bright chroma green. Hand-pixelled retro 16-bit fantasy roguelike sprite with large crisp square pixel clusters, bold ink navy outline, chunky proportions, deep purple-brown shadows, upper-left golden light and bright edge highlights. Limited palette, strong silhouette readable at 32px and 16px on dark stone. No text, no UI badge, no card, no frame, no checkerboard, no ground or cast shadow, no other items.

### large-box.png

Job 14847, seed 26722

> A concept pixel art image in the style of a fantasy game asset of a large square wooden storage crate with a flat top, a blond oak X brace across the front and tawny brown wooden planks. Thick square framing timbers, cool blue grey iron corner caps, small silver rivets. Slightly above, three quarter view with broad face toward us and right side visible. Classic enlarged 32 by 32 pixel RPG dungeon crate. One single isolated closed container, centered in full view with a generous clear margin on every side, on a solid green background, uniform bright chroma green. Hand-pixelled retro 16-bit fantasy roguelike sprite with large crisp square pixel clusters, bold ink navy outline, chunky proportions, deep purple-brown shadows, upper-left golden light and bright edge highlights. Limited palette, strong silhouette readable at 32px and 16px on dark stone. No text, no UI badge, no card, no frame, no checkerboard, no ground or cast shadow, no other items.

### ice-box.png

Job 14847, seed 26742

> A concept pixel art image in the style of a fantasy game asset of a low rectangular white ice box, snow white body and flat lid with thick sky blue rim, dark navy handles, gleaming silver clasp. One big icy blue snowflake relief on the white front panel. Elevated three-quarter view, the full broad face and right edge visible. Enlarged classic 32 pixel fantasy item sprite. One single isolated closed container, centered in full view with a generous clear margin on every side, on a solid green background, uniform bright chroma green. Hand-pixelled retro 16-bit fantasy roguelike sprite with large crisp square pixel clusters, bold ink navy outline, chunky proportions, deep purple-brown shadows, upper-left golden light and bright edge highlights. Limited palette, strong silhouette readable at 32px and 16px on dark stone. No text, no UI badge, no card, no frame, no checkerboard, no ground or cast shadow, no other items.

### sewer-rat.png

Job 14851, seed 26812

> A concept pixel art image in the style of a fantasy game asset of a brown sewer rat, an unmistakable small low scurrying dungeon rodent with a humped chestnut and umber back, sharp ears with coral-pink centers, pointy whiskered face on the right, little glossy black eyes, tiny ivory fangs, sandy beige belly and four short pink paws. Long curved pink rat tail sweeping up behind on the left. Side view from just above like a 32 pixel RPG creature. One single isolated sprite, centered in full view with a generous clear margin on every side, on a solid green background, uniform bright chroma green. Hand-pixelled retro 16-bit fantasy roguelike sprite with large crisp square pixel clusters, bold ink navy outline, chunky proportions, deep purple-brown shadows, upper-left golden light and bright edge highlights. Limited palette, strong silhouette readable at 32px and 16px on dark stone. No text, no UI badge, no card, no frame, no checkerboard, no ground or cast shadow, no other items.

### bear-trap.png

Job 14851, seed 26823

> A concept pixel art image in the style of a fantasy game asset of a open medieval bear trap seen from above at a shallow angle. Two silver steel half-rings laid out flat with a row of thick pointed white fangs curving upwards around the outside. In the middle a single gold and copper circular trigger plate connected by a short blue iron bar. Deep blue steel, bold silver highlights. Broad low open oval, 32 by 32 pixel dungeon floor hazard. One single isolated sprite, centered in full view with a generous clear margin on every side, on a solid green background, uniform bright chroma green. Hand-pixelled retro 16-bit fantasy roguelike sprite with large crisp square pixel clusters, bold ink navy outline, chunky proportions, deep purple-brown shadows, upper-left golden light and bright edge highlights. Limited palette, strong silhouette readable at 32px and 16px on dark stone. No text, no UI badge, no card, no frame, no checkerboard, no ground or cast shadow, no other items.

### arrow-trap.png

Job 14851, seed 26832

> A concept pixel art image in the style of a fantasy game asset of a concealed dart trap revealed. A low irregular grey stone block set with three round black holes, two wooden arrows with shiny triangular silver heads and scarlet red fletching are shooting out of it diagonally toward the lower right. A brass trigger below. Three-quarter view from above. Compact chunky iconic dungeon floor mechanism, blue steel highlights, 32 pixel RPG hazard. One single isolated sprite, centered in full view with a generous clear margin on every side, on a solid green background, uniform bright chroma green. Hand-pixelled retro 16-bit fantasy roguelike sprite with large crisp square pixel clusters, bold ink navy outline, chunky proportions, deep purple-brown shadows, upper-left golden light and bright edge highlights. Limited palette, strong silhouette readable at 32px and 16px on dark stone. No text, no UI badge, no card, no frame, no checkerboard, no ground or cast shadow, no other items.

### dart-trap.png

Job 14858, seed 26913

> A concept pixel art image in the style of a fantasy game asset of a small round spring-loaded dungeon dart trap, viewed from above at an angle. One scarlet-fletched short throwing dart with a shiny silver needle pointing up-right sticks diagonally out of a small circular bronze plate. Dark holes, thick golden brass rim, tiny iron rivets, three cream impact ticks near the hole. One single isolated sprite, centered in full view with a generous clear margin on every side, on a solid green background, uniform bright chroma green. Hand-pixelled retro 16-bit fantasy roguelike sprite with large crisp square pixel clusters, bold ink navy outline, chunky proportions, deep purple-brown shadows, upper-left golden light and bright edge highlights. Limited palette, strong silhouette readable at 32px and 16px on dark stone. No text, no UI badge, no card, no frame, no checkerboard, no ground or cast shadow, no other items.

### falling-rock-trap.png

Job 14858, seed 26923

> A concept pixel art image in the style of a fantasy game asset of a large irregular grey granite rock just hitting a cracked slate plate, a falling rock trap. Three vertical streaks of cream and gold light behind the falling rock, a burst of gold sparks flies out to either side at the base. The rounded jagged rock has crisp pale silver highlights across its top with a few chunky deep purple shadows. One single isolated sprite, centered in full view with a generous clear margin on every side, on a solid green background, uniform bright chroma green. Hand-pixelled retro 16-bit fantasy roguelike sprite with large crisp square pixel clusters, bold ink navy outline, chunky proportions, deep purple-brown shadows, upper-left golden light and bright edge highlights. Limited palette, strong silhouette readable at 32px and 16px on dark stone. No text, no UI badge, no card, no frame, no checkerboard, no ground or cast shadow, no other items.

### squeaky-board.png

Job 14858, seed 26932

> A concept pixel art image in the style of a fantasy game asset of a single thick warped oak plank with one end bent up and a loose iron nail sticking out, in three quarter overhead view. Under the lifted plank a small dark wood support. Orange and copper tones, light tan wood grain, one silver nail. Three pale yellow curved vibration lines above the creaky end, an old loose floorboard of a dungeon. One single isolated sprite, centered in full view with a generous clear margin on every side, on a solid green background, uniform bright chroma green. Hand-pixelled retro 16-bit fantasy roguelike sprite with large crisp square pixel clusters, bold ink navy outline, chunky proportions, deep purple-brown shadows, upper-left golden light and bright edge highlights. Limited palette, strong silhouette readable at 32px and 16px on dark stone. No text, no UI badge, no card, no frame, no checkerboard, no ground or cast shadow, no other items.

### cram-ration.png

Job 14861, seed 27012

> A concept pixel art image in the style of a fantasy game asset of a short stack of three round, flat golden brown hardtack biscuits, packed travel food. The top biscuit has an obvious scalloped bite taken out, exposing cream bread inside. Warm amber crust, dark toasted edges and bold holes across each top like oatcakes. A folded piece of dark burgundy fabric wraps only the base. Seen from slightly above. One single isolated sprite, centered in full view with a generous clear margin on every side, on a solid green background, uniform bright chroma green. Hand-pixelled retro 16-bit fantasy roguelike sprite with large crisp square pixel clusters, bold ink navy outline, chunky proportions, deep purple-brown shadows, upper-left golden light and bright edge highlights. Limited palette, strong silhouette readable at 32px and 16px on dark stone. No text, no UI badge, no card, no frame, no checkerboard, no ground or cast shadow, no other items.

### shrieker.png

Job 14861, seed 27021

> A concept pixel art image in the style of a fantasy game asset of a single shrieker mushroom, headless and eyeless. Tall bright raspberry magenta mushroom with flared trumpet-shaped cap, large black open round resonating cavity rimmed with ivory gills and a pale pink stem rooted on two stubby lavender bulbs. A smaller little trumpet grows beside it, sharing a base. A strange, vivid natural cave fungus with no face, its trumpet lip tilted towards the viewer. One single isolated sprite, centered in full view with a generous clear margin on every side, on a solid green background, uniform bright chroma green. Hand-pixelled retro 16-bit fantasy roguelike sprite with large crisp square pixel clusters, bold ink navy outline, chunky proportions, deep purple-brown shadows, upper-left golden light and bright edge highlights. Limited palette, strong silhouette readable at 32px and 16px on dark stone. No text, no UI badge, no card, no frame, no checkerboard, no ground or cast shadow, no other items.

### violet-fungus.png

Job 14861, seed 27031

> A concept pixel art image in the style of a fantasy game asset of a violet fungus, a stocky purple monster mushroom with one broad convex deep violet cap and bright lavender spots, periwinkle stem and three short, chunky curling sticky tendrils growing from the base. The cap has a pronounced rim of luminous pale pink gills. A faceless eyeless dungeon plant. Rich indigo shadows, a single clean squat silhouette. One single isolated sprite, centered in full view with a generous clear margin on every side, on a solid green background, uniform bright chroma green. Hand-pixelled retro 16-bit fantasy roguelike sprite with large crisp square pixel clusters, bold ink navy outline, chunky proportions, deep purple-brown shadows, upper-left golden light and bright edge highlights. Limited palette, strong silhouette readable at 32px and 16px on dark stone. No text, no UI badge, no card, no frame, no checkerboard, no ground or cast shadow, no other items.

### inventory-action-icon.png

Job 14865, seed 27115

> A concept pixel art image in the style of a fantasy game asset of a medieval traveller's backpack standing upright with a prominent rolled sky-blue blanket at the very top and two side pouches. Warm saddle brown leather, central gold buckle, russet trim. Front three-quarter view, strong sky-blue spiral on the end of the blanket. One single isolated sprite, centered in full view with a generous clear margin on every side, on a solid green background, uniform bright chroma green. Hand-pixelled retro 16-bit fantasy roguelike sprite with large crisp square pixel clusters, bold ink navy outline, chunky proportions, deep purple-brown shadows, upper-left golden light and bright edge highlights. Limited palette, strong silhouette readable at 32px and 16px on dark stone. No text, no UI badge, no card, no frame, no checkerboard, no ground or cast shadow, no other items.

## Repairs to existing sprites

In an empty working directory, copy these seven originals into `sources/` using the manifest’s `installedPath` for each ID. Work from the shared originals, as applying these crops twice would remove part of the picture. The mask coordinates and green limits are specific to these seven images.

```bash
#!/bin/bash
set -euo pipefail
export MAGICK_THREAD_LIMIT=2 MAGICK_OCL_DEVICE=OFF
mkdir -p tiles
clean_sprite_edges() {
    local id="$1" alpha="$2"
    magick "sources/$id.png" -alpha set -channel A -fx "$alpha" +channel \
      -channel G -fx 'min(g,max(r,b))' +channel -background black -alpha background -strip -depth 8 "PNG32:tiles/$id.png"
}
clean_sprite_edges bag-of-holding 'g>max(r,b)+0.15 ? 0 : (a>0.54 ? 1 : 0)'
clean_sprite_edges bag-of-tricks 'g>max(r,b)+0.15 ? 0 : (a>0.54 ? 1 : 0)'
clean_sprite_edges amulet-of-life-saving 'g>max(r,b)+0.12 ? 0 : (a>0.60 ? 1 : 0)'
clean_sprite_edges little-dog-pet 'j>=24 && (g>max(r,b)+0.02 || (j>26 && (i<5 || i>24)) || (j>27 && (i>8 && i<15)) || (j>27 && i<7)) ? 0 : (a>0.5 ? 1 : 0)'
clean_sprite_edges wand-of-magic-missile 'g>max(r,b)+0.13 ? 0 : (a>0.54 ? 1 : 0)'
clean_sprite_edges spellbook-class-icon 'g>max(r,b)+0.105 && min(min(p[-1,0].a,p[1,0].a),min(p[0,1].a,p[0,-1].a))<0.5 ? 0 : (a>0.55 ? 1 : 0)'
magick sources/crossbow-bolt.png -crop 32x16+0+0 +repage -channel A -threshold 50% +channel \
  -channel G -fx 'min(g,max(r,b))' +channel \
  -trim +repage -gravity center -background none -extent 32x32 -background black -alpha background -strip -depth 8 PNG32:tiles/crossbow-bolt.png
```

## Verification

Each row represents a 32 × 32 RGBA sprite. The visible bounds exclude padding. Every alpha value is 0 or 255. Green counts visible pixels with green above both red and blue. Residue counts fully transparent pixels with any nonzero color channel. These criteria apply to this selection only.

The review included the actual dungeon floor, light parchment, a checker, and 32 px and 16 px samples. A separate clean sync reproduced the installed files byte for byte, including the tile index. The hashes below are the first 12 digits of SHA-256.

| Tile | Visible bounds | Solid | Clear | Green | Residue | SHA-256 |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| `chest` | 30 × 27 | 690 | 334 | 0 | 0 | `f2f465358913` |
| `large-box` | 30 × 28 | 711 | 313 | 0 | 0 | `7c33e4fe96e2` |
| `ice-box` | 30 × 27 | 656 | 368 | 0 | 0 | `a8166540d8fd` |
| `bag-of-holding` | 27 × 28 | 522 | 502 | 0 | 0 | `fe1653456618` |
| `bag-of-tricks` | 21 × 28 | 362 | 662 | 0 | 0 | `a9efd2f275da` |
| `little-dog-pet` | 28 × 28 | 431 | 593 | 0 | 0 | `dafe44a92d8c` |
| `amulet-of-life-saving` | 29 × 29 | 502 | 522 | 0 | 0 | `fae1b065836a` |
| `sewer-rat` | 29 × 20 | 350 | 674 | 0 | 0 | `166cae04574e` |
| `arrow-trap` | 30 × 26 | 515 | 509 | 0 | 0 | `478cfc4178de` |
| `bear-trap` | 30 × 23 | 510 | 514 | 0 | 0 | `8f61737b90d5` |
| `wand-of-magic-missile` | 27 × 27 | 183 | 841 | 0 | 0 | `ab362b8137cb` |
| `spellbook-class-icon` | 29 × 26 | 506 | 518 | 0 | 0 | `d80e5ed54cb6` |
| `crossbow-bolt` | 28 × 8 | 134 | 890 | 0 | 0 | `bae71fac2bc3` |
| `dart-trap` | 24 × 30 | 410 | 614 | 0 | 0 | `e61c3eb1757d` |
| `falling-rock-trap` | 28 × 30 | 488 | 536 | 0 | 0 | `1d36652df398` |
| `squeaky-board` | 30 × 25 | 406 | 618 | 0 | 0 | `4f073826a8aa` |
| `cram-ration` | 30 × 30 | 749 | 275 | 0 | 0 | `5e3553fefd1b` |
| `shrieker` | 25 × 30 | 456 | 568 | 0 | 0 | `c03d46f4fe15` |
| `violet-fungus` | 30 × 30 | 668 | 356 | 0 | 0 | `3f4b56e84d82` |
| `inventory-action-icon` | 30 × 30 | 739 | 285 | 0 | 0 | `8ecbe97ca40d` |

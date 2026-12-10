# Original artwork prompt record

Mode: built-in image generation. No external game artwork or user photographs supplied.

## Character reference — generated

Use case: stylized-concept. Original character design reference sheet for a premium hand-painted 2D romantic platform game, Love Loves: A Holiday Night. This is a fictional provisional design, not a real person's likeness. One charming adult Black woman heroine with warm deep brown skin, expressive dark eyes, soft rounded features, voluminous curly black hair tied in a high ponytail with a small deep-red ribbon. Stylish emerald green short-sleeved tunic dress over dark leggings, delicate gold trim and narrow gold waist sash, warm red short cape/scarf, comfortable brown ankle boots. A subtle green gold blue trim is a color reference only, not an authentic cultural garment claim. Illustrated storybook gouache and clean expressive ink outlines, soft sophisticated shading, readable silhouette, adult proportions around four and a half heads tall. Transparent background. Show exactly THREE full-body views in one horizontal row: front three-quarter, right-facing side profile, back three-quarter. All identical height and outfit, evenly spaced with generous margins, feet aligned. Side profile is the production animation reference. Friendly adventurous expression, no weapon, no snow, no symbols, no text, no labels, no borders, no watermark. Canvas landscape 1536x1024.

Output saved in `assets/art/source/gerly_reference.png`. Actual RGBA alpha inspected: 991,287 fully transparent pixels, 521,264 pixels with alpha above 199. Maximum alpha 254. Reference is not a production sprite.

## Production requests — M1 provisional design gate passed

- 4×4 equal-cell player animation atlas preserving the exact reference design, sixteen full figures with generous gutters, true transparency.
- Painted distance layers at 16:9 for a fictional Libreville-inspired Atlantic coast at Christmas night, rainforest, chapel village, and garden.
- Separate transparent atlas of physical props, platform modules, enemies, collectible items and fiancé.

All assets require local inspection and manifest entries before integration.

## Hero source — generated

Reference input: gerly_reference.png. Identity-preserve production atlas of the SAME adult heroine, preserve warm brown skin, curly high ponytail with red bow, red short cape scarf, emerald tunic gold and blue hem, dark leggings and brown boots. Hand-painted gouache storybook with clean expressive ink contours, readable at 86px. Transparent background, 4×4 equal grid, sixteen full-body right-facing side-view poses, centered with transparent gutters and identical scale. Row1: idle; breathing idle; run contact right leg forward; run passing. Row2: opposite run contact; opposite passing; jump; fall. Row3: land crouch; double-jump compact; dash leaning right; attack windup. Row4: attack release; hurt; arm-raised victory; hands-over-heart victory. No text, grid, labels, scenery, floor or watermark. Actual output was 1254×1254; normalized to 768×768 with 192×192 frames, common scale, feet at176.

## Coast background — generated

Original illustrated far-distance layer, 16:9 panoramic night scene of a fictional Atlantic coastal neighborhood inspired by Libreville. Moonlit deep navy sky, pale gold moon upper right, estuary-like calm Atlantic water reflecting gold lights, distant low-rise homes, lit windows, festive string lights and palms. Navy, indigo, teal, warm gold, restrained red. Gouache paper grain and illustrated ink edges. No snow, mountains, castles, people, words, logos, watermark, foreground platforms or barriers. Quiet contrast in center, dark teal water at bottom, similar sky/water at sides. Actual output1672×941. Source generated directly as final-size background; no flattening into physical terrain.

## Props source — generated

Reference: gerly_reference.png for illustrated style only, exclude heroine. Transparent 4-column×3-row atlas of full isolated sprites with gutters. Row1: flat sandstone coastal platform; flat moss/log platform; flat pale garden stone platform; brass candle lantern with green/red bow. Row2: golden five-point star; ribbon-wrapped chocolates; pink tropical flower; cute blue-grey moth. Row3: round teal leaf creature; fictional adult Black male fiancé in cream rolled-sleeve shirt/teal trousers/brown shoes; full palm; tropical leaf/fern cluster. Orthographic side-view platforms with readable flat contact edges, no generic symbols. No grid, text, labels, border, floor, watermark. Midnight teal, emerald, warm gold, small red accents. Actual output1536×1024. Source did not obey perfectly equal row heights, so measured transparent valleys at340/640 were used for safe extraction. Every source sprite is intact.


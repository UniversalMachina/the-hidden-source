"""Arrange user-requested side-by-side comparisons without repainting either image."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
import json

ROOT=Path(__file__).resolve().parents[2]
OUT=ROOT/'assets/art/v9/style-study'
paths=['restrained-scene.png','painted-scene.png']
labels=['A · Restrained hand-drawn','B · Painted reference style']
font=ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf',25)
images=[Image.open(OUT/p).convert('RGB') for p in paths]
assert images[0].size==images[1].size==(1672,941)
# Identical crop window and scale: show actual generated placement, not independently aligned heads.
crop=(340,435,760,855)
board=Image.new('RGB',(1200,650),'#211A25')
draw=ImageDraw.Draw(board)
full=Image.new('RGB',(1672,520),'#211A25')
fd=ImageDraw.Draw(full)
for n,(im,label) in enumerate(zip(images,labels)):
    draw.text((n*600+22,12),label,font=font,fill='#F0C697')
    board.paste(im.crop(crop).resize((600,600),Image.Resampling.LANCZOS),(n*600,50))
    fd.text((n*836+22,12),label,font=font,fill='#F0C697')
    full.paste(im.resize((836,470),Image.Resampling.LANCZOS),(n*836,50))
board.save(OUT/'side-by-side.png')
full.save(OUT/'full-scene-comparison.png')
(OUT/'comparison.json').write_text(json.dumps({
    'kind':'single-pose generated style comparison, not animation',
    'source_images':paths,'source_size':[1672,941],
    'closeup_crop_shared':list(crop),'closeup_display_size':[600,600],
    'painting_modified_by_compositor':False,
    'style_a':'restrained colored contours and broad cel shadows',
    'style_b':'painted forms, brush texture and dimensional sunset lighting',
    'limit':'Generated scene edits have small pose/background differences; comparison is not pixel-registered animation evidence.'
},indent=2)+'\n')
print('Saved side-by-side.png and full-scene-comparison.png')

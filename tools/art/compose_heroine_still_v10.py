"""Genuine alpha composition of a separately generated heroine and existing scenery."""
from pathlib import Path
import hashlib
import json
import numpy as np
from PIL import Image
from render_v8_parallax import prepare_strip, draw_strip

ROOT = Path(__file__).resolve().parents[2]
ENV = ROOT/'assets/art/v9/environment'
HERO = ROOT/'assets/art/v10/heroine.png'
OUT = ROOT/'output/layered-heroine'
OUT.mkdir(parents=True, exist_ok=True)
layout = json.loads((ENV/'layout.json').read_text())
baseline = 620
background = Image.new('RGBA', (1280,720), layout['background_fill'])
for name in ['far','middle','ground']:
    size = tuple(layout['display_sizes'][name])
    if name == 'far':
        y = 0
    elif name == 'middle':
        y = baseline-size[1]
    else:
        y = baseline-layout['ground_visible_top_px']*size[1]/Image.open(ENV/'ground.png').height
    draw_strip(background, prepare_strip(ENV/f'{name}.png', size), 0, y)

source = Image.open(HERO)
assert source.mode == 'RGBA', 'A genuine transparent heroine asset is required'
alpha = np.asarray(source)[:,:,3]
assert alpha.min() == 0 and alpha.max() == 255
# Uniform scale only: retain generated paint/alpha, no new silhouette or body-part edits.
ys,xs = np.nonzero(alpha>=128)
solid_bounds = (int(xs.min()),int(ys.min()),int(xs.max()+1),int(ys.max()+1))
# Ignore near-invisible generated alpha dust when measuring scale/contact; keep edge guard.
bounds = (max(0,solid_bounds[0]-2),max(0,solid_bounds[1]-2),
          min(source.width,solid_bounds[2]+2),min(source.height,solid_bounds[3]+2))
cropped = source.crop(bounds)
target_height = 180
factor = target_height/(solid_bounds[3]-solid_bounds[1])
size = (round(cropped.width*factor), round(cropped.height*factor))
hero = cropped.resize(size, Image.Resampling.LANCZOS)
position = (round(430-size[0]/2), round(baseline-(solid_bounds[3]-bounds[1])*factor))
overlay = Image.new('RGBA', background.size)
overlay.alpha_composite(hero, position)
final = Image.alpha_composite(background, overlay)
background.save(OUT/'background-only.png')
overlay.save(OUT/'heroine-overlay.png')
final.convert('RGB').save(OUT/'heroine-composed.png')

mask = np.asarray(overlay)[:,:,3]>0
outside_identical = bool(np.array_equal(np.asarray(final)[~mask], np.asarray(background)[~mask]))
assert outside_identical, 'Only the heroine overlay may change the assembled background'
files = [HERO]+[ENV/f'{name}.png' for name in ['far','middle','ground']]
report = {
    'method':'Pillow alpha composition of separate PNG assets; no scene image generation',
    'canvas':[1280,720], 'draw_order':['far','middle','ground','heroine'],
    'sources':[{ 'path':p.relative_to(ROOT).as_posix(), 'sha256':hashlib.sha256(p.read_bytes()).hexdigest()} for p in files],
    'hero_source_dimensions':list(source.size), 'hero_source_crop_bounds':list(bounds),
    'hero_solid_alpha_bounds':list(solid_bounds),
    'hero_uniform_scale':factor, 'hero_display_size':list(size), 'hero_top_left':list(position),
    'baseline':baseline, 'outside_hero_pixels_unchanged':outside_identical,
    'source_hero_file_unchanged':True, 'hero_repainted_by_compositor':False,
    'animation':False, 'audio':False
}
(OUT/'composition.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps(report))

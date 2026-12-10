"""Prepare the accepted fixed-palette cleanup and a three-image timing study.

No invented poses, body-part rig, optical flow or interpolated drawings.
The user's agreed palette-cleanup step removes generated fill variation.
"""
from pathlib import Path
import json
import cv2
import numpy as np
from PIL import Image
import imageio.v2 as imageio
import hashlib
import argparse
from clean_sprite_alpha import clean_cutout

parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument('--cutouts-only',action='store_true',help='Prepare cleaned cutouts/metadata for review without rewriting videos')
args=parser.parse_args()

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'assets/art/v8'
PREVIEW = ROOT / 'build/three-pose-v8'
PREVIEW.mkdir(parents=True, exist_ok=True)
(OUT / 'frames').mkdir(exist_ok=True)
(OUT / 'rgba').mkdir(exist_ok=True)
source = Image.open(OUT / 'source/run_three_cleanup_generated.png').convert('RGB')
rgb = np.asarray(source)
# A single dark ink/hair color avoids introducing banding between near-identical darks.
hexes = ['211A25', '97502F', '204CDD', 'ED3D30', 'FFC438', 'FFF0D4', 'FFFFFF']
palette = np.array([[int(h[n:n+2], 16) for n in (0, 2, 4)] for h in hexes], dtype=np.uint8)
lab = cv2.cvtColor(rgb.astype(np.float32)/255, cv2.COLOR_RGB2LAB)
pal_lab = cv2.cvtColor(palette.reshape(1, -1, 3).astype(np.float32)/255, cv2.COLOR_RGB2LAB)[0]
dist = ((lab[:, :, None, :] - pal_lab[None, None, :, :])**2).sum(axis=3)
indices = dist.argmin(axis=2)
flat = Image.fromarray(palette[indices])
flat.save(OUT / 'three_pose_flat.png')
# Register whole drawings by the same waist-knot landmark, not changing silhouette bounds.
# Preserve all vertical bob/ground registration; no scaling or body-part deformation.
boundaries = [round(n*source.width/3) for n in range(4)]
cell = max(source.height, max(b-a for a, b in zip(boundaries, boundaries[1:])))
waist_x = [429, 1090, 1827]
target_waist_x = 400
x_translations = [target_waist_x-(waist_x[i]-boundaries[i]) for i in range(3)]
frames = []
alpha_frames = []
source_hashes = []
alpha_checks = []
for i in range(3):
    frame = Image.new('RGB', (cell, cell), 'white')
    frame.paste(flat.crop((boundaries[i], 0, boundaries[i+1], source.height)), (x_translations[i], 0))
    frame_path=OUT / f'frames/frame_{i+1:02d}.png'
    if frame_path.exists():
        assert np.array_equal(np.asarray(frame),np.asarray(Image.open(frame_path))), 'Accepted source drawing unexpectedly changed'
    else:
        frame.save(frame_path)
    source_hashes.append(hashlib.sha256(frame_path.read_bytes()).hexdigest())
    frames.append(frame)
    transparent,cleanup_report=clean_cutout(frame,i)
    transparent.save(OUT/f'rgba/frame_{i+1:02d}.png')
    alpha_frames.append(transparent)
    alpha_checks.append(cleanup_report)

# Continuous 12fps three-pose repetition. The incomplete gait has a visible reset.
# 60Hz container holds each authored drawing for5output frames, exactly1/12second.
display=[]
for frame in alpha_frames:
    canvas=Image.new('RGBA',(512,512),'#4A242B')
    canvas.alpha_composite(frame.resize((512,512),Image.Resampling.LANCZOS))
    display.append(canvas.convert('RGB'))
if not args.cutouts_only:
 with imageio.get_writer(str(PREVIEW/'three-pose-12fps.mp4'), fps=60, codec='libx264',
                       quality=9, macro_block_size=None, ffmpeg_log_level='error',
                       output_params=['-pix_fmt', 'yuv420p', '-movflags', '+faststart']) as video:
    for repeat in range(32):
        for drawing in display:
            for tick in range(5):
                video.append_data(np.asarray(drawing))

# GIF's centisecond resolution alternates80/90/80ms; MP4 provides exact12Hz.
shared = display[0].quantize(colors=255)
gif_frames = [f.quantize(palette=shared, dither=Image.Dither.NONE) for f in display]
if not args.cutouts_only:
 gif_frames[0].save(PREVIEW/'three-pose-12fps.gif', save_all=True,
                   append_images=gif_frames[1:], duration=[80,90,80], loop=0, optimize=False)
contract = {
    'kind':'three consecutive run drawings; incomplete motion segment, not seamless cycle',
    'frame_paths':[f'frames/frame_{i+1:02d}.png' for i in range(3)],
    'source_size':list(source.size), 'cell_size':[cell, cell], 'crop_boundaries_x':boundaries,
    'drawing_fps':12, 'segment_ms':250, 'preview_output_fps':60,
    'preview_reset_break_ms':0, 'preview_duration_seconds':8,
    'rgba_frame_paths':[f'rgba/frame_{i+1:02d}.png' for i in range(3)],
    'feet_pivot':[400,708], 'display_scale':240/693,
    'alpha_extraction':'border-connected white removed; known eye white preserved; motif white converted to ivory; other white artifacts cleaned; tiny ivory boundary fragments removed; transparent RGB extruded from nearest paint',
    'alpha_revision':'edge_cleanup_v3; alpha differs from previous border-only extraction at removed white and ivory fringe pixels',
    'alpha_checks':alpha_checks, 'source_frame_sha256':source_hashes,
    'palette':['#'+h for h in hexes], 'palette_cleanup':'nearest Lab class, one shared seven-color palette',
    'source_preserved':True, 'registration':'whole-drawing horizontal waist alignment only',
    'source_waist_landmark_x':waist_x, 'target_waist_x':target_waist_x,
    'whole_frame_x_translations':x_translations, 'vertical_offsets':[0,0,0],
    'rig':False, 'frame_interpolation':False, 'audio':False,
    'status':'continuous_three_pose_parallax_study_pending_review'
}
(OUT/'animations.json').write_text(json.dumps(contract, indent=2)+'\n')
print(json.dumps({'frames':3,'unique_source_flat_colors':len(np.unique(palette[indices].reshape(-1,3),axis=0)),
                  'cell_size':cell,'previews_rendered':not args.cutouts_only,'movie_frames':480 if not args.cutouts_only else None,'movie_seconds':8 if not args.cutouts_only else None,'blank_reset_frames':0}))

"""Silent V7 comparison and parallax animation mockups, not engine footage."""
from pathlib import Path
import argparse
import json
import numpy as np
from PIL import Image, ImageDraw, ImageFont
import imageio.v2 as imageio
from render_drawn_preview import ROOT, image, strip, layer


def frames(folder):
    spec = json.loads((ROOT / folder / 'animations.json').read_text())
    atlas = Image.open(ROOT / spec['texture'].removeprefix('res://')).convert('RGBA')
    w, h = spec['frame_size']
    c = spec['columns']
    return [atlas.crop((i % c*w, i//c*h, (i % c+1)*w, (i//c+1)*h))
            for i in spec['frames']], spec


def writer(path):
    return imageio.get_writer(str(path), fps=60, codec='libx264', quality=8,
                             macro_block_size=None, ffmpeg_log_level='error',
                             output_params=['-pix_fmt', 'yuv420p', '-movflags', '+faststart'])


def main():
    p = argparse.ArgumentParser()
    p.add_argument('--smooth', help='Optional 48-frame interpolation directory')
    p.add_argument('--out', default='build/white-run-preview')
    p.add_argument('--comparison-only', action='store_true')
    args = p.parse_args()
    out = ROOT / args.out
    out.mkdir(parents=True, exist_ok=True)
    clean, _ = frames(Path('assets/art/v7/clean'))
    smooth, spec = frames(Path(args.smooth)) if args.smooth else ([], {})
    assert not smooth or len(smooth) == 48
    font = ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf', 23)
    if smooth:
        panels = []
        for n in range(48):
            panel = Image.new('RGBA', (960, 480), '#172b38')
            draw = ImageDraw.Draw(panel)
            draw.text((40, 20), 'Clean drawings · 10 fps', font=font, fill='#cee0e5')
            draw.text((520, 20), 'Interpolation test · 60 fps', font=font, fill='#cee0e5')
            draw.line((0, 420, 960, 420), fill='#7b9396')
            draw.line((480, 0, 480, 480), fill='#344d5a')
            for i, sprite in enumerate((clean[n//6], smooth[n])):
                panel.alpha_composite(sprite.resize((384, 384), Image.Resampling.LANCZOS),
                                      (i*480+48, 100))
            panels.append(np.asarray(panel.convert('RGB')))
        with writer(out / 'interpolation-comparison.mp4') as video:
            for n in range(480):
                video.append_data(panels[n % 48])
        Image.fromarray(panels[0]).save(out / 'comparison.jpg', quality=94)
    if args.comparison_only:
        return
    far = strip(image('assets/art/v2/backgrounds/coast.png', (1536, 864)), 1536, True)
    mid = strip(image('assets/art/v2/backgrounds/coast_midground.png', (1536, 768)), 1536, True)
    palm = strip(image('assets/art/v2/props/palm.png', (200, 300)), 1800)
    ground = strip(image('assets/art/v2/props/platform_coast.png', (256, 128)), 256)
    fern = strip(image('assets/art/v2/props/fern.png', (220, 165)), 850)
    name = 'interpolated-parallax.mp4' if smooth else 'clean-parallax.mp4'
    with writer(out / name) as video:
        for n in range(480):
            distance = n * 250 / 60
            canvas = Image.new('RGBA', (1280, 720), '#102636')
            layer(canvas, far, distance*.08, -72)
            layer(canvas, mid, distance*.24, -148)
            layer(canvas, palm, distance*.52, 320)
            layer(canvas, ground, distance, 620)
            canvas.alpha_composite(smooth[n % 48] if smooth else clean[(n % 48)//6], (302, 412))
            layer(canvas, fern, distance*1.15, 650)
            rgb = canvas.convert('RGB')
            video.append_data(np.asarray(rgb))
            if n == 160:
                rgb.save(out / 'preview.jpg', quality=94)
            if n % 120 == 0:
                print(f'Rendered {n}/480', flush=True)
    (out / 'preview.json').write_text(json.dumps({
        'kind': 'external animation mockup, not gameplay capture',
        'output_fps': 60, 'duration_seconds': 8, 'cycle_ms': 800,
        'source_key_drawings': 8, 'source_key_spacing_ms': 100,
        'interpolation': bool(smooth), 'interpolation_contract': args.smooth,
        'interpolation_status': spec.get('status'),
        'frame_index': 'n % 48; clean index=(n % 48)//6',
        'audio': False, 'rig': False, 'speed_px_per_second': 250
    }, indent=2)+'\n')
    print(f'Saved {out}', flush=True)


if __name__ == '__main__':
    main()

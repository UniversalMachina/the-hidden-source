"""Present hand-drawn-style full-body frames with no rig, warping or tweening.

The only character processing here is one common display scale and fixed-pivot
placement. This silent external animation mockup is not Godot gameplay footage.
"""
from pathlib import Path
import math
import json
import argparse
import numpy as np
from PIL import Image, ImageOps, ImageDraw, ImageFont
import imageio.v2 as imageio

ROOT=Path(__file__).resolve().parents[2]
ART=ROOT/'assets/art/v5'
OUT=ROOT/'build/drawn-run-preview'
W,H=1280,720
L=Image.Resampling.LANCZOS


def image(path,size):
    return Image.open(ROOT/path).convert('RGBA').resize(size,L)


def strip(texture,spacing,mirror=False):
    # Repeat complete adjacent cells before sampling. Fractional scrolling does
    # not introduce integer-position stepping or separate alpha seams.
    period=spacing*(2 if mirror else 1)
    result=Image.new('RGBA',(period*(math.ceil(W/period)+2),texture.height))
    for i in range(math.ceil(result.width/spacing)):
        tile=ImageOps.mirror(texture) if mirror and i%2 else texture
        result.alpha_composite(tile,(i*spacing,0))
    return result,period


def layer(canvas,prepared,scroll,y):
    texture,period=prepared
    offset=scroll%period
    sampled=texture.transform((W,H),Image.Transform.AFFINE,
                              (1,0,offset,0,1,-y),Image.Resampling.BICUBIC)
    canvas.alpha_composite(sampled)


def load_frames():
    metadata=json.loads((ART/'animations.json').read_text())
    atlas=Image.open(ROOT/metadata['texture'].removeprefix('res://')).convert('RGBA')
    width,height=metadata['frame_size']
    cols=metadata['columns']
    frames=[]
    for i in metadata['frames']:
        x,y=i%cols*width,i//cols*height
        frames.append(atlas.crop((x,y,x+width,y+height)))
    return frames,metadata


def main():
    global ART, OUT
    parser=argparse.ArgumentParser()
    parser.add_argument('--fps',type=float,default=None)
    parser.add_argument('--art',default='assets/art/v5')
    parser.add_argument('--out',default='build/drawn-run-preview')
    parser.add_argument('--reference',default=None)
    options=parser.parse_args()
    ART=ROOT/options.art
    OUT=ROOT/options.out
    OUT.mkdir(parents=True,exist_ok=True)
    frames,meta=load_frames()
    options.fps=options.fps or float(meta.get('fps',16.5))
    scale=float(meta.get('display_scale',1))
    frames=[f.resize((round(f.width*scale),round(f.height*scale)),L) for f in frames]
    pivot=[v*scale for v in meta['feet_pivot']]
    far=strip(image('assets/art/v2/backgrounds/coast.png',(1536,864)),1536,True)
    mid=strip(image('assets/art/v2/backgrounds/coast_midground.png',(1536,768)),1536,True)
    palm=strip(image('assets/art/v2/props/palm.png',(200,300)),1800)
    ground=strip(image('assets/art/v2/props/platform_coast.png',(256,128)),256)
    fern=strip(image('assets/art/v2/props/fern.png',(220,165)),850)
    # Ground speed is metadata-driven so reviewers can compare the drawn plant.
    speed=float(meta.get('stride_px_per_cycle',210))*options.fps/len(frames)*scale
    writer=imageio.get_writer(str(OUT/'hand-drawn-run.mp4'),fps=60,codec='libx264',
                             quality=8,macro_block_size=None,ffmpeg_log_level='error',
                             output_params=['-pix_fmt','yuv420p','-movflags','+faststart'])
    for n in range(480):
        t=n/60; distance=t*speed
        canvas=Image.new('RGBA',(W,H),'#102636')
        layer(canvas,far,distance*.08,-72)
        layer(canvas,mid,distance*.24,-148)
        layer(canvas,palm,distance*.52,320)
        layer(canvas,ground,distance,620)
        hero=frames[math.floor(t*options.fps)%len(frames)]
        # Platform art begins five pixels below its texture rectangle origin.
        canvas.alpha_composite(hero,(round(430-pivot[0]),round(625-pivot[1])))
        layer(canvas,fern,distance*1.15,650)
        rgb=canvas.convert('RGB')
        writer.append_data(np.asarray(rgb))
        if n==160:rgb.save(OUT/'preview.jpg',quality=94)
    writer.close()
    # Review GIF is a flipbook of the actual authored drawings, with shared
    # palette and frame duration. The MP4 is preferred for precise timing.
    close=[]
    for frame in frames:
        backdrop=Image.new('RGBA',frame.size,'#172b38')
        backdrop.alpha_composite(frame)
        close.append(backdrop.resize((384,384),L).convert('RGB'))
    palette=close[0].quantize(colors=255)
    gifs=[f.quantize(palette=palette,dither=Image.Dither.NONE) for f in close]
    gifs[0].save(OUT/'hand-drawn-closeup.gif',save_all=True,append_images=gifs[1:],
                 duration=round(100/options.fps)*10,loop=0,optimize=False)
    (OUT/'preview.json').write_text(json.dumps({
        'kind':'external animation mockup, not gameplay capture',
        'drawing_fps':options.fps,'output_fps':60,'duration_seconds':8,
        'drawings':len(frames),'speed_px_per_second':speed,
        'rigging':False,'body_part_rotation':False,'frame_warping':False,
        'crossfade':False,'audio':False},indent=2)+'\n')
    if options.reference:
        reference=Image.open(ROOT/options.reference).convert('RGBA')
        cell_w,cell_h=meta['frame_size']
        cols=meta['columns']
        reference_frames=[reference.crop((i%cols*cell_w,i//cols*cell_h,
                          i%cols*cell_w+cell_w,i//cols*cell_h+cell_h))
                          for i in meta['frames']]
        font=ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf',23)
        panels=[]
        for original,replacement in zip(reference_frames,frames):
            panel=Image.new('RGBA',(960,480),'#172b38')
            draw=ImageDraw.Draw(panel)
            draw.text((40,20),'Original motion reference',font=font,fill='#cee0e5')
            draw.text((520,20),'Our character replacement',font=font,fill='#cee0e5')
            draw.line((0,420,960,420),fill='#7b9396',width=1)
            draw.line((480,0,480,480),fill='#344d5a',width=1)
            for index,sprite in enumerate([original,replacement]):
                sprite=sprite.resize((384,384),L)
                panel.alpha_composite(sprite,(index*480+48,round(420-pivot[1]*1.5)))
            panels.append(panel.convert('RGB'))
        comparison=imageio.get_writer(str(OUT/'reference-comparison.mp4'),fps=60,
                      codec='libx264',quality=8,macro_block_size=None,
                      ffmpeg_log_level='error',output_params=['-pix_fmt','yuv420p','-movflags','+faststart'])
        for n in range(480):
            comparison.append_data(np.asarray(panels[math.floor(n/60*options.fps)%len(panels)]))
        comparison.close()
        panels[0].save(OUT/'comparison.jpg',quality=94)
    print('Saved silent drawn flipbook and parallax MP4.')


if __name__=='__main__':main()

"""Silent external V8 animation mockup, not a Godot gameplay capture.
Only existing whole-body drawings are replayed; there is no pose interpolation.
"""
from pathlib import Path
import argparse, json, math
import numpy as np
from PIL import Image, ImageOps
import imageio.v2 as imageio

ROOT=Path(__file__).resolve().parents[2]
ART=ROOT/'assets/art/v8'
OUT=ROOT/'build/v8-parallax'
W,H=1280,720
BASELINE=620
HERO_X=430
SPEED=250
RATES={'far':.06,'middle':.25,'ground':1.0}
SIZES={'far':(1280,720),'middle':(1536,768),'ground':(768,256)}

def prepare_strip(path,size):
    tile=Image.open(path).convert('RGBA').resize(size,Image.Resampling.LANCZOS)
    period=size[0]*2
    strip=Image.new('RGBA',(period*(math.ceil(W/period)+2),size[1]))
    for n in range(strip.width//size[0]):
        strip.alpha_composite(ImageOps.mirror(tile) if n%2 else tile,(n*size[0],0))
    return strip,period

def draw_strip(canvas,prepared,scroll,y):
    strip,period=prepared
    sample=strip.transform((W,H),Image.Transform.AFFINE,(1,0,scroll%period,0,1,-y),Image.Resampling.BICUBIC)
    canvas.alpha_composite(sample)

def load_scene():
    meta=json.loads((ART/'animations.json').read_text())
    scale=meta['display_scale']
    size=tuple(round(v*scale) for v in meta['cell_size'])
    frames=[Image.open(ART/path).convert('RGBA').resize(size,Image.Resampling.LANCZOS) for path in meta['rgba_frame_paths']]
    # Texture contact offset can be authored independently of the heroine registration.
    env_path=ART/'environment/layout.json'
    env=json.loads(env_path.read_text()) if env_path.exists() else {}
    for name,size in env.get('display_sizes',{}).items():
        SIZES[name]=tuple(size)
    layers={name:prepare_strip(ART/'environment'/f'{name}.png',size) for name,size in SIZES.items()}
    meta['background_fill']=env.get('background_fill','#B54B32')
    ground_top=float(env.get('ground_visible_top_px',264))*SIZES['ground'][1]/Image.open(ART/'environment/ground.png').height
    return meta,frames,layers,ground_top

def render_frame(n,meta,frames,layers,ground_top):
    t=n/60;distance=t*SPEED
    canvas=Image.new('RGBA',(W,H),meta['background_fill'])
    draw_strip(canvas,layers['far'],distance*RATES['far'],0)
    draw_strip(canvas,layers['middle'],distance*RATES['middle'],BASELINE-SIZES['middle'][1])
    draw_strip(canvas,layers['ground'],distance,BASELINE-ground_top)
    scale=meta['display_scale'];px,py=meta['feet_pivot']
    canvas.alpha_composite(frames[(n//5)%3],(round(HERO_X-px*scale),round(BASELINE-py*scale)))
    return canvas.convert('RGB')

def main():
    global ART,OUT
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--art',default='assets/art/v8')
    parser.add_argument('--out',default='build/v8-parallax')
    parser.add_argument('--preview-only',action='store_true',help='Render three still poses for review before encoding any video')
    args=parser.parse_args();ART=ROOT/args.art;OUT=ROOT/args.out
    OUT.mkdir(parents=True,exist_ok=True)
    meta,frames,layers,ground_top=load_scene()
    for n in [0,5,10]:
        still=render_frame(n,meta,frames,layers,ground_top)
        still.save(OUT/f'pose_{n//5}.jpg',quality=95)
        if n==0:still.save(OUT/'preview.jpg',quality=95)
    if args.preview_only:
        (OUT/'static_preview.json').write_text(json.dumps({'kind':'static external mockup for visual review','art':args.art,'video_rendered':False,'drawing_fps':12,'parallax_rates':RATES,'layer_display_sizes':SIZES,'ground_texture_display_top':BASELINE-ground_top},indent=2)+'\n')
        print('Static review frames saved; full video not rendered.')
        return
    gif=[];counts=[0,0,0]
    with imageio.get_writer(str(OUT/'heroine-parallax.mp4'),fps=60,codec='libx264',quality=8,macro_block_size=None,ffmpeg_log_level='error',output_params=['-pix_fmt','yuv420p','-movflags','+faststart']) as writer:
        for n in range(480):
            image=render_frame(n,meta,frames,layers,ground_top)
            writer.append_data(np.asarray(image));counts[(n//5)%3]+=1
            if n in [0,5,10]: image.save(OUT/f'pose_{n//5}.jpg',quality=95)
            if n==0: image.save(OUT/'preview.jpg',quality=95)
            if n%5==0: gif.append(image.resize((640,360),Image.Resampling.LANCZOS))
    palette=gif[0].quantize(colors=255)
    gif=[im.quantize(palette=palette,dither=Image.Dither.NONE) for im in gif]
    gif[0].save(OUT/'heroine-parallax.gif',save_all=True,append_images=gif[1:],duration=[80,90,80]*32,loop=0,optimize=False)
    report={'kind':'external animation mockup, not gameplay capture','duration_seconds':8,'output_fps':60,'frame_count':480,'drawing_fps':12,'drawings':3,'source_pose_exposures':counts,'blank_reset_frames':0,'audio':False,'interpolation':False,'rig':False,'source_drawings_unchanged':True,'hero_baseline':BASELINE,'hero_screen_x':HERO_X,'hero_display_scale':meta['display_scale'],'ground_texture_display_top':BASELINE-ground_top,'speed_px_s':SPEED,'parallax_rates':RATES,'layer_display_sizes':SIZES,'draw_order':['far','middle','ground','hero'],'limit':'Existing three poses form an incomplete gait; visible loop reset remains.'}
    report['art']=args.art
    report['source_pose_layout_unchanged']=True
    report['cutout_alpha_revision']=meta.get('alpha_revision')
    report['palette_remap']=meta.get('palette_remap')
    report['source_drawings_unchanged']=not bool(meta.get('palette_remap'))
    (OUT/'preview.json').write_text(json.dumps(report,indent=2)+'\n')
    print(json.dumps(report))

if __name__=='__main__': main()

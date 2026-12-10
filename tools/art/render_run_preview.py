"""Silent external animation mockup using the prototype's actual atlas/layers.

This is intentionally not represented as recorded Godot gameplay.
"""
from pathlib import Path
import json
import math
import numpy as np
from PIL import Image, ImageDraw, ImageOps
import imageio.v2 as imageio
from build_run_rig import render as render_rig

ROOT=Path(__file__).resolve().parents[2]
ART=ROOT/'assets/art/v4'
OUT=ROOT/'build/run-prototype'
W,H=1280,720
L=Image.Resampling.LANCZOS


def load(path,size):
    return Image.open(ROOT/path).convert('RGBA').resize(size,L)


def setup():
    return {
        'far':load('assets/art/v2/backgrounds/coast.png',(1536,864)),
        'mid':load('assets/art/v2/backgrounds/coast_midground.png',(1536,768)),
        'palm':load('assets/art/v2/props/palm.png',(200,300)),
        'fern':load('assets/art/v2/props/fern.png',(220,165)),
        'ground':load('assets/art/v2/props/platform_coast.png',(256,128))}


def tile(canvas,im,x,y,spacing=None,mirror=False):
    spacing=spacing or im.width
    first=math.floor((-x-im.width)/spacing)
    last=math.ceil((W-x)/spacing)
    for i in range(first,last+1):
        layer=ImageOps.mirror(im) if mirror and i%2 else im
        canvas.alpha_composite(layer,(round(x+i*spacing),round(y)))


def background(assets,x):
    im=Image.new('RGBA',(W,H),'#102636')
    tile(im,assets['far'],-x*.08,-72,mirror=True)
    tile(im,assets['mid'],-x*.24,-148,mirror=True)
    tile(im,assets['palm'],-x*.52+100,320,1800)
    tile(im,assets['ground'],-x,620)
    return im


def approach(x,target,amount):
    return min(target,x+amount) if x<target else max(target,x-amount)


def trace():
    x=0.; v=0.; phase=0.; facing=1
    states=[]
    for n in range(720):
        t=n/60
        axis=1 if .6<=t<6.4 else -1 if 7.1<=t<10.8 else 0
        v=approach(v,axis*300,(900 if axis else 1200)/60)
        dx=v/60; x+=dx
        phase=(phase+abs(dx)/240)%1
        if abs(v)>1:facing=1 if v>0 else -1
        states.append({'t':t,'x':x,'v':v,'phase':phase,'facing':facing})
    return states


def main():
    OUT.mkdir(parents=True,exist_ok=True)
    assets=setup()
    sheet=Image.open(ART/'run_sheet.png').convert('RGBA')
    frames=[sheet.crop((i%10*256,i//10*256,i%10*256+256,i//10*256+256)) for i in range(60)]
    idle=Image.open(ART/'idle.png').convert('RGBA')
    states=trace()
    writer=imageio.get_writer(str(OUT/'run-parallax.mp4'),fps=60,codec='libx264',
                             quality=8,macro_block_size=None,ffmpeg_log_level='error',
                             output_params=['-pix_fmt','yuv420p','-movflags','+faststart'])
    thumbs=[]
    for n,state in enumerate(states):
        im=background(assets,state['x'])
        draw=ImageDraw.Draw(im)
        draw.ellipse((397,614,464,624),fill=(4,20,25,90))
        amount=min(1.,abs(state['v'])/180.)
        strength=amount*amount*(3-2*amount)
        hero=render_rig(state['phase'],strength)[0]
        if state['facing']<0:hero=ImageOps.mirror(hero)
        im.alpha_composite(hero,(302,396))
        tile(im,assets['fern'],-state['x']*1.15,650,850)
        rgb=im.convert('RGB')
        writer.append_data(np.asarray(rgb))
        if n in [160,360,500]:rgb.save(OUT/f'preview-{n}.jpg',quality=94)
        if 120<=n<240 and n%3==0:thumbs.append(rgb.resize((768,432),L))
    writer.close()
    # Stable shared GIF palette prevents encoder-induced frame palette flicker.
    palette=thumbs[0].quantize(colors=255)
    gifs=[f.quantize(palette=palette,dither=Image.Dither.NONE) for f in thumbs]
    gifs[0].save(OUT/'run-parallax.gif',save_all=True,append_images=gifs[1:],
                 duration=50,loop=0,optimize=False)
    close=[]
    for n in range(20):
        f=Image.new('RGBA',(384,384),'#172b38')
        sprite=sheet.crop(((n*3)%10*256,(n*3)//10*256,(n*3)%10*256+256,(n*3)//10*256+256))
        f.alpha_composite(sprite.resize((384,384),L))
        close.append(f.convert('RGB'))
    pal=close[0].quantize(colors=255)
    close=[f.quantize(palette=pal,dither=Image.Dither.NONE) for f in close]
    close[0].save(OUT/'run-closeup.gif',save_all=True,append_images=close[1:],duration=40,loop=0,optimize=False)
    (OUT/'motion_trace.json').write_text(json.dumps(states,indent=2)+'\n')
    print('Saved 12-second silent 60fps MP4, shared-palette GIFs and screenshots.')


if __name__=='__main__':main()

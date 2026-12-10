from pathlib import Path
from PIL import Image,ImageDraw
import json
ROOT=Path(__file__).resolve().parents[4]
BASE=ROOT/'assets/art/v7';OUT=BASE/'bridges';OUT.mkdir(exist_ok=True)
pairs=[(2,3,15,250),(3,4,21,350),(6,7,39,650),(7,0,45,750)]
targets=Image.new('RGB',(1024,1024),'white')
guides=Image.new('RGB',(1536,1536),'white');d=ImageDraw.Draw(guides)
def onwhite(path):
    im=Image.open(path).convert('RGBA');bg=Image.new('RGBA',im.size,'white');bg.alpha_composite(im);return bg.convert('RGB')
for n,(before,after,failed,time) in enumerate(pairs):
    x,y=n%2,n//2
    frame=onwhite(BASE/f'interpolated/v7_rife425/frame_{failed:02}.png')
    targets.paste(frame.resize((512,512),Image.Resampling.LANCZOS),(x*512,y*512))
    for side,index in enumerate([before,after]):
        key=onwhite(BASE/f'clean/frame_{index:02}.png').resize((384,384),Image.Resampling.LANCZOS)
        guides.paste(key,(x*768+side*384,y*768+160))
        d.text((x*768+side*384+20,y*768+130),f'Key {index} - '+('BEFORE' if side==0 else 'AFTER'),fill='#17232d',font_size=24)
    d.text((x*768+20,y*768+40),f'Panel {n}: draw midpoint at {time} ms',fill='#17232d',font_size=26)
    d.text((x*768+20,y*768+590),f'Keep pose between key {before} and key {after}; exactly two arms, two legs.',fill='#17232d',font_size=19)
targets.save(BASE/'source/bridge_edit_targets.png')
guides.save(BASE/'source/bridge_key_guides.png')
(OUT/'input_map.json').write_text(json.dumps([{'panel':n,'before':b,'after':a,'failed_frame':f,'time_ms':t} for n,(b,a,f,t) in enumerate(pairs)],indent=2))
print('Saved bridge_edit_targets.png and bridge_key_guides.png')

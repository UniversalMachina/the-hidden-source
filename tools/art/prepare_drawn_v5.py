"""Whole-drawing crop/common-scale assembly. No rig, warping or limb transforms."""
from pathlib import Path
import json
from PIL import Image, ImageDraw

ROOT=Path(__file__).resolve().parents[2]
OUT=ROOT/'assets/art/v5'
source=Image.open(OUT/'source/run_source.png').convert('RGBA')
assert source.size==(1448,1086)
cell=362; scale=.55; scaled_cell=round(cell*scale); offset=(13,31)
order=[0,1,3,4,5,6,7,8,9,10,11]
phases=['R_contact','R_compression','omitted_arm_pop','R_passing','rise_L','flight_L','L_contact','L_compression','L_push','L_passing','rise_R','flight_R']
atlas=Image.new('RGBA',(1024,768));frames=[];records=[]
contact=Image.new('RGB',(1024,3*284),'#263c48');draw=ImageDraw.Draw(contact)
for n in range(12):
    x,y=n%4,n//4;rect=(x*cell,y*cell,(x+1)*cell,(y+1)*cell)
    raw=source.crop(rect)
    sb=raw.getchannel('A').point(lambda a:255 if a>32 else 0).getbbox()
    if not sb:raise ValueError(n)
    frame=Image.new('RGBA',(256,256))
    frame.alpha_composite(raw.resize((scaled_cell,scaled_cell),Image.Resampling.LANCZOS),offset)
    b=frame.getchannel('A').point(lambda a:255 if a>32 else 0).getbbox()
    if not b or b[0]<=0 or b[1]<=0 or b[2]>=256 or b[3]>=256:raise ValueError(f'Clip {n}')
    frame.save(OUT/'run'/f'frame_{n:02}.png');frames.append(frame)
    atlas.alpha_composite(frame,(x*256,y*256))
    contact.paste(frame,(x*256,y*284),frame)
    draw.line((x*256,y*284+224,(x+1)*256,y*284+224),fill='#536673')
    draw.text((x*256+8,y*284+263),f'{n}: {phases[n]}',fill='#f4e9cd' if n!=2 else '#ef9292')
    records.append({'index':n,'source_rect':rect,'source_alpha_bbox':sb,
                    'source_edge_warning':sb[0]<=0 or sb[1]<=0 or sb[2]>=cell or sb[3]>=cell,
                    'scale':scale,'actual_resample_scale':scaled_cell/cell,'translation':offset,
                    'alpha_bbox':b,'foot_clearance':224-b[3],'active':n in order})
atlas.save(OUT/'run_sheet.png');contact.save(OUT/'run/contact_sheet.jpg',quality=95)
for name,sequence,size,duration in [('loop_11.gif',order,256,61),('loop_11_enlarged.gif',order,512,61),('source_12_review.gif',list(range(12)),256,56)]:
    imgs=[Image.alpha_composite(Image.new('RGBA',(256,256),'#263c48'),frames[i]).convert('RGB').resize((size,size),Image.Resampling.LANCZOS) for i in sequence]
    imgs[0].save(OUT/'run'/name,save_all=True,append_images=imgs[1:],duration=duration,loop=0,disposal=2)
meta={'texture':'res://assets/art/v5/run_sheet.png','columns':4,'rows':3,'frame_size':[256,256],
      'feet_pivot':[128,224],'frames':order,'display_scale':1.0,'stride_px_per_cycle':210,
      'fps':16.5,'loop':True,'status':'whole_body_drawing_cycle_timed_review_pending',
      'omitted_source_frames':{'2':'Premature near-arm-forward pose produces extra pump; targeted edit rejected for color/tunic drift'}}
(OUT/'animations.json').write_text(json.dumps(meta,indent=2))
(OUT/'run/normalization.json').write_text(json.dumps({'source_size':list(source.size),'source_cell':[362,362],
  'method':'Fixed source grid, one uniform scale and one translation for every whole drawing. No bbox centering, bottom pinning, rigging, warping or recoloring.',
  'reference_root_source':[209,350],'target_root':[128,224],'requested_scale':scale,'translation':offset,'frames':records},indent=2))
print(json.dumps({'atlas':[1024,768],'active_frames':order,'frame_count':len(order),
                 'edge_warnings':[r['index'] for r in records if r['source_edge_warning']],
                 'foot_clearance':[r['foot_clearance'] for r in records]}))

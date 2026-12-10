"""Compare full-frame redraw against CC0 motion guide; no pose manipulation."""
from pathlib import Path
import json
from PIL import Image,ImageDraw
import numpy as np

ROOT=Path(__file__).resolve().parents[2]
OUT=ROOT/'assets/art/v6'
reference=Image.open(ROOT/'assets/references/rgsdev-character-prototype/run-guide.png').convert('RGB')
replacement=Image.open(OUT/'source/replacement_candidate.png').convert('RGBA')
assert reference.size==(2048,1024) and replacement.size==(1774,887)
# Exact2:1images permit one global isotropic conversion, without per-frame fitting.
ref=reference.resize((1024,512),Image.Resampling.LANCZOS)
rep=replacement.resize((1024,512),Image.Resampling.LANCZOS)
rep.save(OUT/'source/candidate_scaled.png')
comparison=Image.new('RGB',(1024,4*282),'#263c48')
overlay_sheet=Image.new('RGB',(1024,2*282),'#263c48')
draw=ImageDraw.Draw(comparison); odraw=ImageDraw.Draw(overlay_sheet)
frames=[]; records=[]
for n in range(8):
    rect=((n%4)*256,(n//4)*256,(n%4+1)*256,(n//4+1)*256)
    r=ref.crop(rect);p=rep.crop(rect);frames.append(p)
    p.save(OUT/'run'/f'candidate_{n:02}.png')
    x,y=(n%2)*512,(n//2)*282
    comparison.paste(r,(x,y));comparison.paste(p,(x+256,y),p)
    draw.line((x,y+213,x+512,y+213),fill='#cd8f8f')
    draw.text((x+8,y+262),f'{n}: reference | replacement',fill='#f4e9cd')
    ar=np.asarray(r);ink=Image.fromarray(np.where(ar.min(axis=2)<105,150,0).astype('uint8'))
    cyan=Image.new('RGBA',(256,256),(91,220,230,0));cyan.putalpha(ink)
    over=Image.alpha_composite(Image.alpha_composite(Image.new('RGBA',(256,256),'#263c48'),p),cyan)
    ox,oy=(n%4)*256,(n//4)*282
    overlay_sheet.paste(over.convert('RGB'),(ox,oy))
    odraw.text((ox+8,oy+262),f'{n}: cyan = source strokes',fill='#f4e9cd')
    bb=p.getchannel('A').point(lambda a:255 if a>32 else 0).getbbox()
    ap=np.asarray(p).astype(float);a=ap[:128]
    mask=(a[:,:,0]>90)&(a[:,:,0]>a[:,:,1]*1.18)&(a[:,:,0]<a[:,:,1]*1.95)&(a[:,:,1]>a[:,:,2]*1.12)&(a[:,:,3]>220)
    face=np.median(a[mask][:,:3],axis=0).tolist() if mask.any() else None
    records.append({'frame':n,'alpha_bbox':bb,'sole_y':bb[3] if bb else None,'nominal_guide_floor_y':213,'upper_skin_median_rgb':face})
comparison.save(OUT/'run/reference_comparison.jpg',quality=95)
overlay_sheet.save(OUT/'run/reference_overlay.jpg',quality=95)
gifs=[Image.alpha_composite(Image.new('RGBA',(256,256),'#263c48'),p).convert('RGB') for p in frames]
gifs[0].save(OUT/'run/candidate_loop_100ms.gif',save_all=True,append_images=gifs[1:],duration=100,loop=0,disposal=2)
(OUT/'run/comparison_metrics.json').write_text(json.dumps({'reference_size':[2048,1024],'replacement_size':[1774,887],
    'requested_to_actual_ratio':1774/2048,'guide_to_output_scale':.5,'candidate_to_output_scale':1024/1774,
    'per_frame_transforms':False,'output_translation':[0,0],'durations_ms':[100]*8,'frames':records},indent=2))
print(json.dumps(records,indent=2))

# One shared registration correction approved after independent source comparison.
# The redraw's boot sole thickness extends beyond the prototype triangle feet.
# Shift the whole atlas together, never independently align individual poses.
aligned=Image.new('RGBA',(1024,512));aligned.alpha_composite(rep,(0,-5))
aligned.save(OUT/'run_sheet.png')
comparison.save(OUT/'run/reference_comparison_before.jpg',quality=95)
overlay_sheet.save(OUT/'run/reference_overlay_before.jpg',quality=95)
comparison_after=Image.new('RGB',(1024,4*282),'#263c48');ad=ImageDraw.Draw(comparison_after)
overlay_after=Image.new('RGB',(1024,2*282),'#263c48');ao=ImageDraw.Draw(overlay_after)
active=[];aligned_records=[]
for n in range(8):
    rect=((n%4)*256,(n//4)*256,(n%4+1)*256,(n//4+1)*256)
    r=ref.crop(rect);p=aligned.crop(rect);active.append(p)
    p.save(OUT/'run'/f'frame_{n:02}.png')
    x,y=(n%2)*512,(n//2)*282
    comparison_after.paste(r,(x,y));comparison_after.paste(p,(x+256,y),p)
    ad.line((x,y+213,x+512,y+213),fill='#cd8f8f')
    ad.text((x+8,y+262),f'{n}: reference | replacement shared y-5',fill='#f4e9cd')
    ar=np.asarray(r);ink=Image.fromarray(np.where(ar.min(axis=2)<105,150,0).astype('uint8'))
    cyan=Image.new('RGBA',(256,256),(91,220,230,0));cyan.putalpha(ink)
    over=Image.alpha_composite(Image.alpha_composite(Image.new('RGBA',(256,256),'#263c48'),p),cyan)
    ox,oy=(n%4)*256,(n//4)*282;overlay_after.paste(over.convert('RGB'),(ox,oy))
    ao.text((ox+8,oy+262),f'{n}: source cyan / shared y-5',fill='#f4e9cd')
    bb=p.getchannel('A').point(lambda a:255 if a>32 else 0).getbbox()
    if not bb or bb[0]<=0 or bb[1]<=0 or bb[2]>=256 or bb[3]>=256:raise ValueError(f'Clipping: {n}')
    aligned_records.append({'frame':n,'alpha_bbox':bb,'sole_y':bb[3],'clearance_from_213':213-bb[3]})
comparison_after.save(OUT/'run/reference_comparison_after.jpg',quality=95)
overlay_after.save(OUT/'run/reference_overlay_after.jpg',quality=95)
for filename,size in [('loop_100ms.gif',256),('loop_enlarged_100ms.gif',512)]:
    imgs=[Image.alpha_composite(Image.new('RGBA',(256,256),'#263c48'),p).convert('RGB').resize((size,size),Image.Resampling.LANCZOS) for p in active]
    imgs[0].save(OUT/'run'/filename,save_all=True,append_images=imgs[1:],duration=100,loop=0,disposal=2)
metadata={'texture':'res://assets/art/v6/run_sheet.png','columns':4,'rows':2,'frame_size':[256,256],
    'feet_pivot':[128,213],'frames':list(range(8)),'durations_ms':[100]*8,'fps':10,'loop':True,
    'stride_px_per_cycle':200,'display_scale':1.0,'status':'reference_correspondence_reviewed_timed_poc_review_pending',
    'motion_reference':'rgsdev Character Prototype Animated, CC0-1.0',
    'reference_timing':'Original GIF8frames×100ms=800ms','registration':'One global1774→1024scale then shared y−5px; no per-frame transforms'}
(OUT/'animations.json').write_text(json.dumps(metadata,indent=2))
(OUT/'run/normalization.json').write_text(json.dumps({'reference_size':[2048,1024],'raw_replacement_size':[1774,887],
    'guide_to_output_scale':.5,'replacement_to_output_scale':1024/1774,'shared_translation':[0,-5],
    'per_frame_transforms':False,'frames':aligned_records,
    'limitations':['Pose correspondence is approximate, not pixel-exact.','Flight feet have somewhat greater clearance than template after common ground correction.','Far hands retain grey shadow/glove-like color from guide; documented P2.']},indent=2))
print(json.dumps({'final_atlas':[1024,512],'durations_ms':[100]*8,'shared_translation':[0,-5],'aligned':aligned_records},indent=2))

"""User-authorized white-background cleanup and common-scale atlas preparation.

Does not interpolate, rig, re-pose, recolor character fills or synthesize motion.
"""
from pathlib import Path
import json
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as ndi

ROOT=Path(__file__).resolve().parents[2]; OUT=ROOT/'assets/art/v7'
raw=Image.open(OUT/'source/white_source.png').convert('RGB')
previous=Image.open(ROOT/'assets/art/v6/source/replacement_candidate.png').convert('RGBA')
assert raw.size==previous.size==(1774,887)
c=np.asarray(raw).astype(np.float64); old=np.asarray(previous)
nearwhite=(c.min(axis=2)>235)&((c.max(axis=2)-c.min(axis=2))<30)
labels,count=ndi.label(nearwhite,np.ones((3,3)))
border_labels=np.unique(np.concatenate([labels[0],labels[-1],labels[:,0],labels[:,-1]]))
background=np.isin(labels,border_labels[border_labels!=0])
old_eye=(old[:,:,3]>180)&(old[:,:,0]>200)&(old[:,:,1]>190)&(old[:,:,2]>170)
protected=[]; enclosed_removed=[]
for label in range(1,count+1):
    if label in border_labels:continue
    mask=labels==label;area=int(mask.sum())
    # Existing V6 alpha/ivory eye evidence distinguishes true eyes from white gaps.
    eye_overlap=float((mask&old_eye).sum())/max(1,area)
    old_solid=float((mask&(old[:,:,3]>128)).sum())/max(1,area)
    if eye_overlap>.35 and old_solid>.7:
        protected.append({'label':label,'pixels':area,'eye_overlap':eye_overlap})
    else:
        background|=mask;enclosed_removed.append({'label':label,'pixels':area,'old_solid_fraction':old_solid})
foreground=~background
# Avoid matte-white antialiasing fringes. Estimate local true contour color from
# the nearest opaque interior, solve white compositing, and unmatte boundary RGB.
interior=ndi.binary_erosion(foreground,iterations=2)
_,nearest=ndi.distance_transform_edt(~interior,return_indices=True)
f=c[nearest[0],nearest[1]]
inside_distance=ndi.distance_transform_edt(foreground)
outside_distance=ndi.distance_transform_edt(background)
band=(foreground&(inside_distance<=2.5))|(background&(outside_distance<=2.5))
v=255-f;denom=np.maximum((v*v).sum(axis=2),1)
estimate=np.clip(((255-c)*v).sum(axis=2)/denom,0,1)
alpha=foreground.astype(float);alpha[band]=estimate[band];alpha[alpha<.025]=0
out_rgb=c.copy()
valid=band&(alpha>.025)&(alpha<.999)
out_rgb[valid]=np.clip((c[valid]-255*(1-alpha[valid,None]))/alpha[valid,None],0,255)
low=valid&(alpha<.08);out_rgb[low]=f[low]
out_rgb[alpha==0]=0
rgba=np.dstack([np.rint(out_rgb),np.rint(alpha*255)]).clip(0,255).astype(np.uint8)
clean=Image.fromarray(rgba,'RGBA');clean.save(OUT/'source/clean_alpha_source.png')
white=Image.new('RGBA',raw.size,'white');white.alpha_composite(clean)
white.convert('RGB').save(OUT/'source/white_clean.png')
dark=Image.new('RGBA',raw.size,'#101c2a');dark.alpha_composite(clean)
dark.convert('RGB').resize((1330,665),Image.Resampling.LANCZOS).save(OUT/'clean/dark_background_check.jpg',quality=95)
report={'raw_size':list(raw.size),'background_sample':[raw.getpixel((0,0)),raw.getpixel((1000,440))],
        'protected_white_eye_components':protected,'removed_enclosed_white_components':enclosed_removed,
        'cleanup':'Connected near-white removal plus eye-aware enclosed gap removal and local white-matte edge decontamination.',
        'geometry':[]}
for n in range(8):
    x,y=n%4,n//4;rect=(round(x*1774/4),round(y*887/2),round((x+1)*1774/4),round((y+1)*887/2))
    a=np.array(previous.crop(rect))[:,:,3]>128;b=np.array(clean.crop(rect))[:,:,3]>128
    ya,xa=np.where(a);yb,xb=np.where(b)
    report['geometry'].append({'frame':n,'old_bbox':[int(xa.min()),int(ya.min()),int(xa.max()+1),int(ya.max()+1)],
        'new_bbox':[int(xb.min()),int(yb.min()),int(xb.max()+1),int(yb.max()+1)],
        'silhouette_iou':round(float((a&b).sum()/(a|b).sum()),5),
        'centroid_delta':[round(float(xb.mean()-xa.mean()),3),round(float(yb.mean()-ya.mean()),3)]})
(OUT/'source/cleanup_report.json').write_text(json.dumps(report,indent=2))
print(json.dumps({'protected_eye_components':len(protected),'removed_enclosed_components':len(enclosed_removed),'geometry':report['geometry']},indent=2))

# Registration is inherited only after measured source drift supports it.
scaled=clean.resize((1024,512),Image.Resampling.LANCZOS)
atlas=Image.new('RGBA',(1024,512));atlas.alpha_composite(scaled,(0,-5))
atlas.save(OUT/'clean/run_sheet.png')
white_atlas=Image.new('RGBA',atlas.size,'white');white_atlas.alpha_composite(atlas)
white_atlas.convert('RGB').save(OUT/'clean/white_sheet.png')
contact=Image.new('RGB',(1024,2*282),'#101c2a');cd=ImageDraw.Draw(contact)
frames=[];frame_records=[]
for n in range(8):
    x,y=n%4,n//4;rect=(x*256,y*256,(x+1)*256,(y+1)*256)
    frame=atlas.crop(rect);frames.append(frame);frame.save(OUT/'clean'/f'frame_{n:02}.png')
    bb=frame.getchannel('A').point(lambda a:255 if a>32 else 0).getbbox()
    if not bb or bb[0]<=0 or bb[1]<=0 or bb[2]>=256 or bb[3]>=256:raise ValueError(f'Clip{n}')
    contact.paste(frame,(x*256,y*282),frame)
    cd.line((x*256,y*282+213,(x+1)*256,y*282+213),fill='#455567')
    cd.text((x*256+8,y*282+262),f'{n}: clean source /100ms',fill='#e5ddd1')
    frame_records.append({'index':n,'alpha_bbox':bb,'sole_y':bb[3]})
contact.save(OUT/'clean/contact_sheet.jpg',quality=95)
gifs=[Image.alpha_composite(Image.new('RGBA',(256,256),'#101c2a'),p).convert('RGB') for p in frames]
gifs[0].save(OUT/'clean/source_loop_100ms.gif',save_all=True,append_images=gifs[1:],duration=100,loop=0,disposal=2)
hand_points={'frame0_far':(313,248),'frame3_far':(1497,205),'frame4_far':(181,714),
             'frame6_far':(1169,710),'frame7_far':(1667,627)}
hand_report={}
for name,(hx,hy) in hand_points.items():
    before=np.median(old[hy-3:hy+4,hx-3:hx+4,:3].reshape(-1,3),axis=0).tolist()
    after=np.median(c[hy-3:hy+4,hx-3:hx+4,:3].reshape(-1,3),axis=0).tolist()
    hand_report[name]={'source_point':[hx,hy],'v6_median_rgb':before,'v7_white_source_median_rgb':after}
(OUT/'clean/hand_color_report.json').write_text(json.dumps(hand_report,indent=2))
meta={'texture':'res://assets/art/v7/clean/run_sheet.png','columns':4,'rows':2,'frame_size':[256,256],
      'feet_pivot':[128,213],'frames':list(range(8)),'durations_ms':[100]*8,'cycle_ms':800,'fps':10,'loop':True,
      'display_scale':1.0,'stride_px_per_cycle':200,'status':'clean_eight_source_frames_interpolation_pending',
      'registration':'Common1774→1024resize, sharedY−5, no perposechanges',
      'interpolated':False}
(OUT/'clean/animations.json').write_text(json.dumps(meta,indent=2))
(OUT/'clean/normalization.json').write_text(json.dumps({'source_size':[1774,887],'atlas_size':[1024,512],
    'shared_scale':1024/1774,'shared_translation':[0,-5],'pivot':[128,213],'frames':frame_records,
    'white_cleanup':'source/cleanup_report.json','hand_colors':'clean/hand_color_report.json'},indent=2))
print(json.dumps({'clean_atlas':[1024,512],'frames':frame_records,'hand_samples':hand_report},indent=2))

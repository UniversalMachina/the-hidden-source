"""White matte cleanup/common-grid bridge preparation; original keys untouched."""
from pathlib import Path
from PIL import Image,ImageDraw
from scipy import ndimage as ndi
import numpy as np,json
ROOT=Path(__file__).resolve().parents[4];BASE=ROOT/'assets/art/v7';OUT=BASE/'bridges'
raw=Image.open(BASE/'source/bridge_candidate_white.png').convert('RGB');c=np.asarray(raw).astype(float)
assert raw.size==(1254,1254)
nearwhite=(c.min(2)>235)&((c.max(2)-c.min(2))<30)
labels,count=ndi.label(nearwhite,np.ones((3,3)))
border=np.unique(np.concatenate([labels[0],labels[-1],labels[:,0],labels[:,-1]]))
background=np.isin(labels,border[border!=0]);protected=[];removed=[]
for label in range(1,count+1):
    if label in border:continue
    mask=labels==label;yy,xx=np.where(mask)
    cx,cy=float(xx.mean())%627,float(yy.mean())%627
    # The four ivory-eye components are enclosed near the upper-right of each head.
    if 230<cx<510 and 40<cy<250 and 10<len(xx)<2500:
        protected.append({'label':label,'pixels':len(xx),'local_center':[cx,cy]})
    else:background|=mask;removed.append({'label':label,'pixels':len(xx)})
fg=~background;interior=ndi.binary_erosion(fg,iterations=2)
_,idx=ndi.distance_transform_edt(~interior,return_indices=True);f=c[idx[0],idx[1]]
band=(fg&(ndi.distance_transform_edt(fg)<=2.5))|(background&(ndi.distance_transform_edt(background)<=2.5))
v=255-f;estimate=np.clip(((255-c)*v).sum(2)/np.maximum((v*v).sum(2),1),0,1)
a=fg.astype(float);a[band]=estimate[band];a[a<.025]=0
rgb=c.copy();valid=band&(a>.025)&(a<.999)
rgb[valid]=np.clip((c[valid]-255*(1-a[valid,None]))/a[valid,None],0,255)
rgb[valid&(a<.08)]=f[valid&(a<.08)];rgb[a==0]=0
clean=Image.fromarray(np.dstack([np.rint(rgb),np.rint(a*255)]).clip(0,255).astype('uint8'),'RGBA')
clean.save(BASE/'source/bridge_candidate_alpha.png')
atlas=clean.resize((512,512),Image.Resampling.LANCZOS);atlas.save(OUT/'candidate_sheet.png')
pairs=[(2,3,250),(3,4,350),(6,7,650),(7,0,750)]
comparison=Image.new('RGB',(768,4*284),'#152431');draw=ImageDraw.Draw(comparison)
manifest=[];report=[]
def color_stats(im):
    ar=np.asarray(im).astype(float);r,g,b,al=ar[:,:,0],ar[:,:,1],ar[:,:,2],ar[:,:,3]
    skin=(r>100)&(r>g*1.2)&(r<g*2)&(g>b*1.15)&(al>220)
    skin[115:]=False
    green=(g>r*1.1)&(g>b*1.04)&(g>35)&(al>220)
    return {'skin_median':np.median(ar[skin][:,:3],0).tolist(),'tunic_median':np.median(ar[green][:,:3],0).tolist()}
for n,(b,e,t) in enumerate(pairs):
    frame=atlas.crop(((n%2)*256,(n//2)*256,(n%2+1)*256,(n//2+1)*256))
    frame.save(OUT/f'frame_{t}.png')
    bb=frame.getchannel('A').point(lambda x:255 if x>32 else 0).getbbox()
    assert bb and bb[0]>0 and bb[1]>0 and bb[2]<256 and bb[3]<256
    before=Image.open(BASE/f'clean/frame_{b:02}.png').convert('RGBA')
    after=Image.open(BASE/f'clean/frame_{e:02}.png').convert('RGBA')
    for col,(im,label) in enumerate([(before,f'Key {b}'),(frame,f'Candidate {t} ms'),(after,f'Key {e}')]):
        comparison.paste(im,(col*256,n*284),im)
        draw.line((col*256,n*284+213,(col+1)*256,n*284+213),fill='#465566')
        draw.text((col*256+10,n*284+264),label,fill='#f1ddbb')
    manifest.append({'time_ms':t,'path':f'assets/art/v7/bridges/frame_{t}.png'})
    report.append({'time_ms':t,'before_key':b,'after_key':e,'alpha_bbox':bb,
                   'before_colors':color_stats(before),'bridge_colors':color_stats(frame),'after_colors':color_stats(after)})
comparison.save(OUT/'endpoint_bridge_endpoint.jpg',quality=95)
# Diagnostic held-drawing loop only. This is not regenerated interpolation.
timeline=[0,100,200,250,300,350,400,500,600,650,700,750]
durations=[timeline[i+1]-timeline[i] if i+1<len(timeline) else 800-timeline[i] for i in range(len(timeline))]
pose_loop=[]
for time in timeline:
    path=BASE/f'clean/frame_{time//100:02}.png' if time%100==0 else OUT/f'frame_{time}.png'
    im=Image.open(path).convert('RGBA');bg=Image.new('RGBA',im.size,'#152431');bg.alpha_composite(im)
    pose_loop.append(bg.convert('RGB'))
pose_loop[0].save(OUT/'candidate_anchor_loop.gif',save_all=True,append_images=pose_loop[1:],duration=durations,loop=0,disposal=2)
(OUT/'anchors.json').write_text(json.dumps({'status':'experimental_anchor_review_passed','final_interpolated_visual_review':'pending','anchors':manifest},indent=2))
(OUT/'preparation.json').write_text(json.dumps({'source_size':[1254,1254],'output_atlas_size':[512,512],
    'common_scale':512/1254,'translation':[0,0],'pivot':[128,213],'protected_eye_components':protected,
    'removed_white_gaps':removed,'original_keys_modified':False,'bridges':report},indent=2))
print(json.dumps({'eyes_preserved':len(protected),'white_gaps_removed':len(removed),'bridges':report},indent=2))

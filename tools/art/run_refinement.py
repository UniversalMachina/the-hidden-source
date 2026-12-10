"""Anatomical-anchor run normalization; source artwork is preserved unchanged.

Unlike the v2 pipeline this aligns the tunic hem/pelvis landmark and retains
phase-dependent foot clearance. No silhouette centering or per-frame fit scale.
"""
from pathlib import Path
import json
import numpy as np
from PIL import Image, ImageDraw

ROOT=Path(__file__).resolve().parents[2]
OUT=ROOT/'assets/art/v3'

def green_hem(frame):
    a=np.asarray(frame).astype(float)
    r,g,b,alpha=a[:,:,0],a[:,:,1],a[:,:,2],a[:,:,3]
    mask=(g>35)&(g>r*1.15)&(g>b*1.05)&(alpha>200)
    yy,xx=np.where(mask)
    if len(xx)<20: raise ValueError('Tunic landmark not detected')
    bottom=int(np.percentile(yy,99))
    edge=mask[max(0,bottom-8):bottom+1]
    sy,sx=np.where(edge)
    return [round(float(np.mean(sx)),3),float(bottom)]

def face(frame):
    a=np.asarray(frame).astype(float)
    region=a[:int(frame.height*.46)]
    r,g,b,alpha=region[:,:,0],region[:,:,1],region[:,:,2],region[:,:,3]
    yy,xx=np.where((r>90)&(r>g*1.18)&(r<g*1.95)&(g>b*1.12)&(alpha>200))
    return [round(float(np.mean(xx)),3),round(float(np.mean(yy)),3)]

def eye(frame):
    a=np.asarray(frame).astype(float)
    region=a[:int(frame.height*.36)]
    r,g,b,alpha=region[:,:,0],region[:,:,1],region[:,:,2],region[:,:,3]
    yy,xx=np.where((r>190)&(g>180)&(b>155)&(alpha>200))
    return [round(float(np.mean(xx)),3),round(float(np.mean(yy)),3)]

def crop_cells(path,cols,rows,indices):
    image=Image.open(path).convert('RGBA'); w,h=image.size
    result=[]
    for i in indices:
        x,y=i%cols,i//cols
        rect=[round(x*w/cols),round(y*h/rows),round((x+1)*w/cols),round((y+1)*h/rows)]
        frame=image.crop(rect)
        result.append({'image':frame,'source':str(path.relative_to(ROOT)).replace('\\','/'),'rect':rect,
                       'anchor':green_hem(frame),'face':face(frame),'eye':eye(frame)})
    return result

if __name__=='__main__':
    cells=crop_cells(OUT/'source/run_candidate_01.png',4,2,range(4))
    cells+=crop_cells(OUT/'source/opposite_half_03.png',2,2,range(4))
    # Belt/waist center was visually annotated, not inferred from the cape/feet.
    # Two source resolutions use one fixed conversion each, never per-pose fit.
    waist_x=[251,251,250,253,351,351,350,352]
    scales=[.415]*4+[.287]*4
    eye_y=[46,48,46,44,46,47,42,44]
    phase=['contact_R','down_R','passing_L','flight_L','contact_L','down_L','passing_R','flight_R']
    atlas=Image.new('RGBA',(768,384))
    contact=Image.new('RGB',(4*256,3*280),'#162a35')
    draw=ImageDraw.Draw(contact)
    records=[]; normalized=[]
    for n,c in enumerate(cells):
        scale=scales[n]
        dx=104-waist_x[n]*scale
        dy=eye_y[n]-c['eye'][1]*scale
        # Lanczos prefilter avoids aliasing when reducing the large source art.
        # Integer translation adds no second resampling or pose distortion.
        scaled=c['image'].resize((round(c['image'].width*scale),round(c['image'].height*scale)),Image.Resampling.LANCZOS)
        frame=Image.new('RGBA',(192,192))
        frame.alpha_composite(scaled,(round(dx),round(dy)))
        bbox=frame.getchannel('A').point(lambda p:255 if p>32 else 0).getbbox()
        if not bbox or bbox[0]<=0 or bbox[1]<=0 or bbox[2]>=192 or bbox[3]>=192:
            raise ValueError(f'Clipped normalized frame {n}: {bbox}')
        frame.save(OUT/'run'/f'run_{n}.png'); normalized.append(frame)
        atlas.alpha_composite(frame,((n%4)*192,(n//4)*192))
        preview=frame.resize((256,256),Image.Resampling.LANCZOS)
        contact.paste(preview,((n%4)*256,(n//4)*280),preview)
        draw.line(((n%4)*256,(n//4)*280+235,(n%4+1)*256,(n//4)*280+235),fill='#3d5660')
        draw.text(((n%4)*256+8,(n//4)*280+260),f'{n}: {phase[n]}',fill='#f4d58e')
        records.append({'frame':n,'phase':phase[n],'source':c['source'],'source_rect':c['rect'],
                        'source_waist_x':waist_x[n],'source_eye':c['eye'],
                        'target_waist_x':104,'target_eye_y':eye_y[n],
                        'scale':scale,'translation':[round(dx,3),round(dy,3)],
                        'alpha_bbox':bbox,'foot_clearance':176-bbox[3],
                        'output_eye':eye(frame),'output_face':face(frame)})
    idle=Image.open(ROOT/'assets/art/v2/characters/gerly/idle_0.png').convert('RGBA')
    for column,(label,im) in enumerate([('v2 idle',idle),('v3 contact',normalized[0]),('v2 run',Image.open(ROOT/'assets/art/v2/characters/gerly/run_0.png').convert('RGBA')),('v3 contact L',normalized[4])]):
        preview=im.resize((256,256),Image.Resampling.LANCZOS)
        contact.paste(preview,(column*256,560),preview)
        draw.text((column*256+8,820),label,fill='#f4d58e')
    atlas.save(OUT/'run_sheet.png'); contact.save(OUT/'run/contact_sheet.jpg',quality=95)
    def gif(name,frames,size,duration):
        bg=[Image.alpha_composite(Image.new('RGBA',(192,192),'#162a35'),im).convert('RGB').resize(size,Image.Resampling.LANCZOS) for im in frames]
        bg[0].save(OUT/'run'/name,save_all=True,append_images=bg[1:],duration=duration,loop=0,disposal=2)
    gif('run_gameplay_scale.gif',normalized,(98,98),71)
    gif('run_enlarged.gif',normalized,(384,384),71)
    gif('idle_run_transition.gif',[idle]*8+normalized*2+[idle]*8,(192,192),71)
    (OUT/'run/anchors.json').write_text(json.dumps({'method':'manual waist-x plus detected ivory-eye vertical anchor; no silhouette centering or foot pinning','frames':records},indent=2))
    baseline=[Image.open(ROOT/f'assets/art/v2/characters/gerly/run_{n}.png').convert('RGBA') for n in range(8)]
    def stats(frames):
        eyes=[eye(f) for f in frames]
        faces=[face(f) for f in frames]
        return {'eye_centroids':eyes,'eye_x_range':round(max(e[0] for e in eyes)-min(e[0] for e in eyes),3),
                'eye_y_range':round(max(e[1] for e in eyes)-min(e[1] for e in eyes),3),
                'face_centroids':faces,
                'alpha_boxes':[f.getchannel('A').point(lambda p:255 if p>32 else 0).getbbox() for f in frames]}
    metrics={'v2':stats(baseline),'v3':stats(normalized),'v2_idle':{'eye':eye(idle),'face':face(idle),'alpha_bbox':idle.getchannel('A').point(lambda p:255 if p>32 else 0).getbbox()},
             'notes':['Silent GIFs are sprite previews, not gameplay recordings.','Opposite half source has different source resolution; each half uses fixed scale.','Framecount does not certify gait smoothness. Independent review pending.']}
    (OUT/'run/metrics.json').write_text(json.dumps(metrics,indent=2))
    print(json.dumps(metrics,indent=2))

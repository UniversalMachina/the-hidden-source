"""Cyclic neural frame interpolation; originals are copied exactly, not regenerated.
Uses official Practical-RIFE4.25 MIT weights/code in output/tooling. The model
predicts flow/occlusion using white-composited RGB. Alpha follows exactly that
same flow and mask as a fourth auxiliary channel; unmatting recovers RGBA.
No skeleton, body-part transform, or unwarped image crossfade is used.
"""
from __future__ import annotations
import argparse, hashlib, importlib.util, json, sys, time
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw
import torch
from fractions import Fraction

ROOT = Path(__file__).resolve().parents[2]
TOOLING = ROOT / 'assets/art/v7/interpolated/tooling'

def exclude_downloaded_models_from_godot():
    """Git ignore is separate from Godot's importer/export resource scan."""
    for name in ['tooling','tooling426','film_tooling']:
        directory=TOOLING.parent/name
        if directory.exists():
            (directory/'.gdignore').touch()

def sample_schedule(anchor_times):
    """48 exact rational sample times; anchors may have unequal intervals."""
    times=[Fraction(str(t)) for t in anchor_times]
    assert times==sorted(set(times)) and times[0]==0 and times[-1]<800
    assert all((t*48/800).denominator==1 for t in times), 'Every exact anchor must lie on the60Hz output grid'
    result=[]
    for n in range(48):
        t=Fraction(n*800,48)
        left=max(i for i,value in enumerate(times) if value<=t)
        right=(left+1)%len(times)
        end=times[right] if right else Fraction(800)
        result.append((left,right,float((t-times[left])/(end-times[left]))))
    return result

def add_bridges(originals, manifest_path):
    anchors=[{'time_ms':i*100,'kind':'source','source_index':i,'image':im} for i,im in enumerate(originals)]
    if manifest_path:
        manifest=json.loads(manifest_path.read_text(encoding='utf-8-sig'))
        occupied={a['time_ms'] for a in anchors}
        for entry in manifest['anchors']:
            time_ms=float(entry['time_ms'])
            assert 0<time_ms<800 and time_ms not in occupied, 'Bridge may not replace or duplicate an original key'
            path=Path(entry['path'].removeprefix('res://'))
            if not path.is_absolute():
                path=ROOT/path if (ROOT/path).exists() else manifest_path.parent/path
            image=Image.open(path)
            assert image.mode=='RGBA' and image.size==(256,256), f'Bridge must be256RGBA: {path}'
            anchors.append({'time_ms':time_ms,'kind':'bridge','path':str(path.relative_to(ROOT)),'sha256':sha(path),'image':image.copy()})
            occupied.add(time_ms)
    return sorted(anchors,key=lambda a:a['time_ms'])

def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def background(image, color=(24,39,49)):
    out=Image.new('RGBA', image.size, color+(255,)); out.alpha_composite(image)
    return out.convert('RGB')

def tensor(image, device):
    a=np.asarray(image,dtype=np.float32)/255
    alpha=a[...,3:4]
    white=a[...,:3]*alpha+(1-alpha)
    return torch.from_numpy(np.concatenate([white,alpha],axis=2)).permute(2,0,1).unsqueeze(0).to(device)

def unpack(value):
    out=value[0].detach().float().cpu().permute(1,2,0).numpy()
    alpha=np.clip(out[...,3:4],0,1)
    rgb=np.clip((out[...,:3]-(1-alpha))/np.maximum(alpha,1/255),0,1)
    rgb[alpha[...,0]<1/255]=0
    rgba=np.concatenate([rgb,alpha],axis=2)
    return Image.fromarray(np.rint(rgba*255).astype(np.uint8),'RGBA')

def film_probe(originals, dest):
    """Bounded alternative-model check, opaque white evidence only (not game assets)."""
    path=TOOLING.parent/'film_tooling/film_net_fp32.pt'
    model=torch.jit.load(str(path),map_location='cpu').eval().cuda()
    canvas=Image.new('RGB',(256*5,280*3),'white'); draw=ImageDraw.Draw(canvas)
    with torch.inference_mode():
        for row,(i,j) in enumerate([(2,3),(6,7),(7,0)]):
            x=tensor(originals[i],'cuda')[:,:3]; y=tensor(originals[j],'cuda')[:,:3]
            for col,t in enumerate([0,.25,.5,.75,1]):
                value=x if t==0 else y if t==1 else model(x,y,x.new_full((1,1),t)).clamp(0,1)
                array=np.rint(value[0].permute(1,2,0).cpu().numpy()*255).astype(np.uint8)
                canvas.paste(Image.fromarray(array),(col*256,row*280+24))
                draw.text((col*256+4,row*280+4),f'FILM {i}->{j} t={t}',fill='black')
    canvas.save(dest/'film_probe.jpg',quality=95)
    print('FILM diagnostic saved; opaque comparison only, not an RGBA deliverable.')

def main():
    exclude_downloaded_models_from_godot()
    p=argparse.ArgumentParser(); p.add_argument('--source',default='assets/art/v6/animations.json'); p.add_argument('--output',default='assets/art/v7/interpolated/v6_trial'); p.add_argument('--scale',type=float,default=1.0)
    p.add_argument('--model-dir',default=str(TOOLING/'train_log')); p.add_argument('--model-version',default='4.25')
    p.add_argument('--film-probe',action='store_true',help='Evaluate three difficult pairs with the alternative FILM model; no game atlas')
    p.add_argument('--anchors',help='Reviewed bridge manifest with anchors:[{time_ms,path}]; eight original poses are immutable')
    args=p.parse_args(); source=ROOT/args.source; dest=ROOT/args.output; dest.mkdir(parents=True,exist_ok=True)
    spec=json.loads(source.read_text(encoding='utf-8-sig')); atlas_path=ROOT/spec['texture'].removeprefix('res://'); atlas=Image.open(atlas_path).convert('RGBA')
    w,h=spec['frame_size']; cols=spec['columns']; order=spec['frames']; durations=spec['durations_ms']
    assert len(order)==8 and durations==[100]*8, 'Reference must retain eight100ms exposures'
    assert w==h==256, 'This tested inference path expects256px cells'
    originals=[atlas.crop(((f%cols)*w,(f//cols)*h,(f%cols+1)*w,(f//cols+1)*h)) for f in order]
    if args.film_probe:
        film_probe(originals,dest)
        return
    anchors=add_bridges(originals,ROOT/args.anchors if args.anchors else None)
    schedule=sample_schedule([a['time_ms'] for a in anchors])
    sys.path.insert(0,str(TOOLING))
    model_dir=Path(args.model_dir)
    module_spec=importlib.util.spec_from_file_location('rife_ifnet',model_dir/'IFNet_HDv3.py'); module=importlib.util.module_from_spec(module_spec); module_spec.loader.exec_module(module)
    IFNet=module.IFNet
    device=torch.device('cuda' if torch.cuda.is_available() else 'cpu'); torch.set_num_threads(4)
    model=IFNet().to(device).eval()
    weights=torch.load(model_dir/'flownet.pkl',map_location='cpu',weights_only=True)
    weights={k.removeprefix('module.'):v for k,v in weights.items()}
    missing,extra=model.load_state_dict(weights,strict=False)
    assert not missing, missing
    assert all(k.startswith(('teacher.','caltime.')) for k in extra), extra
    inputs=[tensor(a['image'],device) for a in anchors]; output=[]; records=[]; start=time.time()
    with torch.inference_mode():
        for index,(i,j,fraction) in enumerate(schedule):
            if fraction==0:
                image=anchors[i]['image'].copy()
            else:
                pair=torch.cat([inputs[i],inputs[j]],dim=1)
                _,_,merged=model(pair,timestep=fraction,scale_list=[x/args.scale for x in [16,8,4,2,1]])
                image=unpack(merged[-1])
            path=dest/f'frame_{index:02d}.png'; image.save(path); output.append(image)
            records.append({'frame':index,'time_ms':index*800/48,'kind':anchors[i]['kind'] if fraction==0 else 'synthesized','anchor_pair_times_ms':[anchors[i]['time_ms'],anchors[j]['time_ms'] if j else 800],'fraction':fraction,'sha256':sha(path)})
            if index%6==5:
                print(f'Finished samples{index-5}..{index}',flush=True)
    sheet=Image.new('RGBA',(w*8,h*6))
    for n,image in enumerate(output): sheet.paste(image,((n%8)*w,(n//8)*h))
    sheet.save(dest/'run_sheet.png')
    exact=[np.array_equal(np.asarray(output[i*6]),np.asarray(originals[i])) for i in range(8)]
    assert all(exact)
    bridge_exact=[np.array_equal(np.asarray(output[round(a['time_ms']*48/800)]),np.asarray(a['image'])) for a in anchors if a['kind']=='bridge']
    assert all(bridge_exact)
    contract={'texture':'res://'+(dest/'run_sheet.png').relative_to(ROOT).as_posix(),'columns':8,'rows':6,'frame_size':[w,h],'feet_pivot':spec['feet_pivot'],'display_scale':spec.get('display_scale',1),'frames':list(range(48)),'durations_ms':[1000/60]*48,'cycle_ms':800,'fps':60,'stride_px_per_cycle':spec.get('stride_px_per_cycle',200),'source_keyframe_indices':list(range(0,48,6)),'source_frame_count':8,'synthesized_frame_count':40,'method':'Practical-RIFE4.25 neural flow, same-flow alpha, white unmatting','status':'candidate_pending_visual_review'}
    contract['method']=f'Practical-RIFE{args.model_version} neural flow, same-flow alpha, white unmatting'
    contract['bridge_frame_indices']=[round(a['time_ms']*48/800) for a in anchors if a['kind']=='bridge']
    contract['bridge_frame_count']=len(bridge_exact)
    contract['synthesized_frame_count']=48-len(anchors)
    (dest/'animations.json').write_text(json.dumps(contract,indent=2),encoding='utf8')
    provenance=TOOLING.parent/'dependencies'/f'rife{args.model_version.replace(".", "")}'/'provenance.json'
    report={'source':str(source.relative_to(ROOT)),'source_atlas_sha256':sha(atlas_path),'source_frames_exact':exact,'cycle_ms':800,'source_frame_times_ms':list(range(0,800,100)),'seam_synthesized':True,'output_frames':48,'elapsed_seconds':round(time.time()-start,2),'device':str(device),'scale':args.scale,'model_version':args.model_version,'weight_sha256':sha(model_dir/'flownet.pkl'),'provenance':str(provenance.relative_to(ROOT)),'frames':records}
    report['bridge_frames_exact']=bridge_exact
    report['anchors']=[{k:v for k,v in a.items() if k!='image'} for a in anchors]
    if args.anchors:
        report['bridge_manifest']=args.anchors
        report['bridge_manifest_sha256']=sha(ROOT/args.anchors)
    (dest/'validation.json').write_text(json.dumps(report,indent=2),encoding='utf8')
    # Ordered all-segment contact sheet; source endpoints followed by five in-betweens.
    contact=Image.new('RGB',(256*6,278*8),(24,39,49)); d=ImageDraw.Draw(contact)
    for n,image in enumerate(output):
        x=(n%6)*256;y=(n//6)*278;contact.paste(background(image),(x,y+22));d.text((x+5,y+4),f"{n}: {records[n]['kind'].upper()}",fill='white')
    contact.save(dest/'contact_sheet.jpg',quality=93)
    # GIF has centisecond timing; alternate20/10/20ms to preserve800ms exactly.
    # MP4 generated by parent is the exact60fps presentation evidence.
    previews=[background(im).quantize(colors=128) for im in output]
    previews[0].save(dest/'loop.gif',save_all=True,append_images=previews[1:],duration=[20,10,20]*16,loop=0,disposal=2)
    print(json.dumps({k:v for k,v in report.items() if k!='frames'},indent=2))

if __name__=='__main__': main()

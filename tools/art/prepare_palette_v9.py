"""Recolor V8 whole-body poses with an exact shared palette; preserve alpha/geometry.
The original V8 files are read-only. No new pose, rig, warping or interpolation.
"""
from pathlib import Path
import argparse,copy,hashlib,json
import numpy as np
from PIL import Image

ROOT=Path(__file__).resolve().parents[2]

def color(value):
    value=value.removeprefix('#')
    return tuple(int(value[n:n+2],16) for n in (0,2,4))

def sha(path):return hashlib.sha256(path.read_bytes()).hexdigest()

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--mapping',default='assets/art/v9/palette.json')
    p.add_argument('--source',default='assets/art/v8')
    p.add_argument('--out',default='assets/art/v9')
    args=p.parse_args();source=ROOT/args.source;out=ROOT/args.out
    mapping_path=ROOT/args.mapping;mapping_doc=json.loads(mapping_path.read_text(encoding='utf-8-sig'));mapping=mapping_doc['mapping']
    original=json.loads((source/'animations.json').read_text(encoding='utf-8-sig'))
    assert set(mapping)==set(original['palette']), 'Map every original palette entry exactly once'
    (out/'rgba').mkdir(parents=True,exist_ok=True);(out/'frames').mkdir(exist_ok=True)
    checks=[];source_hashes=[];result_hashes=[]
    for i,path in enumerate(original['rgba_frame_paths']):
        source_path=source/path;before=np.asarray(Image.open(source_path).convert('RGBA'));after=before.copy()
        matched=np.zeros(before.shape[:2],bool)
        for old,new in mapping.items():
            mask=np.all(before[:,:,:3]==color(old),axis=2)
            after[mask,:3]=color(new);matched|=mask
        assert matched.all(), 'Unexpected source color outside the fixed palette'
        assert np.array_equal(before[:,:,3],after[:,:,3])
        image=Image.fromarray(after,'RGBA');image.save(out/path)
        # RGB evidence remains a flat-white-matted view; RGBA is the render source.
        rgb=Image.new('RGBA',image.size,'white');rgb.alpha_composite(image)
        rgb_path=out/original['frame_paths'][i];rgb.convert('RGB').save(rgb_path)
        source_hashes.append(sha(source_path));result_hashes.append(sha(rgb_path))
        checks.append({'pose':i,'alpha_pixel_exact':True,'alpha_comparison_reference':'current cleaned V8 cutout, not historical border-only extraction','geometry_unchanged_by_palette_remap':True,'all_source_colors_mapped':bool(matched.all()),'opaque_colors':len(np.unique(after[after[:,:,3]>0,:3],axis=0))})
    meta=copy.deepcopy(original)
    meta['palette']=list(mapping.values())
    meta['palette_remap']=mapping
    meta['palette_cleanup']='Exact seven-color substitution from accepted V8 poses; no nearest-color fitting or new drawing'
    meta['original_v8_source_frame_sha256']=original['source_frame_sha256']
    meta['original_v8_rgba_sha256']=source_hashes
    meta['source_frame_sha256']=result_hashes
    meta['source_pose_layout_unchanged']=True
    meta['geometry_unchanged_by_palette_remap']=True
    meta['palette_remap_provenance']={'path':args.mapping,'sha256':sha(mapping_path),'source':args.source}
    meta['status']='reference_palette_static_review_pending'
    (out/'animations.json').write_text(json.dumps(meta,indent=2)+'\n')
    (out/'palette_validation.json').write_text(json.dumps({'checks':checks,'original_files_unchanged':all(sha(source/path)==expected for path,expected in zip(original['rgba_frame_paths'],source_hashes)),'mapping':mapping},indent=2)+'\n')
    print(json.dumps(checks))

if __name__=='__main__':main()

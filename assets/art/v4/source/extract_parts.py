"""Crop generated cutouts without repainting; retain original alpha and source."""
from pathlib import Path
from PIL import Image,ImageDraw
import json
ROOT=Path(__file__).resolve().parents[1]
image=Image.open(ROOT/'source/hero_cutout_source.png').convert('RGBA')
names=['head','torso','cape','upper_arm','forearm','thigh','shin_with_boot','hair','collar']
# Approximate attachment landmarks manually inspected on the original source.
# Coordinates are source pixels, transformed to cropped-image local pixels below.
anchors={
 'head':{'neck':(273,325)},
 'torso':{'neck':(628,80),'shoulder':(664,112),'waist':(626,270),'hip':(626,357)},
 'cape':{'attachment':(1180,58),'trailing_tip':(916,364)},
 'upper_arm':{'shoulder':(223,491),'elbow':(193,770)},
 'forearm':{'elbow':(631,493),'wrist':(628,715),'fist':(627,761)},
 'thigh':{'hip':(1044,492),'knee':(1034,773)},
 'shin_with_boot':{'knee':(200,899),'ankle':(190,1140),'toe':(285,1216)},
 'hair':{'attachment':(710,915)},
 'collar':{'clasp':(1054,1048)},
}
metadata={'source':'assets/art/v4/source/hero_cutout_source.png','source_size':list(image.size),
          'note':'Approximate manually inspected attachment anchors; rig owner may tune once. No independent animation poses.','parts':{}}
out=ROOT/'parts';out.mkdir(exist_ok=True)
for n,name in enumerate(names):
    ox,oy=(n%3)*418,(n//3)*418
    cell=image.crop((ox,oy,ox+418,oy+418))
    bbox=cell.getchannel('A').point(lambda a:255 if a>32 else 0).getbbox()
    if not bbox:raise ValueError(name)
    rect=(ox+bbox[0],oy+bbox[1],ox+bbox[2],oy+bbox[3])
    part=image.crop(rect);part.save(out/f'{name}.png')
    metadata['parts'][name]={'size':list(part.size),'source_rect':rect,
       'source_edge_warning':bbox[0]<=0 or bbox[1]<=0 or bbox[2]>=418 or bbox[3]>=418,
       'anchors':{k:[v[0]-rect[0],v[1]-rect[1]] for k,v in anchors[name].items()}}
# Knee-to-ankle part and ankle/boot overlap, so the boot can stay flat during IK.
for name,rect,joints in [
 ('shin',(139,869,245,1155),{'knee':(200,899),'ankle':(190,1140)}),
 ('boot',(139,1106,302,1233),{'ankle':(190,1140),'heel':(157,1224),'toe':(285,1216),'sole':(217,1228)})]:
    part=image.crop(rect);part.save(out/f'{name}.png')
    metadata['parts'][name]={'size':list(part.size),'source_rect':rect,'source_edge_warning':False,
       'intentional_joint_overlap':True,'anchors':{k:[v[0]-rect[0],v[1]-rect[1]] for k,v in joints.items()}}
(out/'anchors.json').write_text(json.dumps(metadata,indent=2))
contact=Image.new('RGB',(1280,960),'#263c48');draw=ImageDraw.Draw(contact)
for n,name in enumerate(metadata['parts']):
    part=Image.open(out/f'{name}.png');part.thumbnail((280,270),Image.Resampling.LANCZOS)
    x,y=(n%4)*320,(n//4)*320
    contact.paste(part,(x+(320-part.width)//2,y+10+(270-part.height)//2),part)
    draw.text((x+12,y+295),name,fill='#f4e9cd')
contact.save(out/'contact_sheet.jpg',quality=95)
print(json.dumps(metadata,indent=2))

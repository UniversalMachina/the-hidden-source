from pathlib import Path
import json
from PIL import Image, ImageDraw

ROOT=Path(__file__).resolve().parents[2]
source=ROOT/'assets/art/v2/source/props_source.png'
image=Image.open(source).convert('RGBA')
out=ROOT/'assets/art/v2/props'; out.mkdir(parents=True,exist_ok=True)
# Actual alpha valleys inspected after generation. The generator's row spacing
# is not mathematically uniform; these boundaries prevent clipping heads/fronds.
rows=[(0,340),(340,670),(670,1024)]
names=['platform_coast','platform_forest','platform_chapel','lantern',
       'star','chocolate','flower','enemy_moth','enemy_puff','fiance','palm','fern']
sizes=[(256,128)]*3+[(160,224)]+[(96,96)]*3+[(192,144),(160,160),(160,256),(320,480),(320,240)]
metadata={}
contact=Image.new('RGB',(4*320,3*300),'#162a35'); draw=ImageDraw.Draw(contact)
for index,(name,size) in enumerate(zip(names,sizes)):
    column,row=index%4,index//4
    rect=(column*384,rows[row][0],(column+1)*384,rows[row][1])
    if index < 3:
        # Keep physical contact edge at local y=0, trim foliage above flat top.
        rect=(rect[0],139,rect[2],rect[3])
    cell=image.crop(rect)
    bbox=cell.getchannel('A').point(lambda p:255 if p>32 else 0).getbbox()
    if not bbox: raise ValueError(name)
    edge=bbox[0]<1 or bbox[1]<1 or bbox[2]>=cell.width-1 or bbox[3]>=cell.height-1
    sprite=cell.crop(bbox)
    scale=min(size[0]/sprite.width,size[1]/sprite.height)
    sprite=sprite.resize((round(sprite.width*scale),round(sprite.height*scale)),Image.Resampling.LANCZOS)
    target=Image.new('RGBA',size)
    offset=((size[0]-sprite.width)//2,0 if name.startswith('platform') else size[1]-sprite.height)
    target.alpha_composite(sprite,offset)
    target.save(out/f'{name}.png')
    preview=target.copy(); preview.thumbnail((300,270),Image.Resampling.LANCZOS)
    contact.paste(preview,(column*320+(320-preview.width)//2,row*300+270-preview.height),preview)
    draw.text((column*320+12,row*300+282),name,fill='#f4d58e')
    metadata[name]={'size':size,'source_rect':rect,'alpha_bbox':bbox,'source_edge_warning':edge,'intentional_top_contact_crop':index<3,'offset':offset}
(out/'props.json').write_text(json.dumps(metadata,indent=2))
contact.save(out/'contact_sheet.jpg',quality=95)
# Original generated star is also the application mark; no third-party icon.
icon=Image.open(out/'star.png').convert('RGBA')
canvas=Image.new('RGBA',(256,256)); icon.thumbnail((224,224))
canvas.alpha_composite(icon,((256-icon.width)//2,(256-icon.height)//2))
canvas.save(ROOT/'assets/art/v2/icon.png')
canvas.save(ROOT/'assets/art/v2/icon.ico',sizes=[(16,16),(24,24),(32,32),(48,48),(64,64),(128,128),(256,256)])
print(json.dumps({'props':len(names),'edge_warnings':[k for k,v in metadata.items() if v['source_edge_warning']]}))


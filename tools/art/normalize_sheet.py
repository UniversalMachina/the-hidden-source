"""Normalize explicitly gridded generated sprites; preserve alpha and source files.

Only transforms explicitly authorized by the game's sprite preparation brief:
crop each uniform source cell, measure alpha silhouette, fit aspect-preserving,
align to fixed feet pivot, emit deterministic frame metadata and contact sheet.
"""
from pathlib import Path
import argparse, json
from PIL import Image, ImageDraw

def normalize(source, destination, cols, rows, names, cell=192, foot=176):
    source, destination = Path(source), Path(destination)
    destination.mkdir(parents=True, exist_ok=True)
    image = Image.open(source).convert('RGBA')
    width, height = image.size
    if len(names) != cols * rows:
        raise ValueError('One name required for every source cell')
    metadata = {'source': str(source), 'source_size': [width, height],
                'cell_size': [cell, cell], 'pivot': [cell//2, foot], 'frames': []}
    atlas = Image.new('RGBA', (cols*cell, rows*cell))
    contact = Image.new('RGB', (cols*cell, rows*(cell+24)), '#162a35')
    draw = ImageDraw.Draw(contact)
    first = image.crop((0,0,round(width/cols),round(height/rows)))
    first_bbox = first.getchannel('A').point(lambda p: 255 if p > 32 else 0).getbbox()
    if not first_bbox:
        raise ValueError('First reference frame is empty')
    common_scale = (foot-8)/(first_bbox[3]-first_bbox[1])
    for index, name in enumerate(names):
        x, y = index % cols, index // cols
        source_rect = (round(x*width/cols), round(y*height/rows),
                       round((x+1)*width/cols), round((y+1)*height/rows))
        frame = image.crop(source_rect)
        mask = frame.getchannel('A').point(lambda p: 255 if p > 32 else 0)
        bbox = mask.getbbox()
        if not bbox:
            raise ValueError(f'Empty sprite {name}')
        touches = bbox[0] <= 1 or bbox[1] <= 1 or bbox[2] >= frame.width-1 or bbox[3] >= frame.height-1
        sprite = frame.crop(bbox)
        factor = min(common_scale, (cell-24)/sprite.width, (foot-8)/sprite.height)
        sprite = sprite.resize((max(1,round(sprite.width*factor)), max(1,round(sprite.height*factor))), Image.Resampling.LANCZOS)
        output = Image.new('RGBA', (cell,cell))
        output.alpha_composite(sprite, ((cell-sprite.width)//2, foot-sprite.height))
        output.save(destination / f'{name}.png')
        atlas.alpha_composite(output, (x*cell,y*cell))
        contact.paste(output, (x*cell,y*(cell+24)), output)
        draw.text((x*cell+8,y*(cell+24)+cell+4), name, fill='#f4d58e')
        metadata['frames'].append({'name':name,'source_rect':source_rect,'alpha_bbox':bbox,'source_touches_edge':touches,'scale':factor})
    atlas.save(destination / 'atlas.png')
    contact.save(destination / 'contact_sheet.jpg',quality=95)
    (destination/'frames.json').write_text(json.dumps(metadata,indent=2))
    print(json.dumps({'frames':len(names),'edge_warnings':[x['name'] for x in metadata['frames'] if x['source_touches_edge']]}))

if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('source')
    parser.add_argument('destination')
    parser.add_argument('--cols',type=int,required=True)
    parser.add_argument('--rows',type=int,required=True)
    parser.add_argument('--names',required=True)
    args = parser.parse_args()
    normalize(args.source,args.destination,args.cols,args.rows,args.names.split(','))

"""Bake a continuous two-bone cutout rig from a single generated character kit.

No independent-pose generation, per-frame recoloring or silhouette recentering.
All frame placement uses a fixed root and subpixel affine sampling.
"""
from pathlib import Path
import math
import json
from functools import lru_cache
import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'assets/art/v4'
PARTS = OUT / 'parts'
S = 2
SIZE = 256
TAU = math.tau


@lru_cache
def part(name):
    image = Image.open(PARTS / (name + '.png')).convert('RGBA')
    if name == 'shin':
        # The boot owns the cuff; exclude the duplicated cuff from the shin.
        image = image.crop((0,0,image.width,237))
    image.info['part_name'] = name
    return image


def place(canvas, image, source_anchor, target_anchor, sx, sy, angle=0):
    """Inverse affine transform at subpixel resolution, with no bounding-box jumps."""
    c, s = math.cos(angle), math.sin(angle)
    a, b, d, e = c / sx, s / sx, -s / sy, c / sy
    x, y = target_anchor
    ax, ay = source_anchor
    coeff = (a / S, b / S, ax-a*x-b*y, d / S, e / S, ay-d*x-e*y)
    warped = image.transform(canvas.size, Image.Transform.AFFINE, coeff,
                             Image.Resampling.BICUBIC)
    canvas.alpha_composite(warped)


def bone(canvas, image, start, end, width, anchors=(.08, .92)):
    named = {
        'upper_arm':((67,25),(37,304)), 'forearm':((46,27),(42,295)),
        'thigh':((84,32),(74,313)), 'shin':((61,30),(51,232)),
        'torso':((108,15),(106,292))}
    key=image.info.get('part_name')
    if key in named:
        source_start,source_end=map(np.array,named[key])
        source_axis=source_end-source_start
        source_length=np.linalg.norm(source_axis)
        source_axis=source_axis/source_length
        target_axis=np.array(end)-np.array(start)
        target_length=np.linalg.norm(target_axis)
        target_axis=target_axis/target_length
        source_basis=np.column_stack(([source_axis[1],-source_axis[0]],source_axis))
        target_basis=np.column_stack(([target_axis[1],-target_axis[0]],target_axis))
        matrix=target_basis@np.diag([width/image.width,target_length/source_length])@source_basis.T
        inverse=np.linalg.inv(matrix)
        translation=source_start-inverse@np.array(start)
        coefficients=(inverse[0,0]/S,inverse[0,1]/S,translation[0],
                      inverse[1,0]/S,inverse[1,1]/S,translation[1])
        canvas.alpha_composite(image.transform(canvas.size,Image.Transform.AFFINE,
                               coefficients,Image.Resampling.BICUBIC))
        return
    dx, dy = end[0]-start[0], end[1]-start[1]
    length = math.hypot(dx, dy)
    place(canvas, image, (image.width*.5, image.height*anchors[0]), start,
          width/image.width, length/(image.height*(anchors[1]-anchors[0])),
          -math.atan2(dx, dy))


def ik(hip, ankle, a=46, b=45):
    delta = np.array(ankle)-np.array(hip)
    distance = min(float(np.linalg.norm(delta)), a+b-.01)
    unit = delta / max(float(np.linalg.norm(delta)), .01)
    along = (a*a-b*b+distance*distance)/(2*max(distance,.01))
    height = math.sqrt(max(0, a*a-along*along))
    return np.array(hip)+unit*along+np.array([unit[1],-unit[0]])*height


def foot_path(phase):
    p = phase % 1
    contact = .36
    reach = 240*contact/2
    if p < contact:
        return np.array([reach-240*p, 213.6]), 0.0
    q = (p-contact)/(1-contact)
    # Hermite recovery preserves the same backward foot velocity at touchdown.
    m = -240*(1-contact)
    x = (2*q**3-3*q*q+1)*(-reach)+(q**3-2*q*q+q)*m
    x += (-2*q**3+3*q*q)*reach+(q**3-q*q)*m
    lift = 44*math.sin(math.pi*q)**2
    return np.array([x, 213.6-lift]), -.50*math.sin(TAU*q)


def render(phase, strength=1):
    img = Image.new('RGBA', (SIZE*S,SIZE*S))
    cyc = TAU*phase
    bob = 4.0*math.sin(2*cyc-.4)*strength
    squash = .045*math.cos(2*cyc-.6)*strength
    hip = np.array([128.,130.+20*strength+bob])
    shoulder = hip+np.array([9*strength,-43*(1-squash)])
    pieces = {name: part(name) for name in
              ['head','torso','cape','upper_arm','forearm','thigh','shin','boot','collar']}

    def leg(offset, far):
        foot, angle = foot_path(phase+offset)
        foot[0] = foot[0]*strength+hip[0]+(-5 if far else 5)*(1-strength)
        foot[1] = 213.6+(foot[1]-213.6)*strength
        knee = ik(hip,foot)
        # Both limbs reuse the identical painted material; depth comes from order.
        bone(img,pieces['thigh'],hip,knee,19)
        bone(img,pieces['shin'],knee,foot,14)
        boot = pieces['boot']
        place(img,boot,(51,34),foot,
              28/boot.width,15/boot.height,angle*strength)
        return foot.tolist()

    def arm(offset):
        swing = -.95*math.cos(cyc+offset)*strength
        upper = shoulder+np.array([22*math.sin(swing),25*math.cos(swing)])
        bend=swing+1.35*strength
        fore = upper+np.array([26*math.sin(bend),26*math.cos(bend)])
        bone(img,pieces['upper_arm'],shoulder,upper,13)
        bone(img,pieces['forearm'],upper,fore,12)

    far_foot = leg(.5,True)
    arm(math.pi)
    cape = pieces['cape']
    # Cape attachment remains fixed; scale/rotation supplies smooth delayed drag.
    place(img,cape,(cape.width*.88,cape.height*.10),shoulder+[-4,-2],
          (73+5*math.sin(cyc-.7)*strength)/cape.width,
          (64+3*math.cos(cyc-.8)*strength)/cape.height,
          -.12+.08*math.sin(cyc-.9)*strength)
    near_foot = leg(0,False)
    torso = pieces['torso']
    bone(img,torso,shoulder,hip,34*(1+squash),(.08,.94))
    collar=pieces['collar']
    place(img,collar,(169,59),shoulder+[0,3],25/collar.width,10/collar.height,.08)
    head = pieces['head']
    neck = shoulder+np.array([1.,-3.])
    place(img,head,(231,301),neck,
          66/head.width*(1+squash*.25),65/head.height*(1-squash*.25),
          .02*math.sin(cyc-.3)*strength)
    arm(0)
    return img.resize((SIZE,SIZE),Image.Resampling.LANCZOS), {
        'phase':phase,'hip':hip.tolist(),'shoulder':shoulder.tolist(),
        'near_foot':near_foot,'far_foot':far_foot,'squash':squash}


def build():
    OUT.mkdir(parents=True,exist_ok=True)
    frames=[]; metadata=[]
    atlas=Image.new('RGBA',(2560,1536))
    for i in range(60):
        image, pose=render(i/60)
        atlas.alpha_composite(image,((i%10)*256,(i//10)*256))
        frames.append(image); metadata.append(pose)
    atlas.save(OUT/'run_sheet.png')
    idle,_=render(0,0)
    idle.save(OUT/'idle.png')
    # Eight evenly spaced poses show both halves and their alternating legs.
    sheet=Image.new('RGB',(1024,512),'#172b38')
    for n,i in enumerate(range(0,60,8)):
        sheet.paste(frames[i],((n%4)*256,(n//4)*256),frames[i])
    sheet.save(OUT/'contact_sheet.jpg',quality=94)
    (OUT/'rig_poses.json').write_text(json.dumps(metadata,indent=2)+'\n')
    (OUT/'animations.json').write_text(json.dumps({
        'texture':'res://assets/art/v4/run_sheet.png','columns':10,'rows':6,
        'frame_size':[256,256],'feet_pivot':[128,224],'frames':list(range(60)),
        'stride_px_per_cycle':240,'cycle_seconds_at_cruise':.8,
        'construction':'one generated cutout kit, continuous rig, fixed colors',
        'status':'prototype_pending_visual_review'},indent=2)+'\n')
    print('Baked 60 continuous rig frames, idle, contact sheet and metadata.')


if __name__=='__main__':
    build()

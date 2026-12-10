"""Deterministic cutout cleanup for the three accepted V8 RGB drawings.
Pure-white artifacts, tiny ivory contour fragments and invisible RGB padding
are cleaned. Original RGB drawings remain untouched.
"""
import numpy as np
from scipy import ndimage
from PIL import Image

EYE_REGION=(450,180,530,280)
MOTIF_REGIONS=[(410,350,450,410),(420,385,465,440),(420,340,465,390)]
IVORY=(255,240,212)

def rectangle(shape,box):
    mask=np.zeros(shape,bool);x0,y0,x1,y1=box;mask[y0:y1,x0:x1]=True;return mask

def clean_cutout(frame,pose):
    source=np.asarray(frame.convert('RGB'));white=np.all(source==255,axis=2)
    labels,count=ndimage.label(white)
    border=np.unique(np.concatenate([labels[0],labels[-1],labels[:,0],labels[:,-1]]));border=border[border!=0]
    background=np.isin(labels,border)
    enclosed=white & ~background
    sizes=np.bincount(labels.ravel())
    candidates=[int(label) for label in np.unique(labels[rectangle(white.shape,EYE_REGION)]) if label and label not in border and 100<=sizes[label]<=2000]
    assert candidates, 'Known eye-white component missing'
    eye_label=max(candidates,key=lambda label:sizes[label]);eye=labels==eye_label
    assert np.all(rectangle(white.shape,EYE_REGION)[eye]), 'Eye component escapes expected head region'
    alpha=np.where(background,0,255).astype(np.uint8);rgb=source.copy()
    motif=enclosed & ~eye & rectangle(white.shape,MOTIF_REGIONS[pose])
    rgb[motif]=IVORY
    residual=enclosed & ~eye & ~motif
    distance=ndimage.distance_transform_edt(alpha>0)
    edge_flakes=residual & (distance<=2.0)
    alpha[edge_flakes]=0
    interior=residual & ~edge_flakes
    valid_paint=~white
    nearest=ndimage.distance_transform_edt(~valid_paint,return_distances=False,return_indices=True)
    rgb[interior]=source[nearest[0][interior],nearest[1][interior]]
    # Quantization made antialiased white-background fringes into tiny ivory
    # color islands attached to the silhouette. Their alpha may be connected
    # to the body, so identify color components rather than dropping body parts.
    ivory=(alpha>0) & np.all(rgb==IVORY,axis=2)
    ivory_labels,ivory_count=ndimage.label(ivory,structure=np.ones((3,3)))
    ivory_sizes=np.bincount(ivory_labels.ravel())
    boundary_distance=ndimage.distance_transform_edt(alpha>0)
    fringe=np.zeros(alpha.shape,bool);fringe_components=0
    for label in range(1,ivory_count+1):
        component=ivory_labels==label
        if ivory_sizes[label]<=16 and boundary_distance[component].min()<=1.5:
            fringe|=component;fringe_components+=1
    alpha[fringe]=0
    # Pad invisible texels with the nearest real paint, excluding white eye pixels.
    # This prevents straight-alpha bilinear sampling from introducing white fringes.
    padding=alpha==0
    paint=(alpha>0) & ~np.all(rgb==255,axis=2)
    nearest_paint=ndimage.distance_transform_edt(~paint,return_distances=False,return_indices=True)
    rgb[padding]=rgb[nearest_paint[0][padding],nearest_paint[1][padding]]
    remaining_white=(alpha>0) & np.all(rgb==255,axis=2)
    assert np.array_equal(remaining_white,eye)
    retained_nonwhite=~white & ~fringe
    assert np.all(alpha[retained_nonwhite]==255) and np.array_equal(rgb[retained_nonwhite],source[retained_nonwhite])
    assert np.all(alpha[eye]==255) and np.all(rgb[eye]==255)
    assert not np.any(np.all(rgb[padding]==255,axis=1))
    report={'pose':pose,'eye_white_pixels_preserved':int(eye.sum()),'eye_white_pixel_exact':True,'motif_white_pixels_recolored_ivory':int(motif.sum()),'edge_white_flakes_removed':int(edge_flakes.sum()),'interior_white_pixels_filled_from_nearest_paint':int(interior.sum()),'ivory_boundary_fragments_removed':fringe_components,'ivory_boundary_pixels_removed':int(fringe.sum()),'nonwhite_source_pixels_removed_as_fringe':int((fringe & ~white).sum()),'alpha_pixels_changed_from_border_only_cutout':int((edge_flakes|fringe).sum()),'opaque_white_outside_eye':int((remaining_white & ~eye).sum()),'retained_nonwhite_art_pixel_exact':True,'transparent_RGB_extruded':True,'transparent_white_RGB_pixels':0,'removed_background_pixels':int(background.sum()),'original_RGB_source_unchanged':True}
    return Image.fromarray(np.dstack([rgb,alpha]),'RGBA'),report

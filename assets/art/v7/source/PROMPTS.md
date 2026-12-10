# White-background edit prompt

Tool: built-in image generation/editing, **transparent_background=false**.

Edit target: `assets/art/v6/source/replacement_candidate.png`, actual existing eight-pose1774×887RGBA sheet, visually inspected before editing.

## Request

Precision edit, exactly two changes: replace transparent/black display backdrop with opaque purewhite#FFFFFF, uniform with no ground/shadows/gray/checkerboard/texture/borders/labels; correct every gray/blue glove-looking farhand to warm darker brown skin matching brown arms/face. Both hands bare brown human skin, not gray/blue/silver/black gloves/mittens. Nearhands retain warmbrown; farhands modest darker warmbrown such as#87513A, consistent across sheet. Explicitly correct top-left rightsidehand, top-right leftsidehand, bottom-left leftsidehand, bottom-third rightsidehand, bottom-right rightsidehand and any othergrayhand. Repaint handfills rather than relying on backdrop removal. Preserve hand outlines/positions.

Preserve everything else: all8completeposes,4×2order,2:1canvas, scale/frame registration/head/face/eyes/hair/tunic/cape palette/outlines/elbow-handgeometry/torsolean/knees/feet/heights/near-faridentity/timing. No redesign/newgait/omissions/extra frames/straightening/recentering/body changes. Hand-drawn-style wholeposes, no rig. Keep exact relative source placement and generous originalcellmargins. Same simple mutedgreentunic/crimsoncape/darkcurls/charcoalboots. One unchanged palette except hand correction. Output fullsheet on purewhite opaque backdrop, not transparent. Geometry/registration invariant; only hand fills/backdrop change.

## Actual result

1774×887RGB source saved untouched as`white_source.png`. Backdrop values are nearwhite253–255; exact-white normalization is supplied separately as`white_clean.png`. Hand fills visibly and numerically changed to warmbrown. Sourcepose overlap/centroid/bounds compared againstV6before normalization; no broad gait regeneration was performed.

White-background removal, enclosed-gap handling, edge decontamination, fixedglobalresize and sharedY−5are the user-authorized cleanup/preparation stage. They do not alter anatomical poses or interpolate motion. The gameplay/integration owner receives clean eight-frame RGBA sources for the separately requested interpolation.

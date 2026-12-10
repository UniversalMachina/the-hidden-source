# Drawn bridge-pose candidate record

Purpose: repair four specific large occlusion changes where RIFE/FILM interpolation produced duplicate arms/hands. Four new whole-body candidate drawings at250,350,650,750ms within the existing800ms loop. Original eight clean keys are untouched.

## Inputs

- Edit targets: `source/bridge_edit_targets.png`,1024×1024opaque white2×2sheet made from failed RIFE4.25midpoints15,21,39,45, each256RGBA composited on white and scaled2×into512pxcells.
- Key guides: `source/bridge_key_guides.png`,1536×1536white2×2panels showing paired before/after keys2→3,3→4,6→7,7→0. Labels are reference annotations only.
- Both inputs were visually inspected before the built-in edit request.

## Built-in image edit request

Precise hand-drawn animation bridge repair. Image1is edit target four failed midpoint figures; image2has matching before/afterkeys as motion/appearance guides, not poses to copy. Exactly four whole-body midpoint drawings in same2×2layout and identical registration on purewhite1024square. Keep midpoint head/face/hair/bodycenter/scale/costumepalette/root and approximate intermediate legs. Repair artifacts, no newgait. Exactly two connected arms/twohands/twolegs/twofeet; remove ghostarms/hands and blurred doubleboots.

Top-left250ms/key2→3: neararm halfway up/back between lowbeforearm and high bentbackafterarm, one coherent shoulder-elbow-forearm-hand chain, remove danglingbrownhand belowcape; do not retain endpointhigharmunchanged. Fararm transitions forward. Top-right350ms/key3→4: neararm halfway down from highbackswing toward next lowarm, remove ghosthandathip, preservelegrecovery. Bottom-left650ms/key6→7: neararm halfway up/back, remove extra longdanglingarm/hand and malformedreararmstreakthroughcape. Bottom-right750ms/key7→0: neararm halfway down from flightbackstroke toward nextcontact, coherentfararmarc. True halfway poses, not endpointduplicates.

Preserve same warmbrownskin on bothhands, darkroundedcurls, mutedgreentunic/redcape/charcoallegs/boots and clean flowingink/celstyle. Organic wholefigures, no puppetjoints/cutouts/skeleton. Repair redcape whereghostlimbs removed, no residualfleshpatch. Single opaque silhouettes, no trails/blur/duplicatedoutlines. No text/arrows/grid/shadows/floor/borders. Fourfullfigures insideoriginal512cells. Onlyfourbridgeposes; eightkeysunchanged. Priorities: correctlimbcount, correspondence, palette/scale/registration.

## Output and processing

Actual output1254×1254RGB saved intact at`source/bridge_candidate_white.png`. White matting uses connected/enclosed background removal and protects the four ivory-eye components; edge RGB is decontaminated against white. One common isotropic1254→512resize gives2×2atlas/256pxindividualframes, with no per-pose translation, warping or limb transforms.

Candidate paths:`frame_250.png`, `frame_350.png`, `frame_650.png`, `frame_750.png`. `anchors.json` is explicitly marked pending independent review. `endpoint_bridge_endpoint.jpg` compares every candidate directly with both original keys under the same root registration. `candidate_anchor_loop.gif` is a diagnostic held-drawing loop of originalkeys+candidatebridges at their actual times; it is not regenerated interpolation.

## Current findings / limitations

All four candidates visibly remove duplicate limbs and retain two readable arms/legs. Their suitability as true halfway arm arcs remains for independent review; some250/650arm positions favor the highbackswing endpoint. Median tunic colors are slightly brighter/greener than neighboring keys (bridge approximately60/85/74RGB, keys57–59/77–80/69–72). Skinmedians are broadlyclose, with250ms differing more from its first endpoint. Exact measurements and geometry are in`preparation.json`. Do not claim palette/identity/motion approval from removal of the extra hand alone.

Independent reviewer granted a provisional PASS for experimental interpolation: all four anatomies are coherent without duplicate hands, and the original eight keys remain untouched. The early high backswing at 250/650ms and slightly brighter green tunic remain known limitations. Gameplay may test synthesis with these anchors; final approval requires visual review of the actual interpolated cycle. This supersedes the pending status above, which records the initial handoff.

Source and generated artwork remain retained. Built-in original image editing under applicable OpenAI terms; original motion is the previously documented CC0 rgsdev reference. No desktop app/audio was launched by the art agent.

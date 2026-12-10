# Run refinement prompt record

Tool: built-in image generation. Original project references only. All three generation outputs are retained. Programmatic processing is limited to user-authorized cropping, landmark placement, uniform scaling, atlas assembly, measurement and silent previews.

## Candidate01 — source top half selected

Inputs: v2/source/direction_concept.png and v2/source/hero_source.png.

Identity-preserve production eight-frame side-view run loop of exact stylized adult Black heroine: rounded warm dark face, simple eyes, one large sculpted black cloud of curls, plain muted emerald tunic, crimson cape/tiny gold clasp, charcoal leggings/dark ankle boots. Clean ink/simple flat cel shapes, no new detail, trim, strands, jewelry, realism or costume redesign. True alpha. Requested2048×1024,4columns×2rows,512px cells, full character facing right, same scale/head/hair/torso/camera, pelvis on same vertical centerline, small gentle head bob, cohesive cape/hair follow-through, invisible common floor, generous transparent gutters. No shadow/grid/text/labels/numbers/background/weapons/VFX/watermarks. Row1 contact right forward/left back/opposing arms; down right bearing weight, left heel lifts; passing left knee forward/right pushes back; flight left reaches/right trails/both feet clear. Row2 opposite contact left forward/right back; opposite down; right passing; right flight into first contact. Near leg lighter charcoal/far darker, arms similarly depth-shaded. Eight distinct equally spaced phases, no duplicate figures, high jumping or large torso bounce.

Output1774×887RGBA. Full eight-frame candidate rejected because second half repeated near/far limb roles. Top four poses selected after independent review of final normalized sequence.

## Candidate02 — rejected targeted edit

Input: run_candidate_01.png.

Preserve exact character/design/style/scale/4×2alpha layout. Change bottom row only because it repeats top near/far roles; preserve top row. Bottom-left contact far/dark leg forward, near/light trails, near arm forward bent before chest. Next down far planted, near heel lifts, near arm forward. Passing far back, near knee forward, arms pass. Flight near reaches/far trails and feet clear, transitioning to top-left. Consistent limb depth shading, head/torso/hair nearly same location, tiny bob, no new detail. Keep full anatomical silhouettes/gutters, no text/grid/ground/shadows. Goal alternate gait rather than duplicate4poses.

Output retained as run_candidate_02.png. Rejected because near/far reversal remained inadequate. No frames from this candidate are active.

## Opposite-half03 — selected

Input: run_candidate_01.png for design only.

New square2×2atlas, four full-body right-facing poses, opposite half-cycle rather than copying reference arrangement. Near bare brown arm swings forward toward right in first two poses, elbow90degrees/fist before chest; far arm backward. Near leg light charcoal/far dark charcoal. Top-left far leg forward heel contact, near leg back toe leaving, near arm forward/far arm back. Top-right far leg planted flexed, near heel lifts, near arm begins lowering. Bottom-left far leg pushes back, near knee passes forward, near arm begins backward. Bottom-right near leg reaches/far trails, near arm back/far forward, slight flight. Exact same face/cloud curls/plain emerald tunic/crimson cape/gold clasp/dark boots and adult proportions. Requested1024×1024four512cells, full figures360px high, consistent scale/pelvis/head, generous alpha margins, no labels/grid/floor/shadows/scenery. Four coherent poses, not duplicates.

Actual1254×1254RGBA. All four poses selected as second half of final candidate. Opposite contact/down arm layering visibly improved. Passing/flight limb identity remains a documented P2 ambiguity; no perfect-gait assertion.

## Processing selection

First source top4frames scale0.415; second source4frames scale0.287, each fixed by source resolution rather than per-frame silhouette fitting. Waist-x annotated per source; ivory-eye-y detected and placed with small phase bob. Feet are not bottom-aligned. Output192px cells, root96,176,4×2atlas768×384. Native run cadence is distance-driven by200worldpixels/cycle, with14fps metadata fallback. The independent reviewer approved this correction for integration based on actual PNGs/contact sheet/metrics, with native motion remaining unverified.

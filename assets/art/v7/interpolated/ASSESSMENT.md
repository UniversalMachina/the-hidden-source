# V7 interpolation experiment — limited comparison result

## Latest result: bridge-assisted experimental comparison

`v7_bridged/` is approved **only for experimental comparison**, not production or native selection. Its metadata status is `experimental_review_only`; the native prototype stays on the clean eight source poses.

Four independently reviewed bridge drawings at250,350,650,750ms reduce the sparse-pose occlusion ambiguity. RIFE4.25 then synthesizes only between adjacent anchors. The output retains all eight original keys and four bridges pixel-for-pixel, with36 synthesized samples for48 total frames over800ms. Exact rational scheduling preserves the global60fps timeline and the750→800ms loop segment. See `v7_bridged/validation.json`, `focused_intervals.jpg`, and `contact_sheet.jpg`.

Independent review found the duplicated rear-arm defect substantially resolved, but some hand/leg smear, early backswing timing, and greener/brighter tunic pulses remain. This is a limited improvement suitable for an honest comparison, not a fully clean animation or production approval. No further model experiments were performed after this decision.

Reproduce the candidate (the tool resets metadata to pending review):

```powershell
python tools/art/interpolate_run_v7.py --source assets/art/v7/clean/animations.json --anchors assets/art/v7/bridges/anchors.json --output assets/art/v7/interpolated/v7_bridged
```

Downloaded model directories are ignored by Git and each contains `.gdignore` to prevent Godot import/export. The script creates these exclusions when invoked. Small dependency licenses and provenance remain tracked under `dependencies/`.

## Earlier unbridged experiment: rejected

The corrected V7 source artwork passed its separate extraction/color review. These neural in-between candidates did **not** pass visual review and are not selected for a playable scene or game.

## Implemented and verified

- `tools/art/interpolate_run_v7.py` runs Practical-RIFE4.25/4.26 using CUDA, with five synthesized frames between each source pair, including7→0.
- Both corrected-source candidates contain48RGBA256px frames, with a total800ms cycle at60fps. The eight original RGBA poses are pixel-identical at indices0,6,12,18,24,30,36,42 (times0,100,…700ms).
- RGB is composited onto white for optical-flow prediction. Alpha is an auxiliary fourth channel warped by the same learned flow and occlusion mask; white is removed algebraically afterward. Pale costume/eyes are not color-keyed away.
- Source poses and synthesized frames are identified individually in `validation.json`. Source poses remain the source of truth.
- `final_validation.json` checks original-pixel identity, full cycle duration, sizes and transparent outer borders. These checks do not imply acceptable anatomy or motion.

## Observed failures

Gameplay engineer and independent reviewer inspected ordered contact sheets and the difficult crossing/loop regions. RIFE4.25/4.26 create two rear-arm/hand paths around output39 (source6→7). Outputs15 and45 retain partial limbs, trails, or abrupt topology changes. Face/hair are relatively stable, but the extra limbs are material defects. Scale0.5,1,2 did not resolve them. Corrected V7 hand colors do not fix the sparse-pose occlusion ambiguity.

A bounded FILM Style alternative test also failed on source2→3,6→7,7→0: hands disappear and feet/cape smear. Evidence is `v7_film/film_probe.jpg`; this is an opaque diagnostic, not an RGBA candidate. Quarter/midpoint samples expose the failure without synthesizing a full replacement atlas.

No unbridged interpolated candidate is approved or integrated. The honest fallback is the corrected eight held source drawings, retaining their original100ms exposures. Clean higher-rate motion would need authored crossing in-betweens before interpolation is reconsidered.

## Reproduction

```powershell
python tools/art/interpolate_run_v7.py --source assets/art/v7/clean/animations.json --output assets/art/v7/interpolated/v7_rife425
python tools/art/interpolate_run_v7.py --source assets/art/v7/clean/animations.json --model-dir assets/art/v7/interpolated/tooling426/RIFEv4.26_0921 --model-version 4.26 --output assets/art/v7/interpolated/v7_rife426
python tools/art/interpolate_run_v7.py --source assets/art/v7/clean/animations.json --output assets/art/v7/interpolated/v7_film --film-probe
```

Re-running creates pending-review metadata; it does not override the rejection recorded here. GIF previews alternate20/10/20ms because GIF only supports centisecond delays; each total cycle remains800ms. The48-frame PNG sequence/atlas is the exact60fps artifact.

## Tool provenance

- Practical-RIFE4.25 downloaded from the official author's linked Google Drive model archive. 4.26 downloaded from the author's `hzwer/RIFE` Hugging Face archive. The official Practical-RIFE README explicitly applies the project's MIT license to linked trained models. Full license texts, URLs and weight SHA256 hashes are in tracked `dependencies/rife425/` and `dependencies/rife426/`; downloaded model directories are ignored by Git.
- FILM is Google Research's Frame Interpolation for Large Motion; the tested TorchScript file comes from the `dajes/frame-interpolation-pytorch` port author's v1.0.2 release. This port is explicitly unofficial and Apache2.0 licensed. Its source/model URLs, license text and SHA256 are in tracked `dependencies/film/`; the downloaded model is ignored by Git.
- No paid service, visible application, audio playback, or full-game modification was used.

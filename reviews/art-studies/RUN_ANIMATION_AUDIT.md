# Running animation audit — version 0.3 work

Reviewer `/root/reviewer`, independent visual/gameplay and technical passes. Scope: improve running smoothness while preserving the user's simple v2 silhouette style. No visible native game launch or audio playback is permitted in this work session. Static sprite inspection, silent previews and headless behavior tests are allowed; they do not establish rendered human play feel.

## Baseline evidence

Inspected actual `assets/art/v2/characters/gerly/contact_sheet.jpg`, eight individual run PNGs, frames.json and `scripts/holiday/player.gd`. All run frames have common scale 0.740088 and 192×192 cells with nominal feet pivot (96,176). The v2 normalization centers each complete alpha silhouette, including the changing cape and limbs, then places every pose's lowest pixel at y176.

An independent pixel measurement selected opaque warm skin pixels in the upper 65px of each frame (to isolate the face rather than hands/cape). Face-mask centroid x for run 0–7: **122.17,125.35,121.36,112.95,114.42,119.13,120.29,113.32px**. This is a reproducible silhouette-alignment proxy, not an inferred exact skeletal joint. The horizontal range is 12.40 source pixels, or approximately 6.32 logical gameplay pixels at the runtime 0.51 scale. The run 2→3 shift is 8.41 source pixels. The shared pivot and fixed runtime offset do not cancel this shift.

## Baseline findings

| ID | Severity | Evidence | Correction and acceptance |
|---|---|---|---|
| RUN-01 | P1 | Whole-silhouette centering produces measured 12.40px horizontal face-anchor range across the eight frames. Cape extension changes the normalization offset even when body position should remain steady. | Anchor poses to explicit torso/pelvis landmarks with one consistent scale. Quantify remaining horizontal landmark range and inspect a silent loop; no abrupt anatomical translation at phase boundaries. |
| RUN-02 | P2 | Every pose's lowest alpha pixel is forced to the same floor, including visibly tucked/airborne leg poses. The contact sheet includes adjacent wide-extension poses and limited near/far leg distinction. | Preserve a meaningful contact/down/passing/up rhythm and opposite-leg half cycles. Flight poses may lift both feet; contact poses must align to the common ground. Review phase order, not just frame count. |
| RUN-03 | P2 | Run cadence is time-based 14fps, eased to at least 55% even at low speed. `_animation_rate` is shared with non-run states. | Make gait advancement consistent with actual movement/stride; stationary or blocked characters must not walk. Non-run action timing must not inherit slow-run cadence. Test stopping, start, reversal, platform riding and attacks. |
| RUN-04 | P2 | Landing holds one crouched pose for 0.10s even at 350px/s, moving 35 world pixels during that pose. Facing flips on requested direction before residual momentum reverses. | Use purposeful short moving-landing and reversal transitions without changing responsive movement physics. Test phase continuity and avoid obvious reverse-facing glide. |
| RUN-05 | P2 rendering risk | Baseline player animation updates on 60Hz physics, interpolation is disabled, camera/finale motion is in render processing and moving terrain is drawn from raw body coordinates. | Integrator is implementing consistent physics interpolation and teleport resets. Verify settings/transform ownership headlessly; high-refresh visual smoothness remains unverified without native rendering. |

## Style and quality acceptance

- Keep rounded loose curls, simple eyes, flat muted green tunic, plain red cape and boots. Do not reintroduce v1 miniature fabric detail, ornate trim or realistic rendering.
- Preserve heroine scale and silhouette relative to the other v2 states. A new run atlas must not become a different character or grow/shrink at idle/run boundaries.
- Use transparent uniform cells, unclipped limbs/cape and documented body/ground anchors. Torso stability must be measured separately from cape extent.
- Review actual pose order and the loop boundary. Extra interpolated frames or numerical tests alone cannot repair incorrect anatomy or gait.
- Exercise run startup, low-speed movement, full speed, stopping, reversal, moving landing, attack, dash, airborne transitions and respawn with actual engine tests.
- Re-run gameplay, integration and expanded-route checks after playback/interpolation changes. Retain the established physics capability unless a separately justified change is required.
- Clearly label silent sprite loops and offline compositions as previews, not native gameplay recordings. Do not claim high-refresh smoothness, polished human feel or final gift approval from headless tests.

**Baseline verdict: FAIL for the requested smooth-running refinement because RUN-01 is a concrete asset-alignment defect.** Core movement correctness remains passed from prior reviews. Art/gameplay/integration owners have been notified; this report will record independent correction verification when revised artifacts arrive.

## Playback and interpolation correction pass

Independently read revised player.gd, main.gd, presentation.gd, platform_visual.gd, project settings, animation_test.gd, presentation_test.gd and interpolation_probe.gd. Ran actual Godot 4.5.1 with `--headless --audio-driver Dummy --fixed-fps 60`:

- **17 animation checks passed, zero failures.** Slow movement covered 140px with 5 pose changes while full speed covered 700px with 28 changes. Run phase follows displacement, subtracting platform carry distance. Idle/run thresholds have hysteresis. Timed attack traces match exactly after idle versus slow running. A brief attack preserves underlying run phase without changing travel. Moving landing resumes gait immediately; stationary landing retains its pose. Combat aim remains immediate while run art follows actual travel during reversal. Stationary cinematic run no longer walks in place; 52px/s cinematic movement uses slower cadence.
- **10 presentation checks passed, zero failures.** Project interpolation is enabled; player, follow target and camera update in physics order. Respawn propagates interpolation reset and snaps the camera. Follow motion is monotonic and pauses. Moving terrain is a child at its body's origin and inherits interpolation. Cinematic motion supplies actual speed.

RUN-03 and RUN-04 behavior corrections pass this headless scope. RUN-05 configuration/lifecycle corrections pass; native high-refresh visual quality remains unverified. RUN-01 asset correction and RUN-02 gait-phase quality still await final art review. The runtime now reads a JSON animation contract; final package checks must verify that contract and its atlas were exported, because source-only success is insufficient for FileAccess-loaded metadata.

First art candidate was independently rejected: its second row substantially repeated the same near-leg/arm arrangement rather than establishing a clear opposite-foot half-cycle. The art owner reported a similarly unsuccessful targeted second edit and is taking one final focused pass; a documented landmark correction is preferable to silently shipping inconsistent regenerated anatomy.

## Final chosen asset correction

Independently viewed `assets/art/v3/run/contact_sheet.jpg`, its v2 idle/run comparison, individual final PNGs and anchors.json. The selected atlas combines the first candidate's first four poses with the third focused opposite-half source. The unchanged simplified loose curls, plain green tunic, red cape and dark boots remain cohesive with v2. Runtime scale is comparable; the run has a natural forward lean rather than a new detailed character treatment.

Independently measured actual pixels using a separate ivory-eye color mask: v2 horizontal landmark range **12.610px**, v3 **3.760px** in the 192px source cells. At 0.51 gameplay scale this is approximately **6.43px →1.92px**, a roughly 70% reduction. The art owner's slightly different threshold reports 12.4→3.616px; both methods support the same improvement. This measures sprite landmark drift, not whole-game perceived smoothness.

All final frame alpha bounds remain inside their cells. Bottom coordinates are **175,175,175,163,174,176,176,160**, relative to ground pivot 176: contact/down poses stay within 0–2 source pixels of ground, while flight poses have 13/16 source pixels of clearance. The body uses explicit waist/eye alignment instead of recentering the changing cape. Near/far arm ordering in the opposite contact/down half is improved over the rejected repeated row.

**RUN-01 resolved: PASS for the measured asset-alignment correction and integration.** RUN-02 remains a **P2 limitation**: passing/flight limb identity is not perfectly differentiated, and no native motion review has established planted-foot accuracy or fully polished gait. Eight frames are not represented as eight independently verified anatomical phases. The selected correction is accepted within this documented scope; it is not a final rendered-animation or gift-quality pass.

## Final source and export checks

After the final v3 JSON contract was activated, the independent reviewer ran all suites once in real Godot with headless Dummy audio:

| Suite | Result |
|---|---|
| animation_test.gd | 23 checks, zero failures; actual v3 JSON/texture/grid logged |
| presentation_test.gd | 10 checks, zero failures; interpolation configuration/lifecycle |
| gameplay_test.gd | 31 checks, zero failures; existing movement capability preserved |
| integration_test.gd | 27 checks, zero failures; progression/save/menu behavior preserved |
| all_levels_playthrough.gd | All three input-driven routes passed, 36 stars, three chapel lanterns, zero respawns, 297.17 simulated seconds |
| exported_animation_contract_test.gd | 10 checks passed against source resources and then exported EXE/PCK |

Additional final animation tests cover actual wall blocking, stationary moving-platform riding, fresh run contact restart, metadata atlas selection and low analog action direction. The gameplay owner corrected a low-axis facing mismatch without changing speed/gravity/jump constants; the independent 23-check run verifies it.

Version 0.3 exported EXE independently passes **23 animation checks** and **10 contract checks**, with explicit exit 0. The contract test confirms both JSON files, v3 run texture, 4×2 grid of 192px cells, feet pivot, v2 idle/attack restoration and all frame IDs in bounds. Source JSON export filters were inspected. The first external presentation run found a test-harness-only dependency on an intentionally excluded test helper; it was stopped, the test owner corrected its relative helper path, and the independent packaged rerun passed all 10 checks with exit 0. No production code changed for this test correction.

Tested 0.3 EXE SHA-256: `72FC61FBC0D53014E2DE84B119E7E7EB1EA5FC53A42E57DE10B547457A735CB4`.

Tested 0.3 PCK SHA-256: `AC34D00FFCB9BC5C827D0693A132085E11D73651CD50274A174FF05DD101AE25`.

**Scoped verdict: PASS for the requested measured alignment, playback and interpolation implementation improvements.** Residual P2 phase ambiguity and native rendered/human-feel verification remain open. No visible native window or audio was launched during this audit.

Final packaged traversal follow-up: independently ran `tests/holiday/all_levels_playthrough.gd` as an external script against the exact version0.3 EXE/PCK above, headlessly with Dummy audio and fixed FPS60. All three actual-input routes, all36stars, three lanterns and finale passed with zero respawns,297.17simulated seconds and exit0. Evidence: `reviews/holiday/RUN03_PACKAGE_ROUTE_LOG.txt`. This confirms the exported build retains traversal behavior after physics/interpolation changes; it remains an automated knowledgeable route, not a human pacing or rendered quality test.

# Revised visual direction — independent precheck

Reviewer `/root/reviewer`, role G, 2026-12-10. Inspected actual `assets/art/v2/source/direction_concept.png` and current `scripts/holiday/main.gd`; no visible application was launched and no audio was played. User's latest preference supersedes the original title/HUD-heavy treatment. This concept is not a game screenshot.

**Verdict: PASS for revised concept direction and production, not M3 integrated visual approval.** No P0/P1 defect identified in the concept itself.

The revised heroine uses rounded, simplified shapes, a strong dark-hair silhouette, red cape, restrained green outfit and clear facial expression. Environment depth comes from distinct dark foreground leaves, muted blue coastal layers and a few warm lamps/windows. The illustrated stone edge is legible. The design materially departs from the initial detailed painted sprites and flat gold-tile presentation. No obvious borrowed Hollow Knight character, mask or insignia is present in the inspected concept; this is visual inspection, not comprehensive originality certification.

## Findings

| ID | Severity | Evidence | Correction / acceptance |
|---|---|---|---|
| V2-01 | P2 readability risk | Dark hair/boots and dark rock/foreground share low values in the concept. | Production compositions must preserve heroine silhouette via background value separation and restrained edge light. Inspect at actual gameplay scale. |
| V2-02 | P2 documentation drift | docs/art-studies/ART_DIRECTION.md still binds the v1 ponytail/bow/gold-blue trim reference and old presentation rules. | Update the current style bible and preserve v1 records as history. Creative owner notified. |
| V2-03 | P2 unverified animation | New sheet is planned as24 poses with8 run frames; concept cannot demonstrate smooth motion. | Inspect actual production frames, pivot/scale validation and playback evidence when available; do not equate frame count with quality. |
| V2-04 | P1 replay flow | Current `_ready()->continue_game()` loads finished progress straight into finale. Credits' Return to journey invokes `show_title()->continue_game()` and returns to finale; restart is reachable only through pause in play, while Escape ignores finale/credits. | Add a clear replay/new-journey route after completion with appropriate confirmation, and verify finished-save relaunch to fresh game headlessly. Root notified. |

Source review confirms main now starts directly in the journey, removes chapter/title cards and persistent control banner, shows only small health marks/star count plus contextual prompts, and keeps full controls in pause settings. This supports the requested interface reduction, but actual revised HUD composition has not been rendered for review.

Earlier technical findings: source now uses player body center and `enemy.contact_center()` for contact; finale sets `player.presentation_animation` instead of fighting the regular animation selector. These are promising code corrections requiring runtime verification. Earlier screenshot text overflow and character scale/facing fixes require new evidence, not acceptance by description.

M3 remains open. All further execution must stay headless during the user's workday, with no visible game or audio playback. Missing board/photographs still leave direct fidelity and likeness unverified.

## Production-sheet and regression follow-up

Viewed `assets/art/v2/characters/gerly/contact_sheet.jpg` containing24 poses:4 idle,8 run, jump/fall/land/double-jump/dash,3 attack,hurt and3 victory. Character costume, hair mass and facial design are consistent with the new concept. Programmatic inspection of frames.json and actual192×192 PNG alpha bounds confirms every pose ends at foot y176 with no source-edge clipping; run frames share scale0.7401. Their hair-top positions vary from18–26px, a modest8px source-cell range; this does not establish smooth gait or planted-foot motion. No P1 static production-sprite defect identified. **PASS for provisional v2 sprite integration; motion remains unverified.**

V2-04 replay P1 is resolved. Independently reran24 integration checks and7 reviewer regressions, including saved-completion relaunch and the actual credits replay-button callback. Contact-center and cinematic-animation corrections also pass the reviewer regressions. These are headless behavior checks, not rendered visual acceptance.

Provisional content authoring may continue at the lead's explicitly documented discretion while desktop rendering is unavailable under the user's constraint. This report does **not** mark the mandatory full M3 rendered-quality gate passed, assign an unsupported8/10 animation score, or approve a finished gift release.

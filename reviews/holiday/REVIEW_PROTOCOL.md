# Independent review protocol

Reviewer: independent agent `/root/reviewer`, carrying out separate technical (F) and visual/gameplay (G) passes. Implementers do not approve their own artifacts. Reviews are evidence-based; an absent artifact or unavailable input is never counted as a passing test.

## Milestone gates

1. **Design:** inspect GAME_DESIGN, ART_DIRECTION, CULTURAL_REFERENCES, ARCHITECTURE, ASSET_MANIFEST, TASKS and AGENT_RESPONSIBILITIES. Check feasibility, controls, pacing, cultural claims, scope and acceptance criteria.
2. **Core:** inspect movement/combat source and actual test results. Verify jump buffering, coyote time, jump release, double jump reset, dash reset, damage cooldown, recovery, collectibles and checkpoint persistence.
3. **Vertical slice:** inspect a rendered playable section and animation/contact sheets. Test readability, movement, collision, audio/settings and progression. Reference fidelity cannot be evaluated without the missing board.
4. **Content:** inspect each handcrafted level and its reachable route; evaluate variation, checkpoint intervals, mandatory collectible reachability and finale trigger.
5. **Polish:** inspect full-playthrough evidence, frame pacing, camera, transitions, UI, sound and known issues.
6. **Windows:** inspect export files, package contents, standalone launch/relaunch evidence, save/load and runtime logs.

Each review records scope, exact artifacts, findings, severity, evidence, correction, acceptance and verdict. P0 blocks playability or delivery. P1 is a major gameplay, visual or usability defect. P2 is a noticeable quality issue. P3 is optional. P0/P1 defects must be corrected and independently rechecked before release. Limit correction rounds to three per milestone, then escalate unresolved issues to the lead.

## Evidence restrictions

- Source inspection can establish that code exists; it cannot establish animation quality, responsiveness, enjoyable pacing or audio quality.
- A screenshot can establish static composition; it cannot establish smooth animation, collision behavior or controller support.
- A successful export does not establish standalone launch, progression or dependency independence.
- Scores describe observed work. Unavailable evidence is marked unverified, never replaced by an invented score.
- The supplied brief refers to a board, but no image attachment was supplied. Gerly's likeness and direct board fidelity remain unverified.

## Release matrix

Actual results will be entered in docs/holiday/QA_REPORT.md, with paths to evidence. Required coverage: launch; new game; move/jump; double jump/dash; combat/damage; enemy behavior; collect; checkpoint; fall/respawn; transitions; pause/settings; keyboard; controller when present; window/fullscreen/resolution; save/load; ending; credits; exit; packaged relaunch. Include screenshots from all three levels and finale. Record whether a test was manual, automated integration, source inspection or unverified.

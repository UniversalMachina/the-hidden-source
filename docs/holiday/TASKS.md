# Production backlog and quality gates

Statuses: planned / in progress / evidence ready / independently passed / blocked. A status changes only when its artifacts and review exist.

| Milestone | Owner responsibilities | Deliverables | Acceptance and dependency | Status |
|---|---|---|---|---|
| M1 Design | A creative; lead architecture/coordination; C art inventory; G independent design audit | GAME_DESIGN, ART_DIRECTION, CULTURAL_REFERENCES, architecture, ownership, manifest and this backlog | Actual reference absence disclosed; feasible scope; review names concrete issues; design accepted before production | Independently passed for provisional production; reviews/holiday/M1_DESIGN_REVIEW.md |
| M2 Core | B movement/combat; D route audit; F technical audit | Modular player, enemies, pickups, checkpoints, small test map, results | Runtime checks run/jump/double jump/dash/attack/damage/fall/recovery; no P0/P1 | Movement fit independently passed; see M2_LEVEL_DESIGN_REVIEW and M2_TECHNICAL_REVIEW; latest integration checks separate |
| M3 Coastal slice | C assets; D map; E UI/audio; G visual/play audit | V2 graphic art, normalized sprites, minimal HUD, direct gameplay, silent headless checks | V2 concept/hero static precheck accepted; full native rendering/audio/play gate cannot run under current no-launch/no-sound instruction | Full M3 deferred; lead explicitly permits provisional content production, not gift-release approval |
| M4 Chapters | D levels; B reachability audit; C assets; G visual review | Expanded coast22k, forest24k, chapel23k; twelve stars/ten required, six moving ledges total, three final lanterns | Reachable required stars, safe checkpoints, reliable exits and finale, independent per-level evidence | Authored data and v2 art complete; input-driven three-level traversal passed with 36 stars, three lanterns and zero respawns; final independent rerun recorded in QA_REPORT |
| M5 Polish | E presentation; B fixes; F/G independent verification | Full playthrough results and visual rubric | Real interaction, save and progression checks; human first-time pacing and visual polish | Headless checks passed; native visual, hardware, audio and human acceptance deferred |
| M6 Release | Lead export; F independent packaging review | Source, standalone x64 review folder/ZIP, icon, instructions, QA and limitation report | Native package runs headlessly and contains runtime files/licenses; final rendered gift approval separate | Windows development build exported and independently checked; archive audit recorded in QA_REPORT |

## Priority implementation order
1. Establish actual Godot version, project import and clear file ownership. Obtain independent M1 review.
2. Build movement and recovery before decorating; test a forgiving route with reusable components.
3. Replace rejected v1 art/UI with v2 graphic silhouettes, layered atmosphere and direct play. Use static inspection and silent headless tests only during workday; no desktop game launch or audible playback.
4. Under explicit provisional gate, expand coast and add forest/chapel using proven components. Preserve first8coastal star placements and first8200px geometry. Audit new geometry and update old exit-based tests. Full M3 remains deferred.
5. Validate full progression, input focus, save data and settings; tune density and duration from real playthroughs.
6. Export and audit artifacts when ready. Native launch/audio acceptance must wait until the user lifts the workday constraint. Archive only with honest development status while release gates remain unverified.

## Known gaps at design handoff
- Actual visual reference board and photographs absent: art fidelity/likeness cannot be verified.
- No personal memories, anniversary date or fiancé appearance supplied: do not invent them.
- Original automated coast route was approximately32seconds/7stars. Expanded data is intended to address this major pacing gap;10–20minutes remains unverified and cannot be inferred from length.
- Native visual/audio acceptance, controller hardware, first-time play duration and rendering performance remain unverified under current workday constraints. Windows package execution was independently verified headlessly.
- Actual v2 generated assets were statically inspected. In-game animation quality and complete rendered appearance still require visual playtesting.

Each review report must state severity (P0–P3), evidence, correction, acceptance criteria and verdict. Implementers fix their own findings; independent reviewers verify the correction. Maximum three focused rounds before unresolved issues go to the lead. An archive may be labeled a development build if a release gate remains unsatisfied; never call such a build the finished gift.

## 0.3 requested running audit

Dedicated asset, gameplay and independent review passes found and corrected body alignment drift, speed-inconsistent gait cadence, animation interruption resets, reverse-facing glide and frozen moving landings. A dedicated v3 atlas preserves the simple v2 direction, while other states continue using v2. Camera/player/platform interpolation and teleport resets were added without retuning movement or level data. Actual evidence and residual gait/native-motion limits are recorded in `reviews/art-studies/RUN_ANIMATION_AUDIT.md`. The 0.3 review package contains the updated silent preview and preserves prior 0.2 ZIPs.

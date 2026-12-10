# Production backlog and quality gates

Statuses: planned / in progress / evidence ready / independently passed / blocked. A status changes only when its artifacts and review exist.

| Milestone | Owner responsibilities | Deliverables | Acceptance and dependency | Status |
|---|---|---|---|---|
| M1 Design | A creative; lead architecture/coordination; C art inventory; G independent design audit | GAME_DESIGN, ART_DIRECTION, CULTURAL_REFERENCES, architecture, ownership, manifest and this backlog | Actual reference absence disclosed; feasible scope; review names concrete issues; design accepted before production | Independently passed for provisional production; reviews/M1_DESIGN_REVIEW.md |
| M2 Core | B movement/combat; D route audit; F technical audit | Modular player, enemies, pickups, checkpoints, small test map, results | Runtime checks run/jump/double jump/dash/attack/damage/fall/recovery; no P0/P1 | Movement fit independently passed; see M2_LEVEL_DESIGN_REVIEW and M2_TECHNICAL_REVIEW; latest integration checks separate |
| M3 Coastal slice | C assets; D map; E UI/audio; G visual/play audit | V2 graphic art, normalized sprites, minimal HUD, direct gameplay, silent headless checks | V2 concept/hero static precheck accepted; full native rendering/audio/play gate cannot run under current no-launch/no-sound instruction | Full M3 deferred; lead explicitly permits provisional content production, not gift-release approval |
| M4 Chapters | D levels; B reachability audit; C assets; G visual review | Expanded coast22k, forest24k, chapel23k; twelve stars/ten required, six moving ledges total, three final lanterns | Reachable required stars, safe checkpoints, reliable exits and finale, independent per-level evidence | Provisional data ready; author coordinate check passed36supported stars/22grounded checkpoints/max200px gaps; independent runtime integration review pending |
| M5 Polish | E presentation; B fixes; F/G independent verification | Full playthrough results and visual rubric | Test listed controls, transitions, settings, saves, corruption recovery, credits and exit; first-time duration measured; P0/P1 fixed and rechecked | Planned |
| M6 Release | Lead export; F independent packaging review | Source, standalone x64 release folder/ZIP, icon, screenshots, instructions, QA and limitation report | Launch/relaunch packaged executable without dev dependencies; save works; completion works; all required runtime files present | Planned |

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
- Native visual/audio acceptance, controller hardware, first-time play duration, performance and Windows package execution remain unverified under current workday constraints.
- Generated art and production animation quality need visual inspection; initial source prompts are not assets.

Each review report must state severity (P0–P3), evidence, correction, acceptance criteria and verdict. Implementers fix their own findings; independent reviewers verify the correction. Maximum three focused rounds before unresolved issues go to the lead. An archive may be labeled a development build if a release gate remains unsatisfied; never call such a build the finished gift.

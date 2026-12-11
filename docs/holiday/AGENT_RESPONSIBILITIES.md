# Responsibilities and gates

The lead integrates, owns architecture, project configuration, main scene, world presentation, UI, audio, save system, test harness and packaging (role E).

| Responsibility | Delegated owner | Exclusive files | Independent acceptance |
|---|---|---|---|
| A Creative direction | creative | docs/holiday/GAME_DESIGN.md, docs/art-studies/ART_DIRECTION.md, docs/holiday/CULTURAL_REFERENCES.md, docs/holiday/TASKS.md | reviewer G reviews actual docs before production |
| B Gameplay | gameplay assignment after design | scripts/holiday/player.gd, scripts/holiday/enemy.gd, scripts/holiday/moving_platform.gd | reviewer F + level designer D inspect and test |
| C Art and asset engineering | art | assets/art, art tools, docs/art-studies/ASSET_MANIFEST.md | reviewer G views images and consistency |
| D Level design | creative after design gate | data/levels.gd | B + G review actual coordinates/gameplay |
| E UI/audio/polish | lead | scripts/holiday/main.gd, presentation.gd, audio.gd, assets/audio, scenes, tests | G reviews captures and interaction |
| F Technical review | reviewer technical pass | reviews, docs/holiday/QA_REPORT.md, docs/holiday/RELEASE_CHECKLIST.md | source, real logs and package evidence |
| G Visual/gameplay review | reviewer distinct visual pass | reviews | captured frames, assets and gameplay evidence |

Four concurrent agent slots require sequential responsibility assignments. Roles F/G share an independent reviewer context but perform separate documented passes. No implementer is sole approver. Shared checkout uses exclusive file ownership; cross-owner corrections requested and serialized. No agent commits another agent's unfinished files.

Milestones: M1 design → independent design gate; M2 movement arena → technical and gameplay audit; M3 coast slice → visual audit; M4 remaining content → per-level review; M5 complete playthrough/polish; M6 Windows package → independent release audit. P0/P1 findings block final-release designation. At most three focused correction rounds per milestone before escalation to lead. Missing reference board/photos blocks fidelity/likeness acceptance, not provisional engineering. Scores must cite real evidence, never fabricated passes.

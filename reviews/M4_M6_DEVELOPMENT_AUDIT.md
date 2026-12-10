# Expanded levels and Windows development package audit

Reviewer `/root/reviewer`, roles F/G, 10 December 2026. Final package files inspected under `build/LoveLoves`. No visible window or audio playback was used.

## Expanded-route review

Read actual `data/levels.gd`, `tests/all_levels_playthrough.gd` and the one-way moving-platform correction. The route harness uses real Godot Input actions after a normal spawn; it reads authored platforms to choose launch/landing points, waits for physics, collects by normal overlap and activates lanterns/exits with InputEventAction. It does not teleport through the route, seed collected stars, suppress contact damage or change movement constants. It is an automated knowledgeable route, not a human playtest.

Independently ran the source harness and then the same external harness against the **exported executable and PCK**. Both passed all three routes with 12 stars per level, all three chapel lanterns, every exit and final garden transition. No respawns. Visited 38 coastal, 35 forest and 34 chapel upper platforms. Simulation times: coast 96.65s, forest 101.62s, chapel 98.17s; total including transitions 297.17s. The fixed-FPS run accelerated wall time and cannot establish 60FPS rendering performance or first-time human duration.

The gameplay engineer found a moving-platform underside obstruction during the forest route. Owner corrected moving-platform colliders to one-way, matching elevated static ledges. Reviewer independently reran **31 core checks, zero failures**, including jumping through the underside and landing on top. The complete expanded route then passed, independently verifying the correction. No P0/P1 route blocker remains in this tested route.

## Final exported package

EXE SHA-256: `8E24FA790D6E740BACF9E70222A8BBA5BB96ADCAA0C7D0FFA45C15EC9B939F25`

PCK SHA-256: `AB60B5617D8D3826ECCFA9E71B3E063367E2025E6015B37081BAE056727A9006`

Confirmed x64 PE machine 0x8664, product name, version 0.2.0.0 and embedded original star icon. The folder includes EXE, PCK, READ-ME-FIRST, Godot MIT/copyright notices, both font licenses and original-asset usage notice. README explicitly identifies a development review build, silent defaults and remaining rendering/controller/performance limitations.

Independently executed the final EXE from its own folder with `--headless --audio-driver Dummy --fixed-fps 60`, using external test scripts that load game resources from the PCK:

- Expanded actual-input routes: pass; `FINAL_PACKAGE_ROUTE_LOG.txt`.
- Three-level integration: 27 checks, zero failures, exit 0; `FINAL_PACKAGE_INTEGRATION_LOG.txt`.
- Independent reviewer regressions: 7 checks, zero failures, exit 0; `FINAL_PACKAGE_REGRESSION_LOG.txt`.

The tests use explicit failure counts and exit statuses. Earlier smoke used release-stripped asserts; the owner also replaced those with explicit failure handling. Packaged repeated launch, saved-completion reload and replay were verified. Final ZIP integrity is a separate last packaging check.

## Static art and limitations

Viewed actual v2 heroine/props contact sheets, coast scenery and transparent midground, rainforest/waterfall, chapel and garden. The chapel's cross/stained glass remain intact scenery; the garden has two peaceful doves. Character and scenery use consistent simplified dark silhouettes, muted teal depth and restrained warm light. No P1 static asset defect found. Source changed fiancé scale/facing and shortened finale text, but revised native composition still requires rendered review. Long repeated terrace patterns and the approximately five-minute knowledgeable automated route leave first-time pacing/enjoyment unverified.

**Verdict: PASS for expanded-route logic and native Windows development package behavior. NOT APPROVED as a finished gift.** The latest no-window/no-audio instruction prevents the native visual/audio acceptance work; M3 rendered quality, M5 human playthrough, hardware controller, display switching and 1080p performance remain open. Static artwork and headless results cannot close those gates.

Final checkpoint follow-up: activation now uses a narrow vertical column above each safe ground checkpoint. Independent final-package integration passed 27 checks, including upper-route activation, and actual routes finish with last checkpoint indices 7/6/6. P2 long retraversal risk from bypassed upper-route checkpoints is resolved.

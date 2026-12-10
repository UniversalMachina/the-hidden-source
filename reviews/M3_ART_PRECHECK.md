# M3 static-art precheck

**Superseded visual direction:** The user rejected the initial art/UI and requested a more stylized, original platformer direction with minimal titles/instructions and smooth movement. The M3 gate is reset. The initial asset integration precheck below is historical evidence, not approval of the revised look or authorization to continue producing the old direction. Future testing is headless only during the user's workday; no visible game launch or audio playback.

Reviewer `/root/reviewer`, role G. Date 2026-12-10. This is a static asset review, not the integrated vertical-slice gate.

Viewed `assets/art/characters/gerly/contact_sheet.jpg`, `assets/art/props/contact_sheet.jpg` and `assets/art/backgrounds/coast.png`. Read normalization script, frame metadata, runtime animation map and manifest. Independently inspected actual image dimensions and alpha channels with Pillow: reference1536×1024 RGBA alpha0–254; source hero1254×1254 RGBA alpha0–255; runtime atlas768×768 RGBA alpha0–255. Frame metadata records 192px cells, foot pivot(96,176), no source-edge touches and a common scale except a negligible victory fit adjustment.

## Findings

| ID | Severity | Evidence | Correction / acceptance |
|---|---|---|---|
| ART-01 | P2 metadata, resolved | Manifest originally listed source hero1280×1280; actual file and frames.json are1254×1254. | Art owner corrected to1254×1254; reviewer reread manifest and verified correction. Runtime output was unaffected. |
| ART-02 | P2 animation risk | Run has four frames but limited opposite-leg silhouette differentiation; idle frames are subtle. Named jump/fall/land/double/dash/hurt states use single poses. | Review real playback at gameplay scale. If stilted, improve pose rhythm or production frames; do not assign8+ animation from stills. |
| ART-03 | P2 integration risk | Fiancé source faces right. Finale composition places him opposite approaching heroine. | Flip appropriately during integration so the couple face one another. |
| ART-04 | P2 input limitation | Missing reference board and personal photographs. | Keep fidelity and likeness unverified. |

## Static assessment

Heroine preserves complexion, dark ponytail, red bow/scarf, gold-edged green tunic and boots across poses. Individual poses are expressive and complete, with no obvious cut limbs or labels. Coast image has restrained moonlight, warm windows, water reflection and tropical silhouettes with open gameplay contrast space. Props share a painted style and separate platform modules from actors, foliage and distant scenery. Collectible silhouettes are readable. Fantasy enemies are explicitly invented and not represented as folklore. No copied game character identified from the inspected artwork; this is visual inspection, not exhaustive plagiarism clearance.

**PASS for provisional static-art integration.** Actual animation, terrain tiling, collider alignment, camera, lighting, HUD legibility and gameplay remain to be inspected in rendered captures and runtime. Full rubric is not yet scored because integrated evidence is absent.

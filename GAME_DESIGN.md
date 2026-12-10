# Love Loves: A Holiday Night — game design

## Status and intended audience
An offline Windows gift for Gerly: a forgiving action-platformer about restoring Christmas light and coming home to love. Latest user steering requests clean, direct platforming with original graphic silhouettes and layered atmosphere, and rejects the first art/UI pass. Start directly in the world; no opening title or large panels. Current v2 reference is `assets/art/v2/source/direction_concept.png`. No original reference board or photograph was supplied, so characters remain fictional avatars rather than claimed likenesses. During the workday, no native desktop launch or audible playback is authorized; static and silent headless verification may continue.

## Experience and scope
Three handcrafted chapters followed by a peaceful garden reunion. Target first-time play: 10–20 minutes, to be verified by a full human playthrough rather than inferred from map length. Movement is the main pleasure; fighting is brief and optional when a safe route exists. No timer, lives counter, death screen, grinding, inventory, skill tree, or online dependencies.

Provisional expanded content has twelve stars per chapter, ten required, optional chocolates/flowers, safe checkpoints and minimal contextual hints. Collecting a star restores light. Compact HUD reports progress and exits name any missing count. Collected items survive falling; checkpoints restore health. Coast is now 22,000px with 52 static terrain pieces, forest 24,000px with 49, and chapel 23,000px with 47. Vertical terraces stay within the current camera's visible y=280–610 band. Mandatory ground gaps are at most 200px; rises are at most 110px. Forest has four moving ledges and chapel two, with safe static routes so players are never forced to wait for a cycle. No timers or dialogue padding.

The original coastal route was traversed automatically in approximately 32 seconds with seven stars. That proves the old content was much too short to support the requested duration; it is not a first-time human measurement. The expanded 69,000px total has an unobstructed run baseline of about 197 seconds at 350px/s. Star detours, vertical routes and learning add time, but even this expansion cannot honestly establish 10–20 minutes without measured play. Target roughly 3–5 minutes per chapter for a new player, with an unforced brief finale. If testing falls short, add distinct traversal sequences and purposeful side routes, not waiting, repeated copy or empty distance. Current duration remains unverified.

## Controls and movement
Logical viewport 1280×720, scaling to 1920×1080. A/D or Left/Right run; Space jumps and double-jumps; releasing Space early shortens a jump; Shift dashes; J casts a short-range warm magical pulse; E interacts; Escape pauses. Xbox-compatible target: left stick/D-pad move, A jump, X attack, B/right shoulder dash, Y interact, Start pause. UI must expose the real bindings and support keyboard focus.

Tune around 330–380 pixels/second running, 0.10–0.14 seconds coyote time, 0.12–0.16 seconds jump buffer, roughly 150px first-jump rise and 260px combined rise. Use smooth acceleration, strong ground braking and responsive air control. Dash should last about 0.16 seconds, recover quickly, and have a readable trail. Ground and air dash availability must be explicit and consistent. Required gaps must remain comfortably below demonstrated maximum reach. No mandatory blind landing.

Gerly has three health points and a generous post-hit invulnerability window. A friendly shimmer replaces violent hit effects. Enemy contact nudges her away without stun-lock. Attack feedback appears immediately. Two original fantasy creatures: a small ground-patrolling dusk puff and a floating moth-like glimmer. They are invented characters, not authentic Gabonese folklore or threatened animals. No enemy spawns on a checkpoint or exit. Sacred objects are never targets, projectiles, currency, or damage sources.

## Chapter direction
| Chapter | Composition and play | Emotional beat |
|---|---|---|
| Christmas in Libreville | Atlantic-inspired night horizon, palms, warmly lit homes and rooftops. Start on safe broad ground; introduce jump, an optional upper chocolate route, dash, then one easily bypassed puff. | “The lights have wandered off. Shall we bring them home?” |
| The Forest of Stars | Tall rainforest trunks, river reflections and a distant waterfall. Teach double jump over safe ground, then generous moving-platform crossings and a flower detour. | “Even on the quiet paths, love finds a little light.” |
| The Chapel of Light | Fictional village garden and illuminated chapel, restrained stained glass, candles, Christmas star. Combine jumps and dash; final challenge crosses a short series of garden terraces and lights three garden lanterns with E. No boss or sacred combat. | “Faith, hope, and love. One more light to bring home.” |
| The Garden of Love | Safe walking space; fiancé waits under a flowering arch. Stars illuminate progressively, Gerly approaches, both turn toward each other, camera settles, message appears, then credits become available. | Gratitude, commitment and joyful anticipation of marriage. |

## Finale copy
“Gerly, happy anniversary. Thank you for the love we share. May God guide our steps and fill our life with grace. I am grateful for you, and excited for our marriage. With all my love.”

Biblical reference: “And now abideth faith, hope, charity, these three; but the greatest of these is charity.” — 1 Corinthians 13:13, KJV. This is a blessing and gift dedication, not a fabricated relationship memory. No date, location of meeting, private anecdote or fiancé likeness is supplied. Optional personal fields remain explicitly marked in source configuration and are omitted from recipient-facing copy until supplied.

## Presentation and progression
Launch directly into saved progress or the opening playable coast. In-play HUD shows small health marks and star progress; no large chapter banner, title panel or persistent narrative box. Hints are brief, contextual and nonblocking. Pause freezes gameplay and offers Resume, volume controls, fullscreen, restart/new game, Credits and Quit. Save chapter/checkpoint and collected identifiers locally, version the data, validate corrupted saves and recover safely. New Game must clearly reset saved progress. A changed map must not restore a saved checkpoint into unsafe terrain.

## Acceptance gates
- M1: independent reviewer checks this document, art direction, architecture, provenance and task ownership. Missing reference input remains a visible limitation.
- M2: actual runtime demonstrates run, variable jump, double jump, dash, attack, damage, collection, fall recovery and checkpoint restoration.
- M3: the v2 concept and hero static precheck and silent headless regressions permit **provisional content production only**, explicitly authorized by the lead after current review. Full integrated native visual/animation/audio/playthrough gate is **deferred** under the user's no-desktop-launch/no-sound constraint. It is not passed by static art. Keep this exception visible and require eventual rendered/gameplay evidence before gift-release approval.
- M4: three distinct routes and safe finale are independently checked for reachable stars, recoverable mistakes and reliable transitions.
- M5: full unassisted playthrough verifies pacing, emotional flow, settings, saves and input; fix P0/P1 issues and re-review.
- M6: exported Windows executable launches without development dependencies, plays through to credits, saves and relaunches; archive contains documentation and required runtime files. Never substitute source inspection for these checks.

## Verified development evidence

The final headless input-driven traversal collected all 36 stars, lit all three chapel lanterns and reached the ending with zero respawns in 297.17 simulation seconds. This is a knowledgeable automated route, not a first-time human duration. Checkpoints activate across the narrow vertical lane above their safe ground position so raised routes do not lose late-level recovery coverage. Moving platforms allow upward passage and catch downward landings. Native visual, human pacing and hardware checks remain deferred under the user’s workday instruction.

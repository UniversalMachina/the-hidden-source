extends SceneTree
## Writes assets/game/ASSET_CHECKLIST.md: every final asset file The Hidden Source asks for, and
## whether it is installed under res://assets/game/. Also writes asset_manifest.json (the same list
## as data) and a TODO.md in every asset folder, listing the files that belong in that folder.
##
## The list is derived from the code and level data, so new slots appear automatically:
##   - animated slots and required clips: AssetLibrary.ANIMATED / REQUIRED_CLIPS
##   - themes and music ids: LevelCatalog (each level's "theme" and "music")
##   - ability names (for ui_texture("ability_" + name) style calls): LevelCatalog springs
##   - sound effects: AudioDirector.SFX_IDS
##   - static props/UI: ui_texture("..."), prop_texture("...") and texture_or_null("...") literals,
##     plus play_music("...") literals, scanned from scripts/platformer/ at run time.
## The descriptions below (IDs, sizes, pivots) only decorate rows; an unknown slot still gets a row.
##
## Run headless from the project root:
##   ./tools/godot/Godot_v4.5.1-stable_win64_console.exe --headless --audio-driver Dummy --path . --script tools/assets/asset_checklist.gd

const OUTPUT := "res://assets/game/ASSET_CHECKLIST.md"
const SCAN_ROOT := "res://scripts/platformer"
const COMMAND := "./tools/godot/Godot_v4.5.1-stable_win64_console.exe --headless --audio-driver Dummy --path . --script tools/assets/asset_checklist.gd"

var library: Script
var asset_root := "res://assets/game/"

## Descriptions for animated slots, keyed by AssetLibrary.ANIMATED id.
const ANIMATED_INFO := {
	"heroine": {"id": "HER-*", "what": "Heroine, every clip in one contract", "size": "cell 384×384, pivot (192,352), scale 0.36, 8 columns",
		"clips": ["idle", "run", "jump", "fall", "land", "attack", "dash", "leap", "hurt", "restore"],
		"notes": "run: `mode: distance`, `stride_px` 200; attack: `gameplay.active_frames` + `cancel_frame`, events sword_impact, sword_recovery; events dash_burst, leap_burst, restore_touch, footstep",
		"now": "TEMPORARY recoloured CC0 timing atlas (`assets/art/temp/heroine_timing/`)"},
	"enemy_husk": {"id": "HSK-*", "what": "Thorn husk enemy", "size": "cell 192×192, pivot (96,176), scale 0.32",
		"clips": ["patrol", "windup", "lunge", "recover", "stagger", "death"], "notes": "readable at 52 px tall",
		"now": "TEMPORARY drawn shape (`actors/thorn_husk.gd`)"},
	"enemy_elder": {"id": "ELD-*", "what": "Elder husk (level 5 guardian)", "size": "cell 384×384, pivot (192,360), scale ≈0.33",
		"clips": ["patrol", "windup", "lunge", "recover", "stagger", "death"], "notes": "body 96×112 world px; windup exposures 3,3,2",
		"now": "TEMPORARY drawn shape (`actors/thorn_husk.gd`)"},
	"prop_checkpoint": {"id": "PRP-CHECKPOINT", "what": "Carved standing stone with water-light", "size": "96×160, pivot (48,152)",
		"clips": ["dormant", "activate", "lit"], "now": "TEMPORARY drawn shape (`world/checkpoint.gd`)"},
	"prop_spring": {"id": "PRP-SPRING", "what": "Ability spring (water stone basin)", "size": "128×128, pivot (64,120)",
		"clips": ["dormant", "taken"], "now": "TEMPORARY drawn shape (`world/ability_spring.gd`)"},
	"prop_gate": {"id": "PRP-GATE", "what": "Thorn barrier gate", "size": "96×256, pivot (48,248)",
		"clips": ["solid", "dissolve"], "notes": "solid rect 46×190 world px", "now": "TEMPORARY drawn shape (`world/thorn_gate.gd`)"},
	"prop_exit": {"id": "PRP-EXIT", "what": "Stone arch at the end of levels 1–4", "size": "≈320×360, pivot bottom centre",
		"clips": ["idle"], "now": "TEMPORARY drawn shape (`world/level_goal.gd`)"},
	"prop_source": {"id": "PRP-SOURCE", "what": "Sacred split rock hiding the source", "size": "≈1024×800 master, ≈400×320 world, pivot bottom centre",
		"clips": ["dry", "restore", "flowing"], "notes": "restore: 8 drawings over 2.4 s", "now": "TEMPORARY drawn shape (`world/level_goal.gd`)"},
	"fx_slash": {"id": "FX-SLASH", "what": "Water-sword arc", "size": "256×192, pivot (40,96)", "clips": ["play"],
		"notes": "must cover the 78×56 hit box", "now": "TEMPORARY drawn shape (`fx/water_fx.gd`)"},
	"fx_hit": {"id": "FX-HIT", "what": "Impact splash on an enemy", "size": "128×128, pivot centre", "clips": ["play"],
		"now": "TEMPORARY drawn shape (`fx/water_fx.gd`)"},
	"fx_dash": {"id": "FX-DASH", "what": "Dash trail", "size": "256×128, pivot (224,64)", "clips": ["play"],
		"notes": "must not hide the heroine", "now": "TEMPORARY drawn shape (`fx/water_fx.gd`)"},
	"fx_leap": {"id": "FX-LEAP", "what": "Leap geyser under the feet", "size": "128×256, pivot (64,240)", "clips": ["play"],
		"now": "TEMPORARY drawn shape (`fx/water_fx.gd`)"},
	"fx_splash": {"id": "FX-SPLASH-S", "what": "Jump / land / footstep droplets", "size": "128×64, pivot (64,60)", "clips": ["play"],
		"now": "TEMPORARY drawn shape (`fx/water_fx.gd`)"},
	"fx_shimmer": {"id": "FX-SHIMMER", "what": "Respawn / checkpoint / spring ring", "size": "192×192, pivot centre", "clips": ["play"],
		"now": "TEMPORARY drawn shape (`fx/water_fx.gd`)"},
}

## Descriptions for static files, keyed by path relative to assets/game/.
const STATIC_INFO := {
	"props/thorns.png": {"id": "PRP-THORNS", "what": "Thorn strip hazard", "size": "seamless horizontal strip (≈128×48), spikes up; drawn 24 px tall",
		"now": "TEMPORARY drawn spikes (`world/thorn_hazard.gd`)"},
	"props/water_surface.png": {"id": "PRP-POOL", "what": "Water surface for pools/chasms", "size": "seamless horizontal strip (≈256×64), drawn 32 px tall, scrolled 18 px/s",
		"now": "TEMPORARY drawn surface (`world/water_pool.gd`)"},
	"props/sprout.png": {"id": "PRP-SPROUT", "what": "Sprout where husks fell (after restoration)", "size": "≈64×96 world px, bottom-centre pivot",
		"now": "TEMPORARY drawn shape (`world/sprout.gd`)"},
	"ui/drop_full.png": {"id": "UI-DROP", "what": "Health drop, full", "size": "72×72 (shown at 36×36), pivot centre", "now": "TEMPORARY drawn drop (`ui/hud.gd`)"},
	"ui/drop_empty.png": {"id": "UI-DROP", "what": "Health drop, empty", "size": "72×72 (shown at 36×36), pivot centre", "now": "TEMPORARY drawn drop (`ui/hud.gd`)"},
	"ui/title_background.png": {"id": "—", "what": "Title / main-menu background", "size": "PNG, 16:9 (e.g. 1920×1080), stretched to the view", "now": "TEMPORARY Sacred Rock scenery drifting (`ui/main_menu.gd`)"},
	"ui/ability_sword.png": {"id": "UI-ICON", "what": "Ability icon: water sword", "size": "48×48 PNG RGBA (shown at 18×18 in the controls bar)", "now": "none: the bar shows the key only"},
	"ui/ability_dash.png": {"id": "UI-ICON", "what": "Ability icon: water dash", "size": "48×48 PNG RGBA (shown at 18×18 in the controls bar)", "now": "none: the bar shows the key only"},
	"ui/ability_leap.png": {"id": "UI-ICON", "what": "Ability icon: water leap", "size": "48×48 PNG RGBA (shown at 18×18 in the controls bar)", "now": "none: the bar shows the key only"},
	"ui/logo.png": {"id": "—", "what": "Game logo / title lettering on the main menu", "size": "PNG RGBA, about 1040 px wide (shown at up to 520 px, left-aligned over the scenery)", "now": "TEMPORARY title text in the title font (`ui/main_menu.gd`)"},
}

## Per-theme scenery rows: [file, ID, what, size, required, stand-in].
const SCENERY := [
	["env/%s/far.png", "ENV-FAR", "Parallax far: sky, sun or moon, distant ridges", "1600×960 (master 3200×1920), opaque, scroll 0.06/0.04, seamless horizontally", true, "TEMPORARY generated scenery (`assets/art/temp/env/`)"],
	["env/%s/middle.png", "ENV-MID", "Parallax middle: the theme's set pieces", "1600×800, scroll 0.28/0.14, seamless, transparent above", true, "TEMPORARY generated scenery"],
	["env/%s/near.png", "ENV-NEAR", "Parallax near: dark band behind the platforms", "1600×800, scroll 0.55/0.35, seamless, opaque at the bottom", true, "TEMPORARY generated scenery"],
	["env/%s/fg_1.png", "ENV-FG", "Foreground silhouette 1", "480×320 transparent, base at y 200, scroll 1.25; only the top ~120 px shows", true, "TEMPORARY generated scenery"],
	["env/%s/fg_2.png", "ENV-FG", "Foreground silhouette 2", "480×320 transparent", true, "TEMPORARY generated scenery"],
	["env/%s/fg_3.png", "ENV-FG", "Foreground silhouette 3", "480×320 transparent", true, "TEMPORARY generated scenery"],
	["env/%s/fg_4.png", "ENV-FG", "Foreground silhouette 4", "480×320 transparent", true, "none (the temporary set has three)"],
	["terrain/%s/top.png", "TER-TOP", "Platform top band", "512×96 at native size, seamless horizontally, row 36 = walkable edge", true, "TEMPORARY generated scenery"],
	["terrain/%s/face.png", "TER-FACE", "Rock face fill", "256×256 at native size, seamless both ways", true, "TEMPORARY generated scenery"],
	["terrain/%s/ledge.png", "TER-LEDGE / PRP-PLATFORM", "One-way ledge and moving slab strip", "seamless horizontal strip (512×48), top row = walkable edge; drawn at slab height + 10 px", true, "TEMPORARY generated scenery"],
]

const THEME_NOTES := {
	"forest": "crimson sunset over a plum forest, big orange sun, tall spreading trees, ferns: keep the original painted look of assets/art/v9/environment (the user's favourite)",
	"falls": "bleached midday heat on the savanna, pale gold sky, white sun, acacias, a dried-up fall",
	"stone": "violet dusk, seated stone colossi, carved serene heads",
	"hollow": "dark gorge of thorn vines, glowing fungi, little sky",
	"source": "moonlit night, the split sacred rock with its great face, the last thin glowing fall",
}

const SFX_NOTES := {
	"footstep": "fires twice per run cycle; keep very soft",
	"enemy_windup": "the husk telegraph",
	"ui_move": "menu cursor", "ui_accept": "menu confirm",
}

var _install_count := 0
var _total := 0
var _required_total := 0
var _required_installed := 0
var _section_title := ""          # set before each section's rows are built, for the manifest
var _manifest: Array[Dictionary] = []

const MANIFEST := "res://assets/game/asset_manifest.json"

const MUSIC_NOTES := {
	"title": "the main menu: quiet, warm, a single hand drum and a voice-like flute",
	"forest": "Edge of the Forest: a warm sunset over the trees, hopeful, light percussion, birds far off",
	"falls": "The Dry Falls: bleached midday heat, sparse, dry rattles, a thirsty melody",
	"stone": "Stone Giants: dusk, slow and monumental, deep drums, ancient",
	"hollow": "The Thorn Hollow: dark and tense, low strings, creaking",
	"source": "The Sacred Rock: moonlit, reverent, building to release when the water returns",
}

func _init() -> void:
	library = load("res://scripts/platformer/systems/asset_library.gd")
	asset_root = str(library.ROOT)
	var sources := _read_sources(SCAN_ROOT)
	var catalog: Script = load("res://data/levels/catalog.gd")
	var themes: Array[String] = []
	var theme_levels := {}
	var music_ids: Array[String] = []
	var abilities: Array[String] = []
	var foreground_counts := {}
	for i in catalog.count():
		var level: Dictionary = catalog.layout(i)
		var theme := str(level.get("theme", "forest"))
		if not themes.has(theme):
			themes.append(theme)
		theme_levels[theme] = theme_levels.get(theme, []) + ["L%d %s" % [i + 1, str(level.get("title", level.get("id", "")))]]
		foreground_counts[theme] = int(foreground_counts.get(theme, 0)) + (level.get("foreground", []) as Array).size()
		var music := str(level.get("music", theme))
		if not music_ids.has(music):
			music_ids.append(music)
		for spring in level.get("springs", []):
			if not abilities.has(str(spring.ability)):
				abilities.append(str(spring.ability))
	for id in _literals(sources, "play_music\\(\\s*\"([A-Za-z0-9_]+)\"\\s*\\)"):
		if not music_ids.has(id):
			music_ids.append(id)

	var sections: Array[String] = []
	sections.append(_section_p0())
	sections.append(_section_p1(themes, theme_levels, foreground_counts, sources, abilities))
	sections.append(_section_p2(sources, abilities))
	sections.append(_section_p3(music_ids))

	var lines: Array[String] = []
	lines.append("# Asset checklist: The Hidden Source")
	lines.append("")
	lines.append("_Generated by `tools/assets/asset_checklist.gd` on %s. Do not edit by hand; regenerate it._" % Time.get_date_string_from_system())
	lines.append("")
	lines.append("Every final asset file the game asks for, derived from the code and level data (asset slots, level themes, sound ids, and `ui_texture`/`prop_texture` calls in `scripts/platformer/`). ☑ = installed under `assets/game/`, ☐ = still to make. Everything not installed currently uses a **TEMPORARY** stand-in (shown under *Now*).")
	lines.append("")
	lines.append("- **Add an asset:** drop it at the exact path below. Formats, contract schema and fallbacks: `assets/game/ASSET_SLOTS.md`. Art direction, drawings and timing per ID: `docs/platformer/ART_ASSET_REQUESTS.md`.")
	lines.append("- **Import:** open the project in the Godot editor once (or run `--headless --editor --import`), so the files are imported for builds. Audio and fonts need the import before the game sees them.")
	lines.append("- **Regenerate this list:** from the project root run")
	lines.append("")
	lines.append("  ```")
	lines.append("  " + COMMAND)
	lines.append("  ```")
	lines.append("")
	lines.append(_progress_table())
	lines.append("")
	lines.append("**%d of %d installed. Every row is required:** the game is finished only when all %d are in. The same list is in machine-readable form in `assets/game/asset_manifest.json`; the generation brief is `docs/platformer/ASSET_GENERATION_HANDOFF.md`." % [_install_count, _total, _total])
	lines.append("")
	for section in sections:
		lines.append(section)
	var file := FileAccess.open(OUTPUT, FileAccess.WRITE)
	if file == null:
		push_error("Could not write %s" % OUTPUT)
		quit(1)
		return
	file.store_string("\n".join(lines).strip_edges() + "\n")
	file.close()
	var manifest_file := FileAccess.open(MANIFEST, FileAccess.WRITE)
	if manifest_file:
		manifest_file.store_string(JSON.stringify({"generated_by": "tools/assets/asset_checklist.gd", "total": _total,
			"installed": _install_count, "all_required": true, "assets": _manifest}, "\t") + "\n")
		manifest_file.close()
	var folders := _write_folder_todos()
	print("Wrote %s, %s and %d folder TODO.md files: %d of %d installed (all required)." % [OUTPUT, MANIFEST, folders, _install_count, _total])
	quit(0)

# --- Per-folder to-do lists -------------------------------------------------------------------

## The folder an asset goes in ("heroine/animations.json + atlas" goes in heroine/).
static func _folder_of(path: String) -> String:
	var relative := path.trim_prefix("assets/game/")
	if relative.contains(" "):
		return relative.get_slice(" ", 0).get_base_dir()
	return relative.get_base_dir()

func _folders() -> Dictionary:
	var by_folder := {}
	for asset in _manifest:
		var folder := _folder_of(str(asset.path))
		if not by_folder.has(folder):
			by_folder[folder] = []
		(by_folder[folder] as Array).append(asset)
	return by_folder

## A table of folders with how many of their files are done, for the top of the checklist.
func _progress_table() -> String:
	var by_folder := _folders()
	var keys := by_folder.keys()
	keys.sort()
	var lines: Array[String] = ["| Folder | Done | Still to make |", "|---|---|---|"]
	for folder in keys:
		var assets: Array = by_folder[folder]
		var done := 0
		var missing: Array[String] = []
		for asset in assets:
			if asset.installed:
				done += 1
			else:
				missing.append(str(asset.path).trim_prefix("assets/game/" + folder + "/"))
		lines.append("| `assets/game/%s/` | %d of %d | %s |" % [folder, done, assets.size(), ", ".join(missing) if not missing.is_empty() else "nothing: all done"])
	return "\n".join(lines)

## Creates every asset folder with a TODO.md naming the files that belong there. Returns the count.
func _write_folder_todos() -> int:
	var by_folder := _folders()
	for folder in by_folder:
		var assets: Array = by_folder[folder]
		var dir := asset_root + str(folder)
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
		var done := 0
		for asset in assets:
			if asset.installed:
				done += 1
		var lines: Array[String] = ["# assets/game/%s/: %d of %d done" % [folder, done, assets.size()], ""]
		lines.append("_Generated by `tools/assets/asset_checklist.gd`; regenerate it after adding files._")
		lines.append("")
		var theme := str(folder).get_file()
		if THEME_NOTES.has(theme) and (str(folder).begins_with("env/") or str(folder).begins_with("terrain/")):
			lines.append("**Look:** %s." % THEME_NOTES[theme])
			lines.append("")
		lines.append("Put each file here under exactly the name shown. Every file is required. Until a file is here the game uses a temporary stand-in. Style and story: `docs/platformer/ASSET_GENERATION_HANDOFF.md`. Formats: `assets/game/ASSET_SLOTS.md`. All folders: `assets/game/ASSET_CHECKLIST.md`.")
		lines.append("")
		for asset in assets:
			var name := str(asset.path).trim_prefix("assets/game/" + str(folder) + "/")
			lines.append("- [%s] **`%s`** (%s): %s. %s" % ["x" if asset.installed else " ", name, asset.id, asset.what, asset.spec])
			lines.append("  - %s" % str(asset.notes))
		var file := FileAccess.open(dir + "/TODO.md", FileAccess.WRITE)
		if file:
			file.store_string("\n".join(lines) + "\n")
			file.close()
	return by_folder.size()

# --- Sections ---------------------------------------------------------------------------------

func _section_p0() -> String:
	_section_title = "P0: heroine and water effects"
	var rows: Array[String] = []
	for slot in _animated_ids(["heroine"]):
		rows.append(_animated_row(slot))
	for slot in _animated_ids(["fx_"]):
		rows.append(_animated_row(slot))
	return _table("P0: heroine and water effects", "Animated slot = `animations.json` + its atlas PNG in the folder (12 drawings/s, facing right). ☑ needs the contract, the atlas it names and the **bold** clips (the minimum the game accepts). Make every clip listed: the others are required for the finished game too.", rows)

func _section_p1(themes: Array[String], theme_levels: Dictionary, foreground_counts: Dictionary, sources: Dictionary, abilities: Array[String]) -> String:
	var out: Array[String] = []
	var rows: Array[String] = []
	_section_title = "P1: enemies"
	for slot in _animated_ids(["enemy_"]):
		rows.append(_animated_row(slot))
	out.append(_table("P1: enemies", "", rows))
	rows = []
	_section_title = "P1: props"
	for slot in _animated_ids(["prop_"]):
		rows.append(_animated_row(slot))
	var statics := _static_names(sources, "prop_texture", "props/%s.png", abilities)
	for relative in _literal_paths(sources):
		if relative.begins_with("props/") and not statics.has(relative):
			statics.append(relative)
	for relative in statics:
		rows.append(_static_row(relative, true))
	out.append(_table("P1: props", "Animated props are folders with `animations.json` + atlas; static props are single PNGs.", rows))
	for theme in themes:
		rows = []
		_section_title = "P1: scenery, theme `%s`" % theme
		for spec in SCENERY:
			var relative: String = str(spec[0]) % theme
			var notes := "Now: %s" % spec[5]
			if relative.ends_with("/fg_1.png"):
				notes += "; this theme places %d foreground sprites, cycling whichever fg files exist" % int(foreground_counts.get(theme, 0))
			rows.append(_row(_file_exists(relative), bool(spec[4]), str(spec[1]), str(spec[2]), relative, str(spec[3]), notes))
		var levels: Array = theme_levels.get(theme, [])
		var mood: String = THEME_NOTES.get(theme, "")
		out.append(_table("P1: scenery, theme `%s`" % theme, "%s%s." % [", ".join(levels), (" — " + mood) if mood != "" else ""], rows))
	var other: Array[String] = []
	for relative in _literal_paths(sources):
		if not relative.begins_with("props/") and not relative.begins_with("ui/"):
			other.append(_static_row(relative, true))
	if not other.is_empty():
		out.append(_table("P1: other static art found in code", "", other))
	return "\n".join(out)

func _section_p2(sources: Dictionary, abilities: Array[String]) -> String:
	_section_title = "P2: UI and fonts"
	var rows: Array[String] = []
	var statics := _static_names(sources, "ui_texture", "ui/%s.png", abilities)
	for relative in _literal_paths(sources):
		if relative.begins_with("ui/") and not statics.has(relative):
			statics.append(relative)
	for relative in statics:
		rows.append(_static_row(relative, true))
	for spec in [["ui/font", "UI body font", "Now: bundled Nunito (`assets/fonts/Nunito.ttf`)"],
			["ui/title_font", "UI title font", "Now: bundled Cormorant Garamond (`assets/fonts/CormorantGaramond.ttf`)"]]:
		var stem: String = spec[0]
		var found := _first_existing(stem, ["ttf", "otf"])
		rows.append(_row(found != "", true, "—", str(spec[1]), found if found != "" else stem + ".ttf", ".ttf or .otf", str(spec[2])))
	# The app icon is not loaded by code: tools/art/make_icon.py turns it into assets/icon/.
	rows.append(_row(_file_exists("ui/app_icon.png"), true, "UI-APP", "App icon (window, taskbar, .exe and installer)", "ui/app_icon.png",
		"1024×1024 PNG RGBA, readable at 16×16", "then run `python tools/art/make_icon.py`; Now: TEMPORARY water drop over the split rock (`assets/icon/`)"))
	return _table("P2: UI and fonts", "", rows)

func _section_p3(music_ids: Array[String]) -> String:
	var out: Array[String] = []
	var rows: Array[String] = []
	_section_title = "P3: music"
	for id in music_ids:
		var found := _first_existing("audio/music/" + id, ["ogg", "wav", "mp3"])
		rows.append(_row(found != "", true, "—", "Music loop: %s" % id, found if found != "" else "audio/music/%s.ogg" % id,
			".ogg (or .wav/.mp3), seamless loop, 60–120 s", "Now: silent; " + MUSIC_NOTES.get(id, "calm and percussive")))
	out.append(_table("P3: music", "One seamless loop per level music id (from the level catalog). Music always loops.", rows))
	rows = []
	_section_title = "P3: sound effects"
	var audio: Script = load("res://scripts/platformer/systems/audio_director.gd")
	for id in audio.SFX_IDS:
		var found := _first_existing("audio/sfx/" + str(id), ["ogg", "wav", "mp3"])
		var note: String = SFX_NOTES.get(str(id), "")
		rows.append(_row(found != "", true, "—", "Sound effect: %s" % id, found if found != "" else "audio/sfx/%s.ogg" % id,
			".ogg (or .wav/.mp3), short and soft", "Now: silent" + ("; " + note if note != "" else "")))
	out.append(_table("P3: sound effects", "Ids from `AudioDirector.SFX_IDS`.", rows))
	return "\n".join(out)

# --- Rows -------------------------------------------------------------------------------------

func _animated_ids(prefixes: Array) -> Array[String]:
	var result: Array[String] = []
	for slot in library.ANIMATED:
		for prefix in prefixes:
			if str(slot) == prefix or str(slot).begins_with(prefix):
				result.append(str(slot))
				break
	return result

func _animated_row(slot: String) -> String:
	var info: Dictionary = ANIMATED_INFO.get(slot, {})
	var folder := str(library.ANIMATED[slot])
	var required: Array = library.REQUIRED_CLIPS.get(slot, [])
	var asked: Array = info.get("clips", required)
	var check := _check_contract(slot, folder, required, asked)
	var clip_text: Array[String] = []
	for clip in asked:
		clip_text.append("**%s**" % clip if required.has(clip) else str(clip))
	for clip in required:
		if not asked.has(clip):
			clip_text.append("**%s**" % clip)
	var notes := "clips: " + ", ".join(clip_text)
	if info.has("notes"):
		notes += "; " + str(info.notes)
	if str(check.problem) != "":
		notes += "; ⚠ " + str(check.problem)
	notes += "; Now: " + (str(info.get("now", "drawn placeholder")) if not check.installed else "final art")
	return _row(check.installed, true, str(info.get("id", "—")), str(info.get("what", slot)),
		folder + "/animations.json + atlas", "slot `%s`; %s" % [slot, str(info.get("size", "see ASSET_SLOTS.md"))], notes)

func _static_row(relative: String, required: bool) -> String:
	var info: Dictionary = STATIC_INFO.get(relative, {})
	var now: String = "final art" if _file_exists(relative) else str(info.get("now", "drawn placeholder / not shown"))
	return _row(_file_exists(relative), required, str(info.get("id", "—")), str(info.get("what", _guess_what(relative))), relative,
		str(info.get("size", "PNG RGBA")), "Now: " + now)

func _guess_what(relative: String) -> String:
	var stem := relative.get_file().get_basename()
	if stem.begins_with("ability_"):
		return "Ability icon: %s" % stem.trim_prefix("ability_")
	return "%s (found in code)" % stem.replace("_", " ")

func _row(installed: bool, required: bool, id: String, what: String, relative: String, size: String, notes: String) -> String:
	_total += 1
	if installed:
		_install_count += 1
	if required:
		_required_total += 1
		if installed:
			_required_installed += 1
	_manifest.append({"installed": installed, "id": id, "what": what, "path": "assets/game/" + relative,
		"spec": size, "notes": notes, "section": _section_title})
	return "| %s | %s | %s | `assets/game/%s` | %s | %s |" % ["☑" if installed else "☐", id, what, relative,
		size.replace("|", "/"), notes.replace("|", "/")]

func _table(title: String, intro: String, rows: Array[String]) -> String:
	var lines: Array[String] = ["## " + title, ""]
	if intro != "":
		lines.append_array([intro, ""])
	lines.append("| | ID | What | Path | Size / pivot / format | Clips / notes |")
	lines.append("|---|---|---|---|---|---|")
	lines.append_array(rows)
	lines.append("")
	return "\n".join(lines)

# --- File checks ------------------------------------------------------------------------------

func _file_exists(relative: String) -> bool:
	return FileAccess.file_exists(asset_root + relative)

func _first_existing(stem: String, extensions: Array) -> String:
	for extension in extensions:
		if _file_exists("%s.%s" % [stem, extension]):
			return "%s.%s" % [stem, extension]
	return ""

## installed = the game would use it: contract parses, its atlas exists, required clips present.
func _check_contract(slot: String, folder: String, required: Array, asked: Array) -> Dictionary:
	var json_path := asset_root + folder + "/animations.json"
	if not FileAccess.file_exists(json_path):
		return {"installed": false, "problem": ""}
	var data = JSON.parse_string(FileAccess.get_file_as_string(json_path))
	if typeof(data) != TYPE_DICTIONARY:
		return {"installed": false, "problem": "animations.json is not valid JSON"}
	var atlas := str(data.get("atlas", ""))
	if atlas != "" and not atlas.begins_with("res://"):
		atlas = asset_root + folder + "/" + atlas
	if atlas == "" or not FileAccess.file_exists(atlas):
		return {"installed": false, "problem": "atlas missing (%s)" % (atlas if atlas != "" else "no `atlas` field")}
	var clips: Dictionary = data.get("clips", {}) if typeof(data.get("clips")) == TYPE_DICTIONARY else {}
	var missing: Array[String] = []
	for clip in required:
		if not clips.has(clip):
			missing.append(str(clip))
	if slot == "heroine" and clips.has("attack"):
		var gameplay = clips.attack.get("gameplay", {})
		if typeof(gameplay) != TYPE_DICTIONARY or (gameplay.get("active_frames", []) as Array).size() < 2:
			missing.append("attack gameplay.active_frames")
	if not missing.is_empty():
		return {"installed": false, "problem": "missing required: " + ", ".join(missing)}
	var optional_missing: Array[String] = []
	for clip in asked:
		if not clips.has(clip):
			optional_missing.append(str(clip))
	return {"installed": true, "problem": ("optional clips still missing: " + ", ".join(optional_missing)) if not optional_missing.is_empty() else ""}

# --- Source scanning --------------------------------------------------------------------------

func _read_sources(dir_path: String) -> Dictionary:
	var result := {}
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return result
	for file_name in dir.get_files():
		if file_name.ends_with(".gd"):
			result[dir_path.path_join(file_name)] = FileAccess.get_file_as_string(dir_path.path_join(file_name))
	for sub in dir.get_directories():
		result.merge(_read_sources(dir_path.path_join(sub)))
	return result

func _literals(sources: Dictionary, pattern: String) -> Array[String]:
	var regex := RegEx.create_from_string(pattern)
	var found: Array[String] = []
	var paths := sources.keys()
	paths.sort()
	for path in paths:
		for match in regex.search_all(str(sources[path])):
			var value := match.get_string(1)
			if not found.has(value):
				found.append(value)
	return found

## Static names from `fn("name")` literals, plus `fn("prefix_" + x)` / `fn("prefix_%s" % x)`
## calls expanded with the catalog's ability names when the prefix mentions an ability.
func _static_names(sources: Dictionary, fn: String, path_format: String, abilities: Array[String]) -> Array[String]:
	var result: Array[String] = []
	for name in _literals(sources, fn + "\\(\\s*\"([A-Za-z0-9_]+)\"\\s*\\)"):
		result.append(path_format % name)
	var prefixes := _literals(sources, fn + "\\(\\s*\"([A-Za-z0-9_]*)\"\\s*\\+")
	for pair in _literals(sources, fn + "\\(\\s*\"([A-Za-z0-9_]*%s[A-Za-z0-9_]*)\"\\s*%"):
		prefixes.append(pair)
	for prefix in prefixes:
		var template: String = prefix if prefix.contains("%s") else prefix + "%s"
		if prefix.contains("ability") and not abilities.is_empty():
			for ability in abilities:
				var relative := path_format % (template % ability)
				if not result.has(relative):
					result.append(relative)
		else:
			var relative := path_format % (template % "<name>")
			if not result.has(relative):
				result.append(relative)
	return result

## Literal paths passed straight to texture_or_null("...") anywhere in scripts/platformer.
func _literal_paths(sources: Dictionary) -> Array[String]:
	return _literals(sources, "texture_or_null\\(\\s*\"([^\"%]+\\.png)\"\\s*\\)")

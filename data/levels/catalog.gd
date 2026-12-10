class_name LevelCatalog
extends RefCounted
## Ordered list of levels. Each script exposes static layout() -> Dictionary; see
## docs/platformer/LEVEL_FORMAT.md for the schema.

const LEVELS := [
	preload("res://data/levels/level_01_forest_edge.gd"),
	preload("res://data/levels/level_02_dry_falls.gd"),
	preload("res://data/levels/level_03_stone_giants.gd"),
	preload("res://data/levels/level_04_thorn_hollow.gd"),
	preload("res://data/levels/level_05_sacred_rock.gd"),
]

static func count() -> int:
	return LEVELS.size()

static func layout(index: int) -> Dictionary:
	return LEVELS[clampi(index, 0, LEVELS.size() - 1)].layout()

## Abilities the heroine must already own on entering a level (granted by earlier springs).
static func abilities_before(index: int) -> Array[String]:
	var owned: Array[String] = []
	for i in clampi(index, 0, LEVELS.size()):
		for spring in LEVELS[i].layout().get("springs", []):
			if not owned.has(str(spring.ability)):
				owned.append(str(spring.ability))
	return owned

class_name PhysicsLayers
extends RefCounted
## Collision layer bits shared by the world and the heroine.

const SOLID := 1      # rock, gates, boundary walls
const HEROINE := 2
const ONE_WAY := 4    # one-way ledges and moving slabs: she can drop through these (down + jump)
const ONE_WAY_NUMBER := 3   # the same layer as a 1-based layer number, for set_collision_mask_value

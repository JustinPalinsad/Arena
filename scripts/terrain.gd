extends Node3D

@export var tile_scene: PackedScene
@export var side_scene: PackedScene
@export var tile_size := 4.0
@export var tiles_per_side := 10
@export var side_height := 2.0
@export var plateau_rings := 2

# the terrain models are 1x1 pieces whose center sits at (2, 0, 1.5) inside the file
const TILE_OFFSET := Vector3(2.0, 0.0, 1.5)


func _ready() -> void:
	var half := (tiles_per_side - 1) * tile_size / 2.0
	var edge := tiles_per_side * tile_size / 2.0
	var rise := side_height * 0.5  # the side model is 0.5 tall before scaling

	# arena floor
	for x in tiles_per_side:
		for z in tiles_per_side:
			var center := Vector3(x * tile_size - half, 0.0, z * tile_size - half)
			place(tile_scene, center, 0.0, 1.0)

	# ramps along the four edges, rising away from the arena
	for i in tiles_per_side:
		var along := i * tile_size - half
		var out := edge + tile_size / 2.0
		place(side_scene, Vector3(along, rise, -out), 180.0, side_height)
		place(side_scene, Vector3(along, rise, out), 0.0, side_height)
		place(side_scene, Vector3(out, rise, along), 90.0, side_height)
		place(side_scene, Vector3(-out, rise, along), -90.0, side_height)

	# raised flat ground around the ramps (and in the four corners)
	var total := tiles_per_side + 2 + 2 * plateau_rings
	var half_total := (total - 1) * tile_size / 2.0
	var last := plateau_rings + tiles_per_side + 1
	for x in total:
		for z in total:
			var in_square := x >= plateau_rings and x <= last and z >= plateau_rings and z <= last
			var corner_x := x == plateau_rings or x == last
			var corner_z := z == plateau_rings or z == last
			if in_square and not (corner_x and corner_z):
				continue
			var center := Vector3(x * tile_size - half_total, rise, z * tile_size - half_total)
			place(tile_scene, center, 0.0, 1.0)


func place(scene: PackedScene, center: Vector3, yaw_degrees: float, height: float) -> void:
	var pivot := Node3D.new()
	add_child(pivot)
	pivot.position = center
	pivot.rotation_degrees.y = yaw_degrees
	pivot.scale = Vector3(tile_size, height, tile_size)
	var piece := scene.instantiate() as Node3D
	pivot.add_child(piece)
	piece.position = -TILE_OFFSET

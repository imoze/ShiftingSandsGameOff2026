extends Node3D

@onready var terrain = $"Terrain"
@onready var x_limiter : float = terrain.size.x/2 * 0.9
@onready var z_limiter : float = terrain.size.y/2 * 0.9
@onready var dunes = $"Dunes"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for dune in dunes.get_children():
		dune.position.y = -terrain.amplitude


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func height_at(x: float, z: float) -> float:
	var height = terrain.height_at(x,z)
	for dune in dunes.get_children():
		height = max(height, dune.height_at(x,z))
	return height

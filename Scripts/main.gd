extends Node3D

@onready var terrain = $"Terrain"
@onready var x_limiter : float = terrain.size.x/2 * 0.9
@onready var z_limiter : float = terrain.size.y/2 * 0.9
@onready var dunes = $"Dunes"
@onready var spider = $"Creature"

var draging_coef: float = 0.01
var inner_moving: float = 0.75
var uncover_coef: float = 0.80

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for dune in dunes.get_children():
		dune.position.y = -terrain.amplitude


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
		match spider.state:
			spider.State.NORMAL:
				for dune in dunes.get_children():
					var pike = dune.is_on_pike(spider.position)
					var under = dune.height_at(spider.position.x, spider.position.z) > terrain.height_at(spider.position.x, spider.position.z) + 0.02
					if pike and under:
						spider.change_state(spider.State.COVERED)
						spider.covered_by = dune
			spider.State.COVERED:
				var dune = spider.covered_by
				spider.position += draging_coef * delta * Vector3(0, 0, -dune.speed).rotated(Vector3(0,1,0), dune.rotation.y)
				spider.position.y = move_toward(spider.position.y, max(dune.height*uncover_coef-terrain.amplitude, terrain.height_at(spider.position.x, spider.position.z)), delta*inner_moving)
				
				var under = dune.height_at(spider.position.x, spider.position.z) > terrain.height_at(spider.position.x, spider.position.z) + 0.02 + spider.position.y
				if not under:
					spider.change_state(spider.State.NORMAL)
					spider.covered_by = null
	
func height_at(x: float, z: float) -> float:
	var height = terrain.height_at(x,z)
	for dune in dunes.get_children():
		height = max(height, dune.height_at(x,z))
	return height

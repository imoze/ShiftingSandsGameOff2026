extends Node3D

@onready var creature : Node3D = $"../Creature"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	self.position.x = creature.position.x + sin(self.rotation.y)
	self.position.z = creature.position.z + cos(self.rotation.y)

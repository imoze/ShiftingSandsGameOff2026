extends Node3D

@onready var Cam : Node3D = $"../CameraRig"
@onready var terrain : MeshInstance3D = $"../Terrain"

@export_category("Movement")
@export_enum("V1", "V2") var ControlSystem : int
@export var speed : float = 0.5
@export var aceleration : float = 0.1
@export var rotation_speed : float = 0.5
@export var slow_radius : float = 0.3
@export var arrive_radius : float = 0.05
var target : Vector3 = Vector3(0,0,0)
var target_angle : float = 0
var actual_speed : float = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


func _process(delta: float) -> void:
	match ControlSystem:
		0:
			var v2 = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
			self.position += delta * Vector3(v2.x, 0, v2.y).rotated(Vector3(0,1,0), Cam.rotation.y)
		1:
			if Input.is_action_pressed("move_left"):
				self.rotation.y += delta * rotation_speed
			if Input.is_action_pressed("move_right"):
				self.rotation.y -= delta * rotation_speed
			if Input.is_action_pressed("move_forward"):
				self.position += Vector3(
											-sin(self.rotation.y),
											0,
											-cos(self.rotation.y)
										) * delta * speed
			if Input.is_action_pressed("move_backward"):
				self.position += Vector3(
											sin(self.rotation.y),
											0,
											cos(self.rotation.y)
										) * delta * speed
	self.position.y = terrain.height_at(self.position.x, self.position.z)

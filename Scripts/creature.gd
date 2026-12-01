extends Node3D

@onready var Cam : Node3D = $"../CameraRig"
@onready var main : Node3D = $".."

@export_category("Movement")
@export var speed : float = 1
@export var aceleration : float = 0.5
@export var rotation_speed : float = 10
var target_angle : float = 0
var actual_speed : float = 0

enum State {NORMAL, COVERED}
var state = State.NORMAL
var covered_by : Node3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


func _process(delta: float) -> void:
	match state:
		State.NORMAL:
			var v2 = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
			if v2 != Vector2(0,0):
				actual_speed = min(speed, actual_speed + aceleration * delta)
				target_angle = atan2(-v2.x, -v2.y) + Cam.rotation.y
			else:
				actual_speed = 0
			self.position += actual_speed * delta * Vector3(v2.x, 0, v2.y).rotated(Vector3(0,1,0), Cam.rotation.y)
			self.position.x = clamp(self.position.x, -main.x_limiter, main.x_limiter)
			self.position.z = clamp(self.position.z, -main.z_limiter, main.z_limiter)
			self.position.y = main.height_at(self.position.x, self.position.z)
			self.rotation.y = rotate_toward(self.rotation.y, target_angle, rotation_speed*delta)
		State.COVERED:
			pass

func change_state(new_state : State) -> void:
	state = new_state
	if new_state == State.COVERED : self.visible = false
	else : self.visible = true

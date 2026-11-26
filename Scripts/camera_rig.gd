extends Node3D

@export var creature : Node3D
@export var rotation_speed : float = 3
var target_yaw : float = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	self.position = creature.position
	
	self.rotation.y = rotate_toward(self.rotation.y, target_yaw, rotation_speed*delta)
	
	if Input.is_action_pressed("cam_left"):
		target_yaw += rotation_speed * delta
	if Input.is_action_pressed("cam_right"):
		target_yaw -= rotation_speed * delta
	if Input.is_action_pressed("cam_north"):
		target_yaw = 0
	target_yaw = wrapf(target_yaw, -PI, PI)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if not event.pressed : return
		match event.button_index:
			MOUSE_BUTTON_WHEEL_UP:
				self.get_child(0).position.y /= 0.9
				self.get_child(0).position.z /= 0.9
			MOUSE_BUTTON_WHEEL_DOWN:
				self.get_child(0).position.y *= 0.9
				self.get_child(0).position.z *= 0.9

extends Node3D

@export var creature : Node3D
@export var rotation_speed : float = 3
var target_yaw : float = 0
var min_dist : float = 0.15
var max_dist : float = 5
var k : float = 0.5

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
	
	if Input.is_action_pressed("cam_pitch_up"):
		self.get_child(0).rotation.x += rotation_speed * delta
	if Input.is_action_pressed("cam_pitch_down"):
		self.get_child(0).rotation.x -= rotation_speed * delta
	self.get_child(0).rotation.x = clamp(self.get_child(0).rotation.x, -PI/2, PI/2)
	
	self.get_child(0).position.y = clamp(self.get_child(0).position.y, min_dist, max_dist + k*creature.position.y)
	self.get_child(0).position.z = clamp(self.get_child(0).position.z, min_dist, max_dist + k*creature.position.y)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if not event.pressed : return
		match event.button_index:
			MOUSE_BUTTON_WHEEL_DOWN:
				self.get_child(0).position.y /= 0.9
				self.get_child(0).position.z /= 0.9
			MOUSE_BUTTON_WHEEL_UP:
				self.get_child(0).position.y *= 0.9
				self.get_child(0).position.z *= 0.9
		self.get_child(0).position.y = roundf(self.get_child(0).position.y * 100) / 100
		self.get_child(0).position.z = roundf(self.get_child(0).position.z * 100) / 100

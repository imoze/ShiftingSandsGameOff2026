extends Node3D

@onready var pitch : Node3D = self.get_child(0)
@onready var cam : Camera3D = pitch.get_child(0)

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
	match creature.state:
		creature.State.NORMAL:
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
				pitch.rotation.x -= rotation_speed * delta
			if Input.is_action_pressed("cam_pitch_down"):
				pitch.rotation.x += rotation_speed * delta
			pitch.rotation_degrees.x = clamp(pitch.rotation_degrees.x, -80, -15)
			
			#cam.position.z = clamp(cam.position.z, min_dist, max_dist + k*creature.position.y)
		
		creature.State.COVERED:
			var target : Vector3
			target = creature.covered_by.position
			target.y = creature.covered_by.position.y + creature.covered_by.height * $"..".uncover_coef
			
			self.position = self.position.move_toward(target, delta)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if not event.pressed : return
		match event.button_index:
			MOUSE_BUTTON_WHEEL_DOWN:
				cam.position.z /= 0.9
			MOUSE_BUTTON_WHEEL_UP:
				cam.position.z *= 0.9
		cam.position.z = roundf(cam.position.z * 100) / 100

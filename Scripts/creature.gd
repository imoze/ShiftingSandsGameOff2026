extends Node3D

@onready var Cam : Node3D = $"../CameraRig"

@export_category("Movement")
@export_enum("V1", "V2", "V3", "V4") var ControlSystem : int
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
			self.position += delta * Vector3(v2.x, 0, v2.y).rotated(Vector3(0,1,0), Cam.rotation_degrees.y)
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
		2:
			var d : Vector3 = target - position
			d.y = 0
			var dist := d.length()
			if dist > arrive_radius:
				var target_speed := speed * clampf(dist / slow_radius, 0.0, 1.0)
				actual_speed = move_toward(actual_speed, target_speed, aceleration * delta)
				position += d.normalized() * minf(actual_speed * delta, dist)
			else:
				actual_speed = 0
		3:
			var d : Vector3 = target - position
			d.y = 0
			var dist := d.length()
			if dist > arrive_radius:
				var desired := atan2(-d.x, -d.z)
				rotation.y = rotate_toward(rotation.y, desired, rotation_speed * delta)
				var turn_k := maxf(0.0, cos(angle_difference(rotation.y, desired)))
				var dist_k := clampf(dist / slow_radius, 0.0, 1.0)
				actual_speed = move_toward(actual_speed, speed * turn_k * dist_k, aceleration * delta)
				position += Vector3(-sin(rotation.y), 0, -cos(rotation.y)) * actual_speed * delta
			else:
				actual_speed = 0

func  _input(event):
	if ControlSystem in [2, 3]:
			if event is InputEventMouseButton and event.pressed and event.button_index == 1:
				var camera3d = Cam.get_child(0).get_child(0)
				var from = camera3d.project_ray_origin(event.position)
				var to = from + camera3d.project_ray_normal(event.position) * 1000
				
				var space_state = get_world_3d().direct_space_state
				var query = PhysicsRayQueryParameters3D.create(from, to)
				query.collide_with_areas = true
				var result = space_state.intersect_ray(query)
				if result : target = result.position

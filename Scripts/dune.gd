extends Node3D

class_name Dune

@export var speed : float = 0.5

@export var width : float = 20
@export var height : float = 6
@export var depth : float = 20

var cell : float = 0.25
var uv_scale : float = 1

var pre_vave : float = 0.15
var vave_pike : float = 0.25
var vave_clif : float = 1


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_build_mesh()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	position += -global_basis.z * speed * delta

func _build_mesh():
	var W : int = width/cell+1
	var D : int = depth/cell+1
	var ST = SurfaceTool.new()
	ST.begin(Mesh.PRIMITIVE_TRIANGLES)
	
	for i_x in range(W):
		for i_z in range(D):
			var x = i_x*cell - width/2
			var z = i_z*cell - depth/2
			
			var y = local_height(x,z)
			
			ST.set_uv(Vector2(x,z) * uv_scale)
			ST.add_vertex(Vector3(x, y, z))
	
	for i_x in range(width/cell):
		for i_z in range(depth/cell):
			ST.add_index((i_x+1)*D + i_z)
			ST.add_index(i_x*D + i_z+1)
			ST.add_index(i_x*D + i_z)
			
			ST.add_index(i_x*D + i_z+1)
			ST.add_index((i_x+1)*D + i_z)
			ST.add_index((i_x+1)*D + i_z + 1)
	
	ST.generate_normals()
	self.get_child(0).mesh = ST.commit()

func local_height(x: float, z: float) -> float:
	var y : float
	z += depth/2
	x += width/2
	if z <= depth*pre_vave:
		y = height * 0.1 * smoothstep(0, depth*pre_vave, z)
	elif z <= depth*vave_pike:
		y = height*0.1 + height*0.9 * smoothstep(depth*pre_vave, depth*vave_pike, z)
	elif z <= depth*vave_clif:
		y = height * smoothstep(depth*vave_clif, depth*vave_pike, z)
	else:
		y = 0
	
	if x <= width*0.15:
		y *= smoothstep(0, width*0.15, x)
	elif x >= width*0.85:
		y *= smoothstep(width, width*0.85, x)
	
	return y

func height_at(x: float, z: float) -> float:
	var local = to_local(Vector3(x, 0, z))
	return local_height(local.x, local.z) + global_position.y

func is_on_pike(pos: Vector3) -> bool:
	pos = to_local(pos)
	return pos.z > depth*pre_vave - depth/2 and pos.z <= depth*vave_pike - depth/2

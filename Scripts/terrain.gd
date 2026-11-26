extends MeshInstance3D

@export var noise : FastNoiseLite
@export var amplitude : float
@export var size : Vector2 = Vector2(100, 100)
@export var cell : float = 0.5
@export var uv_scale : float = 1 

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	build_mesh()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	#get_viewport().debug_draw = Viewport.DEBUG_DRAW_WIREFRAME
	pass


func build_mesh():
	var W : int = size.y/cell+1
	var ST = SurfaceTool.new()
	ST.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i_x in range(size.x/cell + 1):
		for i_z in range(size.y/cell + 1):
			var x = i_x*cell - size.x/2
			var z = i_z*cell - size.y/2
			ST.set_uv(Vector2(x,z) * uv_scale)
			ST.add_vertex(Vector3(x, height_at(x, z), z))
	
	for i_x in range(size.x/cell):
		for i_z in range(size.y/cell):
			ST.add_index((i_x+1)*W + i_z) #W+i
			ST.add_index(i_x*W + i_z+1) #i+1
			ST.add_index(i_x*W + i_z) #i
			
			ST.add_index(i_x*W + i_z+1) #i+1
			ST.add_index((i_x+1)*W + i_z) #W+i
			ST.add_index((i_x+1)*W + i_z + 1) #W+i+1
	
	ST.generate_normals()
	self.mesh = ST.commit()

func height_at(x: float, z: float) -> float:
	return noise.get_noise_2d(x, z) * amplitude

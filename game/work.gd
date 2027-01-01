extends "res://base.gd"
## Same visible workload. Only representation changes. Counters come from scene objects
## and the previous settled viewport frame. Forward+ can auto-instance the A side.
var group
var meter
var population := 0
var target_draws := 0
var target_nodes := 0
var triangles := 0
var expected := 0


func build(n, side, vp):
	super.build(n, side, vp)
	group = joint(Vector3.ZERO)
	sun.rotation_degrees = Vector3(-59, -33, 0)
	env.ambient_light_energy = .6
	box(Vector3(0,-.16,-1),Vector3(24,.32,16),"729458")
	for x in range(-4,5):
		pipe(Vector3(x*2,1,-7),0,1.5,4.1+.43*(x%3),"236359",null,7)
	courier(Vector3(-4,0,1.41))
	if id == 228:
		build_fence()
	else:
		build_copies()
	target_nodes = group.get_child_count()
	var strip = ColorRect.new()
	strip.color = Color("142639")
	strip.position = Vector2(0, 236)
	strip.size = Vector2(576, 88)
	add_child(strip)
	meter = label("",Vector2(20,239),24,Color("fff6df"))
	aim(Vector3(0,3.85,6.7),Vector3(0,.05,.33))


func build_copies():
	var piece
	var transforms = []
	if id == 144:
		piece = BoxMesh.new()
		piece.size = Vector3(.68,.68,.68)
		piece.material = material("df8747")
		for j in 4:
			for i in 7:
				transforms.append(Transform3D(Basis(Vector3.UP,.25),Vector3((i-3)*1.07,.34,1.2-j*1.2)))
	else:
		piece = CylinderMesh.new()
		piece.radial_segments = 4
		piece.top_radius = 0.
		piece.bottom_radius = .105
		piece.height = .75
		piece.material = material("a2c83f")
		for i in 540:
			transforms.append(Transform3D(Basis(Vector3.FORWARD,rng.randf_range(-.38,.38)),Vector3(rng.randf_range(-3.74,3.74),.32,rng.randf_range(-2.8,1.5))))
	expected = transforms.size()
	if enabled:
		var mm = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = piece
		mm.instance_count = transforms.size()
		for i in mm.instance_count:
			mm.set_instance_transform(i,transforms[i])
		var batch = MultiMeshInstance3D.new()
		batch.multimesh = mm
		group.add_child(batch)
		population = mm.instance_count
	else:
		for pose in transforms:
			mesh(piece,pose.origin,piece.material,group).transform = pose
		population = group.get_child_count()


func build_fence():
	var wood = material("bd7044")
	var stream = SurfaceTool.new()
	stream.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 24:
		var panel = BoxMesh.new()
		var h = 1.35 + .23*cos(i*.62)
		panel.size = Vector3(.278,h,.16)
		var placement = Transform3D(Basis.IDENTITY,Vector3((i-11.5)*.32,h*.5,.2*sin(i*.27)))
		if enabled:
			stream.append_from(panel,0,placement)
		else:
			mesh(panel,placement.origin,wood,group)
		expected += 1
	if enabled:
		mesh(stream.commit(),Vector3.ZERO,wood,group)
	for part in group.get_children():
		triangles += part.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size()/3
	population = triangles/12


func tick(f, keys, manual):
	if manual:
		actor.position += Vector3(keys.x,0,keys.z)*.04
	target_draws = viewport.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)
	var noun = {144:"boxes",200:"blades",228:"planks"}[id]
	var first = "%d %s   /   %d mesh node%s" % [population,noun,target_nodes,"" if target_nodes == 1 else "s"]
	if id == 228:
		first = "%d planks   /   %d triangles" % [population,triangles]
	meter.text = first + "\n" + str(target_draws) + " draw calls in view"
	if f == 70:
		print("WORK ",id," ",int(enabled)," population=",population," nodes=",target_nodes," draws=",target_draws," triangles=",triangles)

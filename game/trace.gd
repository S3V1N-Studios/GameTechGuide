extends "res://base.gd"
## Walk over the three brass orbs. The same shader handles the baseline.
var lens
var eye = Vector3(0, 1.8, 5.65)
var coins = [Vector2(-1.14, 1.63), Vector2(.48, 2.27), Vector2(1.98, 2.54)]
var picked = PackedInt32Array([0, 0, 0])


func build(n, side, vp):
	super.build(n, side, vp)
	lens = ShaderMaterial.new()
	lens.shader = preload("res://shaders/trace.gdshader")
	lens.set_shader_parameter("mode", id if enabled else -id)
	var screen = ColorRect.new()
	screen.size = Vector2(576, 324)
	screen.material = lens
	add_child(screen)
	move_child(screen, 0)
	hud.visible = true


func tick(f, keys, manual):
	clock = f / 60.
	if manual:
		eye += Vector3(keys.x, 0, keys.z) * .06
		eye.x = clamp(eye.x, -2.9, 3.)
		eye.z = clamp(eye.z, 1.38, 7.)
	else:
		eye.x = sin(clock * 2.) * 1.55
	for j in 3:
		if coins[j].distance_to(Vector2(eye.x, eye.z)) < .52:
			picked[j] = 1
	hud.text = "BRASS    %d / 3" % picked.count(1)
	lens.set_shader_parameter("eye", eye)
	lens.set_shader_parameter("forward", (Vector3(0, .82, 0) - eye).normalized())
	lens.set_shader_parameter("clock", clock)
	lens.set_shader_parameter("picked", picked)

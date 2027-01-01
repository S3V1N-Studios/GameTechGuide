extends Node2D
## Both views come from one D3D11 scene. The native program checks the
## NVIDIA HBAO+ result and the composited images before saving either file.

const SIZE := Vector2i(576, 324)
var frame: ImageTexture


func build(n, side, _viewport):
	if DisplayServer.get_name() == "headless":
		return
	var path := OS.get_environment("BEACON_NATIVE_" + str(n))
	if path.is_empty():
		push_error("The HBAO+ replay requires the native D3D11 capture directory.")
		return
	var file := path.path_join("b.rgba" if side else "a.rgba")
	var rgba := FileAccess.get_file_as_bytes(file)
	if rgba.size() != SIZE.x * SIZE.y * 4:
		push_error("Missing or incomplete HBAO+ frame at " + file)
		return
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var image := Image.create_from_data(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8, rgba)
	frame = ImageTexture.create_from_image(image)


func tick(_frame, _keys, _manual):
	pass


func _draw():
	if frame:
		draw_texture(frame, Vector2.ZERO)

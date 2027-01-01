extends Node2D
## Both views play the same simulation ticks from the native Vulkan run.
## Readbacks are temporary. No pre-rendered fallback is stored with the game.
const WIDTH := 576
const HEIGHT := 288
const FRAME_BYTES := WIDTH * HEIGHT * 4
const DARK := Color("122539")
const MINT := Color("67eed1")
const GOLD := Color("ffcf80")
var stream := PackedByteArray()
var texture: ImageTexture
var shown := -1
var count := 0
var enabled := false
var n := 0
var caption := ""


func open_pair(id: int, side: bool, viewport: SubViewport, folder: String, frames: int):
	n = id
	count = frames
	enabled = side
	viewport.disable_3d = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if DisplayServer.get_name() == "headless":
		return
	if folder.is_empty():
		push_error("Start #%d through ./capture so the native SDK can render it." % n)
		return
	var path := folder.path_join("b.rgba" if side else "a.rgba")
	stream = FileAccess.get_file_as_bytes(path)
	if stream.size() != FRAME_BYTES * count:
		stream.clear()
		push_error("Incomplete NVIDIA comparison for #%d" % n)


func tick(frame, _keys, _manual):
	var index := clampi(floori(frame / 5.0), 0, count - 1)
	if index == shown:
		return
	shown = index
	if stream.is_empty():
		return
	var data := stream.slice(shown * FRAME_BYTES, (shown + 1) * FRAME_BYTES)
	var image := Image.create_from_data(WIDTH, HEIGHT, false, Image.FORMAT_RGBA8, data)
	if not texture:
		texture = ImageTexture.create_from_image(image)
	else:
		texture.update(image)
	queue_redraw()


func verify_implementation() -> bool:
	# Headless checks cover playback timing only. Native checks require a GPU.
	return shown == count - 1 and count > 1 and not caption.is_empty()


func _draw():
	if not texture:
		return
	draw_texture(texture, Vector2.ZERO)
	draw_rect(Rect2(0, HEIGHT, WIDTH, 36), DARK)
	draw_string(ThemeDB.fallback_font, Vector2(12, 313), caption,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 18, MINT if enabled else GOLD)

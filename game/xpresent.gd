extends Node2D
## #318. Each GIF step selects the same source picture, not a simulated
## refresh. The graph uses actual XPresent completion timestamps from Xvfb.
const W = 576
const H = 176
const COUNT = 25
const NAVY = Color("122539")
const DARK = Color("0b1a2a")
const WHITE = Color("f6fbff")
const GREY = Color("b7d0e6")
const SLATE = Color("34536b")
const GOLD = Color("ffb83e")
const MINT = Color("39dfc6")
var pictures: Array[ImageTexture] = []
var times := PackedInt64Array()
var refreshes := PackedInt64Array()
var synced := false
var span_us := 0
var pos := 0
var cursor := 0
var ready_to_draw := false


func _ordered(t: PackedInt64Array, m: PackedInt64Array, wait: bool) -> bool:
	if t.size()<2 or m.size()!=t.size() or t[0]<0 or m[0]<0 or t[-1]<=t[0]:
		return false
	for i in range(1,t.size()):
		if t[i]<t[i-1] or m[i]<m[i-1] or (wait and m[i]==m[i-1]):
			return false
	return true


func _read_trace(folder: String) -> bool:
	var file := FileAccess.open(folder.path_join("present.tsv"), FileAccess.READ)
	if file==null:
		return false
	span_us = 0
	for side in 2:
		var t := PackedInt64Array()
		var m := PackedInt64Array()
		for j in COUNT:
			var row := file.get_line().split("\t")
			if row.size()!=4 or row[0]!=str(side) or row[1]!=str(j):
				return false
			if not row[2].is_valid_int() or not row[3].is_valid_int():
				return false
			t.append(row[2].to_int())
			m.append(row[3].to_int())
		if not _ordered(t,m,side==1):
			return false
		# A slow host can delay either path. Scale to the longer measurement.
		span_us = maxi(span_us, t[-1] - t[0])
		if side==int(synced):
			times = t
			refreshes = m
	return file.get_position()==file.get_length()


func _read_images(folder: String) -> bool:
	var file := FileAccess.open(folder.path_join("scene.rgb"),FileAccess.READ)
	if file==null or file.get_length()!=W*H*3*COUNT:
		return false
	for i in COUNT:
		var rgb := file.get_buffer(W*H*3)
		# The stripe at y=70 is cream and moves 18 pixels per picture.
		var offset := 3*(70*W+66+18*i)
		if rgb.size()!=W*H*3 or rgb[offset]!=255 or rgb[offset+1]<230 or rgb[offset+2]<175:
			return false
		if DisplayServer.get_name()!="headless":
			var image := Image.create_from_data(W,H,false,Image.FORMAT_RGB8,rgb)
			pictures.append(ImageTexture.create_from_image(image))
	return true


func build(n,side,_vp):
	synced = side
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var folder := OS.get_environment("BEACON_NATIVE_"+str(n))
	if DisplayServer.get_name()=="headless" and folder.is_empty():
		return
	if folder.is_empty() or not _read_trace(folder) or not _read_images(folder):
		push_error("Missing or invalid XPresent events or game pictures for #318")
		return
	ready_to_draw = pictures.size()==COUNT


func tick(f,keys,manual):
	if manual:
		cursor = clampi(cursor+keys.x-keys.z,0,120)
	else:
		cursor = clampi(f,0,120)
	pos = cursor/5
	if ready_to_draw:
		queue_redraw()


func _point(i: int) -> Vector2:
	# Both panels have the same time scale, including sub-millisecond spans.
	return Vector2(95.+454.*i/(COUNT-1),273.-55.*(times[i]-times[0])/span_us)


func verify_implementation() -> bool:
	if not OS.get_environment("BEACON_NATIVE_318").is_empty():
		return (
			times.size()==COUNT and refreshes.size()==COUNT and span_us>0
			and _ordered(times,refreshes,synced) and _point(0)==Vector2(95.,273.)
			and _point(COUNT-1).x==549. and _point(COUNT-1).y>=218. and _point(COUNT-1).y<=273.
			and (DisplayServer.get_name()=="headless" or ready_to_draw)
		)
	# Parser invariants for the no-display test run. Repeated refresh counts
	# are legal only for asynchronous copies. Reject reversed timestamps.
	var t := PackedInt64Array([12000,12007,12200])
	var repeated := PackedInt64Array([27,27,28])
	var increasing := PackedInt64Array([27,28,29])
	return (
		_ordered(t,repeated,false) and not _ordered(t,repeated,true)
		and _ordered(t,increasing,true)
		and not _ordered(PackedInt64Array([12000,12300,12200]),increasing,false)
		and not _ordered(t,PackedInt64Array([28,27,29]),false)
	)


func _text(x,y,label,size,color=WHITE):
	draw_string(ThemeDB.fallback_font,Vector2(x,y),label,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)


func _draw():
	if not ready_to_draw:
		return
	var accent := MINT if synced else GOLD
	draw_rect(Rect2(0,H,W,324-H),NAVY)
	draw_texture(pictures[pos],Vector2.ZERO)
	_text(16,199,"X11 virtual display    ·    elapsed time",17)
	_text(417,199,"Picture %02d / 25" % (pos+1),17,accent)
	for y in [218,245.5,273]:
		draw_line(Vector2(90,y),Vector2(555,y),SLATE,1.5)
	_text(13,224,"%.0f ms" % (span_us/1000.),16,GREY)
	_text(31,278,"0 ms",16,GREY)
	for i in COUNT:
		var p := _point(i)
		var tint := accent if i<=pos else accent.darkened(.38)
		if i>0:
			draw_line(_point(i-1),p,tint,2.5,true)
		draw_circle(p,4.,tint,true,-1.,true)
	var here := _point(pos)
	draw_line(Vector2(here.x,211),Vector2(here.x,280),WHITE,1.5)
	draw_circle(here,7.,WHITE,true,-1.,true)
	draw_circle(here,4.,accent,true,-1.,true)
	draw_rect(Rect2(0,285,W,39),DARK)
	_text(15,312,"First to last    %.2f ms" % ((times[-1]-times[0])/1000.),20)
	var ticks := refreshes[-1]-refreshes[0]
	_text(357,312,"%d refresh tick%s" % [ticks,"" if ticks==1 else "s"],20,accent)

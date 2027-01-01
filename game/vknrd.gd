extends "res://rtx_view.gd"
## NVIDIA Real-Time Denoisers (NRD) output and its noisy input.
func build(id: int, side: bool, viewport: SubViewport):
	open_pair(id, side, viewport, OS.get_environment("BEACON_NATIVE_" + str(id)), 17)
	caption = "576 × 288  •  One reflection ray per floor pixel"

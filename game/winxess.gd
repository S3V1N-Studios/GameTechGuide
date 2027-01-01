extends "res://vkngx.gd"
## Reuse the tram viewer and its movable 3× crop. The two readbacks here
## come from the Vulkan baseline and the Intel XeSS-SR D3D12 runner.
func build(id: int, side: bool, viewport: SubViewport):
	open_pair(id, side, viewport, OS.get_environment("BEACON_NATIVE_" + str(id)), 24)
	home = Vector2i(236, 108)
	corner = home
	caption = "288 × 144  →  576 × 288"

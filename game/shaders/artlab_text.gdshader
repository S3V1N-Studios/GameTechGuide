shader_type canvas_item;

uniform bool distance_field;
varying vec4 tint;
void vertex() { tint = COLOR; }
void fragment() {
	// Both channels are sampled from the same glyph atlas using linear filtering.
	vec2 glyph = texture(TEXTURE, UV).rg;
	float w = max(fwidth(glyph.g) * .5, .001);
	float coverage = distance_field ? smoothstep(.5-w, .5+w, glyph.g) : glyph.r;
	COLOR = vec4(tint.rgb, tint.a * coverage);
}

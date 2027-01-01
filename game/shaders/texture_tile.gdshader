shader_type canvas_item;
render_mode unshaded;
uniform sampler2D atlas : filter_linear_mipmap, repeat_enable;
uniform sampler2DArray separate : filter_linear_mipmap, repeat_enable;
uniform bool enabled;
uniform float level;
uniform float offset_x;

void fragment() {
	vec2 tiled = UV*vec2(4.0,2.0) + vec2(offset_x,0.0);
	float layer = step(0.5,UV.x);
	if (enabled) {
		COLOR = textureLod(separate,vec3(tiled,layer),level);
	} else {
		vec2 pos = vec2((fract(tiled.x)+layer)*0.5,tiled.y);
		COLOR = textureLod(atlas,pos,level);
	}
}

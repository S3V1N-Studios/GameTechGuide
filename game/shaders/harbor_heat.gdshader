shader_type canvas_item;
uniform sampler2D source : hint_screen_texture, filter_linear, repeat_disable;
uniform float clock;
uniform vec2 heater;
uniform vec2 extent;
void fragment(){
	vec2 p = (heater - SCREEN_UV) / extent;
	float mask = (1. - smoothstep(.55,1.,abs(p.x))) * smoothstep(0.,.14,p.y) * (1.-smoothstep(.57,1.,p.y));
	float wave = sin(p.y*21.-clock*8. + sin(p.x*6.+clock*4.)*2.);
	float flutter = cos(p.y*13.-clock*5.+p.x*11.+sin(clock*4.));
	vec2 shift = vec2(2.5*wave+1.15*flutter,1.75*flutter) * SCREEN_PIXEL_SIZE;
	COLOR = texture(source,SCREEN_UV + mask*shift);
}

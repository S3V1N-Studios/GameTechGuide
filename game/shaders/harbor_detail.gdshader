shader_type canvas_item;
uniform sampler2D source : hint_screen_texture, filter_nearest, repeat_disable;
uniform vec2 sample_at;
void fragment(){
	vec2 d = min(UV,1.-UV);
	COLOR = texture(source,sample_at + (UV-.5) * vec2(150.,92.) / vec2(576.,324.) / 3.);
	if(min(d.x*150.,d.y*92.)<3.) { COLOR = vec4(1.,.72,.24,1.); }
}

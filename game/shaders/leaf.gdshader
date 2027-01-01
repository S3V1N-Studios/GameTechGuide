shader_type spatial;
render_mode cull_disabled;
uniform vec3 paint : source_color;
uniform float clock;
uniform int mode;
uniform vec3 player;
void vertex(){
	vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	float weight=1.-UV.y;
	if(mode==198 || mode==197 || mode==182){
		VERTEX.x+=sin(clock*3.9+p.z*1.9+p.x*.46)*.31*weight;
	}
	if(mode==201){
		vec2 d=p.xz-player.xz;
		VERTEX.xz+=normalize(d+vec2(.001))*(1.-smoothstep(.05,1.2,length(d)))*weight*.55;
	}
}
void fragment(){
	ALBEDO=paint*(1.15-.47*UV.y);
	ROUGHNESS=.81;
	if(mode==117 || mode==203 || mode==204){BACKLIGHT=paint*2.3;}
}

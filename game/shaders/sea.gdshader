shader_type spatial;
render_mode cull_disabled;
uniform int mode;
uniform float clock;
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;
varying vec3 ws;
void vertex(){
	ws=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	if(mode==186 || mode==191){
		vec2 dir=normalize(vec2(.5,1.));
		float t=dot(ws.xz,dir)*2.3-clock*3.;
		VERTEX.y+=.22*sin(t);
		VERTEX.xz+=dir*.16*cos(t);
		NORMAL=normalize(vec3(-.506*dir.x*cos(t),1.-.368*sin(t),-.506*dir.y*cos(t)));
	}
	if(mode==196 || mode==368){
		float r=length(ws.xz-vec2(0.,-1.));
		VERTEX.y+=sin(r*11.-clock*13.)*.10*exp(-1.8*abs(r-mod(clock*1.25,4.)));
	}
}
void fragment(){
	vec2 p=ws.xz;
	float t=clock;
	if(mode==192){p+=vec2(sin(p.y*1.2)*.67,1.)*mod(t,4.);}
	float w=sin(10.*p.y+sin(2.4*p.x+t)*3.+t)+sin(6.*p.x-3.*p.y-t*.32);
	vec2 n=vec2(w,cos(p.x*5.+t*2.2+p.y*7.));
	if(mode==196 || mode==368){
		float r=length(p-vec2(0.,-1.));
		n+=vec2(4.*sin(r*11.-t*13.)*exp(-1.8*abs(r-mod(t*1.25,4.))));
	}
	float z=texture(depth_texture,SCREEN_UV).r;
	vec4 view=INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.-1.,z,1.);
	float depth=max(0.,VERTEX.z-view.z/view.w);
	vec3 col=mix(vec3(.014,.34,.36),vec3(.005,.087,.15),mode==193?clamp(depth*.44,0.,1.):.44);
	vec2 uv=SCREEN_UV+(mode==189?n*.021:vec2(0.));
	vec3 bottom=textureLod(screen_texture,uv,0.).rgb;
	col=mix(col,bottom,mode==189?.74:.34);
	if(mode==190 || mode==191){col+=vec3(.83)*smoothstep(.72,1.,1.-depth*.48+.12*w);}
	if(mode==187){col+=vec3(.72,1.,.83)*pow(1.-abs(sin(p.x*3.+sin(p.y*2.+t)+t*.73)*cos(p.y*4.-cos(p.x*3.-t))),14.)*.7;}
	if(mode==192){col+=vec3(.36)*smoothstep(1.25,1.82,w);}
	NORMAL=normalize(NORMAL+vec3(n.x,n.y,0.)*.087);
	ALBEDO=col;
	METALLIC=.05;
	ROUGHNESS=.23;
	SPECULAR=.62;
}

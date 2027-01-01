shader_type canvas_item;
render_mode unshaded;
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform int mode;
uniform float clock;
uniform vec2 light_uv;
uniform vec2 shutter;
uniform float strength = 1.0;
uniform float zoom = 0.0;
uniform vec4 inset;
uniform vec2 source;

float hash(vec2 p) { return fract(sin(dot(p,vec2(13.1,41.17))) * 17178.01); }
vec3 read_pixel(vec2 p) { return textureLod(screen,p,0.).rgb; }

// Each row of the derivative has weight 1, 2, 1 across its perpendicular axis.
float sobel(vec2 p, vec2 t) {
	vec3 tl=read_pixel(p-t), tr=read_pixel(p+vec2(t.x,-t.y));
	vec3 bl=read_pixel(p+vec2(-t.x,t.y)), br=read_pixel(p+t);
	vec3 gx=tr+br-tl-bl+2.*(read_pixel(p+vec2(t.x,0.))-read_pixel(p-vec2(t.x,0.)));
	vec3 gy=bl+br-tl-tr+2.*(read_pixel(p+vec2(0.,t.y))-read_pixel(p-vec2(0.,t.y)));
	return sqrt(dot(gx,gx)+dot(gy,gy))*.25;
}

vec2 refract_drop(vec2 p, vec2 center, vec2 texel, float radius) {
	vec2 q=(p-center)/texel/radius;
	float f=length(q);
	return q*(.73-.32*f*f)*radius*texel*(1.-smoothstep(.83,1.,f));
}

void fragment(){
	// Re-evaluate each effect at the center of the source pixel. The inset
	// enlarges real output pixels without any extra bilinear interpolation.
	vec2 px=FRAGCOORD.xy;
	if(zoom>0. && all(greaterThanEqual(px,inset.xy)) && all(lessThan(px,inset.xy+inset.zw))){
		px=source+floor((px-inset.xy)/zoom)+.5;
	}
	vec2 texel=SCREEN_PIXEL_SIZE;
	vec2 p=px*texel, d=p-.5;
	float r=dot(d,d);
	if(mode==457){p+=d*(r-.16)*strength;}
	if(mode==184){p.x+=.009*smoothstep(.2,.8,p.y)*sin(105.*p.y+8.*clock+sin(20.*p.x+clock*4.));}
	vec2 drop=vec2(0.);
	if(mode==515){
		drop=refract_drop(p,vec2(.53,.44),texel,34.)
			+refract_drop(p,vec2(.2,.67),texel,22.)
			+refract_drop(p,vec2(.76,.22),texel,16.)
			+refract_drop(p,vec2(.84,.74),texel,28.);
		p-=drop;
	}
	vec3 color=read_pixel(p);
	if(mode==515){ color+=vec3(.7,.92,1.)*max(0.,-drop.y*6.); }
	if(mode==455){color*=1.-smoothstep(.025,.45,r)*.85;}
	if(mode==454){
		color.r=read_pixel(p+d*r*.046).r;
		color.b=read_pixel(p-d*r*.046).b;
	}
	if(mode==456){color+=(hash(floor(px)+floor(clock*60.+.5))-.5)*.23;}
	if(mode==452 && length(shutter)>0.){
		color=vec3(0.);
		for(int j=0;j<17;j++){color+=read_pixel(p+shutter*(float(j)/16.-.5))/17.;}
	}
	if(mode==458){
		vec3 soft=mix(color,textureLod(screen,p,1.).rgb,.60);
		color=soft+strength*(soft-textureLod(screen,p,2.).rgb);
	}
	if(mode==310){color=mix(color, vec3(.018,.031,.07),smoothstep(.12,.39,sobel(p,texel)));}
	if(mode==448 || mode==449){
		vec2 ray=light_uv-p;
		vec2 aspect=vec2(16./9.,1.);
		float g=length(ray*aspect);
		color+=vec3(1.,.7,.28)*exp(-g*17.)*.53;
		if(mode==449){
			color+=vec3(.23,.47,1.)*exp(-abs(ray.y)*185.-abs(ray.x)*3.);
		}else{
			for(int i=1;i<6;i++){
				float f=float(i);
				vec2 v=(light_uv-.5)*(1.-.48*f)-d;
				float u=length(v*aspect)/sqrt(f);
				vec3 tint=mix(vec3(.17,.5,.48),vec3(.68,.27,.11),mod(f,2.));
				color+=tint*(.48+.42*smoothstep(.026,.036,u))*(1.-smoothstep(.034,.04,u));
			}
		}
	}
	// A neutral reference is part of the image, upstream of grading.
	if(mode==442 || mode==463){
		if(mode==442){
			color=mix(color,color*vec3(1.19,.92,.73)+vec3(.038,.012,.05),strength);
		}else{
			vec3 lamp=vec3(1.,.74,.48);
			color*=lamp;
			// Sample the same white patch after the simulated lamp. The
			// per-channel gains equalize the measured RGB at its red level.
			vec3 white_patch=max(vec3(.01),read_pixel(vec2(64.5,260.5)*texel)*lamp);
			color*=mix(vec3(1.),vec3(white_patch.r)/white_patch,strength);
		}
	}
	if(mode==557){color=color*vec3(1.22,.91,.74)+vec3(.04,.012,.05);}
	if(mode==475){
		float v=dot(color,vec3(.3,.59,.11));
		float h=step(.62,fract((px.x+px.y)*.19));
		float j=step(.68,fract((px.x-px.y)*.18));
		color=mix(vec3(.05,.06,.12),vec3(1.,.9,.73),clamp(v*1.7-(1.-step(.64,v))*h*.51-(1.-step(.38,v))*j*.45,0.,1.));
		color=mix(color,vec3(.04,.06,.1),smoothstep(.2,.56,sobel(p,texel)));
	}
	COLOR=vec4(color,1.);
}

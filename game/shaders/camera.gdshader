shader_type canvas_item;
render_mode unshaded;
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform int mode;
uniform float clock;
uniform float flare_x = 0.69;
float hash(vec2 p) { return fract(sin(dot(p,vec2(13.1,41.17))) * 17178.01); }
void fragment(){
	vec2 p=SCREEN_UV, d=p-0.5, texel=SCREEN_PIXEL_SIZE;
	float r=dot(d,d);
	if(mode==457){p+=d*(r-.16)*.82;}
	if(mode==184){p.x+=.009*smoothstep(.2,.8,p.y)*sin(105.*p.y+8.*clock+sin(20.*p.x+clock*4.));}
	if(mode==515){
		vec2 drops=fract(p*vec2(17.,10.)+vec2(0.,clock*-.32))-.5;
		p+=.072*drops*(1.-smoothstep(.05,.15,length(drops)));
	}
	vec3 color=textureLod(screen,p,0.).rgb;
	if(mode==455){color*=1.-smoothstep(.02,.45,r)*.88;}
	if(mode==454){
		color.r=texture(screen,p+d*r*.057).r;
		color.b=texture(screen,p-d*r*.057).b;
	}
	if(mode==456){color+=(hash(floor(FRAGCOORD.xy)+floor(clock*24.))-.5)*.18;}
	if(mode==452){
		color=vec3(0.);
		for(int j=0;j<13;j++){color+=texture(screen,p+vec2(float(j-6)*.003,0.)).rgb/13.;}
	}
	if(mode==458){color+=1.55*(color-textureLod(screen,p,1.6).rgb);}
	if(mode==310){
		vec3 a=texture(screen,p+vec2(texel.x,0.)).rgb-texture(screen,p-vec2(texel.x,0.)).rgb;
		vec3 b=texture(screen,p+vec2(0.,texel.y)).rgb-texture(screen,p-vec2(0.,texel.y)).rgb;
		color=mix(color, vec3(.018,.031,.07),smoothstep(.18,.45,length(a)+length(b)));
	}
	if(mode==448 || mode==449){
		vec2 light=vec2(flare_x,.22),to_light=light-p;
		float g=length(to_light*vec2(1.78,1.));
		color+=vec3(1.,.7,.28)*exp(-g*14.);
		if(mode==449){color+=vec3(.23,.47,1.)*exp(-abs(to_light.y)*185.-abs(to_light.x)*3.);}
		else {
			for(int i=1;i<6;i++){
				float f=float(i);
				vec2 v=(light-.5)*(1.-.42*f)-d;
				color+=vec3(.2,.115,.07)*(1.-smoothstep(.025,.031,length(v*vec2(1.78,1.))/sqrt(f)));
			}
		}
	}
	if(mode==442 || mode==557){color=color*vec3(1.22,.91,.74)+vec3(.04,.012,.05);}
	if(mode==463){color*=vec3(.78,.98,1.32);}
	if(mode==475){
		float v=dot(color,vec3(.3,.59,.11));
		float h=step(.62,fract((FRAGCOORD.x+FRAGCOORD.y)*.19));
		float j=step(.68,fract((FRAGCOORD.x-FRAGCOORD.y)*.18));
		color=mix(vec3(.05,.06,.12),vec3(1.,.9,.73),clamp(v*1.7-(1.-step(.64,v))*h*.51-(1.-step(.38,v))*j*.45,0.,1.));
	}
	COLOR=vec4(color,1.);
}

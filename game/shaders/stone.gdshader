shader_type spatial;
uniform int mode;
uniform float clock;
float hash(vec2 uv){return fract(dot(sin(uv),vec2(345.674,543.452)));}
float stone_noise(vec2 p){
	vec2 cell=floor(p); vec2 a=smoothstep(0.,1.,fract(p));
	return mix(mix(hash(cell),hash(cell+vec2(1.,0.)),a.x),mix(hash(cell+vec2(0.,1.)),hash(cell+vec2(1.,1.)),a.x),a.y);
}
void vertex(){
	if(mode==239){VERTEX.y+=.32*cos(VERTEX.x*5.2+clock*4.4);}
	if(mode==102 || mode==104){
		float h=mode==102?.14*sin(VERTEX.x*7.)*cos(VERTEX.z*8.):.054*hash(VERTEX.xz);
		VERTEX.y+=h;
	}
}
void fragment(){
	vec2 uv=UV*vec2(8.,6.);
	float n=stone_noise(uv*1.7)*.52+stone_noise(uv*4.2)*.29+stone_noise(uv*14.3)*.19;
	if(mode==126){uv+=stone_noise(uv*.97)*.92;}
	float cell=hash(floor(uv));
	vec2 t=fract(uv);
	float edge=min(min(t.x,t.y),min(1.-t.x,1.-t.y));
	vec3 col=mix(vec3(.095,.055,.041),vec3(.57,.29,.12),smoothstep(.012,.038,edge));
	if(mode==240){col=mix(vec3(.07,.41,.33),vec3(.88,.34,.038),smoothstep(.39,.51,n));}
	if(mode==64){col*=smoothstep(.02,.11,edge);}
	if(mode==137){col*=.43+1.08*n;}
	if(mode==125){col*=1.-.68*(1.-smoothstep(.01,.25,distance(t,vec2(.22+.52*cell,.62))));}
	if(mode==130){col=mix(vec3(.97,.87,.57),col,smoothstep(.02,.08,edge+n*.059));}
	if(mode==131 || mode==132){col*=.18+.82*smoothstep(.15,.65,n+(UV.y-.65)*.54);}
	if(mode==135 || mode==136 || (mode>=106 && mode<=109) || mode==211 || mode==212){
		float a=UV.y;
		if(mode==109){a+=.48*(1.-smoothstep(.01,.07,edge));}
		if(mode==108){a=COLOR.r;}
		float cover=smoothstep(.65,.9,a+n*.43);
		col=mix(col,mode==135?vec3(.95):vec3(.081,.276,.043)*(.47+n),cover);
	}
	if(mode==134 || mode==195){
		float wet=smoothstep(.34,.59,n);
		col*=1.-wet*.57; ROUGHNESS=mix(.93,.07,wet);
	} else {ROUGHNESS=.84;}
	ALBEDO=col;
}

shader_type spatial;
render_mode unshaded;
uniform sampler2D checks : source_color, filter_linear_mipmap, repeat_enable;
uniform bool blend_mips;
vec3 tinted(vec2 st,float level){
	vec3 dye=vec3(.82,.27,.08);
	if(mod(level,3.)==1.){dye=vec3(.03,.78,.66);}
	if(mod(level,3.)==2.){dye=vec3(.24,.39,.9);}
	return dye*(.38+.62*textureLod(checks,st,level).r);
}
void fragment(){
	vec2 st=UV*vec2(2.,10.);
	vec2 px=st*vec2(textureSize(checks,0));
	float level=clamp(log2(max(length(dFdx(px)),length(dFdy(px)))),0.,8.);
	if(blend_mips){
		ALBEDO=mix(tinted(st,floor(level)),tinted(st,ceil(level)),fract(level));
	}else{
		ALBEDO=tinted(st,round(level));
	}
}

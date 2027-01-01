shader_type spatial;
render_mode specular_schlick_ggx;
uniform int lesson;
uniform bool applied;
uniform float phase = 0.0;
varying vec3 point;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898,78.233))) * 43758.54);
}
float dust(vec2 p) {
	vec2 i = floor(p), f = smoothstep(vec2(0.),vec2(1.),fract(p));
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),
		mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}

void vertex() {
	if (lesson == 239 && applied) {
		float a = VERTEX.x*2.2 + VERTEX.z*.8 - phase;
		VERTEX.y += .49*sin(a);
		NORMAL = normalize(vec3(-1.078*cos(a),1.,-.392*cos(a)));
	}
	point = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
}

void fragment() {
	vec2 p = point.xz + point.y*vec2(.31,.78);
	float grain = dust(p*16.);
	float flecks = dust(p*72.);
	float mottling = dust(p*3.);
	vec3 soil = vec3(.42,.185,.074) * (.55+.37*grain+.46*flecks);
	vec3 rock = vec3(.245,.31,.39) * (.35+.72*mottling+.48*flecks);
	ROUGHNESS = .9;
	ALBEDO = rock;
	if (lesson == 195) {
		float wet = applied ? 1.-smoothstep(.78,.85,point.y+.065*grain) : 0.;
		ALBEDO = rock*mix(1.,.24,wet);
		ROUGHNESS = mix(.87,.14,wet);
		SPECULAR = mix(.32,.93,wet);
	} else if (lesson == 211) {
		float fade = applied ? 1.-smoothstep(.04,.46,point.y+.27*(grain-.5)) : 0.;
		ALBEDO = mix(rock,soil,fade);
	} else if (lesson == 210) {
		ALBEDO = soil;
	} else if (lesson == 212) {
		vec3 grass = vec3(.16,.36,.089)*(.22+.77*grain+.58*flecks);
		vec3 scree = vec3(.37,.39,.42) * (.44+.92*hash(floor(p*13.)));
		ALBEDO = applied ? grass*COLOR.r+soil*COLOR.g+scree*COLOR.b : grass;
	} else if (lesson == 239 || lesson == 240) {
		vec2 grid = UV * (lesson == 239 ? vec2(12.,8.) : vec2(3.,2.));
		vec2 cell = fract(grid);
		vec2 edge = min(cell,1.-cell);
		vec2 px = fwidth(grid);
		vec2 ink = smoothstep(px*.35,px*1.35,edge);
		float mask = min(ink.x,ink.y);
		ALBEDO = mix(vec3(.039,.32,.4),vec3(.055,.5,.46),mod(floor(grid.x)+floor(grid.y),2.));
		if (lesson == 240) {
			ALBEDO = vec3(.047,.39,.44);
			if (applied) {
				float n = sin(p.x*4.+mottling*5.+p.y*3.);
				ALBEDO = mix(vec3(.02,.18,.26),vec3(.84,.36,.11),smoothstep(-.65,.8,n));
			}
			float diag = abs(cell.x+cell.y-1.);
			mask = min(mask,smoothstep(px.x*.5,px.x*2.3,diag));
		}
		ALBEDO = mix(vec3(.01,.026,.055),ALBEDO,mask);
	}
}

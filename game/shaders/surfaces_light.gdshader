shader_type canvas_item;
uniform int example;
uniform bool feature;
uniform float sweep;
uniform sampler2D data_map : filter_linear, repeat_disable;

// Linear-light teaching models, converted to display values at the end.
float beam(float x, float radius) {
	return exp(-x*x/(2.0*radius*radius));
}

float spot(vec2 p, float radius) {
	return exp(-dot(p,p)/(2.0*radius*radius));
}

// A tapered, folded wax ear, modelled as a thickness field. Distances here
// are local to the wax, independent of screen scale or neighbouring objects.
float contour(vec2 p) {
	p.x -= 0.12*p.y + 0.07*sin(p.y*5.0);
	p.x /= 0.59-0.095*p.y;
	return length(p);
}

float thickness(vec2 p) {
	float rim = beam(contour(p)-0.83,0.093);
	float fold = beam(contour((p-vec2(0.04,-0.06))*vec2(1.55,1.48))-0.87,0.13);
	float lobe = spot(p-vec2(0.04,0.71),0.28);
	float bowl = spot(p-vec2(-0.16,0.09),0.17);
	return 0.36+0.23*p.y+0.19*rim+0.17*fold+0.47*lobe-0.24*bowl;
}

vec3 wax(vec2 p) {
	vec2 bulb = vec2(0.63*sweep,-0.59);
	float edge = contour(p);
	vec3 bg = vec3(0.006,0.017,0.037)+vec3(0.42,0.13,0.027)*spot(p-bulb,0.31);
	bg += vec3(0.95,0.68,0.33)*spot(p-bulb,0.095);
	float d = thickness(p);
	vec3 n = normalize(vec3(d-thickness(p+vec2(0.004,0.0)),d-thickness(p+vec2(0.0,0.004)),0.005));
	float lambert = max(0.0,dot(n,normalize(vec3(-0.78,-0.43,0.37))));
	vec3 red = vec3(0.68,0.067,0.025)*(0.18+0.53*lambert);
	// A narrow direct grazing light sets up the same boundary in both views.
	float direct = 1.0-smoothstep(0.51,0.55,length(p-bulb));
	red += vec3(0.37,0.087,0.033)*direct;
	if (feature) {
		vec3 diffuse = vec3(0.0);
		float total = 0.0;
		for (int j=-3; j<=3; j++) {
			for (int i=-3; i<=3; i++) {
				vec2 delta = vec2(float(i),float(j))*0.10;
				vec2 q = p+delta;
				if (contour(q)<1.0) {
					float weight = spot(delta,0.15);
					float input_light = 1.0-smoothstep(0.51,0.55,length(q-bulb));
					diffuse += weight*input_light*exp(-vec3(1.9,4.2,8.4)*max(thickness(q),0.06));
					total += weight;
				}
			}
		}
		red -= vec3(0.37,0.087,0.033)*direct;
		red += vec3(1.65,0.82,0.34)*diffuse/max(total,0.0001);
	}
	return mix(red,bg,smoothstep(0.992,1.008,edge));
}

vec3 hand(vec2 uv) {
	float mask = texture(data_map,uv).r;
	float incident = smoothstep(-1.0,1.0,uv.x*576.0 + uv.y*63.0 - (245.0+sweep*82.0));
	float falloff = 0.65+0.35*beam(uv.y-0.30,0.38);
	vec3 skin = vec3(0.21,0.054,0.033)+incident*falloff*vec3(0.71,0.42,0.22);
	return mix(vec3(0.006,0.017,0.037),skin,mask);
}

vec3 frosted(vec2 p) {
	vec2 bulb = vec2(237.0*sweep,-7.0);
	vec2 d = p-bulb;
	vec3 bg = vec3(0.006,0.017,0.037)+spot(d,50.0)*vec3(0.34,0.13,0.02);
	if (abs(d.x)<4.0 && d.y>10.0) { bg = vec3(0.27,0.37,0.45); }
	if (length(d)<24.0) { bg = vec3(1.0,0.86,0.49); }
	if (abs(d.x)<16.0 && d.y>20.0 && d.y<37.0) { bg = vec3(0.28,0.37,0.47); }
	// A frosted panel reradiates a broad spot of incident light. The
	// lamp silhouette is never alpha composited into the panel.
	if (abs(p.x)<172.0 && abs(p.y)<114.0) {
		vec3 panel = vec3(0.076,0.15,0.212)*(1.0-0.002*p.y);
		if (feature) {
			panel += vec3(1.04,0.55,0.15)*spot(d,57.0);
		}
		return panel;
	}
	if (abs(p.x)<181.0 && abs(p.y)<123.0) { return vec3(0.31,0.47,0.61); }
	return bg;
}

// Side view of a collimated beam, two absorbing slabs and a matte receiver.
// RGB optical depth is proportional to distance through the slab.
vec3 transmission(vec2 p) {
	bool thick = p.y>0.0;
	float y = p.y - (thick ? 76.0 : -76.0);
	float off = y-27.0*sweep;
	float depth = thick ? 3.0 : 1.0;
	vec3 sigma = vec3(1.63,0.18,0.38);
	float start = 212.0;
	float extent = 34.0*depth;
	float length_inside = clamp((p.x-start)/34.0,0.0,depth);
	vec3 power = exp(-sigma*length_inside);
	if (!feature && p.x>start+extent) { power = vec3(0.0); }
	vec3 base = vec3(0.006,0.017,0.037);
	if (p.x > 53.0 && p.x < 99.0 && abs(off)<22.0) {
		return p.x > 89.0 ? vec3(1.0,0.93,0.74) : vec3(0.36,0.47,0.59);
	}
	if (p.x>start && p.x<start+extent && abs(y)<58.0) {
		base = vec3(0.014,0.245,0.204);
		if (min(p.x-start,start+extent-p.x)<3.5 || abs(y)>54.0) {
			base = vec3(0.081,0.84,0.69);
		}
	}
	float beam_power = beam(off,13.0);
	if (p.x>408.0 && p.x<522.0 && abs(y)<59.0) {
		float radial = spot(vec2(p.x-462.0,off),19.0);
		return vec3(0.21,0.22,0.23)+power*1.24*radial;
	}
	if (p.x>=99.0 && p.x<=408.0) { base += 0.68*power*beam_power; }
	return base;
}

void fragment() {
	vec2 p = (UV-vec2(0.5))*vec2(576.0,324.0);
	vec3 c;
	if (example==114) {
		c = wax(p/145.0);
	} else if (example==115) {
		c = hand(UV);
	} else if (example==116) {
		c = frosted(p);
	} else {
		c = transmission(p+vec2(288.0,0.0));
	}
	COLOR = vec4(pow(max(c,vec3(0.0)),vec3(1.0/2.2)),1.0);
}

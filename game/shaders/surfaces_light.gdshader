shader_type canvas_item;
uniform int example;
uniform bool feature;
uniform float sweep;
uniform sampler2D data_map : filter_linear, repeat_disable;
uniform vec3 aperture;
uniform vec3 radiance;
uniform vec3 extinction;
uniform vec3 scattering;
uniform vec3 inward[32];
uniform float radius;
uniform float transmission;
uniform vec2 slab_width;

// Radiometry is in linear light. The final display conversion is shared.
float beam(float x, float width) {
	return exp(-x*x/(2.0*width*width));
}

float spot(vec2 p, float width) {
	return exp(-dot(p,p)/(2.0*width*width));
}

// Wax occupies 0 < z < thickness(p) in object space, with a planar back.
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
	return max(0.06,0.36+0.23*p.y+0.19*rim+0.17*fold+0.47*lobe-0.24*bowl);
}

float incident(vec2 p) {
	return 1.0-smoothstep(radius-0.02,radius+0.02,length(p-aperture.xy));
}

// Single-scattering volume integral. For every depth sample trace incident
// directions to the illuminated back face. Extinction applies on both legs.
vec3 scatter_wax(vec2 p, float thick) {
	vec3 sum = vec3(0.0);
	float step_size = thick/8.0;
	for (int j=0; j<8; j++) {
		float z = step_size*(float(j)+0.5);
		for (int i=0; i<32; i++) {
			vec3 wi = inward[i];
			float travel = z/wi.z;
			vec2 entry = p-wi.xy*travel;
			if (contour(entry)<1.0 && incident(entry)>0.0) {
				// Exclude paths crossing an intervening fold.
				vec2 mid = (p+entry)*0.5;
				if (contour(mid)<1.0 && thickness(mid)>0.5*z) {
					// Henyey-Greenstein phase function at g = 0.35.
					float phase = (1.0-0.35*0.35)/pow(1.0+0.35*0.35-0.7*wi.z,1.5);
					sum += phase*incident(entry)*exp(-extinction*(travel+thick-z));
				}
			}
		}
	}
	// 2pi/32 solid angle per ray, divided by 4pi in the phase function.
	return radiance*scattering*sum*(step_size/64.0);
}

vec3 wax(vec2 p) {
	float edge = contour(p);
	vec2 light = p-aperture.xy;
	vec3 bg = vec3(0.006,0.017,0.037)+vec3(0.42,0.13,0.027)*spot(light,0.31);
	bg += vec3(0.95,0.68,0.33)*spot(light,0.095);
	if (edge>1.01) { return bg; }
	float d = thickness(p);
	vec3 n = normalize(vec3(d-thickness(p+vec2(0.004,0.0)),d-thickness(p+vec2(0.0,0.004)),0.005));
	float lambert = max(0.0,dot(n,normalize(vec3(-0.78,-0.43,0.37))));
	vec3 red = vec3(0.68,0.067,0.025)*(0.18+0.53*lambert);
	red += radiance*incident(p)*exp(-extinction*d);
	if (feature) { red += scatter_wax(p,d); }
	return mix(red,bg,smoothstep(0.992,1.008,edge));
}

vec3 hand(vec2 uv) {
	float mask = texture(data_map,uv).r;
	float incident_light = smoothstep(-1.0,1.0,uv.x*576.0 + uv.y*63.0 - (245.0+sweep*82.0));
	float falloff = 0.65+0.35*beam(uv.y-0.30,0.38);
	vec3 skin = vec3(0.21,0.054,0.033)+incident_light*falloff*vec3(0.71,0.42,0.22);
	return mix(vec3(0.006,0.017,0.037),skin,mask);
}

// One-sided circular emitter parallel to the thin diffuser. Integrate the
// geometric form factor over the source disk, then apply a Lambertian BTDF.
vec3 diffuse_transmission(vec2 p) {
	float integral = 0.0;
	for (int i=0; i<32; i++) {
		float phi = 2.39996323*float(i);
		float r = radius*sqrt((float(i)+0.5)/32.0);
		vec3 delta = aperture-vec3(p,0.0)+vec3(r*cos(phi),r*sin(phi),0.0);
		float rr = dot(delta,delta);
		integral += delta.z*delta.z/(rr*rr);
	}
	return radiance*transmission*(radius*radius/32.0)*integral;
}

vec3 frosted(vec2 p) {
	vec2 d = p-aperture.xy;
	vec3 bg = vec3(0.006,0.017,0.037)+spot(d,50.0)*vec3(0.34,0.13,0.02);
	if (abs(d.x)<4.0 && d.y>10.0) { bg = vec3(0.27,0.37,0.45); }
	if (length(d)<radius) { bg = vec3(1.0,0.86,0.49); }
	if (abs(d.x)<16.0 && d.y>20.0 && d.y<37.0) { bg = vec3(0.28,0.37,0.47); }
	if (abs(p.x)<172.0 && abs(p.y)<114.0) {
		vec3 panel = vec3(0.076,0.15,0.212)*(1.0-0.002*p.y);
		return panel+diffuse_transmission(p);
	}
	if (abs(p.x)<181.0 && abs(p.y)<123.0) { return vec3(0.31,0.47,0.61); }
	return bg;
}

// Collimated rays travel along +X. Lookup the transmittance at the exact
// path length through the slab. The receiver inset faces the beam along -X.
vec3 beam_light(float x, vec2 offset, float path, float center) {
	float entry = 212.0;
	float inside = abs(offset.y+center)<58.0 ? clamp(x-entry,0.0,path) : 0.0;
	if (!feature && x>entry+path && inside>0.0) { return vec3(0.0); }
	float u = (inside+0.5)/float(textureSize(data_map,0).x);
	return radiance*texture(data_map,vec2(u,0.5)).rgb*spot(offset,16.0);
}

vec3 slab(vec2 p) {
	bool thick = p.y>0.0;
	float y = p.y - (thick ? 76.0 : -76.0);
	float center = 27.0*sweep;
	float off = y-center;
	float start = 212.0;
	float extent = thick ? slab_width.y : slab_width.x;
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
	if (p.x>408.0 && p.x<522.0 && abs(y)<59.0) {
		return vec3(0.21,0.22,0.23)+beam_light(408.0,vec2(p.x-462.0,off),extent,center)/PI;
	}
	if (p.x>=99.0 && p.x<=408.0) { base += 0.17*beam_light(p.x,vec2(0.0,off),extent,center); }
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
		c = slab(p+vec2(288.0,0.0));
	}
	COLOR = vec4(pow(max(c,vec3(0.0)),vec3(1.0/2.2)),1.0);
}

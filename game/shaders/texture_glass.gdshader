shader_type canvas_item;
render_mode unshaded;

// Orthographic rays against two crossing panes or three cut crystal leaves.
// The pass loop models re-drawing the geometry with the previous depth as a
// lower bound. It deliberately uses no GPU render targets or timing claims.
uniform bool peeling;
uniform bool enabled;
uniform float orbit;
uniform int preview = -1;
uniform bool detail;
uniform bool reference;

vec4 intersect_leaf(vec3 origin, vec3 ray, int i, out float distance_m) {
	float sign_x = (i == 0) ? -1.0 : 1.0;
	float theta = i == 2 ? 0.0 : 0.60 * sign_x;
	vec3 normal = vec3(-sin(theta), 0.0, cos(theta));
	vec3 across = vec3(cos(theta), 0.0, sin(theta));
	vec3 center = i == 2 ? vec3(0.0,0.03,0.02) : vec3(sign_x*0.27, -0.12*sign_x, 0.0);
	distance_m = dot(center - origin,normal) / dot(ray,normal);
	vec3 hit = origin + ray * distance_m - center;
	vec2 p = vec2(dot(hit,across),hit.y);
	vec3 tint = i == 2 ? vec3(1.0,0.73,0.12) : (i == 0 ? vec3(1.0,0.19,0.38) : vec3(0.02,0.86,0.99));
	float inset;
	if (peeling) {
		// Faceted leaves on three intersecting planes.
		float roll = i == 2 ? 0.0 : -0.88 * sign_x;
		p = mat2(vec2(cos(roll),sin(roll)),vec2(-sin(roll),cos(roll))) * p;
		inset = min(0.53 - abs(p.x), 0.76 - abs(p.x)*0.81 - abs(p.y)*0.76);
	} else {
		vec2 d = abs(p) - vec2(0.96, 0.64);
		inset = 0.08 - length(max(d,vec2(0.0))) - min(max(d.x,d.y),0.0);
	}
	float etch = 1.0-smoothstep(0.013,0.024,abs(inset-0.075));
	float edge = 1.0-smoothstep(0.018,0.033,inset);
	float shine = smoothstep(0.32,0.63,p.y-0.29*p.x);
	float pattern = max(edge,etch*0.67);
	tint = mix(tint,vec3(1.0),pattern*0.78 + shine*0.19);
	return vec4(tint, smoothstep(-0.005,0.005,inset)*(0.65+0.32*pattern));
}

void fragment() {
	vec2 p = (UV - vec2(0.5)) * (detail ? vec2(1.28,-0.96) : vec2(3.2,-2.4));
	vec3 right_axis = vec3(cos(orbit), 0.0, -sin(orbit));
	vec3 ray = -vec3(sin(orbit)*cos(0.24),sin(0.24),cos(orbit)*cos(0.24));
	vec3 up_axis = cross(right_axis,ray);
	vec3 origin = p.x*right_axis + p.y*up_axis - ray*4.0;
	vec4 surfaces[3];
	float depths[3];
	int layers = peeling ? 3 : 2;
	for (int k=0; k<layers; k++) {
		float d;
		surfaces[k] = intersect_leaf(origin,ray,k,d);
		depths[k] = d;
	}

	float grid = step(0.975, max(fract(p.x*4.0),fract(p.y*4.0)));
	vec3 backdrop = vec3(0.105,0.209,0.292) + vec3(grid*0.06 + p.y*0.025);
	float through = 1.0;
	vec3 light = vec3(0.0);
	if (enabled && !peeling && !reference) {
		float total = 0.0;
		for (int k=0; k<layers; k++) {
			float weight = surfaces[k].a * exp(-1.8*(depths[k]-4.0));
			light += weight * surfaces[k].rgb;
			total += weight;
			through *= 1.0-surfaces[k].a;
		}
		light *= (1.0-through) / max(0.0001,total);
	} else {
		float previous = 0.0;
		for (int pass_index=0; pass_index<layers; pass_index++) {
			vec4 sample_color = vec4(0.0);
			if (enabled || reference) {
				float nearest = 100.0;
				for (int k=0; k<layers; k++) {
					if (surfaces[k].a>0.0 && depths[k]>previous && depths[k]<nearest) {
						sample_color = surfaces[k];
						nearest = depths[k];
					}
				}
				previous = nearest;
			} else {
				// Whole-object ordering flips when the nearer center changes.
				int index = (!peeling && orbit > 0.0) ? 1-pass_index : pass_index;
				sample_color = surfaces[index];
			}
			if (preview == -1 || preview == pass_index) {
				light += through * sample_color.a * sample_color.rgb;
				through *= 1.0-sample_color.a;
			}
		}
	}
	COLOR = vec4(light + through*backdrop,1.0);
}

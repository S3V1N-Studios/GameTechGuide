shader_type canvas_item;
render_mode unshaded;

// Unit Fresnel. Importance sample GGX half vectors with the same sequence
// and separable Smith weights used for the white-furnace readout in GDScript.
uniform float roughness;
uniform float angle;
uniform bool enabled;
uniform sampler2D albedo_lut : filter_nearest, repeat_disable;
uniform float mean_albedo;
const int SAMPLES = 384;

float smith(float c, float a2) {
	return 2.0*c/(c+sqrt(c*c*(1.0-a2)+a2));
}

vec3 studio(vec3 l) {
	float key = max(0.0,dot(l,normalize(vec3(-0.58 + angle,0.78,0.4))));
	float rim = smoothstep(0.70,0.88,l.x)*smoothstep(-0.12,0.25,l.y);
	return mix(vec3(0.115,0.084,0.068),vec3(0.42,0.65,0.84),smoothstep(-0.20,0.23,l.y))
		+ vec3(1.8,1.65,1.35)*pow(key,9.0) + vec3(rim*0.8);
}

void fragment() {
	vec2 p = (UV-0.5)*vec2(2.0,-2.0);
	float radius = length(p);
	vec3 radiance = vec3(0.0);
	if (radius < 1.0) {
		vec3 n = vec3(p,sqrt(max(0.0001,1.0-dot(p,p))));
		vec3 t = normalize(cross(vec3(0.0,1.0,0.0),n));
		vec3 b = cross(n,t);
		float a2 = pow(roughness,4.0);
		float energy = 0.0;
		vec2 turn = vec2(1.0,0.0);
		for (int j=0; j<SAMPLES; j++) {
			float u = (float(j)+0.5)/float(SAMPLES);
			float c = sqrt((1.0-u)/(1.0-u+a2*u));
			vec3 h = (turn.x*t+turn.y*b)*sqrt(1.0-c*c) + n*c;
			turn = mat2(vec2(-0.7373689,0.6754903),vec2(-0.6754903,-0.7373689))*turn;
			vec3 l = 2.0*h.z*h - vec3(0.0,0.0,1.0);
			float nl = dot(n,l);
			if (nl>0.0 && h.z>0.0) {
				float w = smith(n.z,a2)*smith(nl,a2)*h.z/(n.z*c);
				radiance += studio(l)*w;
				energy += w;
			}
		}
		radiance /= float(SAMPLES);
		if (enabled) {
			// Ideal-conductor Kulla–Conty lobe. The complement of the GGX
			// albedo in BOTH directions sets the strength of repeated scatter.
			// Integrate the studio again over the incident hemisphere with
			// solid angle 2*pi/bins. The GGX radiance above stays untouched.
			float missed = 1.0 - clamp(energy / float(SAMPLES), 0.0, 1.0);
			int bins = textureSize(albedo_lut,0).x;
			vec3 extra = vec3(0.0);
			turn = vec2(1.0,0.0);
			for (int j=0; j<bins; j++) {
				float nl = (float(j)+0.5)/float(bins);
				vec3 l = n*nl + (turn.x*t + turn.y*b)*sqrt(1.0-nl*nl);
				turn = mat2(vec2(-0.7373689,0.6754903),vec2(-0.6754903,-0.7373689))*turn;
				float incoming = texelFetch(albedo_lut,ivec2(j,0),0).r;
				float brdf = (1.0-incoming)*missed/(PI*max(1.0-mean_albedo,0.000001));
				extra += studio(l)*nl*brdf;
			}
			radiance += extra*(2.0*PI/float(bins));
		}
	}
	// Encode the linear studio values for this non-HDR 2D canvas.
	vec3 rgb = mix(12.92*radiance,1.055*pow(radiance,vec3(1.0/2.4))-0.055,
		step(vec3(0.0031308),radiance));
	COLOR = vec4(rgb,1.0-smoothstep(0.985,1.0,radius));
}

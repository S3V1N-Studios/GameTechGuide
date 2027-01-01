shader_type spatial;
render_mode unshaded, cull_disabled;

// Evaluate the BRDF explicitly in linear light. The world-space inputs come
// from the scene lights and mesh, and are shared by both orthographic views.
uniform int example;
uniform bool feature;
uniform float sweep;
uniform vec3 tint : source_color = vec3(1.0);
uniform float roughness = 0.46;
uniform float metalness = 0.0;
uniform sampler2D data_map : filter_linear, repeat_disable;
uniform vec3 light_direction;
uniform vec3 radiance;
uniform vec3 light_center;
uniform vec3 light_width;
uniform vec3 light_height;
uniform float coat_roughness = 0.0;
uniform vec2 slope;
uniform float diffuse_gain = 1.0;
uniform float specular_gain = 1.0;

float ggx(float nh, float a) {
	float d = 1.0 + nh * nh * (a * a - 1.0);
	return a * a / (PI * d * d);
}

vec3 fresnel(vec3 f0, float cosine) {
	return f0 + (1.0-f0) * pow(clamp(1.0-cosine,0.0,1.0),5.0);
}

// Height-correlated Smith visibility including the projected area denominator.
// For an isotropic surface, the two stretched direction lengths reduce to
// sqrt(a*a + (1-a*a)*cosine*cosine).
float visibility(float nv, float nl, float a) {
	float vl = sqrt(a*a + (1.0-a*a)*nl*nl);
	float vv = sqrt(a*a + (1.0-a*a)*nv*nv);
	return 0.5 / max(0.00001,nv*vl + nl*vv);
}

vec3 lit_sample(vec3 n, vec3 v, vec3 l) {
	vec3 h = normalize(l + v);
	float nl = max(dot(n,l),0.0);
	float nv = max(dot(n,v),0.002);
	float nh = max(dot(n,h),0.0);
	float a = roughness * roughness;
	float d = ggx(nh,a);
	float vis = visibility(nv,nl,a);
	vec3 fill = tint * 0.055;
	vec3 diffuse = tint * diffuse_gain / PI;
	vec3 f0 = mix(vec3(0.04),tint,metalness);
	vec3 f = fresnel(f0,dot(v,h));
	if (example==120) {
		// The plotted, normalized distribution and the actual BRDF consume
		// the same sampled table. Lookup is by cosine of half-vector angle.
		float width = float(textureSize(data_map,0).x);
		d = texture(data_map,vec2((nh*(width-1.0)+0.5)/width,0.5)).r;
		fill *= 0.36;
	} else if (example==94) {
		if (!feature) {
			float phong = pow(max(0.0,dot(reflect(-l,n),v)),0.5/(a*a));
			return fill + radiance*nl*(diffuse + vec3(0.38*phong));
		}
		diffuse *= (1.0-f) * (1.0-metalness);
		// Both materials receive the same ambient fill and moving white lamp.
	} else if (example==111) {
		// Both the normal distribution and the Smith term use the rotated
		// tangent frame, including on the isotropic reference.
		float angle = sweep*PI*0.5;
		vec3 t = normalize(cross(vec3(-sin(angle),cos(angle),0.0),n));
		vec3 b = cross(n,t);
		vec3 q = vec3(dot(t,h)/slope.x, dot(b,h)/slope.y, nh);
		d = 1.0 / max(0.00001,PI*slope.x*slope.y*dot(q,q)*dot(q,q));
		float vl = length(vec3(slope.x*dot(t,l),slope.y*dot(b,l),nl));
		float vv = length(vec3(slope.x*dot(t,v),slope.y*dot(b,v),nv));
		vis = 0.5 / max(0.00001,nv*vl+nl*vv);
		fill += tint*0.14*(0.5+n.y*0.5);
	}
	return fill + radiance*nl*(diffuse + specular_gain*d*vis*f);
}

// Integrate a rectangular softbox over the world-space panel. Each patch
// subtends cos(theta) * dA / distance^2 steradians at the shading point.
vec3 polish(vec3 p, vec3 n, vec3 v, vec2 uv) {
	float nv = max(dot(n,v),0.001);
	float base = (example==99) ? texture(data_map,uv).r : roughness;
	float a = max(0.021,base*base);
	float coat = coat_roughness*coat_roughness;
	vec3 axis = normalize(cross(light_width,light_height));
	float area = length(cross(light_width,light_height));
	vec3 sum = vec3(0.0);
	for (int y=0; y<32; y++) {
		vec3 row = light_center + light_height*((float(y)+0.5)/32.0-0.5);
		for (int x=0; x<4; x++) {
			vec3 delta = row + light_width*((float(x)+0.5)/4.0-0.5) - p;
			vec3 l = normalize(delta);
			float nl = max(dot(n,l),0.0);
			if (nl>0.0) {
				vec3 h = normalize(l+v);
				float nh = clamp(dot(n,h),0.0,1.0);
				float f = fresnel(vec3(0.04),dot(v,h)).r;
				float flux = nl*max(dot(l,axis),0.0)/dot(delta,delta);
				vec3 value = vec3(ggx(nh,a)*visibility(nv,nl,a)*f);
				if (example==110) {
					value += (1.0-f)*tint/PI;
					if (coat>0.0) {
						// Refraction is neglected. Attenuate both boundary
						// crossings before adding the top interface reflection.
						float fin = fresnel(vec3(0.04),nl).r;
						float fout = fresnel(vec3(0.04),nv).r;
						value *= (1.0-fin)*(1.0-fout);
						value += vec3(ggx(nh,coat)*visibility(nv,nl,coat)*f);
					}
				}
				sum += flux*value;
			}
		}
	}
	vec3 fill = (example==99) ? tint : tint*(0.36+0.48*nv);
	return fill + sum*radiance*area/128.0;
}

vec3 velvet(vec3 n, vec3 v, vec3 l, vec2 uv) {
	float nl = max(dot(n,l),0.0);
	float nv = max(dot(n,v),0.0);
	float nh = max(dot(n,normalize(l+v)),0.0);
	float weave = 0.94 + 0.06*sin(uv.x*700.0)*sin(uv.y*530.0);
	vec3 cloth = tint*(0.24+radiance*nl/PI)*weave;
	if (feature) {
		// Charlie cloth distribution with Neubelt visibility.
		float p = 1.0/roughness;
		float d = (2.0+p)*pow(max(0.0,1.0-nh*nh),p*0.5)/(2.0*PI);
		float vis = 0.25/max(0.01,nl+nv-nl*nv);
		cloth += radiance*vec3(0.79,0.17,0.28)*d*vis*nl*weave;
	}
	return cloth;
}

void fragment() {
	vec3 n = normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
	vec3 v = INV_VIEW_MATRIX[2].xyz;
	if (example==112) {
		ALBEDO = velvet(n,v,light_direction,UV);
	} else if (example==99 || example==110) {
		ALBEDO = polish((INV_VIEW_MATRIX*vec4(VERTEX,1.0)).xyz,n,v,UV);
	} else {
		ALBEDO = lit_sample(n,v,light_direction);
	}
}

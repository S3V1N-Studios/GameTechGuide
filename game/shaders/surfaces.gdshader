shader_type spatial;
render_mode unshaded, cull_disabled;

// The rig uses orthographic projection. Both camera and lamp directions are
// parallel across a sample, so an orbit is independent of sample placement.
uniform int example;
uniform bool feature;
uniform float sweep;
uniform vec3 tint : source_color = vec3(1.0);
uniform float roughness = 0.46;
uniform float metalness = 0.0;
uniform sampler2D data_map : filter_linear, repeat_disable;

float ggx(float nh, float a) {
	float d = 1.0 + nh * nh * (a * a - 1.0);
	return a * a / (PI * d * d);
}

float smith(float nx, float a) {
	return 2.0 * nx / (nx + sqrt(a*a + (1.0-a*a)*nx*nx));
}

// Both distributions have equal peaks and the same integrated projected area.
float blinn(float nh, float a) {
	float exponent = 2.0/(a*a) - 2.0;
	return (exponent+2.0) * pow(nh,exponent) / (2.0*PI);
}

vec3 lit_sample(vec3 n, vec3 v, vec3 l) {
	vec3 h = normalize(l + v);
	float nl = max(dot(n,l),0.0);
	float nv = max(dot(n,v),0.002);
	float nh = max(dot(n,h),0.0);
	float vh = max(dot(v,h),0.0);
	float a = roughness * roughness;
	float d = ggx(nh,a);
	vec3 fill = tint * 0.055;
	vec3 diffuse = tint / PI;
	vec3 f0 = mix(vec3(0.04),tint,metalness);
	vec3 f = f0 + (1.0-f0) * pow(1.0-vh,5.0);
	if (example==120) {
		if (!feature) { d = blinn(nh,a); }
		// Isolate the distribution by using the same Fresnel and masking.
		diffuse = vec3(0.0);
		fill *= 0.36;
	} else if (example==94) {
		if (!feature) {
			// Classic artist-controlled white Phong highlight over diffuse.
			float phong = pow(max(0.0,dot(reflect(-l,n),v)),0.5/(a*a));
			return fill + 2.1*nl*(diffuse + vec3(0.38*phong));
		}
		diffuse *= (1.0-f) * (1.0-metalness);
		fill += f0 * (0.065 + 0.09*n.y);
	} else if (example==271) {
		if (!feature) { diffuse = vec3(0.0); }
		if (roughness>0.7) { d = 0.0; }
	} else if (example==111 && feature) {
		// Elliptical GGX distribution in a tangent frame turned about N.
		float angle = sweep*PI*0.5;
		vec3 t = normalize(cross(vec3(-sin(angle),cos(angle),0.0),n));
		vec3 b = cross(n,t);
		float ax = a*3.6;
		float ay = a/3.6;
		vec3 q = vec3(dot(t,h)/ax, dot(b,h)/ay, nh);
		d = 1.0 / max(0.00001,PI*ax*ay*dot(q,q)*dot(q,q));
	}
	if (example==111) {
		diffuse = vec3(0.0);
		fill += tint*0.14*(0.5+n.y*0.5);
	}
	vec3 spec = d * smith(nv,a) * smith(nl,a) * f / (4.0*nv);
	float radiance = (example==120 || example==111) ? 0.94 : 2.1;
	return fill + radiance * (diffuse * nl + spec);
}

// A long studio strip integrated along its length. Rougher reflections
// spread across a wider angle while their peak gets dimmer.
float strip(float x, float width) {
	return exp(-0.5*x*x/(width*width));
}

vec3 polish(vec3 n, vec3 v, vec2 uv) {
	vec3 r = reflect(-v,n);
	float x = atan(r.x,r.z);
	vec3 sky = vec3(0.45,0.76,1.0);
	if (example == 99) {
		float rough = texture(data_map,uv).r;
		float width = 0.045 + rough*rough*0.67;
		float shine = strip(x - sweep*0.54,width);
		shine += 0.25*strip(x + 0.84 - sweep*0.54,width*0.55);
		return tint + sky*0.14*shine/width;
	}
	// A diffuse painted body with a broad base reflection. The second lobe
	// reflects part of the light before it reaches the underlying finish.
	float offset = x-1.45*sweep-0.125*n.y;
	vec3 paint = tint*(0.16+max(dot(n,normalize(vec3(-0.3,0.8,0.6))),0.0));
	paint += sky*0.24*strip(offset,0.36);
	if (feature) {
		float fresnel = 0.04+0.96*pow(1.0-max(dot(n,v),0.0),5.0);
		paint = paint*(1.0-fresnel)+vec3(66.0)*fresnel*strip(offset,0.06);
	}
	return paint;
}

vec3 velvet(vec3 n, vec3 v, vec3 l, vec2 uv) {
	float nl = max(dot(n,l),0.0);
	float nv = max(dot(n,v),0.0);
	float nh = max(dot(n,normalize(l+v)),0.0);
	float weave = 0.94 + 0.06*sin(uv.x*700.0)*sin(uv.y*530.0);
	vec3 cloth = tint*(0.24+nl)*weave;
	if (feature) {
		// Charlie cloth distribution with Neubelt visibility.
		float p = 1.0/0.52;
		float d = (2.0+p)*pow(max(0.0,1.0-nh*nh),p*0.5)/(2.0*PI);
		float vis = 0.25/max(0.01,nl+nv-nl*nv);
		cloth += vec3(2.4,0.51,0.81)*d*vis*nl*weave;
	}
	return cloth;
}

void fragment() {
	vec3 n = normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
	vec3 v = INV_VIEW_MATRIX[2].xyz;
	vec3 l = normalize(vec3(-0.54,0.48,0.9));
	if (example==94) { l = normalize(vec3(1.5*sweep,0.42,0.75)); }
	if (example==111) { l = normalize(vec3(-0.21,0.24,0.97)); }
	if (example==112) {
		ALBEDO = velvet(n,v,normalize(vec3(1.6*sweep,0.28,0.83)),UV);
	} else if (example==99 || example==110) {
		ALBEDO = polish(n,v,UV);
	} else {
		ALBEDO = lit_sample(n,v,l);
	}
}

shader_type canvas_item;
// Deferred lighting. This draw receives the modified material and the
// visible normal and depth at each pixel. It has no access to decal art.
uniform sampler2D surfaces : filter_nearest, repeat_disable;
uniform sampler2D geometry : filter_nearest, repeat_disable;
uniform float sweep;
uniform float camera_z;
uniform float pixels_per_unit;

void fragment() {
	vec4 s = texture(surfaces,UV);
	vec4 hit = texture(geometry,UV);
	vec2 xy = (UV-vec2(0.5))*vec2(textureSize(surfaces,0))*vec2(1.0,-1.0)/pixels_per_unit;
	vec3 p = vec3(xy,camera_z-hit.w);
	vec3 n = normalize(hit.xyz);
	vec3 base = pow(s.rgb,vec3(2.2));
	vec3 color = 0.27*base;
	float a2 = s.a*s.a*s.a*s.a;
	float nv = max(n.z,0.001);
	float gv = 2.0*nv/(nv+sqrt(a2+(1.0-a2)*nv*nv));
	// Uniform line of emitters moving across the two curved plates.
	for (int j=0; j<24; j++) {
		vec3 delta = vec3(4.2*sweep,(float(j)+0.5)/6.0-2.0,3.0)-p;
		vec3 l = normalize(delta);
		float nl = max(dot(n,l),0.0);
		float gl = 2.0*nl/(nl+sqrt(a2+(1.0-a2)*nl*nl));
		vec3 h = normalize(l+vec3(0.0,0.0,1.0));
		float nh = max(dot(n,h),0.0);
		float d = 1.0+(a2-1.0)*nh*nh;
		float f = 0.04+0.96*pow(1.0-h.z,5.0);
		float spec = gv*gl*f*a2/(4.0*nv*PI*d*d);
		color += (36.0/24.0)*(base*nl*(1.0-f)/PI+vec3(spec))/dot(delta,delta);
	}
	COLOR = vec4(pow(color,vec3(1.0/2.2)),1.0);
}

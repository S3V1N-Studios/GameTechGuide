shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled, fog_disabled;
varying vec3 ray;
float hash_at(vec3 p) {
	p = fract(p * vec3(.1031,.103,.0973));
	p += dot(p,p.yzx + 33.33);
	return fract((p.x+p.y)*p.z);
}
float clouds(vec3 p) {
	vec3 cell = floor(p);
	vec3 f = smoothstep(vec3(0.),vec3(1.),fract(p));
	vec3 u = vec3(1.,0.,0.);
	return mix(
		mix(mix(hash_at(cell),hash_at(cell+u),f.x),mix(hash_at(cell+u.yxz),hash_at(cell+u.xxy),f.x),f.y),
		mix(mix(hash_at(cell+u.yyx),hash_at(cell+u.xyx),f.x),mix(hash_at(cell+u.yxx),hash_at(cell+vec3(1.)),f.x),f.y),f.z);
}
void vertex(){ray = VERTEX;}
void fragment(){
	vec3 p = normalize(ray);
	float n = .68 * clouds(p*6.) + .24 * clouds(p*13.) + .08 * clouds(p*30.);
	vec3 air = mix(vec3(.82,.77,.56),vec3(.033,.18,.54),sqrt(max(0.,p.y)));
	ALBEDO = mix(air,vec3(1.,.98,.90),smoothstep(.49,.69,n)*smoothstep(.0,.17,p.y));
}

shader_type sky;
// All distances here and in the two-channel atmosphere table are kilometres.
// The table stores integrated gas and aerosol densities on rays to space.
uniform sampler2D columns : filter_linear, repeat_disable;
uniform sampler2D phase_curve : filter_linear, repeat_disable;
uniform vec3 sun_axis;
uniform vec3 lighting_axis;
uniform vec3 molecular;
uniform float aerosol;
uniform float altitude;
uniform float sea_dip;
uniform float air_dip;
uniform float radius;
uniform float ceiling;
uniform vec2 scale_height;

vec2 solar_column(float h, float cosine) {
	vec2 size = vec2(textureSize(columns, 0));
	vec2 uv = vec2(clamp(cosine,0.,1.), sqrt(clamp(h/ceiling,0.,1.)));
	return textureLod(columns,(uv*(size-1.)+.5)/size,0.).rg;
}

vec3 transmission(vec2 column) {
	return exp(-molecular*column.x - vec3(aerosol*column.y));
}

void sky() {
	vec3 original = normalize(EYEDIR);
	float elevation = asin(clamp(original.y,-1.,1.)) + sea_dip;
	// The control sky stays at sea level while tracking the same horizon.
	float angle = max(0.,elevation) - air_dip;
	vec3 ray = vec3(original.x,0.,original.z);
	ray *= cos(angle) / max(.00001,length(ray));
	ray.y = sin(angle);
	float observer_radius = radius + altitude;
	float b = observer_radius * ray.y;
	float upper = (ceiling-altitude) * (2.*radius + ceiling + altitude);
	float reach = sqrt(b*b+upper)-b;
	float mu = clamp(dot(ray,lighting_axis),-1.,1.);
	float pr = 3.*(1.+mu*mu)/(16.*PI);
	// Each sample of the Mie table is power per unit solid angle.
	float size = float(textureSize(phase_curve,0).x);
	float coord = (.5*(mu+1.)*(size-1.)+.5)/size;
	float pm = textureLod(phase_curve,vec2(coord,.5),0.).r;
	vec3 scatter = vec3(0.);
	vec2 column = vec2(0.);
	const int STEPS = 32;
	float start = 0.;
	for (int i = 1; i <= STEPS; i++) {
		float u = float(i)/float(STEPS);
		float stop = reach*u*u;
		float s = .5*(start+stop);
		vec3 position = vec3(0.,observer_radius,0.) + ray*s;
		float h = max(0.,length(position)-radius);
		vec2 local = exp(-vec2(h)/scale_height)*(stop-start);
		float cosine = dot(normalize(position), lighting_axis);
		vec2 sunlight = solar_column(h,cosine);
		vec3 attenuation = transmission(sunlight + column + .5*local);
		scatter += attenuation*(molecular*local.x*pr + vec3(aerosol*local.y*pm));
		column += local;
		start = stop;
	}
	// The enlarged disc makes its changing color legible at the guide's scale.
	float disc = 1.-smoothstep(.022,.026,length(original-sun_axis));
	vec3 direct = transmission(solar_column(altitude,sun_axis.y));
	vec3 sky_light = vec3(.003,.007,.016) + 18.*scatter + 14.*disc*direct;
	vec3 water = mix(vec3(.009,.052,.095),vec3(.18,.34,.45),exp(min(0.,elevation)*9.));
	COLOR = mix(water,sky_light,smoothstep(-.002,.002,elevation));
}

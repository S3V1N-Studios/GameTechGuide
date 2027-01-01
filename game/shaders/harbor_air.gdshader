shader_type sky;
// A thin, exponential atmosphere. Optical depths are illustrative.
// The atmosphere and sun disc can use separate elevations for the painted control.
uniform vec3 to_sun;
uniform vec3 sky_sun;
uniform float altitude;
uniform float horizon_shift;
uniform float molecules = 1.;
uniform float particles = 1.;
uniform bool show_ocean = false;

void sky() {
	vec3 d = normalize(EYEDIR);
	float h = d.y + horizon_shift;
	float mu = dot(d, sky_sun);
	float depth = max(0., h);
	float air = exp(-altitude / 8.);
	float dust = exp(-altitude / 1.3);
	float solar_path = 1. / max(.026, sky_sun.y + .017);
	float path = 1. / sqrt(.012 + depth * depth);
	vec3 rayleigh = molecules * vec3(.058, .135, .31) * air;
	float mie = .026 * particles * dust;
	vec3 extinction = rayleigh + vec3(mie);
	vec3 sunlight = exp(-extinction * solar_path * .62);
	vec3 scattered = vec3(.009,.017,.038);
	scattered += sunlight * (1. - exp(-rayleigh * path)) * (.86 + .48 * mu * mu);
	// Forward lobe of the Henyey-Greenstein phase function.
	float g = .83;
	float lobe = (1. - g*g) / pow(max(.001, 1. + g*g - 2.*g*mu), 1.5);
	scattered += sunlight * (1. - exp(-mie * path)) * (.28 + .31 * lobe);
	scattered += sunlight * exp(-depth * 10.) * (.32 * molecules * air + .18 * particles * dust);
	float disc = 1. - smoothstep(.026, .031, length(d - to_sun));
	scattered += 12. * disc * exp(-extinction * solar_path);
	vec3 water = mix(vec3(.013,.082,.13), vec3(.28,.45,.58), exp(min(0.,h) * 12.));
	COLOR = mix(water, scattered, smoothstep(-.002, .003, show_ocean ? h : d.y));
}

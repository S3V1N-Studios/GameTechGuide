shader_type canvas_item;
uniform bool transmit;
uniform vec2 lamp;
uniform float power;
uniform sampler2D attenuation : filter_linear, repeat_disable;

float ellipse(vec2 p, vec2 center, vec2 r) {
	return (length((p-center)/r)-1.0)*min(r.x,r.y);
}

float bump(float d, float w) {
	return exp(-d*d/(w*w));
}

float ear_distance(vec2 p) {
	float body = ellipse(p,vec2(4.,-18.),vec2(82.,107.));
	float lobe = ellipse(p,vec2(-6.,64.),vec2(47.,53.));
	return min(body,lobe)-8.*bump(body-lobe,19.);
}

// The carved height field supplies the visible normal and the optical path.
float height_at(vec2 p) {
	float d = ear_distance(p);
	float inner = ellipse(p, vec2(-2.,-18.), vec2(49.,72.));
	float hole = ellipse(p, vec2(-26.,4.), vec2(29.,36.));
	return (1.-smoothstep(-7.,0.,d)) * (8. + 8.*bump(d+13.,10.)
		- 3.*(1.-smoothstep(-11.,13.,inner)) + 3.*bump(inner+5.,8.)
		- 2.*(1.-smoothstep(-14.,6.,hole)));
}

vec3 through_skin(vec2 p, vec3 incident) {
	float d = ear_distance(p);
	float thickness = .32 + .16*max(0.,-d) + .025*height_at(p);
	float distance_in_skin = thickness / max(.2,abs(incident.z));
	vec3 transmission = texture(attenuation,vec2(clamp(distance_in_skin/8.,0.,1.),.5)).rgb;
	vec2 edge = normalize((p - vec2(0.,-18.)) / vec2(82.,107.) + vec2(.0001));
	float facing = max(0.,dot(edge,normalize(incident.xy)));
	return transmission * facing * (1.-smoothstep(-2.,1.,d));
}

void fragment() {
	vec2 p = UV * vec2(576.,324.);
	vec3 bg = mix(vec3(.045,.092,.16),vec3(.19,.26,.34),1.-UV.y);
	float face = ellipse(p,vec2(138.,95.),vec2(196.,203.));
	vec3 cheek = vec3(.62,.308,.227) * (.68+.32*bump(face+72.,125.));
	cheek += .061*bump(face+57.,51.);
	cheek *= 1.-.53*bump(ellipse(p,vec2(310.,154.),vec2(79.,97.)),29.);
	float hair = ellipse(p, vec2(150.,-29.),vec2(214.,97.));
	cheek = mix(cheek,vec3(.118,.078,.09),1.-smoothstep(-1.,1.,hair));
	float lid = ellipse(p, vec2(151.,120.),vec2(23.,32.));
	cheek = mix(cheek,vec3(.046,.064,.09),1.-smoothstep(-1.,1.,lid));
	cheek += vec3(.67,.73,.73)*bump(length(p-vec2(143.,106.)),5.);
	vec3 surface = mix(bg,cheek,1.-smoothstep(-1.,1.,face));
	vec2 ear = p - vec2(345.,157.);
	ear.x += .25*ear.y;
	float d = ear_distance(ear);
	if (d < 1.5) {
		float concha = ellipse(ear,vec2(-2.,-18.),vec2(49.,72.));
		float canal = ellipse(ear,vec2(-26.,4.),vec2(29.,36.));
		vec2 dx = vec2(1.,0.);
		vec2 dy = vec2(.25,1.);
		float gx = height_at(ear+dx)-height_at(ear-dx);
		float gy = height_at(ear+dy)-height_at(ear-dy);
		float pore = fract(sin(dot(floor(p),vec2(41.21,93.17)))*3758.157);
		vec3 n = normalize(vec3(-gx,-gy,2.) + vec3(.05,-.07,0.)*(pore-.5));
		vec3 key = normalize(vec3(lamp-p,48.));
		vec3 half_vector = normalize(key + vec3(0.,0.,1.));
		float diffuse = max(0.,dot(n,key));
		float spec = pow(max(0.,dot(n,half_vector)),100.);
		vec3 pigment = vec3(.56,.254,.185) * (.76+.24*smoothstep(-12.,15.,concha));
		pigment *= .50+.50*smoothstep(-15.,17.,canal);
		vec3 lit = pigment * (.68 + .37*diffuse*power + .051*pore);
		if (transmit) {
			// A normalized screen-space diffusion kernel spreads backlight
			// farther in the red channel. Gloss is added after this pass.
			vec3 back = normalize(vec3(lamp-p,-80.));
			vec3 sum = through_skin(ear,back);
			vec3 weights = vec3(1.);
			for (int i = 0; i < 8; ++i) {
				float a = float(i)*.78539816;
				vec2 ray = vec2(cos(a),sin(a));
				ray.x += .25*ray.y;
				vec3 near_weight = vec3(.72,.4,.18);
				vec3 far_weight = vec3(.44,.08,.015);
				sum += near_weight*through_skin(ear+4.*ray,back);
				sum += far_weight*through_skin(ear+11.*ray,back);
				weights += near_weight+far_weight;
			}
			lit += power * vec3(1.44,.76,.48) * (sum/weights);
		}
		lit += vec3(.64,.54,.47)*power*spec;
		surface = mix(surface,lit,1.-smoothstep(-1.3,1.3,d));
	}
	COLOR=vec4(surface,1.);
}

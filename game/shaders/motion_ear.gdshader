shader_type canvas_item;
uniform bool transmit;
uniform float lamp;

float ellipse(vec2 p, vec2 center, vec2 r) {
	return (length((p-center)/r)-1.0)*min(r.x,r.y);
}

float bump(float d, float w) {
	return exp(-d*d/(w*w));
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
	float shape = ellipse(ear,vec2(4.,-18.),vec2(82.,107.));
	float lobe = ellipse(ear,vec2(-6.,64.),vec2(47.,53.));
	float d = min(shape,lobe)-8.*bump(shape-lobe,19.);
	float concha = ellipse(ear,vec2(-2.,-18.),vec2(49.,72.));
	float canal = ellipse(ear,vec2(-26.,4.),vec2(29.,36.));
	float rim = bump(d+13.,15.);
	float light = lamp * smoothstep(-24.,68.,ear.x - .4*ear.y);
	float cavity = 1.-smoothstep(-12.,15.,concha);
	vec3 ear_color = vec3(.53,.239,.165) * (.86+.29*rim-.31*cavity);
	ear_color += vec3(.22,.112,.087)*bump(concha+6.,9.)*smoothstep(-31.,-4.,ear.x);
	ear_color *= .49+.51*smoothstep(-15.,17.,canal);
	ear_color += light*rim*vec3(.133,.097,.078);
	if (transmit) {
		float thin = .79*bump(d+10.,24.)+.24*bump(d+35.,44.);
		ear_color += vec3(.63,.114,.032)*light*thin;
	}
	float glint = bump(d+11.,3.) * bump(ear.y+41.,33.);
	ear_color += vec3(.69,.53,.41)*light*glint;
	surface = mix(surface,ear_color,1.-smoothstep(-1.3,1.3,d));
	COLOR=vec4(surface,1.);
}

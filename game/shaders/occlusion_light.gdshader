shader_type canvas_item;
render_mode unshaded;
uniform int mode;
uniform bool effect;
uniform float progress;
uniform float shift;
uniform vec3 sun_direction;
uniform vec3 trees[2];
uniform vec3 crate_center;
uniform sampler2D flutes : filter_linear, repeat_disable;
uniform sampler2D height_map : filter_linear, repeat_enable;
uniform sampler2D screen_data : filter_nearest, repeat_disable;
const vec3 navy = vec3(.07,.145,.224);
const vec3 mint = vec3(.224,.87,.776);
const vec3 gold = vec3(1.,.72,.24);
const vec3 white = vec3(.9,.95,1.);

vec3 floor_tile(vec2 p) {
	vec2 f = abs(fract(p/vec2(88.,62.))-.5);
	float grout = smoothstep(.47,.499,max(f.x,f.y));
	vec3 surface = mix(vec3(.64,.76,.78),vec3(.77,.85,.83),mod(floor(p.x/88.)+floor(p.y/62.),2.));
	return mix(surface,vec3(.39,.56,.62),.65*grout);
}

// Orthographic view with height stored at each visible sample. Once the railing
// leaves the screen the march can no longer test it, even with light overhead.
float rail_height(vec2 p) {
	return texelFetch(screen_data,ivec2(p),0).a*255.;
}
vec3 rail(vec2 p) {
	float height = rail_height(p);
	if(height>0.) {
		if(height>110.) {return gold;}
		return mix(navy,mint,.4+.3*cos((p.x-274.+299.*shift)*.53));
	}
	vec3 c = floor_tile(p+vec2(18.,7.));
	if(effect) {
		for(int i=1;i<=64;i++) {
			vec2 q = p-vec2(2.,.42)*float(i);
			if(q.x<0. || q.y<0.) {break;}
			if(rail_height(q)>float(i)*2.) {
				c *= vec3(.39,.48,.56);
				break;
			}
		}
	}
	return c;
}

// Upright trunk and crown in a continuous 3D distance field.
float tree_dist(vec3 p) {
	vec2 d = vec2(length(p.xz)-8.,abs(p.y-49.)-49.);
	float stem = min(max(d.x,d.y),0.)+length(max(d,vec2(0.)));
	float crown = length((p-vec3(0.,111.,0.))*vec3(1.,.78,1.))-37.;
	return min(stem,crown);
}
float grove_dist(vec3 p) {
	return min(tree_dist(p-trees[0]),tree_dist(p-trees[1]));
}
// Trace the same field for camera visibility and shadow visibility.
vec3 sapling(vec2 p, vec3 c,vec3 l) {
	if(p.x<134. || p.x>385. || p.y>227.) {return c;}
	vec3 ray=vec3(0.,-.5,-.8660254);
	vec3 q=vec3(p.x,0.,2.*p.y)-ray*345.;
	for(int i=0;i<48;i++) {
		float d=grove_dist(q);
		if(d<.25) {
			vec2 e=vec2(.1,0.);
			vec3 n=normalize(vec3(grove_dist(q+e.xyy)-grove_dist(q-e.xyy),
				grove_dist(q+e.yxy)-grove_dist(q-e.yxy),
				grove_dist(q+e.yyx)-grove_dist(q-e.yyx)));
			float diffuse=.16+.78*max(dot(l,n),0.);
			return q.y>65. ? mix(vec3(.025,.24,.21),mint,diffuse) :
				mix(vec3(.22,.105,.085),vec3(.8,.48,.26),diffuse);
		}
		q+=ray*d;
		if(q.y<0.) {break;}
	}
	return c;
}
vec3 slice(vec2 p, float d) {
	if(abs(p.x)>77. || abs(p.y)>52.) {return white;}
	if(d<=0.) {return gold;}
	return mix(navy,mint,.17+.75*pow(max(0.,cos(.54*d)),8.));
}
vec3 orchard(vec2 p) {
	vec3 sun = sun_direction;
	vec3 c=floor_tile(vec2(p.x,2.*p.y));
	if(effect) {
		vec3 pos = vec3(p.x,0.,2.*p.y);
		float t = 1.;
		float light = 1.;
		for(int i=0;i<36;i++) {
			vec3 q = pos+t*sun;
			float d=grove_dist(q);
			if(d < .35) {light=0.;break;}
			light = min(light,7.5*d/t);
			t += d;
			if(t>310.) {break;}
		}
		c *= mix(vec3(.33,.46,.59),vec3(1.),light);
	}
	c=sapling(p,c,sun);
	if (length(p-vec2(35.+337.*shift,28.))<15.) {c=gold;}
	vec2 q = p-vec2(485.,95.);
	if(abs(q.x)<79. && abs(q.y)<54.) {c=slice(q,tree_dist(vec3(q.x*1.55,80.-q.y*1.55,0.)));}
	return c;
}

// A radial search over the actual height map. A horizon bounds the visible
// angles in each azimuth. Integrating the cosine-weighted sectors over the
// hemisphere of a flat receiver gives cos(horizon)^2 per wedge.
float relief(vec2 p) {
	if(p.x<0. || p.x>=576. || p.y<0. || p.y>=324.) {return 0.;}
	return texelFetch(screen_data,ivec2(p),0).r;
}
vec3 machined(vec2 p) {
	vec2 d=abs(p-vec2(288.,164.));
	vec3 c=navy;
	if(d.x>275. || d.y>146.) {return c;}
	float h=relief(p);
	vec2 gradient=.5*vec2(relief(p+vec2(1.,0.))-relief(p-vec2(1.,0.)),
		relief(p+vec2(0.,1.))-relief(p-vec2(0.,1.)));
	vec3 n=normalize(vec3(-gradient,1.));
	c=mix(vec3(.4,.6,.67),vec3(.88,.96,.95),.38+.6*max(0.,dot(n,normalize(vec3(-.64,-.27,.65)))));
	if(effect) {
		float visibility=0.;
		for(int k=0;k<12;k++) {
			float a=(float(k)+.5)*.52359878;
			vec2 dir=vec2(cos(a),sin(a));
			float slope=0.;
			for(int j=1;j<=16;j++) {
				float r=float(j)*(mode==58 ? 2.6 : 5.);
				slope=max(slope,(relief(p+dir*r)-h)/r);
			}
			float angle=atan(slope);
			if(mode==58) {
				visibility+=1.-sin(angle);
			}
			else {
				// Integrate N dot omega times sin(theta) from the zenith
				// to the nearer of the silhouette or the normal tangent.
				float nt=dot(n.xy,dir);
				float theta=min(1.570796-angle,1.570796+atan(nt,n.z));
				float st=sin(theta);
				visibility+=n.z*st*st+nt*(theta-st*cos(theta));
			}
		}
		c*=.16+.84*visibility/12.;
	}
	if(d.x>268. || d.y>139.) {c=vec3(.28,.48,.54);}
	if(length(d-vec2(251.,124.))<8.) {c=gold;}
	return c;
}

float cube_sdf(vec3 p) {
	vec3 d=abs(p)-vec3(54.);
	return length(max(d,vec3(0.)))+min(max(d.x,max(d.y,d.z)),0.);
}
vec3 crate_color(vec2 q, bool red) {
	vec3 core = red ? vec3(.91,.19,.11) : vec3(.69,.35,.18);
	vec3 trim = red ? vec3(1.,.46,.25) : gold;
	if(abs(q.x)>50. || abs(q.y)>50.) {return navy;}
	if(abs(q.x)>42. || abs(q.y)>42. || abs(q.x+q.y)<9.) {return trim;}
	return core*(.92+.08*cos(q.x*.18));
}
vec3 bay(vec2 p) {
	vec2 center=mode==61 ? crate_center.xz : vec2(144.+294.*shift,210.);
	if(mode==62) {center=vec2(253.+253.*shift,206.+46.*shift);}
	vec2 delta=p-center;
	bool wall=p.y<84.;
	vec3 c=wall ? vec3(.66,.79,.83) : floor_tile(p-vec2(0.,84.));
	if(wall && p.y<17.) {c=navy;}
	if(wall && p.y>61. && p.y<69.) {c=mint*.81;}
	if(mode==61) {
		if(effect) {
			vec3 point = wall ? vec3(p.x,84.-p.y,84.) : vec3(p.x,0.,p.y);
			vec3 normal = wall ? vec3(0.,0.,1.) : vec3(0.,1.,0.);
			// Trace cosine-distributed cones from the actual wall or floor
			// point. The distance field bounds the free portion of each cone.
			float occ=0.;
			for(int i=0;i<20;i++) {
				float u=(float(i)+.5)/20.;
				float phi=float(i)*2.399963;
				vec3 dir=vec3(sqrt(u)*cos(phi),sqrt(1.-u),sqrt(u)*sin(phi));
				if(wall) {dir=dir.xzy;}
				float cone=0.;
				float t=1.;
				for(int j=0;j<10;j++) {
					float sep=cube_sdf(point+normal*.3+dir*t-crate_center);
					cone=max(cone,clamp(1.-sep/(.35*t),0.,1.)*(1.-smoothstep(15.,136.,t)));
					if(sep<.3) {break;}
					t+=max(1.,sep);
					if(t>136.) {break;}
				}
				occ+=cone;
			}
			c*=1.-.90*occ/20.;
		}
		vec2 q = p-vec2(485.,95.);
		if(abs(q.x)<79. && abs(q.y)<54.) {
			vec2 cut=vec2(84.+(q.x+70.)*3.,q.y*3.);
			c=slice(q,min(cut.x-84.,cube_sdf(vec3(0.,cut.y,cut.x-center.y))));
		}
	} else if(mode==62) {
		vec2 local=p-vec2(32.,34.);
		if(local.x>=0. && local.x<384. && local.y>0. && local.y<165.) {
			float h=texture(height_map,vec2(local.x/384.,.5)).r;
			c=mix(vec3(.36,.52,.61),vec3(.82,.9,.88),h/23.);
			if(local.y<12. || local.y>151.) {c=vec3(.3,.49,.59);}
			else if(effect) {c*=texture(flutes,vec2(local.x/384.,.5)).r;}
		}
	} else {
		// A radial first-hit search on the visible depth/color buffer.
		// Both modes see the same blockers. SSDO retains the light
		// direction and uses the hit texel's actual albedo for one bounce.
		vec4 center_sample=texelFetch(screen_data,ivec2(p),0);
		if(center_sample.a>0.) {return center_sample.rgb;}
		float lost=0.;
		vec3 bounce=vec3(0.);
		for(int i=0;i<32;i++) {
			float angle=(float(i)+.5)*.19634954;
			vec2 dir=vec2(cos(angle),sin(angle));
			for(int j=1;j<=18;j++) {
				float r=5.*float(j);
				vec2 q=p+r*dir;
				if(q.x<0. || q.x>=576. || q.y<0. || q.y>=324.) {break;}
				vec4 surface=texelFetch(screen_data,ivec2(q),0);
				if(surface.a<=0.) {continue;}
				float h=surface.a*255.;
				float solid=h*h/(r*r+h*h)*(1.-smoothstep(0.,90.,r));
				float direct=effect ? 1.+.69*dot(dir,vec2(-.8,-.6)) : 1.;
				lost+=solid*direct;
				if(effect) {bounce+=solid*surface.rgb*max(.1,.76+dir.x*.28);}
				break;
			}
		}
		return c*(1.-min(.88,1.6*lost/32.))+1.44*bounce/32.;
	}
	if(abs(delta.x)<54. && abs(delta.y)<54.) {c=crate_color(delta,mode==284);}
	return c;
}

float metal_height(float x) {
	return textureLod(height_map,vec2(x/24.,.5),0.).r;
}
vec3 embossed(vec2 p) {
	vec3 c=navy;
	if(p.x<18. || p.x>558. || p.y<56. || p.y>307.) {return c;}
	bool detail=p.y>182.;
	if(p.y>169. && !detail) {return c;}
	float x=detail ? (p.x-288.)/7.5+288. : p.x;
	float h=metal_height(x);
	float slope=(metal_height(x+.5)-metal_height(x-.5));
	vec2 l=normalize(vec2(-1.+2.*shift,.31));
	float illumination=max(0.,dot(l,normalize(vec2(-slope,1.))));
	if(effect) {
		for(int k=1;k<22;k++) {
			float d=float(k);
			if(metal_height(x+l.x*d)>h+l.y*d+.05) {illumination=0.;break;}
		}
	}
	c=mix(vec3(.34,.18,.09),vec3(1.,.86,.44),.15+.85*illumination);
	c*=.93+.07*cos(p.y*.16);
	if(abs(p.x-288.)<37. && (abs(p.y-62.)<2. || abs(p.y-162.)<2.)) {c=mint;}
	return c;
}
void fragment() {
	vec2 p=UV*vec2(576.,324.);
	vec3 c=navy;
	if(mode==50) {c=rail(p);}
	else if(mode==51) {c=orchard(p);}
	else if(mode==58 || mode==59) {c=machined(p);}
	else if(mode==64) {
		c=embossed(p);
		if(length(p-vec2(41.+494.*shift,28.))<16.) {c=gold;}
	}
	else {c=bay(p);}
	COLOR=vec4(c,1.);
}

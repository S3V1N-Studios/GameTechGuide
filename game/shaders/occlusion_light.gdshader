shader_type canvas_item;
render_mode unshaded;
uniform int mode;
uniform bool effect;
uniform float progress;
uniform float shift;
uniform sampler2D flutes : filter_linear, repeat_disable;
const vec3 navy = vec3(.07,.145,.224);
const vec3 mint = vec3(.224,.87,.776);
const vec3 gold = vec3(1.,.72,.24);
const vec3 white = vec3(.9,.95,1.);

float box2(vec2 p,vec2 half_size) {
	vec2 d = abs(p)-half_size;
	return length(max(d,vec2(0.)))+min(max(d.x,d.y),0.);
}
vec3 floor_tile(vec2 p) {
	vec2 f = abs(fract(p/vec2(88.,62.))-.5);
	float grout = smoothstep(.47,.499,max(f.x,f.y));
	vec3 surface = mix(vec3(.64,.76,.78),vec3(.77,.85,.83),mod(floor(p.x/88.)+floor(p.y/62.),2.));
	return mix(surface,vec3(.39,.56,.62),.65*grout);
}

// Orthographic view with height stored at each visible sample. Once the railing
// leaves the screen the march can no longer test it, even with light overhead.
float rail_height(vec2 p) {
	float x = 274.-299.*shift;
	if (box2(p-vec2(x,162.),vec2(6.,130.)) < 0.) {return 108.;}
	if (abs(p.x-x)<14. && abs(p.y-162.)<130. && abs(mod(p.y-12.,96.)-48.)<11.) {return 126.;}
	return 0.;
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
vec3 sapling(vec2 p, vec3 c,vec3 l) {
	if (abs(p.x)<8. && abs(p.y+43.)<45.) {c = mix(navy,vec3(.62,.38,.22),.6+.4*cos(p.x*.33));}
	vec2 t = (p+vec2(0.,93.))/vec2(37.,44.);
	if(length(t)<1.) {
		vec3 n = vec3(t.x,-t.y,sqrt(max(0.,1.-dot(t,t))));
		c = mix(vec3(.025,.24,.21),mint,.14+.8*max(dot(l,n),0.));
	}
	return c;
}
vec3 slice(vec2 p, float d) {
	if(abs(p.x)>77. || abs(p.y)>52.) {return white;}
	if(d<=0.) {return gold;}
	return mix(navy,mint,.17+.75*pow(max(0.,cos(.54*d)),8.));
}
vec3 orchard(vec2 p) {
	vec3 sun = normalize(vec3(-1.+2.*shift,1.,-.55));
	vec3 c=floor_tile(vec2(p.x,2.*p.y));
	if(effect) {
		vec3 pos = vec3(p.x,0.,2.*p.y);
		float t = 1.;
		float light = 1.;
		for(int i=0;i<36;i++) {
			vec3 q = pos+t*sun;
			float d = min(tree_dist(q-vec3(175.,0.,394.)),tree_dist(q-vec3(344.,0.,438.)));
			if(d < .35) {light=0.;break;}
			light = min(light,7.5*d/t);
			t += d;
			if(t>310.) {break;}
		}
		c *= mix(vec3(.33,.46,.59),vec3(1.),light);
	}
	c=sapling(p-vec2(175.,197.),c,sun);
	c=sapling(p-vec2(344.,219.),c,sun);
	if (length(p-vec2(35.+337.*shift,28.))<15.) {c=gold;}
	vec2 q = p-vec2(485.,95.);
	if(abs(q.x)<79. && abs(q.y)<54.) {c=slice(q,tree_dist(vec3(q.x,-q.y+80.,0.)*vec3(1.55,1.55,1.)));}
	return c;
}

// A radial search over the actual height map. A horizon bounds the visible
// angles in each azimuth. Integrating the cosine-weighted sectors over the
// hemisphere of a flat receiver gives cos(horizon)^2 per wedge.
float relief(vec2 p) {
	if(mode==58) {
		vec2 q=vec2(p.x-288.,p.y-167.);
		float rib=abs(mod(length(q*vec2(.7,1.))+22.,44.)-22.);
		return 22.*(1.-smoothstep(7.,11.,rib));
	}
	float slot=clamp(floor((p.x-28.)/104.),0.,4.);
	float d=box2(p-vec2(80.+104.*slot,171.),vec2(29.,96.));
	return -(8.+21.*slot)*(1.-smoothstep(-3.,3.,d));
}
vec3 machined(vec2 p) {
	vec2 d=abs(p-vec2(288.,164.));
	vec3 c=navy;
	if(d.x>275. || d.y>146.) {return c;}
	float h=relief(p);
	float gradient=(relief(p+vec2(1.,0.))-relief(p-vec2(1.,0.)))*.15;
	vec3 n=normalize(vec3(-gradient,0.,1.));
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
			visibility += mode==58 ? 1.-sin(angle) : pow(cos(angle),2.);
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
	vec2 center=mode==61 ? vec2(299.,259.-124.*shift) : vec2(144.+294.*shift,210.);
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
			float occ=0.;
			for(int i=1;i<=7;i++) {
				float t=12.*float(i);
				float sep=cube_sdf(point+normal*t-vec3(center.x,54.,center.y));
				occ+=clamp((t-sep)/t,0.,1.);
			}
			c*=1.-.83*occ/7.;
		}
		vec2 q = p-vec2(485.,95.);
		if(abs(q.x)<79. && abs(q.y)<54.) {
			vec2 cut=vec2(84.+(q.x+70.)*3.,q.y*3.);
			c=slice(q,min(cut.x-84.,cube_sdf(vec3(0.,cut.y,cut.x-center.y))));
		}
	} else if(mode==62) {
		vec2 local=p-vec2(32.,34.);
		if(local.x>=0. && local.x<384. && local.y>0. && local.y<165.) {
			float u=mod(local.x,64.);
			float edge=min(u,64.-u);
			c=mix(vec3(.36,.52,.61),vec3(.82,.9,.88),smoothstep(7.,12.,edge));
			if(local.y<12. || local.y>151.) {c=vec3(.3,.49,.59);}
			else if(effect) {c*=texture(flutes,vec2(local.x/384.,.5)).r;}
		}
	} else {
		float sep=max(0.,box2(delta,vec2(54.)));
		float amount=.75*exp(-sep/35.);
		vec2 direction=normalize(delta+vec2(.001));
		float sky=effect ? .68+.39*dot(direction,vec2(.8,.6)) : .68;
		c*=1.-amount*sky;
		if(effect) {c+=amount*vec3(.62,.09,.035)*(.75-.25*direction.x);}
	}
	if(abs(delta.x)<54. && abs(delta.y)<54.) {c=crate_color(delta,mode==284);}
	return c;
}

float metal_height(float x) {
	float d=abs(mod(x+12.,24.)-12.);
	return 9.*smoothstep(2.,9.,d);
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

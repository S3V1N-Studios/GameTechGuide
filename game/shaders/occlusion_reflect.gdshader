shader_type canvas_item;
render_mode unshaded;
uniform int mode;
uniform bool effect;
uniform float progress;
uniform float shift;
uniform sampler2D screen_data : filter_nearest, repeat_disable;
uniform vec2 aa_offsets[25];
uniform vec4 waves[3];
uniform int filter_radius;
const vec3 navy=vec3(.07,.145,.224);
const vec3 aqua=vec3(.224,.87,.776);
const vec3 amber=vec3(1.,.72,.24);
const vec3 ivory=vec3(.95,.97,1.);

float hash21(vec2 p) {
	vec3 q=fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
float rect_d(vec2 p,vec2 r) {
	vec2 q=abs(p)-r;
	return length(max(q,vec2(0.)))+min(max(q.x,q.y),0.);
}
float segment(vec2 p,vec2 a,vec2 b) {
	vec2 v=b-a;
	return length(p-a-v*clamp(dot(p-a,v)/dot(v,v),0.,1.));
}
vec3 sea(vec2 p) {
	return mix(navy,vec3(.11,.39,.53),.7+.25*sin(.095*p.y+.002*p.x));
}
// The oblique mirror maps a reflected pixel to a different screen column.
// The card continues beyond the viewport. A ray-plane query can still find it.
float lantern_d(vec2 q) {
	vec2 v=q-vec2(round(180.+441.*progress),94.);
	return min(rect_d(v,vec2(56.,37.)),length(v-vec2(0.,-37.))-18.);
}
vec3 lantern(vec2 q) {
	vec2 v=q-vec2(round(180.+441.*progress),94.);
	vec3 c=mix(amber,ivory,.22+.15*cos(v.x*.12));
	if(abs(v.y)>30. || abs(v.x)>48.) {c=vec3(.86,.26,.1);}
	if(length(v)<19.) {c=navy;}
	if(length(v)<11.) {c=aqua;}
	return c;
}
// The CPU rasterizer stores front-facing color and linear depth. Only
// the fallback may intersect the world card beyond the buffer boundary.
vec3 hybrid(vec2 p) {
	if(p.y<162.) {return texelFetch(screen_data,ivec2(p),0).rgb;}
	bool inset=p.y>=247. && p.x>=115.;
	vec2 pixel=inset ? vec2((p.x-115.)/.8,162.+(p.y-247.)/.8) : p;
	vec3 origin=vec3(pixel,0.);
	vec3 dir=normalize(vec3(128.,-(pixel.y-162.)*(1.+1./.60),1.));
	vec3 c=sea(pixel);
	bool fallback=false;
	bool miss=true;
	// The foreground depth layer is one unit away. Search the screen
	// until that layer is reached or the reflected ray leaves the image.
	for(int i=1;i<=16;i++) {
		vec3 v=origin+dir*(float(i)/16./dir.z);
		if(v.x>=576. || v.y<0.) {break;}
		if(v.y>=162.) {continue;}
		vec4 surface=texelFetch(screen_data,ivec2(v.xy),0);
		float depth=surface.a*(255./128.);
		if(v.z>=depth-.0001) {
			c=mix(c,surface.rgb,.88);
			miss=false;
			break;
		}
	}
	if(effect && miss) {
		vec3 normal=vec3(0.,0.,-1.);
		float t=dot(vec3(0.,0.,1.)-origin,normal)/dot(dir,normal);
		vec2 q=(origin+t*dir).xy;
		fallback=t>0. && q.x>=576. && lantern_d(q)<0.;
		if(fallback) {c=mix(c,lantern(q),.88);}
	}
	if(inset) {
		c=fallback ? aqua : c*.51;
		if(p.x<118. || p.y<250.) {c=ivory;}
	}
	return c;
}

vec3 trace_shore(vec2 origin, vec2 spread) {
	// Orthographic reflected line, advanced in view-space depth.
	vec3 ray=vec3(spread.x,-2.30*(origin.y-162.)+spread.y,1.);
	for(int j=1;j<=12;j++) {
		vec3 v=vec3(origin,0.)+ray*(float(j)/12.);
		if(v.x<0. || v.x>=288. || v.y<0.) {break;}
		if(v.y>=162.) {continue;}
		vec4 surface=texelFetch(screen_data,ivec2(v.xy),0);
		if(v.z>=surface.a) {return surface.rgb;}
	}
	return sea(origin);
}
vec3 rough(vec2 p) {
	vec2 local=vec2(mod(p.x,288.),p.y);
	if(abs(p.x-288.)<2.) {return navy;}
	if(p.y<162.) {return texelFetch(screen_data,ivec2(local),0).rgb;}
	vec3 total=vec3(0.);
	int samples=p.x<288. ? 1 : 32;
	for(int i=0;i<32;i++) {
		if(i>=samples) {break;}
		vec2 seed=local+vec2(float(i)*157.13,progress*93.);
		float angle=hash21(seed)*6.283185;
		float radius=sqrt(hash21(seed+482.))*(7.+.216*(p.y-162.));
		vec2 spread=effect ? radius*vec2(cos(angle),sin(angle)) : vec2(0.);
		total+=trace_shore(local,spread);
	}
	return mix(sea(p),total/float(samples),.82);
}

// A subpixel ridge moves across a cropped patch of stamped metal scales.
// Integrate its specular lobe across a pixel when filtering is enabled.
float glint(vec2 p) {
	float a=sin(p.x*2.77+p.y*1.06);
	float b=sin(p.y*2.99-p.x*.84);
	vec3 n=normalize(vec3(a,b,1.));
	return pow(max(dot(n,normalize(vec3(.19,-.38,1.))),0.),55.);
}
vec3 armor(vec2 p) {
	vec2 q=p+vec2(9.3*progress,1.6*progress);
	float row=floor(q.y/52.);
	vec2 tile=vec2(mod(q.x+row*39.,78.)-39.,mod(q.y,52.)-26.);
	float radius=length((tile-vec2(0.,-30.))*vec2(1.,.75));
	float light=.65+.35*cos(.017*q.x-.018*q.y);
	vec3 c=mix(navy,vec3(.33,.53,.62),(.7+.27*cos(tile.x*.073))*light);
	if(radius>44.) {c=navy;}
	else if(radius>39.) {c=amber*.8;}
	else {
		float v=0.;
		if(effect) {
			for(int i=0;i<25;i++) {v+=glint(q+aa_offsets[i])/25.;}
		}
		else {v=glint(q);}
		c+=v*2.4*light*ivory;
	}
	if(length(tile-vec2(0.,-15.))<4.) {c=amber;}
	return c;
}

// Trace a normally incident beam through a wave surface. Compare adjacent
// ray landing positions to estimate how tightly the light reaches the tiles.
vec2 landing(vec2 uv) {
	vec2 slope=vec2(0.);
	float wave_height=0.;
	for(int i=0;i<3;i++) {
		float a=dot(uv,waves[i].xy)+waves[i].w;
		slope+=waves[i].z*cos(a)*waves[i].xy;
		wave_height+=waves[i].z*sin(a);
	}
	vec3 d=refract(vec3(0.,0.,-1.),normalize(vec3(-slope,1.)),.75);
	return uv+d.xy*((13.2+wave_height)/-d.z);
}
vec3 pool(vec2 p) {
	float factor=1.48-.0022*p.y;
	vec2 world=vec2((p.x-288.)*factor,(p.y-300.)*factor);
	vec2 tile=abs(fract(world/65.)-.5);
	float grout=smoothstep(.463,.49,max(tile.x,tile.y));
	vec3 c=mix(vec3(.07,.44,.56),vec3(.12,.53,.61),hash21(floor(world/65.)));
	c=mix(c,vec3(.05,.28,.39),grout);
	if(abs(world.x)<23. || (abs(world.x)<86. && abs(world.y+258.)<14.)) {c=vec3(.05,.22,.35);}
	if(effect) {
		vec2 target=world*.046;
		vec2 uv=target;
		for(int i=0;i<6;i++) {uv+=.75*(target-landing(uv));}
		vec2 root=landing(uv);
		vec2 dx=(landing(uv+vec2(.02,0.))-root)/.02;
		vec2 dy=(landing(uv+vec2(0.,.02))-root)/.02;
		float concentration=1./max(abs(dx.x*dy.y-dx.y*dy.x),.08);
		c*=.65+.24*min(1.65,concentration);
		c+=vec3(.36,.65,.59)*smoothstep(1.54,4.5,concentration);
	}
	return mix(vec3(.07,.27,.42),c,.54+.46*p.y/324.);
}

vec2 sphere_pos(float t) {
	return vec2(82.+405.*smoothstep(.04,.83,t),172.);
}
vec3 room(vec2 p,float t) {
	float pan=37.*smoothstep(.04,.83,t);
	vec2 q=p+vec2(pan,0.);
	vec3 c=mix(vec3(.32,.48,.59),vec3(.52,.68,.7),mod(floor(q.x/64.)+floor(q.y/64.),2.));
	if(mod(q.x,64.)<3. || mod(q.y,64.)<3.) {c=navy;}
	if(q.y>99. && q.y<234.) {
		vec2 d=abs(vec2(mod(q.x,55.)-27.5,q.y-166.));
		c=d.x<9. && d.y<51. ? amber : navy;
		if(abs(d.y-55.)<4.) {c=aqua;}
	}
	vec2 v=(p-sphere_pos(t))/65.;
	if(dot(v,v)<1.) {
		vec3 n=vec3(v,sqrt(max(0.,1.-dot(v,v))));
		float a=max(dot(n,normalize(vec3(-.4,-.5,.8))),0.);
		c=vec3(.9,.24,.1)*(.25+.75*a)+ivory*pow(a,33.);
	}
	return c;
}
// A variance-guided a trous pass over the temporally accumulated
// luminance moments. Reject samples from the other side of a depth edge.
vec3 temporal(vec2 p) {
	ivec2 bounds=textureSize(screen_data,0);
	ivec2 cell=ivec2(p*vec2(bounds)/vec2(576.,324.));
	vec4 center=texelFetch(screen_data,cell,0);
	vec3 albedo=room(p,progress);
	if(!effect) {return albedo*center.x;}
	float variance=max(0.,center.y-center.x*center.x);
	float sigma=.06+2.*sqrt(variance/max(1.,center.z));
	float weight=0.;
	float total=0.;
	for(int j=-2;j<=2;j++) {
		for(int i=-2;i<=2;i++) {
			ivec2 q=clamp(cell+ivec2(i,j),ivec2(0),bounds-ivec2(1));
			vec4 neighbor=texelFetch(screen_data,q,0);
			if(abs(center.w-neighbor.w)>.5) {continue;}
			float kx=i==0 ? 6. : (abs(i)==1 ? 4. : 1.);
			float ky=j==0 ? 6. : (abs(j)==1 ? 4. : 1.);
			float w=kx*ky*exp(-abs(neighbor.x-center.x)/sigma);
			total+=neighbor.x*w;
			weight+=w;
		}
	}
	return albedo*(total/weight);
}

// Glyphs cut into a dock sign and reflected in its floor. The reconstruction
// exercise gives both filters the same single noisy value per source pixel.
vec3 sign_color(vec2 p) {
	vec2 q=p-vec2(288.+14.*sin(progress*4.),81.);
	vec3 c=navy+.06*cos(p.x*.025);
	if(rect_d(q,vec2(234.,69.))<0.) {c=vec3(.06,.24,.3);}
	if(abs(rect_d(q,vec2(222.,61.)))<3.) {c=aqua;}
	vec2 a=q+vec2(125.,0.);
	// P
	float d=segment(a,vec2(-20.,-33.),vec2(-20.,34.));
	d=min(d,abs(rect_d(a-vec2(0.,-14.),vec2(20.,19.))));
	// I
	d=min(d,segment(q,vec2(-66.,-33.),vec2(-66.,34.)));
	// E
	d=min(d,segment(q,vec2(-26.,-33.),vec2(-26.,34.)));
	for(int i=-1;i<=1;i++) {
		d=min(d,segment(q,vec2(-26.,float(i)*33.),vec2(12.,float(i)*33.)));
	}
	// R
	d=min(d,segment(q,vec2(50.,-33.),vec2(50.,34.)));
	d=min(d,abs(rect_d(q-vec2(70.,-14.),vec2(20.,19.))));
	d=min(d,segment(q,vec2(65.,4.),vec2(92.,34.)));
	if(d<6.) {c=ivory;}
	if(min(segment(q,vec2(125.,-33.),vec2(170.,-33.)),segment(q,vec2(170.,-33.),vec2(138.,34.)))<6.) {c=amber;}
	return c;
}
vec3 sign_view(vec2 p) {
	if(p.y<162.) {return sign_color(p);}
	vec2 q=vec2(p.x,324.-p.y);
	q.x+=2.*sin(q.y*.18+progress*5.);
	vec3 guide=sign_color(q);
	vec3 filtered=vec3(0.);
	float weight=0.;
	int extent=filter_radius;
	for(int j=-6;j<=6;j++) {
		for(int i=-6;i<=6;i++) {
			if(abs(i)>extent || abs(j)>extent) {continue;}
			if(mode==91 && !effect && (i!=0 || j!=0)) {continue;}
			vec2 v=vec2(float(i),float(j));
			vec3 paint=sign_color(q+v);
			float seed=hash21(floor(q+v)+progress*234.);
			float noise=seed>.55 ? 1.73 : .4;
			float w=1.;
			if(effect) {
				w=exp(-9.*distance(guide,paint)-dot(v,v)*.032);
			}
			filtered+=paint*noise*w;
			weight+=w;
		}
	}
	return mix(sea(p),filtered/weight,.82);
}
void fragment() {
	vec2 p=UV*vec2(576.,324.);
	vec3 c=navy;
	if(mode==73) {c=hybrid(p);}
	else if(mode==74) {c=rough(p);}
	else if(mode==78) {c=armor(p);}
	else if(mode==87) {c=pool(p);}
	else if(mode==90) {c=temporal(p);}
	else {c=sign_view(p);}
	COLOR=vec4(c,1.);
}

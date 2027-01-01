shader_type canvas_item;
render_mode unshaded;
// A small analytic ray tracer. All intersections and sampling run on the GPU.
uniform vec3 eye;
uniform vec3 forward;
uniform int mode;
uniform float clock;
uniform int picked[3];

float hash(vec2 p){return fract(sin(dot(p,vec2(13.713,43.917)))*42673.72);}
vec3 centre(int i){
	if(i==0){return vec3(0.,1.,0.);}
	if(i==1){return vec3(-1.93,.76,-.55);}
	if(i==2){return vec3(1.89,.69,.5);}
	if(i==3){return vec3(.74,.44,-1.87);}
	if(i==4){return vec3(-1.14,.28,1.63);}
	if(i==5){return vec3(.48,.28,2.27);}
	return vec3(1.98,.28,2.54);
}
float radius(int i){return i==0?1.:(i==1?.76:(i==2?.69:(i==3?.44:.21)));}
float intersect(vec3 o,vec3 d,out int obj){
	float dist=80.;
	obj=-1;
	if(d.y<-.0001){dist=min(dist,-o.y/d.y);obj=7;}
	if(d.z<-.0001 && (-3.4-o.z)/d.z<dist){dist=(-3.4-o.z)/d.z;obj=8;}
	if(d.x<-.0001 && (-3.5-o.x)/d.x<dist){dist=(-3.5-o.x)/d.x;obj=9;}
	for(int i=0;i<7;i++){
		if(i>=4){if(picked[i-4]==1){continue;}}
		vec3 v=o-centre(i);
		float b=dot(v,d),c=dot(v,v)-radius(i)*radius(i),h=b*b-c;
		if(h>0.){
			float t=-b-sqrt(h);
			if(t>.001 && t<dist){dist=t;obj=i;}
		}
	}
	return dist;
}
vec3 normal_at(vec3 p,int i){
	if(i==7){return vec3(0.,1.,0.);}
	if(i==8){return vec3(0.,0.,1.);}
	if(i==9){return vec3(1.,0.,0.);}
	return normalize(p-centre(i));
}
vec3 paint(vec3 p,int i){
	if(i==0){return vec3(.29,.41,.48);}
	if(i==1 || i==9){return vec3(.99,.081,.029);}
	if(i==2){return vec3(.025,.54,.38);}
	if(i>=3 && i<=6){return vec3(1.6,.71,.06);}
	if(i==8){return mix(vec3(.12,.26,.38),vec3(1.9,1.42,.69),step(.24,fract(p.x*.42))*step(1.68,p.y)*step(p.y,3.48));}
	return mix(vec3(.88,.68,.46),vec3(.18,.14,.19),mod(floor(p.x)+floor(p.z),2.));
}
vec3 sky(vec3 d){return mix(vec3(.76,.75,.56),vec3(.16,.36,.69),max(d.y,0.));}
vec3 light_source(){return vec3(-2.4+sin(clock*1.7),4.55,2.5);}
vec3 direct(vec3 p,vec3 d,int obj,bool shadows){
	vec3 n=normal_at(p,obj);
	vec3 l=normalize(light_source()-p);
	float ndl=max(0.,dot(n,l));
	float h=pow(max(dot(normalize(l-d),n),0.),52.);
	int tmp;
	if(shadows && intersect(p+n*.003,l,tmp)<distance(light_source(),p)){ndl=0.;h=0.;}
	return paint(p,obj)*(.21+ndl*.95)+vec3(.82*h);
}
vec3 hemisphere(vec3 n,float u,float v,bool weighted){
	vec3 x=normalize(cross(n,abs(n.y)>.95?vec3(1.,0.,0.):vec3(0.,1.,0.)));
	float z=weighted?sqrt(u):u;
	return n*z+(x*cos(6.283185*v)+cross(n,x)*sin(6.283185*v))*sqrt(max(0.,1.-z*z));
}
vec3 radiance(vec3 p,vec3 n,vec2 seed,int m){
	vec3 sum=vec3(0.);
	bool weight=m!= -92;
	int count= (abs(m)==92?3:16);
	for(int j=0;j<16;j++){
		if(j>=count){break;}
		vec2 q=seed+vec2(float(j)*12.3,127.+float(j));
		vec3 d=hemisphere(n,hash(q),hash(-q.yx),weight);
		int i;
		float t=intersect(p+n*.003,d,i);
		if(m==60){sum+=vec3(smoothstep(.0,1.32,t));}
		else{
			vec3 k=i<0?sky(d):direct(p+n*.003+d*t,d,i,true);
			if(!weight){k*=2.*max(dot(n,d),0.);}
			sum+=k;
		}
	}
	return sum/float(count);
}
float distance_field(vec3 x) {
	vec3 q=abs(x)-vec3(.65);
	float cube=length(max(q,vec3(0.)))+min(max(q.x,max(q.y,q.z)),0.)-.17;
	return max(cube,.42-length(x.xz));
}
float march(vec3 o,vec3 d){
	float t=.03;
	for(int j=0;j<48;j++){
		float h=distance_field(o+t*d-vec3(0.,1.,0.));
		if(h<.001){return t;}
		t+=h;
		if(t>14.){break;}
	}
	return 80.;
}
vec3 trace_ray(vec3 o,vec3 d,vec2 seed){
	int i;
	float t=intersect(o,d,i);
	if(i<0){return sky(d);}
	vec3 p=o+t*d,n=normal_at(p,i);
	if((mode==276 || mode==277) && i==0){
		float h=march(o,d);
		if(h<14.){
			vec3 x=o+d*h-vec3(0.,1.,0.);
			vec2 e=vec2(.001,0.);
			vec3 nn=normalize(vec3(distance_field(x+e.xyy)-distance_field(x-e.xyy),distance_field(x+e.yxy)-distance_field(x-e.yxy),distance_field(x+e.yyx)-distance_field(x-e.yyx)));
			return paint(p,i)*(.24+max(dot(nn,normalize(light_source()-p)),0.));
		}
		return paint(p,8)*.6;
	}
	vec3 col=direct(p,d,i,mode!=-53 && mode!=-85 && abs(mode)!=51);
	if(mode==60){col*=radiance(p,n,seed,mode);}
	if(abs(mode)==89){
		float occlusion=0.;
		float total=0.;
		for(int k=-2;k<=2;k++){
			for(int j=-2;j<=2;j++){
				if(mode<0 && (k!=0 || j!=0)){continue;}
				vec2 q=seed+vec2(float(k),float(j));
				vec3 v=hemisphere(n,hash(q),hash(-q.yx),true);
				int obj;
				float w=exp(-.29*float(k*k+j*j));
				occlusion+=w*smoothstep(.01,1.7,intersect(p+n*.003,v,obj));
				total+=w;
			}
		}
		col*=.13+.87*occlusion/total;
	}
	if(mode==51 && i==7){
		float shadow=march(p+.005*n,normalize(light_source()-p));
		if(shadow<distance(light_source(),p)){col*=.16;}
	}
	if(mode==61 && i==7){
		float sd=distance_field(p-vec3(0.,1.,0.));
		col*=smoothstep(.0,.85,sd);
	}
	if(mode==83 || mode==88 || abs(mode)==92){
		col+=.72*paint(p,i)*radiance(p,n,seed,mode);
	}
	if((mode==72 || mode==84 || mode==71 || mode==76 || mode==-76 || mode==86) && (i==7 || (i==0 && mode!=71))){
		vec3 rd=reflect(d,n);
		vec3 ro=p+n*.003;
		float amount= i==0?.82:.38;
		if(abs(mode)==76){amount=mode<0?.07:.07+.93*pow(1.-max(0.,dot(-d,n)),4.);}
		if(mode==86 && i==0){
			vec3 inside=refract(d,n,1./1.45);
			vec3 back=p-inside*2.*dot(inside,n);
			rd=refract(inside,-normalize(back),1.45);ro=back+rd*.003;amount=.94;
		}
		int j;float k=intersect(ro,rd,j);
		col=mix(col,j<0?sky(rd):direct(ro+rd*k,rd,j,true),amount);
	}
	if(abs(mode)==273){col=paint(p,i)*(.21+.95*max(0.,dot(n,normalize(light_source()-p))));}
	if(mode==273){col+=vec3(pow(max(0.,dot(n,normalize(normalize(light_source()-p)-d))),14.)*.78);}
	if(mode==437){col=min(col,vec3(8.));}
	if(mode==-437){col=min(col,vec3(1.));}
	if(mode==113 && i==0){col*=.97+.82*cos(vec3(14.,18.,22.)*abs(dot(d,n))+.8);}
	return col;
}
void fragment(){
	vec2 uv=(UV-.5)*vec2(1.77778,-1.);
	vec3 right=normalize(cross(forward,vec3(0.,1.,0.)));
	vec3 up=cross(right,forward);
	vec3 d=normalize(forward+right*uv.x+up*uv.y);
	vec3 c=trace_ray(eye,d,FRAGCOORD.xy);
	COLOR=vec4(pow(c/(vec3(.65)+c),vec3(.455)),1.);
}

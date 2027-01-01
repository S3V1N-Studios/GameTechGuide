shader_type canvas_item;
render_mode unshaded;

// 267. Each camera ray hits at most two surfaces. Keep weighted RGBA and
// transmittance in local registers and resolve directly into the canvas.
// The B inset sends the same fragments through in the opposite order.
uniform bool weighted;
uniform bool detail;
uniform bool reference;
uniform bool blue_first;
uniform float falloff;
uniform vec3 red_origin;
uniform vec3 red_x;
uniform vec3 red_y;
uniform vec3 blue_origin;
uniform vec3 blue_x;
uniform vec3 blue_y;

vec4 pane(vec2 p, vec3 tint) {
	vec2 d = abs(p) - vec2(0.96, 0.64);
	float inset = 0.08 - length(max(d,vec2(0.0))) - min(max(d.x,d.y),0.0);
	float etch = 1.0-smoothstep(0.013,0.024,abs(inset-0.075));
	float edge = 1.0-smoothstep(0.018,0.033,inset);
	float shine = smoothstep(0.32,0.63,p.y-0.29*p.x);
	float pattern = max(edge,etch*0.67);
	vec3 color = mix(tint,vec3(1.0),pattern*0.78 + shine*0.19);
	return vec4(color, smoothstep(-0.005,0.005,inset)*(0.65+0.32*pattern));
}

void accumulate(vec4 src, float z, inout vec4 accum, inout float through) {
	float w = exp(-falloff * (z-4.0));
	accum += vec4(src.rgb*src.a,src.a)*w;
	through *= 1.0-src.a;
}

void fragment() {
	vec2 p = (UV - vec2(0.5)) * (detail ? vec2(1.28,-0.96) : vec2(3.2,-2.4));
	// For orthographic rays the local coordinates and hit depth on a plane
	// are affine in the screen position. Coefficients follow the camera.
	vec3 r = red_origin + p.x*red_x + p.y*red_y;
	vec3 b = blue_origin + p.x*blue_x + p.y*blue_y;
	vec4 red = pane(r.xy,vec3(1.0,0.19,0.38));
	vec4 blue = pane(b.xy,vec3(0.02,0.86,0.99));
	float grid = step(0.975, max(fract(p.x*4.0),fract(p.y*4.0)));
	vec3 backdrop = vec3(0.105,0.209,0.292) + vec3(grid*0.06 + p.y*0.025);
	vec3 result;
	if (weighted && !reference) {
		vec4 accum = vec4(0.0);
		float through = 1.0;
		accumulate(blue_first ? blue : red,blue_first ? b.z : r.z,accum,through);
		accumulate(blue_first ? red : blue,blue_first ? r.z : b.z,accum,through);
		vec3 mean_color = accum.rgb / max(0.000001,accum.a);
		result = mix(mean_color,backdrop,through);
	} else {
		bool nearer_blue = reference ? (b.z < r.z) : blue_first;
		vec4 front = nearer_blue ? blue : red;
		vec4 back = nearer_blue ? red : blue;
		result = mix(mix(backdrop,back.rgb,back.a),front.rgb,front.a);
	}
	COLOR = vec4(result,1.0);
}

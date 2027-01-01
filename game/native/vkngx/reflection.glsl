// Original PIER 7 harbor. Camera at the origin, right +X, up +Y, forward +Z.
// Scene lengths and returned ray distances are in metres. RGB is scene-linear.
// The only time-varying inputs are the subpixel camera jitter and the sample
// on the GGX distribution. All structures, materials and lights are static.
const float PIER_WATER_Y = -1.25;
const float PIER_FAR = 240.0;
const float PIER_MISS = 65504.0; // RR specular-hit convention for a sky miss.
const vec3 PIER_GOLD = vec3(1.0, .359, .046);
const vec3 PIER_JADE = vec3(.045, .907, .726);
const int PIER_SKY = 0, PIER_METAL = 1, PIER_PILE = 2, PIER_BOARD = 3;
const int PIER_TOWER = 4, PIER_DECK = 5, PIER_LENS = 6, PIER_WATER = 7;
const int PIER_SHED = 8, PIER_CAP = 9;

struct PierHit {
    float t;
    vec3 normal;
    int materialID;
    vec3 localPos;
    vec3 extent;
    float index;
};

struct PierSurface {
    vec3 diffuse;
    vec3 specular;
    float roughness;
    vec3 emission;
};

uint pierHash(uint state) {
    state ^= state >> 16;
    state *= 0x7feb352du;
    state ^= state >> 15;
    state *= 0x846ca68bu;
    return state ^ (state >> 16);
}

vec2 pierSample(ivec2 pixel, float frame) {
    uint xy = uint(pixel.x) + uint(pixel.y) * 65536u;
    uint seed = pierHash(xy ^ pierHash(uint(int(frame) + 256)));
    uvec2 bits = uvec2(seed, pierHash(seed ^ 0x5a81e36bu)) >> 8;
    return (vec2(bits) + .5) * (1.0 / 16777216.0);
}

// Slab test on a ray with unit direction. Pass in the inverse direction once
// for the whole scene. Its sign tells which face the ray entered.
void pierBox(inout PierHit hit, vec3 rayOrigin, vec3 invDir,
             vec3 center, vec3 size, int kind, float id) {
    vec3 lo = (center - size - rayOrigin) * invDir;
    vec3 hi = (center + size - rayOrigin) * invDir;
    vec3 front = min(lo, hi);
    vec3 back = max(lo, hi);
    float t = max(max(front.x, front.y), front.z);
    if (t <= .0005 || t >= hit.t || t > min(min(back.x, back.y), back.z)) return;
    vec3 axis = front.z == t ? vec3(0,0,1) :
                front.x == t ? vec3(1,0,0) : vec3(0,1,0);
    hit = PierHit(t, -sign(invDir) * axis, kind, rayOrigin + t / invDir - center, size, id);
}

PierHit pierTrace(vec3 ro, vec3 rd) {
    PierHit hit = PierHit(PIER_FAR, vec3(0,0,-1), PIER_SKY, vec3(0), vec3(0), 0.);
    vec3 inv = 1. / mix(rd, vec3(1.e-8), lessThan(abs(rd), vec3(1.e-8)));
    // The reflective plane extends under the pier to the far shore.
    if (rd.y < -.00001) {
        float t = (PIER_WATER_Y - ro.y) / rd.y;
        if (t > .0005 && t < hit.t)
            hit = PierHit(t, vec3(0,1,0), PIER_WATER, ro + t*rd, vec3(0), 0.);
    }
    if (rd.z <= .00001 || ro.z > 75.) return hit;
    if ((17. - ro.z) * inv.z > hit.t) return hit;

    // Distant industrial skyline. Rows of warm cabin windows are evaluated
    // on the walls, so their reflected coordinates come from secondary hits.
    for (int k = -10; k <= 10; ++k) {
        float n = float(k);
        float top = 6.5 + 9.5 * (.5 + .5 * sin(n * 8.16 + .71));
        float x = n * 7.;
        float z = 65. + 3. * cos(n * 4.35);
        pierBox(hit, ro, inv, vec3(x, .5*top - 1., z),
                vec3(3.15, .5*top + 1., 3.), PIER_TOWER, n);
    }

    // Main deck, lower timber rail and the maritime station behind the sign.
    pierBox(hit, ro, inv, vec3(0,.17,25.), vec3(24.,.29,3.8), PIER_DECK, 0.);
    pierBox(hit, ro, inv, vec3(0,-.49,25.), vec3(24.,.09,2.9), PIER_METAL, 0.);
    pierBox(hit, ro, inv, vec3(0,1.61,28.), vec3(13.3,1.2,2.3), PIER_SHED, 0.);
    for (int k = -4; k <= 4; ++k) {
        float x = 4.46*float(k);
        pierBox(hit, ro, inv, vec3(x,-.30,20.97), vec3(.33,1.48,.32), PIER_PILE, float(k));
        pierBox(hit, ro, inv, vec3(x,1.19,20.97), vec3(.385,.085,.38), PIER_CAP, 0.);
    }

    for (int k = -1; k <= 1; k += 2) {
        float side = float(k);
        // Two illuminated pier beacons with iron skirts.
        float x = 15.4*side;
        pierBox(hit, ro, inv, vec3(x,-.38,20.15), vec3(.54,1.89,.48), PIER_PILE, side);
        pierBox(hit, ro, inv, vec3(x,2.8,20.15), vec3(.15,1.4,.15), PIER_METAL, side);
        pierBox(hit, ro, inv, vec3(x,4.23,20.15), vec3(.61,.105,.58), PIER_CAP, side);
        pierBox(hit, ro, inv, vec3(x,4.87,20.15), vec3(.41,.54,.41), PIER_LENS, side);
        pierBox(hit, ro, inv, vec3(x,5.50,20.15), vec3(.62,.115,.56), PIER_CAP, side);
        pierBox(hit, ro, inv, vec3(x,5.72,20.15), vec3(.25,.12,.25), PIER_METAL, side);

        // Sign supports and narrow, illuminated under-deck strips.
        pierBox(hit, ro, inv, vec3(10.9*side,1.91,24.36),
                vec3(.24,1.54,.28), PIER_METAL, side);
        pierBox(hit, ro, inv, vec3(10.9*side,2.64,24.36),
                vec3(.97,.13,.36), PIER_CAP, side);
        pierBox(hit, ro, inv, vec3(8.5*side,.29,21.17),
                vec3(6.65,.045,.055), PIER_LENS, side);
        pierBox(hit, ro, inv, vec3(19.5*side,1.54,27.),
                vec3(4.5,1.11,1.7), PIER_SHED, side);
    }
    // PIER 7 occupies 336 by 68 logical pixels at the requested focal length.
    pierBox(hit, ro, inv, vec3(0.,5.42,24.28), vec3(13.44,2.72,.28), PIER_BOARD, 0.);
    return hit;
}

float pierSegment(vec2 p, vec2 a, vec2 b) {
    vec2 d = b-a;
    return length(p-a-d*clamp(dot(p-a,d)/dot(d,d),0.,1.));
}

// Distance to the centerline of each shaped tube. These functions belong to
// the board's material and are used unchanged on direct and reflected hits.
float pierBowl(vec2 p) {
    vec2 q = vec2(max(0.,p.x-4.), p.y-9.5);
    return min(abs(length(q)-9.5), pierSegment(p,vec2(-13,-19),vec2(-13,19)));
}

float pierLetters(vec2 p) {
    vec2 q = p + vec2(104,0);
    float d = q.x >= -13. ? pierBowl(q) : pierSegment(q,vec2(-13,-19),vec2(-13,19));
    q = p + vec2(61,0);
    d = min(d,pierSegment(q,vec2(0,-19),vec2(0,19)));
    d = min(d,pierSegment(vec2(q.x,abs(q.y)),vec2(-11,19),vec2(11,19)));
    q = p + vec2(19,0);
    d = min(d,pierSegment(q,vec2(-13,-19),vec2(-13,19)));
    d = min(d,pierSegment(vec2(q.x,abs(q.y)),vec2(-13,19),vec2(13,19)));
    d = min(d,pierSegment(q,vec2(-13,0),vec2(8,0)));
    q = p - vec2(25,0);
    d = min(d,q.x >= -13. ? pierBowl(q) : pierSegment(q,vec2(-13,-19),vec2(-13,19)));
    d = min(d,pierSegment(q,vec2(-1,0),vec2(14,-19)));
    return d;
}

float pierSeven(vec2 p) {
    vec2 q = p - vec2(103,0);
    float d = pierSegment(q,vec2(-16,19),vec2(16,19));
    d = min(d,pierSegment(q,vec2(16,19),vec2(-7,-19)));
    return min(d,pierSegment(q,vec2(-8,1),vec2(11,1)));
}

float pierNeon(float distanceToTube, float radius) {
    float core = 1. - smoothstep(radius-.48,radius+.48,distanceToTube);
    // Local light spill on the enamel, evaluated in the plane of the sign.
    float spill = .19 * exp(-max(0.,distanceToTube-radius)*.39);
    return core + spill;
}

vec3 pierBoardLight(vec2 p) {
    float lettering = pierLetters(p);
    float number = pierSeven(p);
    vec2 q = abs(p) - vec2(155,21);
    float border = abs(length(max(q,vec2(0))) + min(0.,max(q.x,q.y)) - 8.);
    vec3 neon = 2.1*PIER_GOLD*pierNeon(lettering,2.85)
              + 1.85*PIER_JADE*pierNeon(number,3.35);
    neon += .82*mix(PIER_GOLD,PIER_JADE,smoothstep(53.,74.,p.x))*pierNeon(border,1.12);
    neon += .71*PIER_JADE*pierNeon(pierSegment(p,vec2(62,-18),vec2(62,18)),1.12);
    // Painted arrowheads at the ends of the enamel panel.
    vec2 a = abs(p);
    float edge = pierSegment(a,vec2(147,0),vec2(139,9));
    return neon + .47 * PIER_JADE*pierNeon(edge,1.6);
}

PierSurface pierMaterial(PierHit h) {
    PierSurface m = PierSurface(vec3(.063,.106,.149),vec3(.04),.65,vec3(0));
    if (h.materialID == PIER_BOARD) {
        m.diffuse = vec3(.038,.081,.104);
        m.roughness = .42;
        if (h.normal.z < -.9) m.emission = pierBoardLight(h.localPos.xy*12.5);
    } else if (h.materialID == PIER_LENS) {
        m.emission = (h.index<0. ? PIER_GOLD : PIER_JADE) * 1.68;
        m.diffuse = vec3(.15);
        m.roughness = .33;
    } else if (h.materialID == PIER_PILE) {
        float belowTop = h.extent.y-h.localPos.y;
        m.diffuse = vec3(.085,.065,.061);
        if (belowTop>.19 && belowTop<.43) m.diffuse = vec3(.94,.63,.18);
        if (belowTop>.6 && belowTop<.75) m.diffuse = vec3(.39,.32,.24);
        m.roughness = .85;
    } else if (h.materialID == PIER_CAP) {
        m.diffuse = vec3(.18,.23,.30);
        m.specular = vec3(.14);
        m.roughness = .36;
    } else if (h.materialID == PIER_DECK) {
        float u = fract(h.localPos.x*.94);
        m.diffuse = u<.027 ? vec3(.035) : vec3(.22,.157,.093);
        m.roughness = .84;
    } else if (h.materialID == PIER_TOWER || h.materialID == PIER_SHED) {
        bool distant = h.materialID == PIER_TOWER;
        vec2 cell = vec2(h.localPos.x, h.localPos.y+h.extent.y);
        cell *= distant ? vec2(.79,.59) : vec2(.56,.53);
        vec2 w = abs(fract(cell + vec2(.5,0))-.5);
        vec2 index = floor(cell + vec2(.5,0));
        float lit = sin(dot(index, vec2(5.31,3.17)) + h.index*3.7);
        m.diffuse = distant ? vec3(.049,.105,.183) : vec3(.12,.155,.19);
        if (h.normal.z<-.9 && w.x < .29 && w.y < .17 && lit>-.45) {
            vec3 tint = lit>.29 ? PIER_GOLD : vec3(.24,.64,.79);
            m.emission = tint * (distant ? .23 : .66);
        }
    } else if (h.materialID == PIER_WATER) {
        m.diffuse = vec3(.005,.018,.029);
        m.specular = vec3(.045);
        m.roughness = .098;
    }
    return m;
}

// Emissive hits, a cool sky and local illumination from the sign and beacons.
// This function is non-recursive: secondary hits never launch another ray.
vec3 pierRadiance(PierHit hit, PierSurface mat, vec3 point, vec3 dir) {
    if (hit.materialID == PIER_SKY) {
        float v = smoothstep(-.025,.51,dir.y);
        return mix(vec3(.073,.166,.236),vec3(.006,.015,.043),v);
    }
    float sun = max(0.,dot(hit.normal,normalize(vec3(-.4,.7,-.65))));
    vec3 light = vec3(.097,.147,.204) + sun*vec3(.204,.248,.315);
    for (int i=-1;i<=1;i+=2) {
        vec3 delta = vec3(15.4*float(i),4.87,20.15) - point;
        vec3 tint = i<0 ? PIER_GOLD : PIER_JADE;
        light += tint * (9. / (2. + dot(delta,delta)));
    }
    vec3 signOffset = vec3(clamp(point.x,-10.,10.),5.42,24.)-point;
    light += mix(PIER_GOLD,PIER_JADE,smoothstep(0.,9.,point.x))
        * (8./(12.+dot(signOffset,signOffset)));
    return mat.diffuse*light + mat.emission;
}

// Sample an isotropic GGX distribution of normals visible from the eye.
// The tangent frame of the horizontal water surface is (+X,+Z,+Y).
vec3 pierVisibleNormal(vec3 wo, float alpha, vec2 xi) {
    vec3 v = normalize(vec3(alpha*wo.xz, wo.y));
    vec3 t = v.x*v.x+v.y*v.y > 1.e-9 ? normalize(vec3(-v.y,v.x,0)) : vec3(1,0,0);
    vec3 b = cross(v,t);
    float r = sqrt(xi.x);
    float phi = 6.28318530718*xi.y;
    float u = r*cos(phi);
    float w = mix(sqrt(max(0.,1.-u*u)), r*sin(phi), .5*(1.+v.z));
    vec3 n = t*u + b*w + v*sqrt(max(0.,1.-u*u-w*w));
    return normalize(vec3(alpha*n.xy,max(0.,n.z))).xzy;
}

// Directional specular albedo for the reconstruction guide. Integrate
// reflectance under unit illumination in a local frame with the same
// GGX visibility and Fresnel terms as the actual ray. No scene lookups or
// secondary intersections are made here, so the guide contains no lighting.
vec3 pierDirectionalAlbedo(float nDotV, float roughness, vec3 f0) {
    float v = clamp(nDotV, .0001, 1.);
    vec3 eye = vec3(sqrt(1.-v*v),v,0.);
    float alpha = roughness*roughness;
    vec3 sum = vec3(0.);
    for (int i=0; i<16; ++i) {
        vec2 sampleDir = vec2((float(i)+.5)/16., fract(.61803399*float(i)));
        vec3 h = pierVisibleNormal(eye,alpha,sampleDir);
        float vh = clamp(dot(eye,h),0.,1.);
        float l = 2.*vh*h.y-v;
        if (l<=0.) continue;
        float masking = 2.*l/(l+sqrt(alpha*alpha+(1.-alpha*alpha)*l*l));
        sum += masking*(f0+(1.-f0)*pow(1.-vh,5.));
    }
    return sum/16.;
}

void reflection(vec2 p, float frame, ivec2 pixel,
                out vec3 color, out float viewZ, out vec3 normal,
                out float roughness, out vec3 diffuse, out vec3 specular,
                out float hitDistance) {
    vec3 rd = normalize(vec3(p.x-288.,144.-p.y,300.));
    PierHit primary = pierTrace(vec3(0.),rd);
    PierSurface surface = pierMaterial(primary);
    vec3 point = rd*primary.t;
    viewZ = primary.materialID == PIER_SKY ? PIER_FAR : point.z;
    normal = primary.normal;
    roughness = surface.roughness;
    diffuse = surface.diffuse;
    specular = pierDirectionalAlbedo(dot(-rd,normal),roughness,surface.specular);
    if (primary.materialID == PIER_SKY) {
        diffuse = vec3(0.);
        normal = vec3(0.);
        specular = vec3(0.);
    }
    hitDistance = primary.materialID == PIER_SKY ? PIER_MISS : 0.;
    color = pierRadiance(primary,surface,point,rd);
    if (primary.materialID != PIER_WATER) return;

    // One importance-sampled glossy reflection. A below-horizon direction
    // contributes zero. No cached mirror image, history or screen-space grain.
    float alpha = roughness*roughness;
    vec3 micro = pierVisibleNormal(-rd,alpha,pierSample(pixel,frame));
    vec3 reflected = reflect(rd,micro);
    float cosIn = dot(normal,reflected);
    if (cosIn <= 0.) return;
    vec3 bounceOrigin = point + .0006*normal;
    PierHit secondary = pierTrace(bounceOrigin,reflected);
    vec3 bouncePoint = bounceOrigin + reflected*secondary.t;
    hitDistance = secondary.materialID == PIER_SKY ? PIER_MISS : length(bouncePoint-point);
    vec3 Li = pierRadiance(secondary,pierMaterial(secondary),bouncePoint,reflected);

    // With visible-normal sampling, the GGX distribution and the masking
    // term cancel against the PDF, leaving Fresnel and incoming shadowing.
    float cosine = clamp(dot(-rd,micro),0.,1.);
    vec3 fresnel = surface.specular+(1.-surface.specular)*pow(1.-cosine,5.);
    float g1 = 2.*cosIn / (cosIn+sqrt(alpha*alpha+(1.-alpha*alpha)*cosIn*cosIn));
    color += Li * fresnel * g1;
}

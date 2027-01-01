// An original coastal tram in logical 576 x 288 image coordinates, Y down.
// Each invocation tests one sample. Color, surface distance and motion change
// together at a hard edge. The caller owns jitter and the projection of viewZ.
const uint TRAM_INK = 0x122539u;
const uint TRAM_BRASS = 0xffb83eu;
const uint TRAM_CREAM = 0xffefc4u;
const uint TRAM_RED = 0xe34d32u;
const uint TRAM_WINE = 0x8f2931u;

struct TramCanvas {
    vec2 p;
    vec3 srgb;
    float paintZ;
    float hitZ;
    float paintDx;
    float hitDx;
};
TramCanvas tramCanvas;

vec3 tramPalette(uint col) {
    return vec3((col >> 16) & 255u, (col >> 8) & 255u, col & 255u) / 255.0;
}

void tramPaint(uint col) {
    tramCanvas.srgb = tramPalette(col);
    tramCanvas.hitZ = tramCanvas.paintZ;
    tramCanvas.hitDx = tramCanvas.paintDx;
}

void tramBox(float x, float y, float w, float h, float radius, uint col) {
    vec2 halfSize = .5 * vec2(w, h);
    vec2 d = abs(tramCanvas.p - vec2(x,y) - halfSize) - halfSize;
    vec2 corner = max(d + radius, vec2(0.0));
    if (dot(corner,corner) <= radius*radius) tramPaint(col);
}

void tramDot(float x, float y, float radius, uint col) {
    vec2 d = tramCanvas.p - vec2(x,y);
    if (dot(d,d) <= radius*radius) tramPaint(col);
}

void tramLine(float x0, float y0, float x1, float y1, float width, uint col) {
    vec2 a = tramCanvas.p - vec2(x0,y0);
    vec2 ab = vec2(x1-x0,y1-y0);
    vec2 d = a - ab * clamp(dot(a,ab)/dot(ab,ab), 0., 1.);
    if (dot(d,d) <= .25*width*width) tramPaint(col);
}

float tramSide(vec2 a, vec2 b) {
    vec2 d = b - a;
    vec2 p = tramCanvas.p - a;
    return d.x*p.y - d.y*p.x;
}

void tramTri(vec2 a, vec2 b, vec2 c, uint col) {
    vec3 s = vec3(tramSide(a,b), tramSide(b,c), tramSide(c,a));
    if (all(greaterThanEqual(s,vec3(0.))) || all(lessThanEqual(s,vec3(0.)))) tramPaint(col);
}

void tramPine(float x, float bottom, float h, uint col) {
    tramBox(x-.026*h,bottom-.64*h,.052*h,.65*h,0.,col);
    for (int i=0; i<3; ++i) {
        float w = h*(.145 + .033*float(i));
        float y = bottom-h+float(i)*.19*h;
        tramTri(vec2(x,y),vec2(x-w,y+.43*h),vec2(x+w,y+.43*h),col);
    }
}

void tramCoast() {
    vec2 p = tramCanvas.p;
    tramCanvas.paintZ = 230.;
    tramPaint(0xffe3aeu);
    // A warm mist line below a clear turquoise sky.
    tramCanvas.srgb = mix(tramPalette(0x88d7e5u),tramCanvas.srgb,clamp(p.y/140.,0.,1.));
    if (p.x < 190.) {
        tramDot(89.,92.,32.,0xfff7bfu);
        tramBox(-9.,43.,57.,6.,3.,0xfff4d2u);
        tramBox(18.,38.,26.,6.,3.,0xfff4d2u);
        tramBox(109.,64.,65.,4.,2.,0xfff4d2u);
        tramBox(126.,59.,31.,7.,3.,0xfff4d2u);
        tramBox(57.,97.,44.,2.,1.,0xffedabu);
        for (int i=0; i<3; ++i) {
            float x = 62.+14.*float(i);
            float y = i==1 ? 38. : 45.+2.*float(i);
            tramLine(x-4.,y-2.,x,y+1.,1.15,0x316079u);
            tramLine(x,y+1.,x+4.,y-3.,1.15,0x316079u);
        }
    }
    tramBox(403.,45.,49.,5.,2.5,0xffffe6u);
    tramBox(417.,40.,21.,8.,4.,0xffffe6u);
    tramBox(421.,50.,45.,2.,1.,0xffffe6u);

    tramCanvas.paintZ = 154.;
    float ridge = 132. + 11.*sin(.037*p.x) + 5.*cos(.079*p.x);
    if (p.y > ridge) tramPaint(0x739ba7u);
    tramCanvas.paintZ = 102.;
    if (p.y > 144. + 7.*sin(.061*p.x + .7)) tramPaint(0x55869au);

    if (p.y >= 151.) {
        tramCanvas.paintZ = 1280./(p.y-141.);
        tramPaint(0x18788du);
        tramCanvas.srgb = mix(tramPalette(0x53d7c8u),tramCanvas.srgb,clamp((p.y-151.)/125.,0.,1.));
        for (int i=0; i<9; ++i) {
            float t = float(i);
            float x = 84.+12.*sin(5.*t);
            float y = 154.+3.*t+.55*t*t;
            tramLine(x-12.+t,y,x+9.,y,1.3,0xffedadu);
            tramLine(x+14.,y+1.5,x+19.,y+1.5,.9,0xffedadu);
            tramLine(x-59.,y+4.,x-37.,y+4.,1.1,0x87ecdbu);
            tramLine(x+357.,y+5.,x+390.,y+5.,1.35,0x8ee7d4u);
        }
    }

    // A daymark striped lighthouse on the western breakwater.
    if (p.x < 105.) {
        tramCanvas.paintZ = 61.;
        float ledge = 134. + max(0.,p.x-40.)*.61 + 3.*sin(p.x*.23);
        if (p.y > ledge && p.y < 165.) tramPaint(0x285467u);
        if (p.y > ledge && p.y < min(ledge+5.,165.)) tramPaint(0x409783u);
        tramLine(14.,166.,81.,166.,1.6,0xafead1u);
        if (p.y>=90. && p.y<135. && abs(p.x-44.)<5.8+.10*(p.y-90.)) {
            bool stripe = p.y>=102. && p.y<114.;
            tramPaint(stripe ? TRAM_RED : TRAM_CREAM);
            if (p.x<42.) tramPaint(stripe ? 0xac3733u : 0xe2bb92u);
        }
        tramBox(42.,119.,3.6,7.,1.6,TRAM_INK);
        tramBox(35.,89.,18.,3.,.65,TRAM_INK);
        tramBox(37.,77.,14.,12.,.9,TRAM_INK);
        tramBox(39.,79.,10.,9.,.5,TRAM_BRASS);
        tramBox(43.,79.,1.,9.,0.,TRAM_INK);
        tramTri(vec2(34.,78.),vec2(44.,70.),vec2(54.,78.),TRAM_RED);
        tramLine(44.,71.,44.,66.,1.,TRAM_INK);
    }

    // Stacked facets form the near cliff across the bay.
    if (p.x > 417.) {
        tramCanvas.paintZ = 32.;
        tramTri(vec2(426.,159.),vec2(576.,58.),vec2(585.,164.),0x347771u);
        tramPine(471.,137.,49.,0x236268u);
        tramPine(486.,134.,69.,0x236268u);
        tramPine(565.,86.,62.,0x236268u);
        tramCanvas.paintZ = 20.;
        float rim = 175.-.79*(p.x-457.) + 5.*sin(.105*p.x);
        if (p.y>rim && p.y<207. && p.x>469.-(p.y-161.)*.25) {
            tramPaint(0x223c53u);
            if (p.x+.34*p.y>565.) tramPaint(0x40546au);
            if (p.x+.34*p.y>595.) tramPaint(0x2c4057u);
            if (p.x-.15*p.y>526.) tramPaint(0x516076u);
            if (p.y<rim+17.) tramPaint(0x267260u);
            if (p.y<rim+7.) tramPaint(0x75ae68u);
        }
        tramPine(513.,138.,68.,0x164453u);
        tramPine(542.,108.,80.,0x164453u);
        tramPine(563.,102.,56.,0x164453u);
        tramLine(457.,207.,510.,207.,2.,0xb0f5e2u);
        tramLine(492.,212.,575.,212.,1.6,0x87ecdbu);
    }
}

void tramTrack() {
    vec2 p = tramCanvas.p;
    tramCanvas.paintZ = 8.2;
    // A pair of copper suspension poles with cantilever braces.
    for (int side=0; side<2; ++side) {
        float x = side==0 ? 121. : 455.;
        float signX = side==0 ? 1. : -1.;
        if (abs(p.x-x)<51.) {
            tramBox(x-4.,3.,8.,229.,1.5,0x24394bu);
            tramBox(x+1.,5.,2.,211.,.4,0x497173u);
            tramBox(x-6.,2.,12.,5.,1.,TRAM_BRASS);
            tramBox(x-5.,165.,10.,65.,1.,TRAM_INK);
            tramLine(x,44.,x+46.*signX,11.,2.7,TRAM_INK);
            tramLine(x,10.,x+48.*signX,10.,3.,TRAM_INK);
            tramLine(x+46.*signX,11.,x+46.*signX,17.,2.2,TRAM_INK);
            tramBox(x-6.,196.,12.,6.,.5,TRAM_BRASS);
        }
    }
    tramLine(0.,16.7,576.,16.7,1.35,TRAM_INK);
    if (p.y > 192.) {
        tramCanvas.paintZ = 7.8;
        tramLine(0.,195.,576.,195.,1.55,TRAM_INK);
        tramLine(0.,204.,576.,204.,.85,TRAM_INK);
        float bay = floor(p.x/48.)*48.;
        tramLine(bay+1.,195.,bay+1.,229.,1.8,TRAM_INK);
        tramLine(bay+1.,228.,bay+48.,195.,.93,TRAM_INK);
    }
    if (p.y<226.) return;
    tramCanvas.paintZ = 7.45;
    tramBox(0.,226.,576.,12.,0.,TRAM_INK);
    tramBox(0.,227.,576.,1.5,0.,0xeeb56eu);
    tramBox(0.,236.,576.,9.,0.,0x285064u);
    tramBox(0.,236.,576.,1.,0.,0x64a69du);
    tramBox(0.,245.,576.,3.,0.,TRAM_INK);
    // Triangular trusses cut a rhythmic silhouette over the sea.
    float bay = floor(p.x/96.)*96.;
    tramLine(bay,247.,bay+48.,288.,8.,TRAM_INK);
    tramLine(bay+48.,288.,bay+96.,247.,8.,TRAM_INK);
    tramLine(bay+48.,248.,bay+48.,288.,3.,TRAM_INK);
    tramDot(bay+48.,241.,2.,TRAM_INK);
    tramDot(bay+48.,241.,.93,0x84a9a8u);
}

void tramPickup() {
    // The contact shoe follows the tram. Every diagonal is analytic and
    // unfiltered, including the two tension wires thinner than one pixel.
    tramCanvas.paintZ = 6.73;
    tramLine(261.,18.6,309.,18.6,2.6,TRAM_INK);
    tramLine(264.,21.,306.,21.,1.1,TRAM_INK);
    tramLine(285.,20.,230.,52.,3.1,TRAM_INK);
    tramLine(285.,20.,340.,52.,3.1,TRAM_INK);
    tramLine(230.,52.,271.,83.,3.3,TRAM_INK);
    tramLine(340.,52.,299.,83.,3.3,TRAM_INK);
    tramLine(276.,22.,234.,48.,.82,TRAM_INK);
    tramLine(294.,22.,336.,48.,.82,TRAM_INK);
    tramLine(241.,50.,286.,23.,.71,TRAM_INK);
    tramLine(329.,50.,284.,23.,.71,TRAM_INK);
    tramLine(244.,42.,312.,80.,.77,TRAM_INK);
    tramLine(325.,43.,257.,80.,.77,TRAM_INK);
    tramLine(249.,39.,316.,77.,.44,TRAM_INK);
    tramLine(320.,40.,253.,77.,.44,TRAM_INK);
    tramLine(232.,52.,276.,81.,1.07,TRAM_INK);
    tramLine(338.,52.,294.,81.,1.07,TRAM_INK);
    for (int i=0; i<2; ++i) {
        float x = i==0 ? 230. : 340.;
        tramDot(x,52.,4.,TRAM_INK);
        tramDot(x,52.,2.,TRAM_BRASS);
    }
    tramDot(285.,20.,3.6,TRAM_INK);
    tramDot(285.,20.,1.7,TRAM_BRASS);
    tramBox(251.,78.,68.,6.,1.5,TRAM_INK);
    tramBox(257.,76.,12.,3.,1.,0x44737fu);
    tramBox(301.,76.,12.,3.,1.,0x44737fu);
}

void tramLetterBowl(float x, bool r) {
    vec2 p = tramCanvas.p;
    tramLine(x,119.,x,137.,3.,TRAM_CREAM);
    tramLine(x,119.,x+5.5,119.,3.,TRAM_CREAM);
    tramLine(x,128.5,x+5.5,128.5,3.,TRAM_CREAM);
    if (p.x>=x+5.5 && abs(length(p-vec2(x+5.5,123.75))-4.75)<=1.5) tramPaint(TRAM_CREAM);
    if (r) tramLine(x+5.,128.5,x+11.,137.,3.,TRAM_CREAM);
}

void tramSign() {
    tramCanvas.paintZ = 5.97;
    tramBox(203.,104.,150.,48.,5.,TRAM_INK);
    tramBox(205.,106.,146.,44.,4.,TRAM_BRASS);
    tramBox(207.,108.,142.,40.,3.,0x0c2135u);
    tramLetterBowl(215.,false);
    tramLine(230.,119.,237.,119.,3.,TRAM_CREAM);
    tramLine(233.5,119.,233.5,137.,3.,TRAM_CREAM);
    tramLine(230.,137.,237.,137.,3.,TRAM_CREAM);
    tramLine(243.,119.,243.,137.,3.,TRAM_CREAM);
    tramLine(243.,119.,252.,119.,3.,TRAM_CREAM);
    tramLine(243.,128.,250.,128.,3.,TRAM_CREAM);
    tramLine(243.,137.,252.,137.,3.,TRAM_CREAM);
    tramLetterBowl(258.,true);
    tramLine(277.,119.,288.,119.,3.,TRAM_CREAM);
    tramLine(288.,119.,280.,137.,3.,TRAM_CREAM);

    // A cut-vinyl arrow. The thin parallel tails and strong diagonal are
    // part of the moving surface and pass through exactly the same scaler.
    tramLine(305.,139.,327.,117.,5.4,TRAM_BRASS);
    tramLine(310.,117.,327.,117.,5.4,TRAM_BRASS);
    tramLine(327.,117.,327.,134.,5.4,TRAM_BRASS);
    tramLine(299.,137.,313.,123.,1.15,TRAM_CREAM);
    tramLine(311.,141.,321.,131.,.85,TRAM_CREAM);
    tramLine(297.,130.,304.,123.,.8,TRAM_BRASS);
    tramDot(341.,114.,1.25,0x9db8bbu);
    tramDot(341.,142.,1.25,0x9db8bbu);
}

void tramCar() {
    vec2 p = tramCanvas.p;
    if (p.y>201.) {
        tramCanvas.paintZ = 6.56;
        tramBox(168.,203.,240.,14.,2.,TRAM_INK);
        for (int i=0; i<4; ++i) {
            float x = 187.+34.*float(i%2)+135.*float(i/2);
            tramDot(x,213.,13.,TRAM_INK);
            tramDot(x,213.,8.,0x405869u);
            tramDot(x,213.,4.,TRAM_INK);
            tramDot(x,213.,2.,TRAM_BRASS);
        }
    }
    tramCanvas.paintZ = 6.28;
    tramBox(156.,83.,262.,18.,6.,TRAM_INK);
    tramBox(160.,84.,253.,12.,5.,0x416273u);
    tramBox(142.,91.,292.,119.,16.,TRAM_INK);
    tramBox(145.,93.,286.,114.,14.,TRAM_RED);
    tramBox(145.,96.,286.,71.,11.,TRAM_CREAM);
    tramBox(140.,89.,296.,9.,4.,TRAM_INK);
    tramBox(141.,90.,294.,4.,2.,TRAM_BRASS);
    tramBox(145.,97.,286.,3.,1.,0xcb7946u);
    tramBox(145.,165.,286.,5.,1.,TRAM_BRASS);
    tramBox(145.,170.,286.,2.,0.,TRAM_WINE);
    tramBox(149.,197.,278.,8.,3.,TRAM_WINE);
    tramBox(147.,195.,281.,2.,.9,TRAM_BRASS);
    tramCanvas.paintZ = 6.16;
    for (int i=0; i<2; ++i) {
        float x = i==0 ? 153. : 361.;
        float w = i==0 ? 42. : 62.;
        tramBox(x,104.,w,57.,5.,TRAM_INK);
        if (p.x>x+3. && p.x<x+w-3. && p.y>107. && p.y<158.) {
            tramPaint(0x1b5066u);
            if (p.y<135.) tramPaint(0x43859au);
            float reflection = p.x-x+.48*(p.y-106.);
            if ((reflection>16. && reflection<24.) || (reflection>26. && reflection<28.))
                tramPaint(0x8ac4cbu);
        }
    }
    // Courier in the front cab.
    tramCanvas.paintZ = 6.1;
    tramBox(375.,140.,33.,18.,4.,TRAM_RED);
    tramDot(391.,129.,15.,TRAM_INK);
    tramDot(391.,129.,13.,TRAM_BRASS);
    tramBox(389.,125.,17.,13.,6.,TRAM_INK);
    tramLine(396.,129.,396.,132.,1.7,0x57ffe2u);
    tramLine(402.,129.,402.,132.,1.7,0x57ffe2u);
    tramLine(383.,143.,399.,145.,5.,0x39dfc6u);
    tramBox(375.,122.,34.,4.,2.,0xffda6bu);
    tramCanvas.paintZ = 6.05;
    tramLine(174.,105.,174.,159.,2.,TRAM_INK);
    tramLine(157.,151.,192.,151.,1.2,TRAM_INK);
    tramLine(363.,151.,420.,151.,1.2,TRAM_INK);
    tramBox(203.,156.,150.,4.,1.,0xbb7042u);
    for (int i=0; i<2; ++i) {
        float x = i==0 ? 163. : 411.;
        tramDot(x,183.,8.,TRAM_WINE);
        tramDot(x,183.,6.5,TRAM_INK);
        tramDot(x,183.,4.8,TRAM_BRASS);
        tramDot(x+1.,182.,3.1,TRAM_CREAM);
        tramBox(x-15.,201.,30.,7.,2.,0x27445du);
    }
    for (int i=0; i<8; ++i) {
        float x = 257.+6.*float(i);
        tramLine(x,187.,x+3.5,178.,2.4,TRAM_WINE);
    }
    tramLine(184.,182.,241.,182.,2.,TRAM_CREAM);
    tramLine(318.,182.,390.,182.,2.,TRAM_CREAM);
    if (p.x>202. && p.x<354. && p.y>103. && p.y<153.) tramSign();
}

float tramTravel(float frame) {
    return 13.0 * sin(6.28318530718 * (mod(frame,24.)+.25) / 24.);
}

void tram(vec2 p, float frame, int id, out vec3 color, out float viewZ, out vec2 velocity) {
    // Both IDs use one scene. The wrapper selects native or half-resolution sampling.
    tramCanvas.p = p;
    tramCanvas.paintDx = 0.;
    tramCoast();
    tramTrack();

    float x = tramTravel(frame);
    tramCanvas.p.x -= x;
    // One previous 60 Hz tick, in 12 Hz frame units. Never include sample jitter.
    tramCanvas.paintDx = tramTravel(frame-.2) - x;
    if (tramCanvas.p.x>=225. && tramCanvas.p.x<=345. && p.y<85.) tramPickup();
    if (tramCanvas.p.x>=139. && tramCanvas.p.x<=437. && p.y>=82. && p.y<=227.) tramCar();

    vec3 c = tramCanvas.srgb;
    color = mix(c/12.92, pow((c+.055)/1.055, vec3(2.4)), greaterThan(c,vec3(.04045)));
    viewZ = tramCanvas.hitZ;
    velocity = vec2(tramCanvas.hitDx, 0.);
}

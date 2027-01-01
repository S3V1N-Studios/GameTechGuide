#pragma once
// Twelve adjoining, independently streamable sections of the Beacon Run coast.
// Paint the master at four texture pixels per display pixel for clean downsampling.
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <initializer_list>
#include <vector>

namespace coast {
using Color = uint32_t;
struct Point { float x, y; };
constexpr int scale = 4, width = 576 * scale, height = 192 * scale;

inline Color mix(Color a, Color b, float t) {
    t = std::clamp(t, 0.f, 1.f);
    Color value = 0;
    for (int shift : {0, 8, 16}) {
        float first = (a >> shift) & 255, last = (b >> shift) & 255;
        value |= Color(first + (last - first) * t + .5f) << shift;
    }
    return value;
}

struct Landscape {
    std::vector<Color> pixels = std::vector<Color>(width * height);
    uint32_t seed = 329;
    int randBelow(int n) {
        seed = seed * 1664525u + 1013904223u;
        return int((seed >> 8) % n);
    }
    void span(int y, float a, float b, Color c) {
        if (y < 0 || y >= height) return;
        int x0 = std::max(0, int(a * scale)), x1 = std::min(width, int(b * scale));
        if (x1 > x0) std::fill_n(pixels.begin() + y * width + x0, x1 - x0, c);
    }
    void box(float x, float y, float w, float h, Color c) {
        for (int k = int(y * scale); k < (y + h) * scale; ++k)
            span(k, x, x + w, c);
    }
    void disc(float x, float y, float r, Color c) {
        for (int k = int((y - r) * scale); k < (y + r) * scale; ++k) {
            float d = (k + .5f) / scale - y;
            float half = std::sqrt(std::max(0.f, r*r - d*d));
            span(k, x - half, x + half, c);
        }
    }
    void poly(std::initializer_list<Point> v, Color c) {
        float y0 = 192, y1 = 0;
        for (auto p : v) { y0 = std::min(p.y, y0); y1 = std::max(p.y, y1); }
        std::vector<float> crossings;
        for (int k = int(y0 * scale); k < y1 * scale; ++k) {
            float y = (k + .5f) / scale;
            crossings.clear();
            Point p = *(v.end() - 1);
            for (auto q : v) {
                if ((p.y > y) != (q.y > y))
                    crossings.push_back(p.x + (q.x - p.x) * (y - p.y) / (q.y - p.y));
                p = q;
            }
            std::sort(crossings.begin(), crossings.end());
            for (size_t i = 1; i < crossings.size(); i += 2)
                span(k, crossings[i - 1], crossings[i], c);
        }
    }
    void fir(float x, float bottom, float h, Color c) {
        box(x - .019f*h, bottom - h, .038f*h, h, c);
        for (int i = 0; i < 4; ++i) {
            float y = bottom - h + i*h*.17f, w = (.08f + .038f*i)*h;
            poly({{x, y}, {x-w, y+.39f*h}, {x, y+.34f*h}, {x+w, y+.39f*h}}, c);
        }
    }
    void sky() {
        for (int k = 0; k < 124*scale; ++k) {
            float y = float(k) / scale;
            Color c = y < 64 ? mix(0x383378, 0xec6484, y/64) : mix(0xec6484, 0xffd483, (y-64)/48);
            span(k, 0, 576, c);
        }
        // Draw random values in a fixed order even when compilers evaluate
        // function arguments differently.
        for (int i = 0; i < 85; ++i) {
            const float radius = .3f + randBelow(6)*.1f;
            const int y = randBelow(50);
            disc(randBelow(576), y, radius, 0xffdaa5);
        }
        disc(201, 85, 41, 0xffad64);
        disc(201, 85, 37, 0xffe392);
        disc(201, 85, 33, 0xfff2b8);
        for (int i = 0; i < 7; ++i) {
            float y = 83 + 4*i, w = 45 - i;
            box(201-w, y, w*2, .5f + i*.3f, mix(0xfa8f71, 0xffd386, i*.14f));
        }
        for (int i = 0; i < 16; ++i) {
            float x = randBelow(610)-38, y = 16 + randBelow(67), w = 28 + randBelow(63);
            if (std::abs(x - 195) < 62) continue;
            Color color = mix(0x985393, 0xffaf94, y/90);
            poly({{x,y}, {x+w*.2f,y-1}, {x+w*.25f,y-3}, {x+w*.45f,y-3}, {x+w*.5f,y-6},
                  {x+w*.69f,y-6}, {x+w*.78f,y-2}, {x+w*.9f,y-2}, {x+w,y}}, color);
            box(x+8, y+.8f, w*.61f, .75f, 0xffab91);
        }
        // Mountain silhouettes and facets pick up the low sun.
        poly({{0,63},{49,78},{89,56},{131,96},{160,87},{185,108},{230,104},{264,82},{277,87},
              {322,48},{374,91},{413,56},{452,79},{491,50},{523,64},{560,36},{576,53},
              {576,127},{0,127}}, 0x91558b);
        poly({{89,56},{131,96},{96,79},{100,86}}, 0xe88489);
        poly({{274,90},{322,48},{308,75},{298,77},{294,84}}, 0xffbd91);
        poly({{322,48},{366,90},{329,80},{322,69},{314,71}}, 0x684889);
        poly({{447,84},{491,50},{472,79}}, 0xd97c85);
        poly({{523,64},{560,36},{549,51},{551,54},{536,66}}, 0xffb795);
        poly({{0,85},{36,77},{97,101},{124,97},{184,120},{236,111},{254,112},{308,94},
              {337,100},{433,64},{479,86},{550,61},{576,69},{576,127},{0,127}}, 0x534582);
        for (int i = 0; i < 140; ++i) {
            float x = randBelow(576);
            float base = 127 - .12f*std::abs(x - 205);
            fir(x, base, 6 + randBelow(12), 0x394077);
            box(x-2, base-3, 5, 40, 0x394077);
        }
        box(0, 122, 576, 3, 0x753f80);
        for (int i = 0; i < 6; ++i) {
            float x = 232 + i*7, y = 42 + randBelow(18);
            poly({{x-5,y-2},{x-1,y-1},{x,y},{x+3,y-3},{x+5,y-3},{x,y+2}},0x292858);
        }
    }

    void water() {
        for (int k=124*scale; k<height; ++k) {
            float depth = (k - 124*scale) / float(height - 124*scale);
            span(k,0,576,mix(0x2babc5,0x12386c,depth));
            int half = 38 + randBelow(21) - int(depth*28);
            span(k, 201-half, 201+half, mix(0xffcd81,0xd86283,depth));
            if (randBelow(3)) {
                const int end = 215 + randBelow(11);
                span(k, 184-randBelow(13), end, 0xffebb3);
            }
        }
        for (int i=0; i<680; ++i) {
            int x=randBelow(576), y=124+randBelow(68), len=randBelow(18)+2;
            Color c = std::abs(x-201)<42 ? 0xff9979 : (i%3==1 ? 0x337aab : 0x69d9d7);
            if (i%5==0) c=0x204678;
            box(x,y,len,.5f+.25f*randBelow(4),c);
        }
    }

    void beacon() {
        constexpr Color ink=0x161d44, red=0xf14949, white=0xffe5ad;
        // Beam, lantern room, balcony, and a tapered tower with a shadow side.
        poly({{407,36},{242,14},{242,54}}, 0xf9a990);
        poly({{407,36},{301,29},{301,43}}, 0xffde9a);
        poly({{392,43},{422,43},{433,114},{383,114}}, ink);
        poly({{395,44},{419,44},{429,113},{387,113}}, white);
        poly({{409,44},{419,44},{429,113},{413,113}}, 0x98b1c8);
        for (int i=0; i<2; ++i) {
            float top=55+i*29, k=i*3.6f;
            poly({{394-k,top},{421+k,top},{423+k,top+14},{392-k,top+14}}, red);
            poly({{410+i*2.f,top},{421+k,top},{423+k,top+14},{411+i*2.f,top+14}}, 0x982c56);
            box(401,top+2,4,8,ink);
        }
        box(385,42,44,5,ink);
        for (int i=0;i<8;++i) box(386+6*i,37,1,6,ink);
        box(385,36,44,1.5f,ink);
        box(393,26,28,16,ink);
        box(396,28,22,12,0xff9f3f);
        disc(407,34,7.5,0xffda69);
        disc(407,34,4.5,0xfffee8);
        box(399,27,1,14,ink);
        box(414,27,1,14,ink);
        poly({{387,27},{407,13},{427,27}},ink);
        poly({{391,25},{407,14},{417,25}},red);
        box(406,8,2,8,ink);
        disc(407,9,2.5,white);
        box(428,91,59,23,0xe0c9aa);
        box(458,91,29,23,0x5f70a2);
        poly({{421,94},{437,79},{472,79},{492,94}},ink);
        poly({{426,92},{438,81},{471,81},{482,92}},red);
        for (int i=0;i<4;++i) box(434+13*i,98,6,9,0xffbc4e);
        for (int i=0;i<22;++i) {
            const int height = 24 + randBelow(53);
            fir(486+randBelow(100),111,height,0x202856);
        }
        poly({{304,139},{332,118},{356,117},{380,104},{443,108},{472,105},{526,91},
              {576,105},{576,171},{516,157},{478,155},{444,143}},ink);
        poly({{318,130},{347,119},{367,118},{388,106},{405,108},{390,113},{386,129},
              {366,119},{353,132}},0x49487c);
        poly({{423,113},{478,108},{515,96},{487,120},{478,147},{469,132},{452,123}},0x3c4478);
        poly({{325,124},{340,116},{356,116},{380,103},{423,106},{462,105},{474,101},
              {526,90},{513,99},{479,107},{421,110},{382,109},{356,120}},0xfb9955);
        box(305,139,130,1.5f,0x8de8d7);
        box(385,143,70,2,0x20537a);
    }

    void foreground() {
        constexpr Color ink=0x111937;
        // A small sloop cuts across the reflection.
        box(171,94,2,65,ink);
        poly({{173,95},{205,99},{173,103}},0xf23447);
        poly({{169,101},{169,150},{131,149}},0xffe5a6);
        poly({{169,101},{141,143},{156,133}},0xffb369);
        poly({{175,106},{175,150},{202,148}},0xef4553);
        poly({{175,106},{198,140},{194,141}},0xffbb68);
        poly({{126,151},{208,151},{196,162},{141,162}},ink);
        poly({{135,154},{201,154},{197,157},{138,157}},0xf68a52);
        box(141,162,58,1.5f,0xffecb8);
        box(107,164,42,1,0x86ece1);
        box(192,165,26,1.5f,0xfff1b6);
        for (int i=0; i<14; ++i) {
            const int height = 27 + randBelow(62);
            fir(randBelow(91),125,height,0x242b58);
        }
        poly({{0,90},{39,100},{59,115},{81,116},{123,136},{0,152}},0x19204b);
        poly({{0,119},{36,108},{79,124},{122,135},{64,132},{36,151},{0,157}},0x293468);
        fir(16,158,147,ink);
        fir(62,155,76,ink);
        fir(44,166,98,ink);
        fir(553,187,124,ink);
        fir(521,180,63,ink);
        poly({{0,134},{40,149},{75,150},{91,172},{138,183},{149,192},{0,192}},ink);
        poly({{308,192},{353,181},{401,183},{434,165},{478,167},{529,148},{576,152},{576,192}},ink);
        for (int i=0; i<92; ++i) {
            float x=randBelow(107), y=160+x*.29f+randBelow(13);
            if (i%2) { x=576-x; y=168+randBelow(26); }
            box(x,y-9,1,11,0x358789);
            disc(x,y-9,randBelow(3)+.5f,i%3==0 ? 0xffb754 : 0xef565c);
        }
    }
};

inline std::vector<Color> paint() {
    Landscape scene;
    scene.sky();
    scene.water();
    scene.beacon();
    scene.foreground();
    for (auto& rgb : scene.pixels)
        rgb = 0xff000000u | ((rgb & 255u) << 16) | (rgb & 0xff00u) | (rgb >> 16);
    return std::move(scene.pixels);
}
}

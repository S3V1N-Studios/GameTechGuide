// A D3D11 scene and NVIDIA HBAO+ on one shared hardware depth buffer.
// See https://github.com/NVIDIAGameWorks/HBAOPlus for the SDK and integration guide.
#define NOMINMAX
#define WIN32_LEAN_AND_MEAN
#include <d3d11.h>
#include <d3dcompiler.h>
#include <dxgi1_2.h>
#include <windows.h>
#include <wrl/client.h>
#define GFSDK_SSAO_DYNAMIC_LOAD_LIBRARY 1
#include <GFSDK_SSAO.h>

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <fstream>
#include <stdexcept>
#include <string>
#include <vector>

using Microsoft::WRL::ComPtr;

namespace {
constexpr UINT width = 576, height = 324;
constexpr float tau = 6.28318530718f;
constexpr float znear = .35f, zfar = 40.f, lens = 4.55f;
constexpr float projection[16] = {
    lens * height / width,         0, 0, 0, 0, lens, 0, 0, 0, 0, zfar / (zfar - znear), 1, 0, 0,
    -znear *zfar / (zfar - znear), 0};

void require(bool condition, const std::string &reason) {
    if (!condition)
        throw std::runtime_error(reason);
}

void check(HRESULT hr, const char *operation) {
    if (FAILED(hr)) {
        char error[256];
        std::snprintf(error, sizeof(error), "%s failed, HRESULT 0x%08lx", operation, (unsigned long)hr);
        throw std::runtime_error(error);
    }
}

void checkedAO(GFSDK_SSAO_Status status, const char *operation) {
    require(status == GFSDK_SSAO_OK, std::string(operation) + " returned " + std::to_string(int(status)));
}

struct V3 {
    float x, y, z;
    V3 operator+(V3 p) const { return {x + p.x, y + p.y, z + p.z}; }
    V3 operator-(V3 p) const { return {x - p.x, y - p.y, z - p.z}; }
    V3 operator*(float s) const { return {x * s, y * s, z * s}; }
    V3 unit() const { return *this * (1.f / std::sqrt(x * x + y * y + z * z)); }
};

V3 polar(float radius, float y, float angle) {
    return {radius * std::cos(angle), y, radius * std::sin(angle)};
}

struct Paint {
    float r, g, b, glow;
    Paint(unsigned rgb, float emission = 0)
        : r(float((rgb >> 16) & 255) / 255), g(float((rgb >> 8) & 255) / 255), b(float(rgb & 255) / 255),
          glow(emission) {}
};

struct Vertex {
    V3 p, n;
    Paint material;
};

struct Geometry {
    std::vector<Vertex> vertices;

    void quad(V3 a, V3 b, V3 c, V3 d, V3 n, Paint m) {
        vertices.insert(vertices.end(),
                        {{a, n, m}, {b, n, m}, {c, n, m}, {a, n, m}, {c, n, m}, {d, n, m}});
    }

    // Sweep the cross section of a machined ring around the Y axis. The end
    // plates, side walls, socket lips and bevels all write real D3D depth.
    void ring(float inner, float outer, float low, float high, float bevel, Paint m, float a0 = 0,
              float arc = tau, V3 center = {}, int steps = 0) {
        if (!steps)
            steps = std::max(3, int(std::ceil(192.f * arc / tau)));
        struct Section {
            float r, y;
        };
        std::array<Section, 6> profile = {{{inner, low},
                                           {inner, high - bevel},
                                           {inner + bevel, high},
                                           {outer - bevel, high},
                                           {outer, high - bevel},
                                           {outer, low}}};
        if (!inner)
            profile[2].r = 0;
        auto at = [&](Section p, float a) { return center + polar(p.r, p.y, a); };
        for (int i = 0; i < steps; ++i) {
            float a = a0 + arc * i / steps, b = a0 + arc * (i + 1) / steps;
            for (int k = inner ? 0 : 2; k < 5; ++k) {
                Section u = profile[k], v = profile[k + 1];
                auto normal = [&](float angle) {
                    return polar(u.y - v.y, v.r - u.r, steps <= 12 ? (a + b) * .5f : angle).unit();
                };
                V3 na = normal(a), nb = normal(b);
                Vertex p{at(u, a), na, m}, q{at(v, a), na, m}, r{at(v, b), nb, m}, s{at(u, b), nb, m};
                vertices.insert(vertices.end(), {p, q, r});
                if (u.r > 0)
                    vertices.insert(vertices.end(), {p, r, s});
            }
        }
        if (arc < tau) {
            for (int end : {0, 1}) {
                float a = a0 + arc * end;
                V3 normal = polar(end ? 1.f : -1.f, 0, a + tau * .25f);
                for (int i = 1; i < 5; ++i) {
                    for (int k : {0, i, i + 1})
                        vertices.push_back({at(profile[k], a), normal, m});
                }
            }
        }
    }

    void jewel() {
        // A cut crystal with a pointed crown, a wide shoulder and a brass socket.
        const unsigned sides[] = {0x079697, 0x41ffde, 0x1abec7, 0x29d7c3, 0x14929b, 0x18c1c2};
        const unsigned crown[] = {0x49eee3, 0xa4fff1, 0x4fecd9, 0x86ffdf, 0xe2fff9, 0x44cfc2};
        for (int i = 0; i < 6; ++i) {
            float a = tau * (i + .2f) / 6, b = a + tau / 6;
            auto facet = [&](V3 p, V3 q, V3 r, Paint paint) {
                V3 u = q - p, v = r - p;
                V3 n = V3{u.y * v.z - u.z * v.y, u.z * v.x - u.x * v.z, u.x * v.y - u.y * v.x}.unit();
                if (n.x * (p.x + q.x + r.x) + n.z * (p.z + q.z + r.z) < 0)
                    n = n * (-1);
                vertices.insert(vertices.end(), {{p, n, paint}, {q, n, paint}, {r, n, paint}});
            };
            V3 p = polar(.51f, 1.07f, a), q = polar(.51f, 1.07f, b);
            V3 r = polar(.47f, 1.60f, a), s = polar(.47f, 1.60f, b);
            facet(p, q, {0, .49f, 0}, Paint(0x0b777f, .35f));
            facet(p, r, s, Paint(sides[i], .48f));
            facet(p, q, s, Paint(sides[i], .48f));
            facet(r, s, {0, 2.235f, 0}, Paint(crown[i], .65f));
        }
    }

    void build() {
        const Paint ceramic(0xc4d1d6), ivory(0xebe6d9), slate(0x415a70), dark(0x25394c);
        const Paint brass(0xf5ad43), copper(0xbb6d2a), mint(0x24edda, .85f);
        // Recessed deck plates extend outside the camera. A separate floor
        // beneath them closes their seams without painted contact shadows.
        quad({-24, -.20f, -24}, {24, -.20f, -24}, {24, -.20f, 24}, {-24, -.20f, 24}, {0, 1, 0}, 0x142538);
        for (int j = -4; j <= 4; ++j)
            for (int i = -4; i <= 4; ++i) {
                float x = i * 2.50f, z = j * 2.24f;
                float dx = 1.235f, dz = 1.105f;
                quad({x - dx, -.15f, z - dz}, {x + dx, -.15f, z - dz}, {x + dx, -.15f, z + dz},
                     {x - dx, -.15f, z + dz}, {0, 1, 0}, ((i + j) & 1) ? 0x34536b : 0x304d63);
                if (std::abs(i) <= 2 && std::abs(j) <= 2) {
                    for (int s : {-1, 1}) {
                        V3 p{x + s * 1.07f, 0, z + .94f};
                        ring(0, .073f, -.151f, -.118f, .012f, dark, 0, tau, p, 8);
                        ring(0, .043f, -.118f, -.105f, .006f, slate, 0, tau, p, 6);
                    }
                }
            }
        ring(0, 3.65f, -.15f, .055f, .065f, ceramic);
        ring(3.59f, 3.675f, -.14f, -.028f, .022f, slate);
        for (int i = 0; i < 24; ++i) {
            float a = tau * i / 24;
            bool lock = i % 6 == 0;
            ring(3.055f, 3.535f, .055f, lock ? .42f : .34f, .065f, lock ? brass : ivory, a - .119f,
                 .238f);
            V3 p = polar(3.30f, 0, a);
            float h = lock ? .42f : .34f;
            ring(0, .09f, h, h + .045f, .017f, slate, 0, tau, p, 6);
            ring(0, .044f, h + .045f, h + .056f, .007f, lock ? mint : dark, 0, tau, p, 6);
        }
        ring(2.32f, 2.72f, .055f, .30f, .061f, ivory);
        ring(2.475f, 2.56f, .30f, .325f, .012f, brass);
        for (int i = 0; i < 8; ++i) {
            float a = tau * (i + .5f) / 8;
            ring(1.51f, 1.90f, .055f, .43f, .062f, ivory, a - .363f, .726f);
            ring(1.545f, 1.865f, .055f, .33f, .046f, copper, a + .368f, .049f);
        }
        ring(0, 1.025f, .055f, .31f, .077f, ivory);
        ring(0, .89f, .31f, .44f, .036f, brass);
        ring(0, .81f, .44f, .59f, .038f, dark);
        ring(.61f, .72f, .59f, .622f, .013f, mint);
        ring(0, .52f, .59f, .73f, .036f, slate);
        ring(.28f, .43f, .73f, .835f, .022f, brass);
        jewel();
    }
};

const char *sceneShader = R"HLSL(
cbuffer Camera : register(b0) {
    float4 projection;
    float4 eye; // sine, cosine, target height, distance
};
struct Vertex { float3 p: POSITION; float3 n: NORMAL; float4 color: COLOR; };
struct Surface {
    float4 clip: SV_POSITION;
    float3 normal: NORMAL;
    float4 color: COLOR;
    float3 world: TEXCOORD0;
};
Surface vs(Vertex v) {
    Surface o;
    float h = v.p.y-eye.z;
    float y = h*eye.y + v.p.z*eye.x;
    float z = eye.w - h*eye.x + v.p.z*eye.y;
    o.clip = float4(v.p.x*projection.x, y*projection.y, z*projection.z+projection.w, z);
    o.normal=v.n;
    o.world=v.p;
    o.color=v.color;
    return o;
}
struct Light {
    float4 ambient: SV_Target0;
    float4 direct: SV_Target1;
};
Light ps(Surface p) {
    Light o;
    float3 n = normalize(p.normal);
    float3 camera = float3(0,eye.z+eye.w*eye.x,-eye.w*eye.y);
    float3 view = normalize(camera-p.world);
    float3 key = normalize(float3(-.69,.84,-.42));
    float ndl = saturate(dot(n,key));
    float h = saturate(dot(n,normalize(view+key)));
    float spec = h*h;
    spec *= spec;
    spec *= spec;
    spec *= spec;
    spec *= spec;
    float3 base = p.color.rgb*p.color.rgb;
    float glow=p.color.a;
    float3 toJewel = float3(0,1.15,0)-p.world;
    float light = saturate(dot(n,normalize(toJewel))) / (1.+3.*dot(toJewel,toJewel));
    float3 sky = float3(.52,.585,.68) * (.69+.31*n.y);
    o.ambient=float4((1.-glow)*sky*base,1.);
    float3 direct = base*(float3(.49,.42,.33)*ndl+float3(.02,.41,.38)*light);
    direct += .38*spec*float3(1.,.91,.72);
    float facet=saturate((p.world.y-.84)*5.);
    float sheen=saturate(1.-abs(p.world.y+.42*p.world.x-1.26)*5.);
    float3 gem=base*(.64+.52*saturate(p.world.y-1.)) +
               float3(.16,.38,.33)*sheen*sheen;
    o.direct=float4(direct*(1.-glow)+glow*lerp(base*1.23,gem,facet),1.);
    return o;
}
)HLSL";

const char *finishShader = R"HLSL(
Texture2D<float4> ambient : register(t0);
Texture2D<float4> direct : register(t1);
Texture2D<float4> occlusion : register(t2);
float4 vs(uint id: SV_VertexID): SV_POSITION {
    return float4(id == 1 ? 3. : -1., id == 2 ? -3. : 1., 0., 1.);
}
float3 lit(int2 p) {
    return direct.Load(int3(p,0)).rgb + ambient.Load(int3(p,0)).rgb * occlusion.Load(int3(p,0)).r;
}
float4 ps(float4 p: SV_POSITION): SV_Target {
    int2 xy = int2(p.xy)*2;
    float3 rgb = .25*(lit(xy)+lit(xy+int2(1,0))+lit(xy+int2(0,1))+lit(xy+int2(1,1)));
    return float4(sqrt(saturate(rgb)),1.);
}
)HLSL";

ComPtr<ID3DBlob> compile(const char *text, const char *entry, const char *profile) {
    ComPtr<ID3DBlob> bytecode, diagnostic;
    HRESULT hr = D3DCompile(text, std::strlen(text), "Beacon Ring", nullptr, nullptr, entry, profile,
                            D3DCOMPILE_ENABLE_STRICTNESS, 0, &bytecode, &diagnostic);
    if (FAILED(hr) && diagnostic) {
        std::fprintf(stderr, "%s\n", static_cast<const char *>(diagnostic->GetBufferPointer()));
    }
    check(hr, "D3DCompile");
    return bytecode;
}

struct Hbao {
    HMODULE dll{};
    GFSDK_SSAO_Context_D3D11 *context{};
    ~Hbao() {
        if (context)
            context->Release();
        if (dll)
            FreeLibrary(dll);
    }
    template <typename T> T load(const char *name) {
        auto fn = GetProcAddress(dll, name);
        require(fn, std::string("Missing HBAO+ export ") + name);
        T result;
        static_assert(sizeof(result) == sizeof(fn));
        std::memcpy(&result, &fn, sizeof(result));
        return result;
    }
    void create(ID3D11Device *device) {
        // Use the original library beside this executable, never a system-wide
        // surrogate. The native launcher stages the SDK separately from source.
        std::wstring path(32768, L'\0');
        DWORD n = GetModuleFileNameW(nullptr, path.data(), DWORD(path.size()));
        require(n && n < path.size(), "Cannot locate executable");
        path.resize(n);
        path.resize(path.find_last_of(L"\\/") + 1);
        path += L"GFSDK_SSAO_D3D11.win64.dll";
        dll = LoadLibraryW(path.c_str());
        require(dll, "Could not load the NVIDIA D3D11 HBAO+ library");
        auto version = load<PFN_GFSDK_SSAO_GetVersion>("GFSDK_SSAO_GetVersion");
        auto init = load<PFN_GFSDK_SSAO_CreateContext_D3D11>("GFSDK_SSAO_CreateContext_D3D11");
        GFSDK_SSAO_Version v;
        checkedAO(version(&v), "GFSDK_SSAO_GetVersion");
        std::printf("NVIDIA HBAO+ %u.%u.%u.%u\n", v.Major, v.Minor, v.Branch, v.Revision);
        checkedAO(init(device, &context, nullptr, GFSDK_SSAO_Version()),
                  "GFSDK_SSAO_CreateContext_D3D11");
        require(context, "Missing NVIDIA HBAO+ context");
    }
    void render(ID3D11DeviceContext *commands, ID3D11ShaderResourceView *z,
                ID3D11RenderTargetView *occlusion) {
        GFSDK_SSAO_InputData_D3D11 input;
        input.DepthData.pFullResDepthTextureSRV = z;
        input.DepthData.DepthTextureType = GFSDK_SSAO_HARDWARE_DEPTHS;
        input.DepthData.ProjectionMatrix.Data = GFSDK_SSAO_Float4x4(projection);
        input.DepthData.ProjectionMatrix.Layout = GFSDK_SSAO_ROW_MAJOR_ORDER;
        input.DepthData.MetersToViewSpaceUnits = 1;
        GFSDK_SSAO_ProjectionMatrixDepthRange range;
        checkedAO(context->GetProjectionMatrixDepthRange(input, range), "GetProjectionMatrixDepthRange");
        require(std::abs(range.ZNear - znear) < .001f && std::abs(range.ZFar - zfar) < .01f,
                "The HBAO+ projection differs from the rasterized depth range");

        GFSDK_SSAO_Parameters params;
        params.Radius = .86f;
        params.Bias = .075f;
        params.PowerExponent = 2.65f;
        params.StepCount = GFSDK_SSAO_STEP_COUNT_8;
        params.DepthStorage = GFSDK_SSAO_FP32_VIEW_DEPTHS;
        params.DepthClampMode = GFSDK_SSAO_CLAMP_TO_BORDER;
        params.Blur.Enable = true;
        params.Blur.Radius = GFSDK_SSAO_BLUR_RADIUS_4;
        params.Blur.Sharpness = 16.f;
        GFSDK_SSAO_Output_D3D11 out;
        out.pRenderTargetView = occlusion;
        out.Blend.Mode = GFSDK_SSAO_OVERWRITE_RGB;
        checkedAO(context->RenderAO(commands, input, params, out), "RenderAO");
        auto allocation = context->GetAllocatedVideoMemoryBytes();
        require(allocation > 0, "No SDK render targets allocated");
        std::printf("RenderAO succeeded, %u bytes of SDK targets, D32 range %.3f to %.3f\n", allocation,
                    range.ZNear, range.ZFar);
    }
};

struct Target {
    ComPtr<ID3D11Texture2D> texture;
    ComPtr<ID3D11ShaderResourceView> srv;
    ComPtr<ID3D11RenderTargetView> rtv;
    ComPtr<ID3D11DepthStencilView> dsv;
    void create(ID3D11Device *device, DXGI_FORMAT format, UINT scale = 2) {
        D3D11_TEXTURE2D_DESC info{};
        info.Width = width * scale;
        info.Height = height * scale;
        info.MipLevels = info.ArraySize = 1;
        info.SampleDesc.Count = 1;
        info.Format = format;
        const bool depth = format == DXGI_FORMAT_R32_TYPELESS;
        info.BindFlags =
            D3D11_BIND_SHADER_RESOURCE | (depth ? D3D11_BIND_DEPTH_STENCIL : D3D11_BIND_RENDER_TARGET);
        check(device->CreateTexture2D(&info, nullptr, &texture), "CreateTexture2D");
        if (depth) {
            D3D11_SHADER_RESOURCE_VIEW_DESC view{};
            view.Format = DXGI_FORMAT_R32_FLOAT;
            view.ViewDimension = D3D11_SRV_DIMENSION_TEXTURE2D;
            view.Texture2D.MipLevels = 1;
            check(device->CreateShaderResourceView(texture.Get(), &view, &srv), "Create depth SRV");
            D3D11_DEPTH_STENCIL_VIEW_DESC write{};
            write.ViewDimension = D3D11_DSV_DIMENSION_TEXTURE2D;
            write.Format = DXGI_FORMAT_D32_FLOAT;
            check(device->CreateDepthStencilView(texture.Get(), &write, &dsv), "Create depth view");
        } else {
            check(device->CreateRenderTargetView(texture.Get(), nullptr, &rtv), "Create render target");
            check(device->CreateShaderResourceView(texture.Get(), nullptr, &srv), "Create color SRV");
        }
    }
};

struct Renderer {
    ComPtr<ID3D11Device> device;
    ComPtr<ID3D11DeviceContext> commands;
    ComPtr<ID3D11RasterizerState> rasterizer;
    Target ambient, direct, depth, occlusion, frame;
    ComPtr<ID3D11VertexShader> finishVS;
    ComPtr<ID3D11PixelShader> finishPS;

    void open() {
        ComPtr<IDXGIFactory1> factory;
        check(CreateDXGIFactory1(IID_PPV_ARGS(&factory)), "CreateDXGIFactory1");
        for (UINT i = 0;; ++i) {
            ComPtr<IDXGIAdapter1> adapter;
            HRESULT hr = factory->EnumAdapters1(i, &adapter);
            if (hr == DXGI_ERROR_NOT_FOUND)
                break;
            check(hr, "EnumAdapters1");
            DXGI_ADAPTER_DESC1 gpu{};
            check(adapter->GetDesc1(&gpu), "GetDesc1");
            if (gpu.Flags & (DXGI_ADAPTER_FLAG_SOFTWARE | DXGI_ADAPTER_FLAG_REMOTE))
                continue;
            const D3D_FEATURE_LEVEL requested = D3D_FEATURE_LEVEL_11_0;
            D3D_FEATURE_LEVEL level{};
            if (FAILED(D3D11CreateDevice(adapter.Get(), D3D_DRIVER_TYPE_UNKNOWN, nullptr, 0, &requested, 1,
                                         D3D11_SDK_VERSION, &device, &level, &commands)))
                continue;
            std::printf("GPU %ls, PCI vendor %04x, feature level %04x\n", gpu.Description, gpu.VendorId,
                        unsigned(level));
            break;
        }
        require(device.Get(), "No physical D3D11 adapter with feature level 11_0");
        D3D11_RASTERIZER_DESC raster{};
        raster.FillMode = D3D11_FILL_SOLID;
        raster.CullMode = D3D11_CULL_NONE;
        raster.DepthClipEnable = TRUE;
        check(device->CreateRasterizerState(&raster, &rasterizer), "CreateRasterizerState");
        ambient.create(device.Get(), DXGI_FORMAT_R16G16B16A16_FLOAT);
        direct.create(device.Get(), DXGI_FORMAT_R16G16B16A16_FLOAT);
        depth.create(device.Get(), DXGI_FORMAT_R32_TYPELESS);
        occlusion.create(device.Get(), DXGI_FORMAT_R8G8B8A8_UNORM);
        frame.create(device.Get(), DXGI_FORMAT_R8G8B8A8_UNORM, 1);
        shaders(finishShader, finishVS, finishPS);
    }

    ComPtr<ID3DBlob> shaders(const char *source, ComPtr<ID3D11VertexShader> &vs,
                             ComPtr<ID3D11PixelShader> &ps) {
        auto v = compile(source, "vs", "vs_5_0");
        auto p = compile(source, "ps", "ps_5_0");
        check(device->CreateVertexShader(v->GetBufferPointer(), v->GetBufferSize(), nullptr, &vs),
              "CreateVertexShader");
        check(device->CreatePixelShader(p->GetBufferPointer(), p->GetBufferSize(), nullptr, &ps),
              "CreatePixelShader");
        return v;
    }

    ComPtr<ID3D11Buffer> buffer(const void *data, UINT bytes, UINT bind) {
        D3D11_BUFFER_DESC info{};
        info.Usage = D3D11_USAGE_IMMUTABLE;
        info.BindFlags = bind;
        info.ByteWidth = bytes;
        D3D11_SUBRESOURCE_DATA init{data, 0, 0};
        ComPtr<ID3D11Buffer> result;
        check(device->CreateBuffer(&info, &init, &result), "CreateBuffer");
        return result;
    }

    void start(ID3D11VertexShader *vs, ID3D11PixelShader *ps, float scale) {
        commands->ClearState();
        commands->VSSetShader(vs, nullptr, 0);
        commands->PSSetShader(ps, nullptr, 0);
        D3D11_VIEWPORT vp{0, 0, width * scale, height * scale, 0, 1};
        commands->RSSetViewports(1, &vp);
        commands->RSSetState(rasterizer.Get());
        commands->IASetPrimitiveTopology(D3D11_PRIMITIVE_TOPOLOGY_TRIANGLELIST);
    }

    void geometry() {
        Geometry model;
        model.build();
        ComPtr<ID3D11VertexShader> vs;
        ComPtr<ID3D11PixelShader> ps;
        auto blob = shaders(sceneShader, vs, ps);
        D3D11_INPUT_ELEMENT_DESC attributes[] = {{"POSITION", 0, DXGI_FORMAT_R32G32B32_FLOAT, 0,
                                                  offsetof(Vertex, p), D3D11_INPUT_PER_VERTEX_DATA, 0},
                                                 {"NORMAL", 0, DXGI_FORMAT_R32G32B32_FLOAT, 0,
                                                  offsetof(Vertex, n), D3D11_INPUT_PER_VERTEX_DATA, 0},
                                                 {"COLOR", 0, DXGI_FORMAT_R32G32B32A32_FLOAT, 0,
                                                  offsetof(Vertex, material), D3D11_INPUT_PER_VERTEX_DATA,
                                                  0}};
        ComPtr<ID3D11InputLayout> layout;
        check(device->CreateInputLayout(attributes, 3, blob->GetBufferPointer(), blob->GetBufferSize(),
                                        &layout),
              "CreateInputLayout");
        const float camera[] = {projection[0],  projection[5], projection[10],
                                projection[14], .55f,          std::sqrt(1 - .55f * .55f),
                                -.27f,          12.5f};
        auto uniform = buffer(camera, sizeof(camera), D3D11_BIND_CONSTANT_BUFFER);
        auto vertices = buffer(model.vertices.data(), UINT(model.vertices.size() * sizeof(Vertex)),
                               D3D11_BIND_VERTEX_BUFFER);
        start(vs.Get(), ps.Get(), 2.f);
        commands->IASetInputLayout(layout.Get());
        UINT stride = sizeof(Vertex), offset = 0;
        commands->IASetVertexBuffers(0, 1, vertices.GetAddressOf(), &stride, &offset);
        commands->VSSetConstantBuffers(0, 1, uniform.GetAddressOf());
        commands->PSSetConstantBuffers(0, 1, uniform.GetAddressOf());
        auto views = std::array<ID3D11RenderTargetView *, 2>{ambient.rtv.Get(), direct.rtv.Get()};
        commands->OMSetRenderTargets(2, views.data(), depth.dsv.Get());
        const float black[4] = {0, 0, 0, 1};
        for (auto view : views)
            commands->ClearRenderTargetView(view, black);
        commands->ClearDepthStencilView(depth.dsv.Get(), D3D11_CLEAR_DEPTH, 1, 0);
        commands->Draw(UINT(model.vertices.size()), 0);
        commands->ClearState();
        std::printf("Rasterized %zu triangles at %ux%u\n", model.vertices.size() / 3, width * 2,
                    height * 2);
    }

    // No CPU shading or placement of contact shadows. The readbacks are
    // exclusively for validation and for transferring the finished image.
    std::vector<BYTE> read(Target &target) {
        D3D11_TEXTURE2D_DESC info;
        target.texture->GetDesc(&info);
        info.Usage = D3D11_USAGE_STAGING;
        info.BindFlags = 0;
        info.CPUAccessFlags = D3D11_CPU_ACCESS_READ;
        ComPtr<ID3D11Texture2D> staging;
        check(device->CreateTexture2D(&info, nullptr, &staging), "Create staging texture");
        commands->CopyResource(staging.Get(), target.texture.Get());
        std::vector<BYTE> data(info.Width * info.Height * 4);
        D3D11_MAPPED_SUBRESOURCE mapped{};
        check(commands->Map(staging.Get(), 0, D3D11_MAP_READ, 0, &mapped), "Map");
        for (UINT y = 0; y < info.Height; ++y)
            std::memcpy(&data[4 * info.Width * y],
                        static_cast<BYTE *>(mapped.pData) + mapped.RowPitch * y, 4 * info.Width);
        commands->Unmap(staging.Get(), 0);
        check(device->GetDeviceRemovedReason(), "GPU readback");
        return data;
    }

    std::vector<BYTE> compose() {
        start(finishVS.Get(), finishPS.Get(), 1.f);
        ID3D11ShaderResourceView *textures[] = {ambient.srv.Get(), direct.srv.Get(), occlusion.srv.Get()};
        commands->PSSetShaderResources(0, 3, textures);
        commands->OMSetRenderTargets(1, frame.rtv.GetAddressOf(), nullptr);
        commands->Draw(3, 0);
        commands->ClearState();
        return read(frame);
    }
};

void save(const char *path, const std::vector<BYTE> &data) {
    std::ofstream out(path, std::ios::binary);
    out.write(reinterpret_cast<const char *>(data.data()), data.size());
    out.close();
    require(out.good(), std::string("Cannot write ") + path);
}

void validate(const std::vector<BYTE> &mask, const std::vector<BYTE> &a, const std::vector<BYTE> &b) {
    int darkest = 255, lightest = 0, changed = 0, peak = 0;
    for (size_t i = 0; i < mask.size(); i += 4) {
        if (mask[i] != mask[i + 1] || mask[i] != mask[i + 2])
            throw std::runtime_error("Non-grayscale AO texture");
        darkest = std::min(darkest, int(mask[i]));
        lightest = std::max(lightest, int(mask[i]));
    }
    for (size_t i = 0; i < a.size(); i += 4) {
        int delta = 0;
        if (a[i + 3] != 255 || b[i + 3] != 255)
            throw std::runtime_error("Incomplete color coverage");
        for (int c = 0; c < 3; ++c) {
            if (a[i + c] < b[i + c])
                throw std::runtime_error("AO increased the incoming ambient light");
            delta = std::max(delta, int(a[i + c]) - int(b[i + c]));
        }
        changed += delta >= 8;
        peak = std::max(peak, delta);
    }
    std::printf("AO range %d to %d of 255, %d pixels darkened by at least 8, peak change %d\n", darkest,
                lightest, changed, peak);
    require(lightest > 240 && darkest < 185 && changed > 5000 && peak > 28,
            "Missing HBAO+ contact shading");
    // Probe the floor of the inner channel against the broad ivory lip next
    // to it, in the final GPU output rather than the intermediate mask.
    auto dimming = [&](int x) {
        int delta = 0;
        for (int y = 143; y <= 147; ++y)
            for (int dx = -2; dx <= 2; ++dx) {
                int i = 4 * (int(width) * y + x + dx) + 1;
                delta += int(a[i]) - int(b[i]);
            }
        return delta / 25.f;
    };
    float channel = dimming(363), lip = dimming(390);
    std::printf("Mean green-channel change on channel floor %.2f, on raised lip %.2f\n", channel, lip);
    require(channel > lip + 5.f, "Channel floor lacks localized contact shading");
}
} // namespace

int main() {
    try {
        Renderer renderer;
        renderer.open();
        Hbao hbao;
        hbao.create(renderer.device.Get());
        renderer.geometry();
        const float unoccluded[4] = {1, 1, 1, 1};
        renderer.commands->ClearRenderTargetView(renderer.occlusion.rtv.Get(), unoccluded);
        auto a = renderer.compose();
        hbao.render(renderer.commands.Get(), renderer.depth.srv.Get(), renderer.occlusion.rtv.Get());
        renderer.commands->ClearState();
        auto ao = renderer.read(renderer.occlusion);
        auto b = renderer.compose();
        validate(ao, a, b);
        save("a.rgba", a);
        save("b.rgba", b);
        return 0;
    } catch (const std::exception &error) {
        std::fprintf(stderr, "HBAO+ failure. %s\n", error.what());
        return 1;
    }
}

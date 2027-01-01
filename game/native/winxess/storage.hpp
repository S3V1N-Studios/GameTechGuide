#pragma once

// D3D12 textures for one frame at a time. The copy footprints are device
// queries. In particular, RG16F motion has padding on a 288-pixel row.
#define NOMINMAX
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <d3d12.h>
#include <dxgi1_6.h>
#include <wrl/client.h>

#include <cstdint>
#include <cstring>
#include <sstream>
#include <stdexcept>

using Microsoft::WRL::ComPtr;

inline void require(bool ok, const std::string& why) {
    if (!ok) throw std::runtime_error(why);
}

inline void checkDX(HRESULT status, const char* function) {
    if (FAILED(status)) {
        std::ostringstream msg;
        msg << function << " failed, HRESULT 0x" << std::hex << uint32_t(status);
        throw std::runtime_error(msg.str());
    }
}
#define DX(call) checkDX((call), #call)

struct Commands {
    ComPtr<ID3D12Device> device;
    ComPtr<ID3D12CommandQueue> queue;
    ComPtr<ID3D12CommandAllocator> allocator;
    ComPtr<ID3D12GraphicsCommandList> list;
    ComPtr<ID3D12Fence> fence;
    HANDLE event = nullptr;
    UINT64 serial = 0;
    ~Commands() {
        if (event) CloseHandle(event);
    }

    void start() {
        ComPtr<IDXGIFactory1> factory;
        DX(CreateDXGIFactory1(IID_PPV_ARGS(&factory)));
        for (UINT i = 0; !device; ++i) {
            ComPtr<IDXGIAdapter1> adapter;
            HRESULT status = factory->EnumAdapters1(i, &adapter);
            if (status == DXGI_ERROR_NOT_FOUND) break;
            DX(status);
            DXGI_ADAPTER_DESC1 info{};
            DX(adapter->GetDesc1(&info));
            if (info.Flags & DXGI_ADAPTER_FLAG_SOFTWARE) continue;
            if (FAILED(D3D12CreateDevice(adapter.Get(), D3D_FEATURE_LEVEL_12_0,
                                          IID_PPV_ARGS(&device)))) continue;
            D3D12_FEATURE_DATA_SHADER_MODEL model{D3D_SHADER_MODEL_6_4};
            if (FAILED(device->CheckFeatureSupport(D3D12_FEATURE_SHADER_MODEL, &model,
                                                   sizeof(model))) ||
                model.HighestShaderModel < D3D_SHADER_MODEL_6_4) {
                device.Reset();
                continue;
            }
            std::printf("D3D12 hardware %ls, vendor %04x, device %04x\n",
                        info.Description, info.VendorId, info.DeviceId);
        }
        require(bool(device), "No D3D12 hardware with Shader Model 6.4");
        D3D12_COMMAND_QUEUE_DESC q{};
        q.Type = D3D12_COMMAND_LIST_TYPE_DIRECT;
        DX(device->CreateCommandQueue(&q, IID_PPV_ARGS(&queue)));
        DX(device->CreateCommandAllocator(q.Type, IID_PPV_ARGS(&allocator)));
        DX(device->CreateCommandList(0, q.Type, allocator.Get(), nullptr, IID_PPV_ARGS(&list)));
        DX(list->Close());
        DX(device->CreateFence(0, D3D12_FENCE_FLAG_NONE, IID_PPV_ARGS(&fence)));
        event = CreateEventW(nullptr, FALSE, FALSE, nullptr);
        require(event, "Failed to create D3D12 completion event");
    }

    void begin() {
        DX(allocator->Reset());
        DX(list->Reset(allocator.Get(), nullptr));
    }

    // The upload buffers, readback, XeSS temporal context and allocator can
    // only be reused once every command for this tick has completed.
    void submitAndWait() {
        DX(list->Close());
        ID3D12CommandList* commands[] = {list.Get()};
        queue->ExecuteCommandLists(1, commands);
        DX(queue->Signal(fence.Get(), ++serial));
        if (fence->GetCompletedValue() < serial) {
            DX(fence->SetEventOnCompletion(serial, event));
            require(WaitForSingleObject(event, INFINITE) == WAIT_OBJECT_0, "D3D12 fence wait failed");
        }
        DX(device->GetDeviceRemovedReason());
        require(fence->GetCompletedValue() == serial, "Incomplete D3D12 submission");
    }
};

struct Texture {
    ComPtr<ID3D12Resource> image, upload, readback;
    D3D12_PLACED_SUBRESOURCE_FOOTPRINT footprint{};
    UINT64 totalBytes{}, rowBytes{};
    UINT rows{};
    D3D12_RESOURCE_STATES state = D3D12_RESOURCE_STATE_COPY_DEST;
    uint8_t* writePtr = nullptr;

    ~Texture() {
        if (writePtr) upload->Unmap(0, nullptr);
    }

    void make(ID3D12Device* device, UINT width, UINT height, DXGI_FORMAT format, bool output = false) {
        D3D12_HEAP_PROPERTIES heap{};
        heap.CreationNodeMask = heap.VisibleNodeMask = 1;
        heap.Type = D3D12_HEAP_TYPE_DEFAULT;
        D3D12_RESOURCE_DESC desc{};
        desc.Dimension = D3D12_RESOURCE_DIMENSION_TEXTURE2D;
        desc.Width = width;
        desc.Height = height;
        desc.DepthOrArraySize = desc.MipLevels = 1;
        desc.Format = format;
        desc.SampleDesc.Count = 1;
        if (output) desc.Flags = D3D12_RESOURCE_FLAG_ALLOW_UNORDERED_ACCESS;
        DX(device->CreateCommittedResource(&heap, D3D12_HEAP_FLAG_NONE, &desc, state, nullptr,
                                           IID_PPV_ARGS(&image)));
        device->GetCopyableFootprints(&desc, 0, 1, 0, &footprint, &rows, &rowBytes, &totalBytes);
        require(totalBytes && totalBytes != UINT64_MAX && height == rows,
                "Invalid D3D12 texture copy layout");

        desc = {};
        desc.Dimension = D3D12_RESOURCE_DIMENSION_BUFFER;
        desc.Width = totalBytes;
        desc.Height = desc.DepthOrArraySize = desc.MipLevels = 1;
        desc.SampleDesc.Count = 1;
        desc.Layout = D3D12_TEXTURE_LAYOUT_ROW_MAJOR;
        heap.Type = D3D12_HEAP_TYPE_UPLOAD;
        DX(device->CreateCommittedResource(&heap, D3D12_HEAP_FLAG_NONE, &desc,
            D3D12_RESOURCE_STATE_GENERIC_READ, nullptr, IID_PPV_ARGS(&upload)));
        const D3D12_RANGE noRead{0, 0};
        DX(upload->Map(0, &noRead, reinterpret_cast<void**>(&writePtr)));
        if (output) {
            // All bits set is NaN in binary16. Catch unwritten RGB values
            // on every readback, even if the preceding tick was successful.
            std::memset(writePtr, 0xff, totalBytes);
            heap.Type = D3D12_HEAP_TYPE_READBACK;
            DX(device->CreateCommittedResource(&heap, D3D12_HEAP_FLAG_NONE, &desc,
                D3D12_RESOURCE_STATE_COPY_DEST, nullptr, IID_PPV_ARGS(&readback)));
        }
    }

    void transition(ID3D12GraphicsCommandList* list, D3D12_RESOURCE_STATES next) {
        if (state == next) return;
        D3D12_RESOURCE_BARRIER b{};
        b.Type = D3D12_RESOURCE_BARRIER_TYPE_TRANSITION;
        b.Transition = {image.Get(), D3D12_RESOURCE_BARRIER_ALL_SUBRESOURCES, state, next};
        list->ResourceBarrier(1, &b);
        state = next;
    }

    void copy(ID3D12GraphicsCommandList* list, bool toCPU) {
        D3D12_TEXTURE_COPY_LOCATION gpu{}, buffer{};
        gpu.pResource = image.Get();
        gpu.Type = D3D12_TEXTURE_COPY_TYPE_SUBRESOURCE_INDEX;
        buffer.pResource = toCPU ? readback.Get() : upload.Get();
        buffer.Type = D3D12_TEXTURE_COPY_TYPE_PLACED_FOOTPRINT;
        buffer.PlacedFootprint = footprint;
        if (toCPU) {
            transition(list, D3D12_RESOURCE_STATE_COPY_SOURCE);
            list->CopyTextureRegion(&buffer, 0, 0, 0, &gpu, nullptr);
        } else {
            transition(list, D3D12_RESOURCE_STATE_COPY_DEST);
            list->CopyTextureRegion(&gpu, 0, 0, 0, &buffer, nullptr);
            transition(list, readback ? D3D12_RESOURCE_STATE_UNORDERED_ACCESS
                                      : D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE);
        }
    }

    void send(ID3D12GraphicsCommandList* list, const uint8_t* source) {
        for (UINT r = 0; r < rows; ++r)
            std::memcpy(writePtr + footprint.Offset + r * footprint.Footprint.RowPitch,
                        source + r * rowBytes, rowBytes);
        copy(list, false);
    }
};

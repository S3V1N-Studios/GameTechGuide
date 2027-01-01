// DirectStorage 1.3, file to D3D12 buffer. Run "329 cpu" and then "329 gpu"
// in a private directory. The two configurations have separate process state.
#define NOMINMAX
#include <windows.h>
#include <dxgi1_6.h>
#include <dstorage.h>
#include <wrl/client.h>
#include <algorithm>
#include <array>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <fstream>
#include <stdexcept>
#include <string>
#include <vector>
#include "coast.h"

// MinGW needs explicit UUID associations for the DirectStorage COM interfaces.
#ifdef __MINGW32__
__CRT_UUID_DECL(IDStorageQueue2, 0xb1c9d643, 0x3a49, 0x44a2, 0xb4, 0x6f, 0x65, 0x36, 0x49, 0x47, 0x0d, 0x18)
__CRT_UUID_DECL(IDStorageFactory, 0x6924ea0c, 0xc3cd, 0x4826, 0xb1, 0x0a, 0xf6, 0x4f, 0x4e, 0xd9, 0x27, 0xc1)
__CRT_UUID_DECL(IDStorageFile, 0x5de95e7b, 0x955a, 0x4868, 0xa7, 0x3c, 0x24, 0x3b, 0x29, 0xf4, 0xb8, 0xda)
__CRT_UUID_DECL(IDStorageStatusArray, 0x82397587, 0x7cd5, 0x453b, 0xa0, 0x2e, 0x31, 0x37, 0x9b, 0xd6, 0x46, 0x56)
__CRT_UUID_DECL(IDStorageCompressionCodec, 0x84ef5121, 0x9b43, 0x4d03, 0xb5, 0xc1, 0xcc, 0x34, 0x60, 0x6b, 0x26, 0x2d)
#endif

namespace {
using namespace std;
using Microsoft::WRL::ComPtr;
using Bytes = vector<uint8_t>;
constexpr UINT tiles = 12, width = 2304, height = 768, row = width / tiles * 4;
constexpr UINT blockSize = height * row, total = tiles * blockSize, runs = 5;
constexpr auto format = DSTORAGE_COMPRESSION_FORMAT_GDEFLATE;
constexpr char archive[] = "coast.gdf";
using Sizes = array<UINT32, tiles>;

void require(bool ok, const string& message) {
    if (!ok) throw runtime_error(message);
}
void check(HRESULT hr, const char* call) {
    if (FAILED(hr)) {
        char code[20];
        snprintf(code, sizeof code, "0x%08lx", (unsigned long)hr);
        throw runtime_error(string(call) + " returned " + code);
    }
}
#define CHECK(call) check((call), #call)

template<typename T> T load(HMODULE library, const char* name) {
    auto p = GetProcAddress(library, name);
    require(p != nullptr, string("Missing DirectStorage API ") + name);
    T fn;
    static_assert(sizeof fn == sizeof p);
    memcpy(&fn, &p, sizeof p);
    return fn;
}

// The game streams twelve independently addressable vertical background tiles.
// Keep the byte-for-byte reference in this order until after the D3D12 readback.
Bytes tileData() {
    auto image = coast::paint();
    require(image.size() * 4 == total, "Unexpected coast resolution");
    Bytes data(total);
    for (UINT i = 0; i < tiles; ++i)
        for (UINT y = 0; y < height; ++y)
            memcpy(data.data() + i * blockSize + y * row, image.data() + y * width + i * row / 4, row);
    return data;
}

void writePack(HMODULE dll, const Bytes& data) {
    auto create = load<decltype(&DStorageCreateCompressionCodec)>(dll, "DStorageCreateCompressionCodec");
    ComPtr<IDStorageCompressionCodec> codec;
    CHECK(create(format, 2, IID_PPV_ARGS(&codec)));
    Bytes block(codec->CompressBufferBound(blockSize));
    ofstream file(archive, ios::binary);
    // The index sits before the compressed streams, outside the requests.
    Sizes sizes{};
    file.seekp(sizeof sizes);
    for (UINT i = 0; i < tiles; ++i) {
        size_t size{};
        CHECK(codec->CompressBuffer(data.data() + i * blockSize, blockSize, DSTORAGE_COMPRESSION_DEFAULT,
                                    block.data(), block.size(), &size));
        require(size && size < blockSize, "Unusable GDeflate tile");
        sizes[i] = static_cast<UINT32>(size);
        file.write(reinterpret_cast<char*>(block.data()), size);
    }
    file.seekp(0);
    file.write(reinterpret_cast<char*>(sizes.data()), sizeof sizes);
    file.close();
    require(bool(file), "Could not create the game pack");
}

Sizes indexPack() {
    ifstream file(archive, ios::binary);
    Sizes sizes{};
    require(bool(file.read(reinterpret_cast<char*>(sizes.data()), sizeof sizes)), "Missing GDeflate index");
    UINT length = sizeof sizes;
    for (auto size : sizes) {
        require(size > 0 && size < blockSize, "Bad GDeflate index");
        length += size;
    }
    file.seekg(0, ios::end);
    require(file.tellg() == length, "Incomplete GDeflate pack");
    return sizes;
}

struct Event {
    HANDLE handle = CreateEventW(nullptr, FALSE, FALSE, nullptr);
    ~Event() { if (handle) CloseHandle(handle); }
    void wait(ID3D12Fence* fence, UINT64 value) {
        CHECK(fence->SetEventOnCompletion(value, handle));
        require(WaitForSingleObject(handle, 15000) == WAIT_OBJECT_0 && fence->GetCompletedValue() == value,
                "D3D12 fence failed or timed out");
    }
};

struct Loader {
    ComPtr<ID3D12Device> device;
    ComPtr<ID3D12CommandQueue> copyQueue;
    ComPtr<ID3D12Fence> fence;
    ComPtr<IDStorageFactory> factory;
    ComPtr<IDStorageFile> file;
    ComPtr<IDStorageQueue2> queue;
    ComPtr<IDStorageStatusArray> status;
    Event done;
    UINT support{};
    LARGE_INTEGER frequency{};

    Loader(HMODULE dll, bool gpu) {
        require(done.handle && QueryPerformanceFrequency(&frequency), "Unavailable fence event or timer");
        ComPtr<IDXGIFactory1> dxgi;
        CHECK(CreateDXGIFactory1(IID_PPV_ARGS(&dxgi)));
        for (UINT i = 0; ; ++i) {
            ComPtr<IDXGIAdapter1> adapter;
            auto hr = dxgi->EnumAdapters1(i, &adapter);
            if (hr == DXGI_ERROR_NOT_FOUND) break;
            CHECK(hr);
            DXGI_ADAPTER_DESC1 desc{};
            CHECK(adapter->GetDesc1(&desc));
            if (desc.Flags & (DXGI_ADAPTER_FLAG_SOFTWARE | DXGI_ADAPTER_FLAG_REMOTE)) continue;
            if (SUCCEEDED(D3D12CreateDevice(adapter.Get(), D3D_FEATURE_LEVEL_12_0, IID_PPV_ARGS(&device)))) {
                printf("Hardware D3D12 device %ls\n", desc.Description);
                break;
            }
        }
        require(device != nullptr, "Hardware D3D12 required");
        D3D12_COMMAND_QUEUE_DESC copy{};
        copy.Type = D3D12_COMMAND_LIST_TYPE_COPY;
        CHECK(device->CreateCommandQueue(&copy, IID_PPV_ARGS(&copyQueue)));
        CHECK(device->CreateFence(0, D3D12_FENCE_FLAG_NONE, IID_PPV_ARGS(&fence)));

        auto getFactory = load<decltype(&DStorageGetFactory)>(dll, "DStorageGetFactory");
        CHECK(getFactory(IID_PPV_ARGS(&factory)));
        CHECK(factory->OpenFile(L"coast.gdf", IID_PPV_ARGS(&file)));
        DSTORAGE_QUEUE_DESC desc{};
        desc.SourceType = DSTORAGE_REQUEST_SOURCE_FILE;
        desc.Capacity = DSTORAGE_MIN_QUEUE_CAPACITY;
        desc.Priority = DSTORAGE_PRIORITY_NORMAL;
        desc.Name = "Coastal panorama";
        desc.Device = device.Get();
        CHECK(factory->CreateQueue(&desc, IID_PPV_ARGS(&queue)));
        CHECK(factory->CreateStatusArray(runs + 1, "Panorama requests", IID_PPV_ARGS(&status)));
        support = queue->GetCompressionSupport(format);
        UINT path = support & (DSTORAGE_COMPRESSION_SUPPORT_GPU_OPTIMIZED |
                               DSTORAGE_COMPRESSION_SUPPORT_GPU_FALLBACK |
                               DSTORAGE_COMPRESSION_SUPPORT_CPU_FALLBACK);
        printf("DirectStorage GDeflate mode %s support 0x%x\n", gpu ? "gpu" : "cpu", support);
        require(gpu ? path == DSTORAGE_COMPRESSION_SUPPORT_GPU_OPTIMIZED ||
                      path == DSTORAGE_COMPRESSION_SUPPORT_GPU_FALLBACK :
                      path == DSTORAGE_COMPRESSION_SUPPORT_CPU_FALLBACK,
                "DirectStorage chose a different decompressor");
    }

    ComPtr<ID3D12Resource> buffer(bool readback) {
        D3D12_HEAP_PROPERTIES heap{};
        heap.Type = readback ? D3D12_HEAP_TYPE_READBACK : D3D12_HEAP_TYPE_DEFAULT;
        heap.CreationNodeMask = heap.VisibleNodeMask = 1;
        D3D12_RESOURCE_DESC desc{};
        desc.Dimension = D3D12_RESOURCE_DIMENSION_BUFFER;
        desc.Width = total;
        desc.Height = desc.DepthOrArraySize = desc.MipLevels = desc.SampleDesc.Count = 1;
        desc.Layout = D3D12_TEXTURE_LAYOUT_ROW_MAJOR;
        ComPtr<ID3D12Resource> output;
        CHECK(device->CreateCommittedResource(&heap, D3D12_HEAP_FLAG_NONE, &desc,
              readback ? D3D12_RESOURCE_STATE_COPY_DEST : D3D12_RESOURCE_STATE_COMMON, nullptr, IID_PPV_ARGS(&output)));
        return output;
    }

    // The copy, validation and image assembly happen outside the timed interval.
    void readback(ID3D12Resource* dst, UINT64 signal, Bytes& pixels) {
        auto read = buffer(true);
        ComPtr<ID3D12CommandAllocator> allocator;
        ComPtr<ID3D12GraphicsCommandList> list;
        CHECK(device->CreateCommandAllocator(D3D12_COMMAND_LIST_TYPE_COPY, IID_PPV_ARGS(&allocator)));
        CHECK(device->CreateCommandList(0, D3D12_COMMAND_LIST_TYPE_COPY, allocator.Get(), nullptr, IID_PPV_ARGS(&list)));
        list->CopyBufferRegion(read.Get(), 0, dst, 0, total);
        CHECK(list->Close());
        ID3D12CommandList* lists[] = {list.Get()};
        copyQueue->ExecuteCommandLists(1, lists);
        CHECK(copyQueue->Signal(fence.Get(), signal));
        done.wait(fence.Get(), signal);
        void* mapped{};
        D3D12_RANGE range{0, total};
        CHECK(read->Map(0, &range, &mapped));
        memcpy(pixels.data(), mapped, total);
        D3D12_RANGE noWrites{};
        read->Unmap(0, &noWrites);
    }

    double submit(UINT trial, const Sizes& sizes, const Bytes& original, Bytes& pixels) {
        auto dst = buffer(false);
        UINT64 offset = sizeof sizes;
        for (UINT i = 0; i < tiles; ++i) {
            DSTORAGE_REQUEST item{};
            item.Options.CompressionFormat = format;
            item.Options.SourceType = DSTORAGE_REQUEST_SOURCE_FILE;
            item.Options.DestinationType = DSTORAGE_REQUEST_DESTINATION_BUFFER;
            item.Source.File = {file.Get(), offset, sizes[i]};
            item.Destination.Buffer = {dst.Get(), i * blockSize, blockSize};
            item.UncompressedSize = blockSize;
            queue->EnqueueRequest(&item);
            offset += sizes[i];
        }
        UINT64 signal = 2 * trial + 1;
        queue->EnqueueStatus(status.Get(), trial);
        queue->EnqueueSignal(fence.Get(), signal);
        LARGE_INTEGER start{}, finish{};
        QueryPerformanceCounter(&start);
        queue->Submit();
        done.wait(fence.Get(), signal);
        QueryPerformanceCounter(&finish);
        CHECK(status->GetHResult(trial));
        CHECK(device->GetDeviceRemovedReason());
        require(queue->GetCompressionSupport(format) == support, "DirectStorage path changed during playback");
        readback(dst.Get(), signal + 1, pixels);
        require(pixels == original, "D3D12 readback differs from the uncompressed game assets");
        require(finish.QuadPart > start.QuadPart, "Invalid transfer timing");
        return (finish.QuadPart - start.QuadPart) * 1000.0 / frequency.QuadPart;
    }
};

void run(bool gpu) {
    HMODULE dll = LoadLibraryW(L"dstorage.dll");
    require(dll != nullptr, "Unable to load DirectStorage 1.3");
    auto configure = load<decltype(&DStorageSetConfiguration1)>(dll, "DStorageSetConfiguration1");
    DSTORAGE_CONFIGURATION1 settings{};
    settings.DisableTelemetry = TRUE;
    settings.NumBuiltInCpuDecompressionThreads = 2;
    // Force identical buffered, mapped file access under Wine. This experiment
    // compares unpacking into GPU memory, not uncached drive performance.
    settings.ForceMappingLayer = settings.DisableBypassIO = settings.ForceFileBuffering = TRUE;
    settings.DisableGpuDecompression = !gpu;
    CHECK(configure(&settings));
    auto original = tileData();
    if (!gpu) writePack(dll, original);
    auto sizes = indexPack();
    Loader loader(dll, gpu);
    Bytes pixels(total);
    loader.submit(0, sizes, original, pixels);
    array<double, runs> elapsed{};
    for (UINT i = 0; i < runs; ++i)
        elapsed[i] = loader.submit(i + 1, sizes, original, pixels);

    string stem = gpu ? "gpu" : "cpu";
    ofstream out(stem + ".rgba", ios::binary);
    for (UINT y = 0; y < height; ++y)
        for (UINT i = 0; i < tiles; ++i)
            out.write(reinterpret_cast<const char*>(pixels.data() + i * blockSize + y * row), row);
    out.close();
    require(bool(out), "Could not write readback");
    ofstream stats(stem + ".tsv", ios::binary);
    stats << stem << '\t' << loader.support << '\t' << blockSize;
    for (auto size : sizes) stats << '\t' << size;
    stats << '\n';
    for (UINT i = 0; i < runs; ++i) stats << (i ? "\t" : "") << elapsed[i];
    stats << '\n';
    stats.close();
    require(bool(stats), "Could not write transfer log");
    sort(elapsed.begin(), elapsed.end());
    printf("%s verified %u tiles, %u bytes per batch, median of %u buffered submissions %.3f ms\n",
           stem.c_str(), tiles, total, runs, elapsed[runs / 2]);
}
}

int main(int argc, char** argv) {
    setbuf(stdout, nullptr);
    try {
        require(argc == 3 && string(argv[1]) == "329" &&
                (string(argv[2]) == "cpu" || string(argv[2]) == "gpu"), "Usage: demo.exe 329 cpu|gpu");
        run(string(argv[2]) == "gpu");
        return 0;
    } catch (const exception& e) {
        fprintf(stderr, "DirectStorage failed: %s\n", e.what());
        return 1;
    }
}

#!/usr/bin/env bash
# Build the locally checked-out NRD 4.18 release. No installation step.
set -euo pipefail
if [[ $# != 1 || "$1" != /* || ! -f "$1/NRD/Include/NRD.h" ]]; then
    echo "Usage: build_sdk.sh ABSOLUTE_CACHE_ROOT (with NRD checked out inside)" >&2
    exit 2
fi
root=$(cd "$1" && pwd -P)
source_dir=$root/NRD
build_dir=$root/nrd-build
if [[ $(git -C "$source_dir" rev-parse HEAD) != 8f12a22fc90e6a3c7f5da4c9c3103633c842963a ]]; then
    echo "Expected the pinned NRD 4.18.0 checkout." >&2
    exit 2
fi
# Use the DXC release pinned by ShaderMake. Older dxc builds can compile
# NRD while silently assigning the wrong Vulkan storage image formats.
mkdir -p "$build_dir/tmp"
export TMPDIR="$build_dir/tmp" XDG_CACHE_HOME="$build_dir/cache"
cmake -S "$source_dir" -B "$build_dir" -G Ninja \
    -DCMAKE_BUILD_TYPE=Release -DNRD_STATIC_LIBRARY=OFF -DNRD_NRI=OFF \
    -DNRD_EMBEDS_SPIRV_SHADERS=ON -DNRD_SUPPORTS_QUAD_INTRINSICS=OFF \
    -DNRD_NORMAL_ENCODING=2 -DNRD_ROUGHNESS_ENCODING=1 \
    -DSHADERMAKE_FIND_COMPILERS=ON -DSHADERMAKE_FIND_DXC=ON -DSHADERMAKE_FIND_DXC_VK=OFF \
    -U SHADERMAKE_DXC_VK_PATH -U SHADERMAKE_DXC_PATH
cmake --build "$build_dir" --target NRD --parallel "${CMAKE_BUILD_PARALLEL_LEVEL:-4}"
test -s "$source_dir/_Bin/libNRD.so"

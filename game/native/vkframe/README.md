# Inspect one Vulkan frame with RenderDoc

Example 324 draws a wall of six crates. Each draw uses the same shader. Draw five deliberately binds a checkerboard. The left panel shows the game’s original framebuffer. The right panel shows the color target and bound texture read from RenderDoc at each draw. In the game, tap Left or Right to step, or press R to restart.

## Requirements

Use the guide’s native Vulkan prerequisites, including a physical graphics device with Vulkan 1.2, a C++17 compiler, Vulkan headers and glslangValidator. The tested combination adds Debian 12 amd64 packages `librenderdoc-dev`, `librenderdoc`, `libstb0` and `python3-renderdoc` with CPython 3.11. The application header, capture library and replay module should come from the same RenderDoc build. The [Python module](https://github.com/baldurk/renderdoc/blob/v1.24/docs/python_api/python_module.rst) must match the interpreter’s major and minor version. The RenderDoc GUI and CLI are unnecessary.

If those packages are already available under `/usr`, use the corresponding system Python. Otherwise the following optional setup extracts verified packages into a temporary directory without changing the host configuration. It assumes an existing CPython 3.11, curl, dpkg-deb, sha256sum and compatible system libraries including libX11, libxcb and libxcb-keysyms. Run it in Bash from the repository root.

```bash
(
  set -eu
  scratch=$(mktemp -d)
  trap 'rm -rf "$scratch"' EXIT
  export BEACON_RENDERDOC_PYTHON="$(command -v python3.11)"
  "$BEACON_RENDERDOC_PYTHON" -c 'import sys; assert sys.version_info[:2] == (3,11)'
  export BEACON_RENDERDOC_ROOT="$scratch/root/usr"
  (
    cd "$scratch"
    cat > SHA256SUMS <<'SUMS'
7abf7f2c381f9df1ead848665548117ec78a7cc23b7f25216986781da581d3b6  librenderdoc-dev_1.24+dfsg-1+deb12u1_amd64.deb
f3784061fd747e308e9e4ca1ff3450dbc7c69b6a2d4f1aefc42d0fbb82e834b5  librenderdoc_1.24+dfsg-1+deb12u1_amd64.deb
9f58a00406ea75eb3acac56e948aa8d80255651f59adf5aa3497e1f9ad0d4e78  python3-renderdoc_1.24+dfsg-1+deb12u1_amd64.deb
72de4b6b991e64ee86f09229f60c3f576f57800f1354154b2a43bb7fcd9d8696  libstb0_0.0~git20220908.8b5f1f3+ds-1_amd64.deb
SUMS
    while read -r hash file; do
      path=r/renderdoc
      if [[ $file == libstb0_* ]]; then
        path=libs/libstb
      fi
      curl --fail --silent --show-error "https://deb.debian.org/debian/pool/main/$path/$file" -o "$file"
      printf '%s  %s\n' "$hash" "$file" | sha256sum -c -
      dpkg-deb --extract "$file" root
    done < SHA256SUMS
  )
  ./capture --only 324
)
```

Debian publishes the package checksums for the [header](https://packages.debian.org/bookworm/amd64/librenderdoc-dev/download), [capture library](https://packages.debian.org/bookworm/amd64/librenderdoc/download), [replay module](https://packages.debian.org/bookworm/amd64/python3-renderdoc/download) and [image library](https://packages.debian.org/bookworm/amd64/libstb0/download).

For repeated captures you can keep the extracted `usr` tree in the ignored `.game-cache/renderdoc/usr` directory and link `.game-cache/renderdoc/python` to the matching interpreter. The launcher also accepts `BEACON_RENDERDOC_ROOT` pointing to that `usr` tree and `BEACON_RENDERDOC_PYTHON` pointing to the Python executable. Both settings apply only to example 324.

## What the check establishes

The launcher runs `inspect_frame.py ./demo OUTPUT_FOLDER 324` from the shader build directory. The helper exposes a private Vulkan layer manifest only to the demo. The program uses the [in-application API](https://github.com/baldurk/renderdoc/blob/v1.24/docs/in_application_api.rst) to capture its own offscreen work. No desktop window, process attachment or system layer registration is needed.

A separate Python process replays the new capture. It extracts the six draw events, checks the actual fragment bindings, compares each drawn region with its texture and checks the final image byte for byte against the original framebuffer. The animation pauses on draw five for inspection. Its playback speed does not measure GPU time. The capture and raw images stay in the temporary output directory and are excluded from publication.

"""Build the three Windows programs locally and run them on a private X server."""

import fcntl
import os
import runpy
import shutil
from pathlib import Path

HERE = Path(__file__).resolve().parent
CACHE = HERE.parents[1] / ".game-cache"
LAYOUT = {
    "winhbao": ("hbao", "include", ("lib/GFSDK_SSAO_D3D11.win64.dll",)),
    "winxess": ("xess", "inc", ("bin/libxess.dll",)),
    "windstorage": (
        "dstorage",
        "native/include",
        (
            "native/bin/x64/dstorage.dll",
            "native/bin/x64/dstoragecore.dll",
        ),
    ),
}
CXX = "x86_64-w64-mingw32-g++"


def inputs(scene):
    """Validate only the requested kit. Setup never runs during capture."""
    sdk, inc, dlls = LAYOUT[scene]
    installer = runpy.run_path(str(HERE / "setup_windows.py"))
    try:
        home = installer["verify"](sdk)
    except (OSError, ValueError) as exc:
        raise RuntimeError(
            f"{sdk} SDK unavailable. See game/README.md for setup. {exc}"
        ) from exc
    return home / inc, [home / name for name in dlls]


def translation_libraries():
    # Proton supplies DXVK and VKD3D-Proton, without launching Steam or
    # sharing any prefix, registry settings or game saves with Steam.
    root = os.getenv("BEACON_PROTON")
    steam = Path.home() / ".local/share/Steam/steamapps/common"
    proton = (
        Path(root).expanduser().resolve() if root else steam / "Proton - Experimental"
    )
    libs = proton / "files/lib/wine"
    paths = [
        libs / project / "x86_64-windows" / f"{name}.dll"
        for project, names in [
            ("dxvk", ("dxgi", "d3d11")),
            ("vkd3d-proton", ("d3d12", "d3d12core")),
        ]
        for name in names
    ]
    for path in paths:
        if not path.is_file():
            raise RuntimeError(
                f"Missing {path}. Set BEACON_PROTON to your Proton Experimental folder."
            )
    return paths


def build_command(scene, include, target):
    if not shutil.which(CXX):
        raise RuntimeError(f"Install {CXX} to build the Windows experiments.")
    libs = ["-ld3d11", "-ld3dcompiler"] if scene == "winhbao" else ["-ld3d12"]
    return [
        CXX,
        "-std=c++17",
        "-O2",
        "-static",
        "-I" + str(include),
        HERE / scene / "main.cpp",
        *libs,
        "-ldxgi",
        "-ldxguid",
        "-luuid",
        "-o",
        target,
    ]


def execute(scene, binary, output, sdk_files, display, env, run_private):
    if not shutil.which("wine64"):
        raise RuntimeError("The Windows examples require wine64.")
    # The working directory is a fresh, disposable recording directory.
    # Keep SDK binaries in the cache and load them unchanged by their real names.
    for path in [*sdk_files, *translation_libraries()]:
        (output / path.name).symlink_to(path)
    (output / "demo.exe").symlink_to(binary)
    state = CACHE / "wine"
    home = state / "home"
    runtime = output / "runtime"
    home.mkdir(mode=0o700, parents=True, exist_ok=True)
    runtime.mkdir(mode=0o700)
    env = env.copy()
    for key in list(env):
        if key.startswith(("WINE", "VKD3D_", "DXVK_", "XDG_")):
            del env[key]
    env.update(
        XDG_RUNTIME_DIR=str(runtime),
        XDG_SESSION_TYPE="x11",
        WINEPREFIX=str(state / "prefix"),
        WINEDEBUG="-all",
        WINEDLLOVERRIDES="winemenubuilder.exe,mscoree,mshtml=;dxgi,d3d11,d3d12,d3d12core=n",
        DXVK_LOG_LEVEL="error",
        VKD3D_DEBUG="err",
        # Report the real vendor instead of DXVK's alternate adapter identity.
        DXVK_CONFIG="dxgi.hideNvidiaGpu = False",
    )
    # DirectStorage configuration is process-wide. Run two processes so each
    # picks its own decompressor for the exact same file.
    test = (
        "wine64 ./demo.exe 329 cpu && wine64 ./demo.exe 329 gpu"
        if scene == "windstorage"
        else "wine64 ./demo.exe"
    )
    # The GPU wrapper needs the real HOME. Redirect only its Wine child.
    cmd = [*display, "env", f"HOME={home}", "sh", "-c", test]
    with (state / "lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        return run_private(cmd, env, 180, cwd=output)

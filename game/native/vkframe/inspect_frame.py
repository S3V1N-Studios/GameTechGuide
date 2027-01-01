"""Capture only the local six-draw example and inspect its offscreen Vulkan frame."""

import json
import os
import subprocess
import sys
import tempfile
from pathlib import Path

W, H = 576, 224
TW, TH = W // 3, H // 2


def require(condition, description):
    if not condition:
        raise RuntimeError(description)


def draws(rd, actions):
    for action in actions:
        if action.flags & rd.ActionFlags.Drawcall:
            yield action.eventId
        yield from draws(rd, action.children)


def tile(rgba, index):
    start = ((index // 3) * TH * W + (index % 3) * TW) * 4
    return b"".join(
        rgba[j : j + TW * 4] for j in range(start, start + W * 4 * TH, W * 4)
    )


def inspect(rd, controller, folder):
    api = controller.GetAPIProperties()
    require(
        api.pipelineType == rd.GraphicsAPI.Vulkan and not api.degraded,
        "Vulkan replay required",
    )
    events = list(draws(rd, controller.GetRootActions()))
    require(
        len(set(events)) == 6 and len(events) == 6, f"Expected six draws, got {events}"
    )
    original = (folder / "final.rgba").read_bytes()
    require(len(original) == W * H * 4, "Incomplete native framebuffer")
    references = [tile(original, 0), tile(original, 4)]
    require(references[0] != references[1], "Missing distinct checkerboard")
    table = []
    resources = {}
    previous = None
    for slot, event in enumerate(events):
        controller.SetFrameEvent(event, True)
        pipe = controller.GetPipelineState()
        # RenderDoc 1.24 represents bindings as BoundResourceArray. Recent
        # builds use UsedDescriptor instead. This shader has one sampled image.
        out = pipe.GetOutputTargets()[0]
        target = out.resourceId if hasattr(out, "resourceId") else out.resource
        bindings = pipe.GetReadOnlyResources(rd.ShaderStage.Pixel)
        require(len(bindings) == 1, f"Unexpected image bindings at event {event}")
        bound = bindings[0]
        source = (
            bound.resources[0].resourceId
            if hasattr(bound, "resources")
            else bound.descriptor.resource
        )
        rgba = bytes(controller.GetTextureData(target, rd.Subresource()))
        texture = bytes(controller.GetTextureData(source, rd.Subresource()))
        require(len(rgba) == len(original), "Unexpected replay target dimensions")
        require(texture in references, f"Unexpected texture at event {event}")
        kind = references.index(texture)
        require(kind == int(slot == 4), f"Incorrect descriptor at event {event}")
        require(
            resources.setdefault(kind, source) == source,
            "Inconsistent texture resource",
        )
        require(
            tile(rgba, slot) == texture,
            f"Texture and rendered area disagree at event {event}",
        )
        if previous is not None:
            changed = [i for i in range(6) if tile(previous, i) != tile(rgba, i)]
            require(changed == [slot], f"Draw {slot + 1} changed slots {changed}")
        previous = rgba
        (folder / f"draw{slot + 1}.rgba").write_bytes(rgba)
        (folder / f"tex{kind}.rgba").write_bytes(texture)
        table.append(f"{event}\t{kind}")
        print(
            f"RenderDoc draw {slot + 1} event {event} image {source} target {target}",
            flush=True,
        )
    require(resources[0] != resources[1], "Checkerboard did not change the binding")
    require(
        previous == original, "Final replay disagrees with the original Vulkan pixels"
    )
    require(
        controller.GetFatalErrorStatus() == rd.ResultCode.Succeeded, "Replay failed"
    )
    (folder / "events.tsv").write_text("\n".join(table) + "\n", encoding="ascii")


def replay(folder):
    import renderdoc as rd

    files = list(folder.glob("*.rdc"))
    require(len(files) == 1, "Expected exactly one fresh RenderDoc file")
    rd.InitialiseReplay(rd.GlobalEnvironment(), [])
    try:
        cap = rd.OpenCaptureFile()
        try:
            status = cap.OpenFile(str(files[0]), "", None)
            require(status == rd.ResultCode.Succeeded, f"Cannot read capture: {status}")
            require(cap.LocalReplaySupport(), "No local replay support")
            status, control = cap.OpenCapture(rd.ReplayOptions(), None)
            require(status == rd.ResultCode.Succeeded, f"Cannot replay: {status}")
            try:
                inspect(rd, control, folder)
            finally:
                control.Shutdown()
        finally:
            cap.Shutdown()
    finally:
        rd.ShutdownReplay()


def capture(exe, out, number):
    require(number == "324", "Only comparison 324 is supported")
    root = Path(os.environ.get("BEACON_RENDERDOC_ROOT", "/usr")).resolve()
    manifest = root / "share/vulkan/implicit_layer.d/renderdoc_capture.json"
    require(
        manifest.is_file(),
        "Install librenderdoc and python3-renderdoc for comparison 324",
    )
    layer = json.loads(manifest.read_text())["layer"]
    require(layer["name"] == "VK_LAYER_RENDERDOC_Capture", "Unexpected Vulkan layer")
    library = root / "lib/librenderdoc.so"
    if not library.exists():
        library = root / "lib/x86_64-linux-gnu/librenderdoc.so"
    require(library.is_file(), "RenderDoc library missing")
    # Explicit layer only for this executable. No registration, global hooks,
    # presentation surface or connection to an already running program.
    layer["library_path"] = str(library)
    for key in ("enable_environment", "disable_environment", "pre_instance_functions"):
        layer.pop(key, None)
    with tempfile.TemporaryDirectory(dir=out) as tmp:
        work = Path(tmp).resolve()
        (work / "layer.json").write_text(
            json.dumps({"file_format_version": "1.1.2", "layer": layer})
        )
        env = os.environ.copy()
        for key in (
            "DISPLAY",
            "WAYLAND_DISPLAY",
            "WAYLAND_SOCKET",
            "XAUTHORITY",
            "VK_INSTANCE_LAYERS",
            "VK_LAYER_PATH",
            "ENABLE_VULKAN_RENDERDOC_CAPTURE",
        ):
            env.pop(key, None)
        env.update(
            TMPDIR=tmp,
            XDG_CONFIG_HOME=tmp,
            XDG_CACHE_HOME=tmp,
            XDG_DATA_HOME=tmp,
            HOME=tmp,
            PYTHONDONTWRITEBYTECODE="1",
        )
        if root != Path("/usr"):
            env["PYTHONPATH"] = str(root / "lib/python3/dist-packages")
            env["LD_LIBRARY_PATH"] = os.pathsep.join(
                filter(
                    None,
                    (
                        str(library.parent),
                        str(root / "lib/x86_64-linux-gnu"),
                        env.get("LD_LIBRARY_PATH"),
                    ),
                )
            )
        # Library paths must take effect before loading the native Python module.
        subprocess.run(
            [exe.resolve(strict=True), work, number],
            check=True,
            timeout=35,
            env=dict(env, VK_LAYER_PATH=tmp, ENABLE_VULKAN_RENDERDOC_CAPTURE="1"),
        )
        subprocess.run(
            [sys.executable, "-B", Path(__file__).resolve(), "--replay", work],
            check=True,
            timeout=40,
            env=env,
        )
        for name in [
            "final.rgba",
            "tex0.rgba",
            "tex1.rgba",
            *(f"draw{i}.rgba" for i in range(1, 7)),
            "events.tsv",
        ]:
            (work / name).replace(out / name)
        next(work.glob("*.rdc")).replace(out / "frame.rdc")
        print(
            "RenderDoc replay verified all six events, two textures and the final framebuffer"
        )


if __name__ == "__main__":
    if len(sys.argv) == 3 and sys.argv[1] == "--replay":
        replay(Path(sys.argv[2]))
    elif len(sys.argv) == 4:
        capture(Path(sys.argv[1]), Path(sys.argv[2]), sys.argv[3])
    else:
        sys.exit("Usage: inspect_frame.py ./demo OUTPUT_FOLDER 324")

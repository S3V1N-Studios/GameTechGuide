#!/usr/bin/env python3
"""Set up the optional NVIDIA RTX SDKs for this checkout on Linux x86-64."""

import argparse
import hashlib
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
CACHE = ROOT / ".game-cache" / "rtx"
SDKS = {
    "dlss": ("NVIDIA/DLSS", "v310.9.16", "9981c6350dc58c0ce21f024fd65e31e851c31689"),
    "nrd": ("NVIDIA-RTX/NRD", "v4.18.0", "8f12a22fc90e6a3c7f5da4c9c3103633c842963a"),
}
SPARSE = [
    "/include/",
    "/lib/Linux_x86_64/libnvsdk_ngx.a",
    "/lib/Linux_x86_64/rel/libnvidia-ngx-dlss.so.*",
    "/lib/Linux_x86_64/rel/libnvidia-ngx-dlssd.so.*",
    "/LICENSE.txt",
    "/README.md",
]
DLSS_HASHES = {
    "libnvsdk_ngx.a": "d3c50bb0d9624fc35e502a8e929b8fc1e2b505017ebdb84c0d5b627e11a235df",
    "rel/libnvidia-ngx-dlss.so.310.9.16": "30982c937afed85c96b8d313323de9a650a2eec6de1bb0f714b21750f4ce98f6",
    "rel/libnvidia-ngx-dlssd.so.310.9.16": "a5d59de18841f15779039dda567a15dd723ba737915f489271fdb5f109fbfb96",
}


def verify(path, sdk, commit):
    if path.is_symlink() or not (path / ".git").is_dir():
        raise ValueError(f"Expected a Git checkout at {path}. Leaving it untouched.")
    git = ["git", "--no-optional-locks", "-C", path]
    head = subprocess.check_output([*git, "rev-parse", "HEAD"], text=True).strip()
    if head != commit:
        raise ValueError(f"{path} has revision {head}. Expected {commit}.")
    if subprocess.run(
        [*git, "diff", "--quiet", "--no-ext-diff", "HEAD", "--"], check=False
    ).returncode:
        raise ValueError(
            f"Cannot verify clean SDK sources at {path}. Leaving them untouched."
        )
    files = ["LICENSE.txt", "README.md"]
    if sdk == "dlss":
        files.extend(["include/nvsdk_ngx_vk.h", "include/nvsdk_ngx_helpers_dlssd_vk.h"])
        for name, expected in DLSS_HASHES.items():
            binary = path / "lib/Linux_x86_64" / name
            digest = hashlib.sha256()
            with binary.open("rb") as stream:
                for chunk in iter(lambda: stream.read(1024 * 1024), b""):
                    digest.update(chunk)
            if digest.hexdigest() != expected:
                raise ValueError(f"SHA-256 mismatch for {binary}")
    else:
        files.extend(["CMakeLists.txt", "Include/NRD.h"])
    for name in files:
        if not (path / name).is_file():
            raise ValueError(f"Missing SDK file {path / name}")


def install(sdk):
    repo, tag, commit = SDKS[sdk]
    dest = CACHE / sdk.upper()
    if dest.exists() or dest.is_symlink():
        verify(dest, sdk, commit)
    else:
        # Publish the checkout only after all downloads and checks succeed.
        with tempfile.TemporaryDirectory(dir=CACHE, prefix=f".{sdk}-") as tmp:
            src = Path(tmp) / dest.name
            clone = ["git", "clone", "--depth", "1", "--branch", tag, "--single-branch"]
            if sdk == "dlss":
                clone.extend(["--filter=blob:none", "--sparse"])
            subprocess.run([*clone, f"https://github.com/{repo}.git", src], check=True)
            if sdk == "dlss":
                subprocess.run(
                    ["git", "-C", src, "sparse-checkout", "set", "--no-cone", *SPARSE],
                    check=True,
                )
            verify(src, sdk, commit)
            src.rename(dest)
    print(f"Verified {repo} {tag} at {dest}", flush=True)
    if sdk == "nrd":
        for tool in ("bash", "cmake", "ninja"):
            if not shutil.which(tool):
                raise ValueError(
                    f"NRD requires {tool} on PATH. Add it and rerun setup."
                )
        subprocess.run(
            ["bash", "game/native/vknrd/build_sdk.sh", CACHE], cwd=ROOT, check=True
        )


def main():
    links = "\n".join(
        f"  {repo} {tag}\n  https://github.com/{repo}/blob/{tag}/LICENSE.txt"
        for repo, tag, _ in SDKS.values()
    )
    parser = argparse.ArgumentParser(
        description=__doc__,
        allow_abbrev=False,
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog=f"""Read the licenses for the SDKs you select before accepting.
{links}

With acceptance, Git downloads pinned releases to .game-cache/rtx.
DLSS includes the DLSS, DLAA and Ray Reconstruction libraries.
NRD builds locally with Bash, CMake 3.30+, Ninja and a C++ compiler.
The build also fetches ShaderMake, DXC and MathLib. No system packages are installed.
Without --accept-licenses this command only displays these instructions.""",
    )
    parser.add_argument("--only", choices=SDKS, help="set up one SDK (default is both)")
    parser.add_argument(
        "--accept-licenses",
        action="store_true",
        help="accept the selected NVIDIA licenses and run local setup",
    )
    args = parser.parse_args()
    if not args.accept_licenses:
        parser.print_help()
        return
    CACHE.mkdir(parents=True, exist_ok=True)
    for sdk in [args.only] if args.only else SDKS:
        install(sdk)


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, subprocess.CalledProcessError) as error:
        sys.exit(f"RTX setup stopped. {error}")

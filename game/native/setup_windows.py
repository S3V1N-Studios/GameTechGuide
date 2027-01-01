#!/usr/bin/env python3
"""Download the optional x64 Windows SDKs for this Game Tech Guide checkout."""

import argparse
import hashlib
import shutil
import sys
import tempfile
import urllib.request
import zipfile
from pathlib import Path
from typing import NamedTuple

CACHE = Path(__file__).resolve().parents[2] / ".game-cache" / "windows"
HBAO = "ea2885cfa9e07784648a028fdd0cb48a4c85da05"
XESS = "8fe81bdbbaf00b3c1b733fd0d830c333dc84e6f0"
DSTORAGE = "1.3.0"


class Release(NamedTuple):
    name: str
    license: str
    url: str
    prefix: str
    files: list[str]
    digest: str


# Select the x64 runtime, import libraries, headers and original notices.
# No filenames from outside these lists are written to the checkout.
SDKS = {
    "hbao": Release(
        "NVIDIA HBAO+",
        f"https://github.com/NVIDIAGameWorks/HBAOPlus/blob/{HBAO}/LICENSE.txt",
        f"https://codeload.github.com/NVIDIAGameWorks/HBAOPlus/zip/{HBAO}",
        f"HBAOPlus-{HBAO}/",
        [
            "LICENSE.txt",
            "README.md",
            "include/GFSDK_SSAO.h",
            "lib/GFSDK_SSAO_D3D11.win64.dll",
            "lib/GFSDK_SSAO_D3D11.win64.lib",
            "lib/GFSDK_SSAO_D3D12.win64.dll",
            "lib/GFSDK_SSAO_D3D12.win64.lib",
        ],
        "88e1ad46269afd10e053a018b41dbbb5d3b707bacfd1e00e03417741caade86b",
    ),
    "xess": Release(
        "Intel XeSS v3.0.2",
        "https://github.com/intel/xess/blob/v3.0.2/LICENSE.txt",
        f"https://codeload.github.com/intel/xess/zip/{XESS}",
        f"xess-{XESS}/",
        [
            "LICENSE.txt",
            "README.md",
            "third-party-programs.txt",
            "bin/libxell.dll",
            "bin/libxess.dll",
            "bin/libxess_dx11.dll",
            "bin/libxess_fg.dll",
            "lib/libxell.lib",
            "lib/libxess.lib",
            "lib/libxess_dx11.lib",
            "lib/libxess_fg.lib",
            "inc/xell/xell.h",
            "inc/xell/xell_d3d12.h",
            "inc/xess/xess.h",
            "inc/xess/xess_d3d11.h",
            "inc/xess/xess_d3d12.h",
            "inc/xess/xess_d3d12_debug.h",
            "inc/xess/xess_debug.h",
            "inc/xess/xess_vk.h",
            "inc/xess/xess_vk_debug.h",
            "inc/xess_fg/xefg_swapchain.h",
            "inc/xess_fg/xefg_swapchain_d3d12.h",
            "inc/xess_fg/xefg_swapchain_debug.h",
        ],
        "8627ae571a4eca3dac1709c7db8079c2634bac1fe089d38852d9c04a27be68df",
    ),
    "dstorage": Release(
        f"Microsoft DirectStorage {DSTORAGE}",
        f"https://www.nuget.org/packages/Microsoft.Direct3D.DirectStorage/{DSTORAGE}/License",
        "https://api.nuget.org/v3-flatcontainer/microsoft.direct3d.directstorage/"
        f"{DSTORAGE}/microsoft.direct3d.directstorage.{DSTORAGE}.nupkg",
        "",
        [
            "LICENSE.txt",
            "LICENSE-CODE.txt",
            "NOTICES.txt",
            "README.md",
            "distributable_files.txt",
            "Microsoft.Direct3D.DirectStorage.nuspec",
            "native/bin/x64/dstorage.dll",
            "native/bin/x64/dstoragecore.dll",
            "native/lib/x64/dstorage.lib",
            "native/include/dstorage.h",
            "native/include/dstorageerr.h",
        ],
        "e04411ea885b08bfd82b9b29f3138017f1c94bae356e060ab85f55e07df97dcf",
    ),
}


def _check(folder: Path, release: Release) -> Path:
    # Hash sorted filenames and their SHA-256 digests. GitHub can recompress
    # source archives without changing a single byte of the pinned payload.
    try:
        if folder.is_symlink() or not folder.is_dir():
            raise ValueError(f"Expected {release.name} in {folder}")
        source = folder / "SOURCE.txt"
        if (
            source.is_symlink()
            or source.read_text(encoding="utf-8").strip() != release.url
        ):
            raise ValueError(f"Unexpected SDK revision in {source}")
        manifest = hashlib.sha256()
        for name in sorted(release.files):
            path = folder / name
            if path.resolve() != folder.resolve() / name or not path.is_file():
                raise ValueError(f"Missing or redirected SDK file {path}")
            digest = hashlib.sha256()
            with path.open("rb") as stream:
                for block in iter(lambda: stream.read(1024 * 1024), b""):
                    digest.update(block)
            manifest.update(name.encode() + b"\0" + digest.digest())
        if manifest.hexdigest() != release.digest:
            raise ValueError(f"SDK file hash mismatch in {folder}")
    except (OSError, RuntimeError) as error:
        raise ValueError(
            f"Cannot verify {release.name} in {folder}. {error}"
        ) from error
    return folder


def verify(sdk: str) -> Path:
    """Return the local, verified SDK root or raise ValueError. Never downloads."""
    if not isinstance(sdk, str) or sdk not in SDKS:
        raise ValueError(f"Unknown SDK {sdk}")
    return _check(CACHE / sdk, SDKS[sdk])


def install(sdk: str):
    release = SDKS[sdk]
    dest = CACHE / sdk
    if not dest.exists() and not dest.is_symlink():
        print(f"Fetching {release.name}", flush=True)
        with tempfile.TemporaryDirectory(dir=CACHE, prefix=f".{sdk}-") as tmp:
            archive = Path(tmp) / "download.zip"
            folder = Path(tmp) / sdk
            with urllib.request.urlopen(release.url, timeout=120) as response:
                if not response.geturl().startswith("https://"):
                    raise ValueError("SDK download requires HTTPS")
                with archive.open("wb") as out:
                    shutil.copyfileobj(response, out)
            with zipfile.ZipFile(archive) as package:
                if (
                    release.prefix
                    and package.comment != release.url.rsplit("/", 1)[1].encode()
                ):
                    raise ValueError(f"Unexpected GitHub revision for {release.name}")
                for name in release.files:
                    path = folder / name
                    path.parent.mkdir(exist_ok=True, parents=True)
                    with (
                        package.open(release.prefix + name) as src,
                        path.open("xb") as out,
                    ):
                        shutil.copyfileobj(src, out)
            (folder / "SOURCE.txt").write_text(release.url + "\n", encoding="utf-8")
            _check(folder, release)
            folder.rename(dest)
    print(f"Verified {release.name} in {verify(sdk)}", flush=True)


def main():
    licenses = "\n".join(f"  {r.name}\n  {r.license}" for r in SDKS.values())
    parser = argparse.ArgumentParser(
        description=__doc__,
        allow_abbrev=False,
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog=f"""Review the selected SDK licenses before accepting.
{licenses}

Files stay in .game-cache/windows. Existing downloads are verified in place.
Without --accept-licenses the command only shows this help.""",
    )
    parser.add_argument(
        "--only", choices=SDKS, help="select one SDK (default is all three)"
    )
    parser.add_argument(
        "--accept-licenses",
        action="store_true",
        help="accept the selected licenses and install the SDKs locally",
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
    except (OSError, ValueError, KeyError, zipfile.BadZipFile) as error:
        sys.exit(f"Windows SDK setup stopped. {error}")

"""Bake the six-piece Beacon Run tree using Pivot Painter for Blender.

Run with Blender 5.3.1 in a disposable background session from the repository
root. The add-on is George Vogiatzis's Pivot Painter for Blender 1.1.2,
GPL-3.0-or-later per the script header. It runs unmodified at export time.
No add-on code is copied into the generated tree or needed to run Godot.

    git clone https://github.com/Gvgeo/Pivot-Painter-for-Blender.git .game-cache/beacon-painter
    git -C .game-cache/beacon-painter checkout --detach 3153caeacc618c182b65e9e6fa9934afd58d9f5e
    blender --factory-startup -b --python-exit-code 1 \
        --python game/native/pivot/export_tree.py -- .game-cache/beacon-painter

The output tree.gd keeps the add-on's linear floating-point image in Blender
row order. The RGB channels contain world pivots and alpha contains the
encoded parent. All corners on one part share its exported PivotPainterMap
UV, so that coordinate is stored just once per part. Convex faces are stored
in screen-space centimetres as X and negative Z, rounded to 0.01 cm.
"""

import hashlib
import importlib.util
import math
import struct
import sys
from pathlib import Path

import bpy

PIN = "4697559cc073d37bc9d093bdc6067aa71dadc9798b7561d2bae2d02de0a387c1"
# Parent, offset up the parent, length and local angle in radians.
PARTS = [
    (None, 0, 145, 0.0),
    (0, 86, 92, -0.92),
    (1, 58, 71, 0.62),
    (0, 111, 93, 1.04),
    (3, 57, 66, -0.55),
    (0, 140, 68, 0.12),
]
COLORS = ("543630", "ad7042", "196353", "3d934e", "80b74e", "abc959")


def load_tool():
    path = Path(sys.argv[sys.argv.index("--") + 1]) / "PivotPainterTool280.py"
    if hashlib.sha256(path.read_bytes()).hexdigest() != PIN:
        raise RuntimeError("Use the unmodified add-on at the commit in this script.")
    spec = importlib.util.spec_from_file_location("pivot_painter", path)
    tool = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = tool
    spec.loader.exec_module(tool)
    tool.register()
    return tool


def limb_geometry(i, length):
    verts, faces, paint = [], [], []

    def face(color, points):
        first = len(verts)
        verts.extend((x, 0.0, z) for x, z in points)
        faces.append(list(range(first, len(verts))))
        paint.append(color)

    def crown(color, x, z, rx, rz):
        angles = [math.tau * k / 12 for k in range(12)]
        face(color, [(x + rx * math.cos(a), z + rz * math.sin(a)) for a in angles])

    width = 8.5 if i == 0 else 5.0
    for color, offset, w in [(0, 0, width), (1, -2, width * 0.41)]:
        face(
            color,
            [(offset - w, 0), (offset + w, 0), (w * 0.7, length), (-w * 0.7, length)],
        )
    if i:
        crown(2, -9, length - 9, 33, 27)
        crown(2, 13, length - 4, 30, 25)
        crown(3, 10, length + 10, 29, 28)
        crown(4, -7, length + 4, 27, 25)
        crown(5, -11, length + 16, 17, 15)
    return verts, faces, paint


def make_tree():
    materials = [bpy.data.materials.new(name) for name in COLORS]
    objects = []
    for i, (parent, attachment, length, angle) in enumerate(PARTS):
        verts, faces, paint = limb_geometry(i, length)
        mesh = bpy.data.meshes.new(f"Limb{i}")
        mesh.from_pydata(verts, [], faces)
        for mat in materials:
            mesh.materials.append(mat)
        for poly, material in zip(mesh.polygons, paint):
            poly.material_index = material
        # The second UV set is owned entirely by Pivot Painter.
        mesh.uv_layers.new(name="Base")
        obj = bpy.data.objects.new(mesh.name, mesh)
        bpy.context.collection.objects.link(obj)
        if parent is not None:
            obj.parent = objects[parent]
        obj.location.z = attachment
        obj.rotation_euler.y = angle
        obj.select_set(True)
        objects.append(obj)
    bpy.context.view_layer.objects.active = objects[0]
    bpy.context.view_layer.update()
    return objects


def export(objects):
    (image,) = (
        im for im in bpy.data.images if im.name.endswith("_PivotPoint_Index_HDR")
    )
    width, height = image.size
    pixels = list(image.pixels)
    assert image.is_float and width * height == len(objects)
    assert list(bpy.context.selected_objects) == objects
    uv_list, geometry = [], []
    for index, obj in enumerate(objects):
        lookup = obj.data.uv_layers["PivotPainterMap"]
        uvs = {tuple(corner.uv) for corner in lookup.data}
        (uv,) = uvs
        uv_list.append(uv)
        x, y = int(uv[0] * width), int(uv[1] * height)
        pixel = (x + y * width) * 4
        rgb = pixels[pixel : pixel + 3]
        assert (height - 1 - y) * width + x == index
        pos = obj.matrix_world.translation
        assert tuple(rgb) == (pos.x, -pos.y, pos.z)
        parent = struct.unpack("<H", struct.pack("<e", pixels[pixel + 3]))[0] - 1024
        assert parent == (objects.index(obj.parent) if obj.parent else index)
        for poly in obj.data.polygons:
            points = []
            for v in poly.vertices:
                world = obj.matrix_world @ obj.data.vertices[v].co
                points.extend((round(world.x, 2), round(-world.z, 2)))
            geometry.append([index, poly.material_index, *points])
    # Draw all wood before the crowns. Each convex polygon becomes a fan.
    geometry.sort(key=lambda f: f[1] >= 2)
    rows = [
        "# Generated by export_tree.py with Pivot Painter for Blender 1.1.2.",
        "extends RefCounted",
        f"const SIZE = Vector2i({width}, {height})",
        "const PIXELS = [",
        *[
            f"\t{', '.join(map(str, pixels[i : i + 4]))},"
            for i in range(0, len(pixels), 4)
        ],
        "]",
        "const UVS = [",
        *[f"\tVector2({u}, {v})," for u, v in uv_list],
        "]",
        "const COLORS = [" + ", ".join(f'Color("{color}")' for color in COLORS) + "]",
        "# Part index, palette index, then consecutive planar vertex coordinates.",
        "const FACES = [",
        *[f"\t{record}," for record in geometry],
        "]",
    ]
    output = Path(__file__).with_name("tree.gd")
    output.write_text("\n".join(rows) + "\n", encoding="utf-8")
    print(f"Baked {len(objects)} branches and {len(geometry)} faces from {image.name}")


def main():
    if not bpy.app.background or "--factory-startup" not in sys.argv:
        raise RuntimeError(
            "Run the isolated background command in the module docstring."
        )
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.unit_settings.system = "METRIC"
    scene.unit_settings.scale_length = 0.01
    objects = make_tree()
    tool = load_tool()
    try:
        settings = scene.pivot_painter
        settings.totaltextures = 1
        settings.rgb = "PivotPoint"
        settings.alpha = "Index"
        settings.uvindex = 1
        settings.savetextures = False
        result = bpy.ops.ue4_tools.create_textures()
        if result != {"FINISHED"}:
            raise RuntimeError(f"Pivot Painter did not finish, received {result}")
        export(objects)
    finally:
        tool.unregister()


if __name__ == "__main__":
    main()

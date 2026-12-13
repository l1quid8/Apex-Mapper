#!/usr/bin/env python3
"""Convert a Lazy Lighting .mapping.json document to a MapMap project.

Lazy Lighting (com.audityapps.light) saves each of its gallery presets as a
small JSON document: a list of warped quads in coordinates from 0 to 1 over the
output, and a list of slots that say which visual fills which quads. MapMap
saves a project as JSON too, so the two can be bridged: this script writes one
texture layer per shape, and one source per distinct visual, shared by every
layer that shows it.

Only the Python 3 standard library is needed. The input file is never changed.

Examples::

    python3 scripts/convert-lazylighting-project.py preset-design-box.mapping.json
    python3 scripts/convert-lazylighting-project.py --width 3840 --height 2160 *.mapping.json
    python3 scripts/convert-lazylighting-project.py --manifest preset-manifest.json presets/*.mapping.json

What carries over: the four corners of every shape, the visual of every slot,
the opacity of the slot, and whether the shape is visible.

Two details decide whether the result opens at all. A texture layer needs an
output shape and an input shape, and MapMap rejects a layer whose output shape
is a plain quad, so both are written as a 2 by 2 mesh. The input shape takes
the default size of its source, 1024 square for a colour and 640 by 480 for
media, which is the size MapMap itself uses before it knows better; it rescales
a video input shape on its own once the frame size arrives.

The corner order differs. Lazy Lighting writes its four corners clockwise from
the top left, and a mesh is row major, so the last two corners are swapped on
the way through. Skip that and every shape becomes a bow tie.

The stacking order differs too. Lazy Lighting draws its first slot at the back,
and MapMap draws its first layer at the front, so the layers are emitted in
reverse slot order. Otherwise the background of a preset covers everything in
front of it.

What has no MapMap equivalent is reported as a note on standard error rather
than being dropped silently: the canvas rectangle, the effect stack, the masked
shapes, the corner radius, the sphere warp, the border glow, the fill view, and
the Pro tier. The crop rectangle is reported as not translated rather than as
impossible, because a layer's input shape can crop; it is left whole here so
that MapMap can still rescale the input shape of a video. A visual that is a
Lazy Lighting shader becomes a plain colour, those shaders being the
application's own compiled metal library.
"""

import argparse
import json
import math
import sys
from pathlib import Path

FORMAT_VERSION = "1.0.0-beta.2"

MESH = "mapmap:mesh"
TEXTURE_LAYER = "mapmap:texture-layer"
COLOR_GENERATOR = "mapmap:color-generator"

# The kind of a Lazy Lighting slot, and the MapMap type of the source it becomes.
TYPES = {
    "video": "mapmap:video",
    "image": "mapmap:image",
    "still": "mapmap:image",
    "camera": "mapmap:camera",
    "shader": COLOR_GENERATOR,
}

# The kinds that name a file, whose name MapMap asks for when the project opens.
MEDIA_KINDS = ("video", "image", "still")

# The default size of the input shape of a source, by the type of that source.
# These are the sizes MapMap gives a source it has not opened a file for yet.
SIZES = {
    COLOR_GENERATOR: (1024, 1024),
    "mapmap:video": (640, 480),
    "mapmap:image": (640, 480),
    "mapmap:camera": (640, 480),
}

# A tolerance for coordinates that a rounding step pushed a hair out of 0..1.
EPSILON = 1e-6

# Document keys that this script reads, used to report the ones it cannot carry.
CARRIED = {"mapping", "play", "name"}


def is_number(value):
    """Return whether a value is a finite number, refusing booleans and texts."""
    if isinstance(value, bool) or not isinstance(value, (int, float)):
        return False
    return math.isfinite(float(value))


def read_number(value, path):
    """Read a finite number, refusing booleans and anything else."""
    if isinstance(value, bool) or not isinstance(value, (int, float)):
        raise ValueError("{}: expected a number, got {!r}".format(path, value))
    number = float(value)
    if not math.isfinite(number):
        raise ValueError("{}: expected a finite number, got {!r}".format(path, value))
    return number


def read_unit(value, path):
    """Read a number from 0 to 1, the range Lazy Lighting keeps its coordinates in."""
    number = read_number(value, path)
    if number < -EPSILON or number > 1 + EPSILON:
        raise ValueError("{}: expected a number from 0 to 1, got {!r}".format(path, value))
    return min(1.0, max(0.0, number))


def read_point(point, path, width, height):
    """Read one corner of a quad, in pixels over the output."""
    if not isinstance(point, dict):
        raise ValueError("{}: expected an object".format(path))
    x = read_unit(point.get("x"), path + ".x")
    y = read_unit(point.get("y"), path + ".y")
    return [round(x * width, 3), round(y * height, 3)]


def read_shapes(mapping, width, height):
    """Read every warp view, by identifier, as four corners in pixels."""
    views = mapping.get("warpViews")
    if not isinstance(views, list):
        raise ValueError("mapping.warpViews: expected an array")

    shapes = {}
    for index, view in enumerate(views):
        path = "mapping.warpViews[{}]".format(index)
        if not isinstance(view, dict):
            raise ValueError("{}: expected an object".format(path))
        identifier = view.get("warpID")
        if not isinstance(identifier, str) or not identifier:
            raise ValueError("{}.warpID: expected a non-empty text".format(path))
        if identifier in shapes:
            raise ValueError("{}.warpID: two shapes use the identifier {!r}".format(path, identifier))
        points = view.get("points")
        if not isinstance(points, list) or len(points) != 4:
            raise ValueError("{}.points: expected four points".format(path))
        shapes[identifier] = {
            "vertices": [read_point(point, "{}.points[{}]".format(path, i), width, height)
                         for i, point in enumerate(points)],
            "visible": view.get("isVisible", True) is not False,
            "path": path,
            "view": view,
        }
    return shapes


def read_visual(source, path):
    """Read the kind, the name and the file suffix of a slot input."""
    if not isinstance(source, dict):
        raise ValueError("{}.input: expected an object".format(path))
    kind = source.get("kind")
    if not isinstance(kind, str) or not kind:
        raise ValueError("{}.input.kind: expected a non-empty text".format(path))
    name = source.get("name", "")
    if not isinstance(name, str):
        raise ValueError("{}.input.name: expected a text".format(path))
    extension = source.get("ext", "")
    if not isinstance(extension, str):
        raise ValueError("{}.input.ext: expected a text".format(path))
    return kind, name, extension


def media_name(name, kind, extension):
    """Return the file name of a visual, using the suffix the document records."""
    if "." in name:
        return name
    if extension:
        return "{}.{}".format(name, extension.lstrip("."))
    if kind == "video":
        return name + ".mp4"
    return name


def make_source(identifier, kind, name, extension, notes):
    """Make the MapMap source of one Lazy Lighting visual."""
    source = {"id": identifier, "type": TYPES[kind], "locked": False, "opacity": 1}
    if kind == "shader":
        notes.append(
            "visual {!r} is a Lazy Lighting shader: written as a plain colour, those shaders "
            "being the application's own compiled metal library".format(name))
        return source
    if kind in MEDIA_KINDS and name:
        source["uri"] = media_name(name, kind, extension)
        notes.append(
            "visual {!r} names a file that the project does not hold: put it next to the "
            "project, or MapMap asks for it when the project opens".format(source["uri"]))
    return source


def make_mesh(vertices):
    """Make the 2 by 2 mesh that MapMap uses as an output or an input shape."""
    return {
        "type": MESH,
        "locked": False,
        "n_columns": 2,
        "n_rows": 2,
        "vertices": vertices,
    }


def mesh_vertices(corners):
    """Turn four corners, clockwise from the top left, into the row major order of a mesh."""
    top_left, top_right, bottom_right, bottom_left = corners
    return [top_left, top_right, bottom_left, bottom_right]


def source_vertices(width, height):
    """Make the four corners of an input shape that shows the whole of a source."""
    return [[0, 0], [width, 0], [0, height], [width, height]]


def make_layer(identifier, source_id, shape, depth, opacity, size):
    """Make the MapMap texture layer that shows a source on one shape."""
    source_width, source_height = size
    return {
        "id": identifier,
        "type": TEXTURE_LAYER,
        "locked": False,
        "opacity": opacity,
        "visible": shape["visible"],
        "depth": depth,
        "source_id": source_id,
        "destination": make_mesh(mesh_vertices(shape["vertices"])),
        "source": make_mesh(source_vertices(source_width, source_height)),
    }


def note_slot(slot, path, notes):
    """Report what a slot holds that this conversion does not translate."""
    if slot.get("fxStack"):
        names = [str(fx.get("name", fx)) if isinstance(fx, dict) else str(fx)
                 for fx in slot["fxStack"]]
        notes.append("{}: effect stack not translated: {}".format(path, ", ".join(names)))
    if slot.get("maskWarpIDs"):
        notes.append("{}: {} masked shape(s) left out, the layer fills its shape "
                     "as it is".format(path, len(slot["maskWarpIDs"])))
    rect = slot.get("cropRect")
    if isinstance(rect, dict):
        rect_width = rect.get("w", 1)
        rect_height = rect.get("h", 1)
        moved = any(is_number(rect.get(key)) and abs(float(rect.get(key))) > EPSILON
                    for key in ("x", "y"))
        trimmed = not is_number(rect_width) or not is_number(rect_height) \
            or float(rect_width) < 1 - EPSILON or float(rect_height) < 1 - EPSILON
        if moved or trimmed:
            notes.append("{}: crop rectangle not translated: x={} y={} w={} h={}; set it on the "
                         "input shape of the layer by hand".format(
                             path, rect.get("x"), rect.get("y"), rect_width, rect_height))
    if slot.get("borderGlowEnabled"):
        notes.append("{}: border glow left out".format(path))
    if slot.get("fillViewEnabled"):
        notes.append("{}: fill view left out".format(path))
    if slot.get("isBankActive"):
        notes.append("{}: the visual bank left out".format(path))
    if slot.get("maskInverse"):
        notes.append("{}: mask inversion left out".format(path))


def note_shape(shape, notes):
    """Report what a shape holds that this conversion does not carry."""
    view = shape["view"]
    path = shape["path"]
    if view.get("isSphere"):
        notes.append("{}.isSphere: the sphere warp left out".format(path))
    radius = view.get("cornerRadius")
    if isinstance(radius, (int, float)) and not isinstance(radius, bool) and radius > 0:
        notes.append("{}.cornerRadius: rounded corners left out".format(path))
    if view.get("kind") not in (None, "quad"):
        notes.append("{}.kind: shape {!r} written as a flat mesh".format(path, view.get("kind")))


def convert(document, width=1920, height=1080, manifest=None):
    """Convert one Lazy Lighting document, returning a MapMap project and notes.

    `manifest` is the preset catalogue of the application, or None: when it is
    given, the notes say whether the preset is Pro-gated.
    """
    if not isinstance(document, dict):
        raise ValueError("expected a Lazy Lighting .mapping.json document")
    if isinstance(width, bool) or isinstance(height, bool) or \
            not isinstance(width, int) or not isinstance(height, int) or width <= 0 or height <= 0:
        raise ValueError("output resolution: expected two positive integers")

    mapping = document.get("mapping")
    if not isinstance(mapping, dict):
        raise ValueError("mapping: expected an object")
    shapes = read_shapes(mapping, width, height)

    play = document.get("play")
    if not isinstance(play, dict):
        raise ValueError("play: expected an object")
    slots = play.get("slots")
    if not isinstance(slots, list):
        raise ValueError("play.slots: expected an array")

    notes = []
    if mapping.get("canvasRect"):
        notes.append("mapping.canvasRect: the canvas rectangle left out, MapMap draws over its "
                     "whole output")

    sources = []
    sizes = {}
    seen = {}
    reported = set()
    pending = []
    for index, slot in enumerate(slots):
        path = "play.slots[{}]".format(index)
        if not isinstance(slot, dict):
            raise ValueError("{}: expected an object".format(path))

        kind, name, extension = read_visual(slot.get("input"), path)
        if kind not in TYPES:
            raise ValueError("{}.input.kind: unknown kind {!r}".format(path, kind))

        opacity = read_unit(slot.get("opacity", 1), path + ".opacity")
        note_slot(slot, path, notes)

        identifiers = slot.get("selectedWarpIDs")
        if not isinstance(identifiers, list) or not identifiers:
            notes.append("{}: no selected shape, the visual is left out".format(path))
            continue

        visual = (kind, name)
        if visual not in seen:
            identifier = len(sources) + 1
            seen[visual] = identifier
            sizes[identifier] = SIZES[TYPES[kind]]
            sources.append(make_source(identifier, kind, name, extension, notes))
        source_id = seen[visual]

        for warp_id in identifiers:
            shape = shapes.get(warp_id)
            if shape is None:
                notes.append("{}: shape {!r} is not one of the warp views, left out".format(
                    path, warp_id))
                continue
            if warp_id not in reported:
                reported.add(warp_id)
                note_shape(shape, notes)
            pending.append((source_id, shape, opacity))

    # MapMap draws its first layer at the front, Lazy Lighting its first slot at the back.
    pending.reverse()
    layers = [make_layer(number + 1, source_id, shape, number, opacity, sizes[source_id])
              for number, (source_id, shape, opacity) in enumerate(pending)]

    if manifest is not None:
        note = describe_tier(manifest, document.get("name"))
        if note:
            notes.append(note)

    for key in sorted(set(document) - CARRIED):
        notes.append("{}: left out, MapMap has no equivalent".format(key))

    project = {
        "version": FORMAT_VERSION,
        "output_resolution": {"width": width, "height": height},
        "sources": sources,
        "layers": layers,
    }
    return project, notes


def read_manifest(path):
    """Read the preset catalogue of Lazy Lighting, by preset identifier."""
    with Path(path).open(encoding="utf-8-sig") as source:
        manifest = json.load(source)
    if not isinstance(manifest, dict) or manifest.get("version") != 1:
        raise ValueError("{}: expected a version 1 preset manifest".format(path))
    categories = manifest.get("categories")
    if not isinstance(categories, list):
        raise ValueError("{}: categories: expected an array".format(path))
    presets = {}
    for category in categories:
        if not isinstance(category, dict) or not isinstance(category.get("presets"), list):
            raise ValueError("{}: categories[].presets: expected an array".format(path))
        for preset in category["presets"]:
            if isinstance(preset, dict) and isinstance(preset.get("id"), str):
                presets[preset["id"]] = preset
    return presets


def describe_tier(manifest, name):
    """Say whether the preset of the given name is Pro-gated, or None when unknown."""
    if not isinstance(name, str):
        return None
    for identifier, preset in manifest.items():
        labels = preset.get("name")
        english = labels.get("en") if isinstance(labels, dict) else None
        if english == name or identifier == name:
            return "the preset {!r} is {}-gated in Lazy Lighting".format(
                name, "Pro" if preset.get("isPro") else "free")
    return None


def output_path(path):
    """Return the sibling project file of a document, never the document itself."""
    stem = path.stem
    if stem.endswith(".mapping"):
        stem = stem[:-len(".mapping")]
    return path.with_name(stem + "-mapmap.mmp")


def convert_file(path, width=1920, height=1080, manifest=None):
    """Convert one document into a sibling project, preserving the original."""
    with path.open(encoding="utf-8-sig") as source:
        document = json.load(source)
    project, notes = convert(document, width, height, manifest)
    output = output_path(path)
    data = json.dumps(project, ensure_ascii=False, indent=4, sort_keys=True, allow_nan=False) + "\n"
    with output.open("xb") as target:
        try:
            target.write(data.encode("utf-8"))
            target.flush()
        except (OSError, UnicodeError):
            target.close()
            output.unlink()
            raise
    return output, project, notes


def main():
    """Convert each given document and report a failing exit status if any failed."""
    parser = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("documents", nargs="+", type=Path)
    parser.add_argument("--width", type=int, default=1920, help="width of the output in pixels")
    parser.add_argument("--height", type=int, default=1080, help="height of the output in pixels")
    parser.add_argument("--manifest", type=Path, default=None,
                        help="the preset-manifest.json of Lazy Lighting, to report the Pro tier")
    parser.add_argument("--stdout", action="store_true", help="print the project, write nothing")
    options = parser.parse_args()

    try:
        manifest = read_manifest(options.manifest) if options.manifest else None
    except (ValueError, OSError) as error:
        print("{}: {}".format(options.manifest, error), file=sys.stderr)
        return 1

    success = True
    for document in options.documents:
        try:
            if options.stdout:
                with document.open(encoding="utf-8-sig") as source:
                    project, notes = convert(json.load(source), options.width, options.height,
                                             manifest)
                for note in notes:
                    print("{}: {}".format(document, note), file=sys.stderr)
                print(json.dumps(project, ensure_ascii=False, indent=4, sort_keys=True,
                                 allow_nan=False))
            else:
                output, project, notes = convert_file(
                    document, options.width, options.height, manifest)
                for note in notes:
                    print("{}: {}".format(document, note), file=sys.stderr)
                print("{} -> {} ({} sources, {} layers)".format(
                    document, output, len(project["sources"]), len(project["layers"])))
        except (ValueError, OSError) as error:
            print("{}: {}".format(document, error), file=sys.stderr)
            success = False
    return 0 if success else 1


if __name__ == "__main__":
    sys.exit(main())

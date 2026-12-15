"""Reproduce the launcher, splash, and in-app mark from assets/logo_app.png."""

import argparse
from io import BytesIO
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageOps

ROOT = Path(__file__).resolve().parents[1]
RES = ROOT / "android/app/src/main/res"
LANCZOS = Image.Resampling.LANCZOS
DENSITIES = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}


def centered(mark, size, inset_size):
    canvas = Image.new("RGBA", (size, size))
    mark = ImageOps.contain(mark, (inset_size, inset_size), LANCZOS)
    canvas.alpha_composite(mark, ((size - mark.width) // 2, (size - mark.height) // 2))
    return canvas


def round_icon(mark):
    mask = Image.new("L", mark.size)
    ImageDraw.Draw(mask).ellipse((2, 2, mark.width - 3, mark.height - 3), fill=255)
    result = mark.copy()
    result.putalpha(ImageChops.multiply(mask, mark.getchannel("A")))
    return result


def monochrome(mark):
    # Isolate the original three ticks and tracks within their existing rows.
    # Color saturation removes most of the cyan frame and gold diagonal.
    alpha = Image.new("L", mark.size)
    width = mark.width
    for left, top, right, bottom in [
        (.250, .303, .361, .390), (.401, .324, .732, .392),
        (.250, .457, .361, .545), (.400, .474, .755, .546),
        (.250, .616, .361, .701), (.400, .632, .754, .698),
    ]:
        box = tuple(round(v * width) for v in (left, top, right, bottom))
        red, green, blue, _ = mark.crop(box).split()
        light = ImageChops.darker(ImageChops.darker(red, green), blue)
        outline = light.point(lambda v: 255 if v >= 160 else 0)
        outline = outline.filter(ImageFilter.MaxFilter(7)).filter(ImageFilter.MinFilter(7))
        outline = ImageOps.expand(outline, border=2)
        ImageDraw.floodfill(outline, (0, 0), 127)
        filled = outline.point(lambda v: 0 if v == 127 else 255)
        alpha.paste(filled.crop((2, 2, filled.width - 2, filled.height - 2)), box[:2])
    white = Image.new("RGBA", mark.size, "white")
    white.putalpha(alpha)
    return white.crop((round(width * .218), round(width * .218),
                       round(width * .782), round(width * .782)))


def files(source):
    # The source contains a square badge. Crop its glowing inner board for
    # Android's layered viewport and leave the outer area to the native mask.
    w = source.width
    board = source.crop(tuple(round(w * v) for v in (.146, .161, .854, .863)))
    corners = Image.new("L", board.size)
    ImageDraw.Draw(corners).rounded_rectangle(
        (0, 0, board.width - 1, board.height - 1), radius=round(w * .106), fill=255,
    )
    board.putalpha(ImageChops.multiply(board.getchannel("A"), corners))
    themed = monochrome(source)
    yield ROOT / "assets/brand/gleamlist_mark.png", centered(source, 192, 192)
    for density, multiplier in DENSITIES.items():
        mipmap = RES / f"mipmap-{density}"
        drawable = RES / f"drawable-{density}"
        legacy = round(48 * multiplier)
        layer = round(108 * multiplier)
        foreground = round(65 * multiplier)
        yield mipmap / "ic_launcher.png", centered(source, legacy, legacy)
        yield mipmap / "ic_launcher_round.png", centered(round_icon(source), legacy, legacy)
        yield drawable / "gleamlist_adaptive.png", centered(board, layer, foreground)
        yield drawable / "gleamlist_monochrome.png", centered(themed, layer, foreground)
        launch = round(96 * multiplier)
        yield drawable / "gleamlist_launch.png", centered(source, launch, launch)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    original = Image.open(ROOT / "assets/logo_app.png").convert("RGBA")
    source = ImageOps.fit(original, (original.width, original.width), LANCZOS)
    for target, bitmap in files(source):
        created = BytesIO()
        bitmap.save(created, "PNG", optimize=True)
        if args.check:
            if not target.is_file() or target.read_bytes() != created.getvalue():
                raise SystemExit(f"Out of date: {target.relative_to(ROOT)}")
        else:
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_bytes(created.getvalue())


if __name__ == "__main__":
    main()

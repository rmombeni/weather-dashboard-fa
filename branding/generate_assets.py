#!/usr/bin/env python3
"""Generate the HavaShenasab brand assets.

The script is intentionally dependency-light (Pillow + numpy) so the whole
identity can be regenerated from source on any machine:

    python3 branding/generate_assets.py

It writes launcher icons, adaptive icon layers, native splash art, store
graphics and the in-app logo used by Flutter.
"""

from __future__ import annotations

import math
import os
from pathlib import Path

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

try:
    import arabic_reshaper
    from bidi.algorithm import get_display
except Exception:  # pragma: no cover - optional text shaping
    arabic_reshaper = None
    get_display = None

ROOT = Path(__file__).resolve().parent.parent
FONT_DIR = ROOT / "app" / "assets" / "fonts"
RES = ROOT / "app" / "android_overrides" / "res"
BRAND = ROOT / "branding"
STORE = ROOT / "store"
DOCS = ROOT / "docs"
APP_ASSETS = ROOT / "app" / "assets" / "branding"

# Brand palette
VIOLET = (124, 92, 255)
VIOLET_LIGHT = (155, 123, 255)
INDIGO = (75, 47, 179)
DEEP = (34, 20, 71)
GOLD = (245, 158, 11)
GOLD_LIGHT = (255, 225, 138)
CYAN = (126, 226, 255)
WHITE = (255, 255, 255)
LAVENDER = (233, 226, 255)

SS = 2  # supersampling factor


_GLYPH_CACHE: dict[tuple[int, bool], Image.Image] = {}
_BG_CACHE: dict[int, Image.Image] = {}
_MASTER = 2048


def rgb(value: tuple[int, int, int], alpha: int = 255) -> tuple[int, int, int, int]:
    return (*value, alpha)


def mix(a: tuple[int, int, int], b: tuple[int, int, int], t: float) -> tuple[int, int, int]:
    return tuple(int(round(a[i] + (b[i] - a[i]) * t)) for i in range(3))


def linear_gradient(
    size: int,
    start: tuple[int, int, int],
    end: tuple[int, int, int],
    angle: float = 45.0,
) -> Image.Image:
    """Return a diagonal linear gradient as RGBA."""
    w = h = size
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    rad = math.radians(angle)
    dx, dy = math.cos(rad), math.sin(rad)
    proj = xx * dx + yy * dy
    proj -= proj.min()
    proj /= max(proj.max(), 1e-6)
    arr = np.zeros((h, w, 4), dtype=np.uint8)
    for i in range(3):
        arr[..., i] = (start[i] + (end[i] - start[i]) * proj).astype(np.uint8)
    arr[..., 3] = 255
    return Image.fromarray(arr, "RGBA")


def radial_glow(
    size: int,
    center: tuple[float, float],
    radius: float,
    color: tuple[int, int, int],
    alpha: int,
) -> Image.Image:
    w = h = size
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    dist = np.sqrt((xx - center[0]) ** 2 + (yy - center[1]) ** 2)
    t = np.clip(1.0 - dist / max(radius, 1e-6), 0.0, 1.0)
    t = t * t * (3 - 2 * t)
    arr = np.zeros((h, w, 4), dtype=np.uint8)
    arr[..., 0] = color[0]
    arr[..., 1] = color[1]
    arr[..., 2] = color[2]
    arr[..., 3] = (t * alpha).astype(np.uint8)
    return Image.fromarray(arr, "RGBA")


def rounded_mask(size: int, radius: float) -> Image.Image:
    mask = Image.new("L", (size, size), 0)
    draw = ImageDraw.Draw(mask)
    draw.rounded_rectangle((0, 0, size - 1, size - 1), radius=radius, fill=255)
    return mask


def capsule(
    draw: ImageDraw.ImageDraw,
    p1: tuple[float, float],
    p2: tuple[float, float],
    width: float,
    fill,
) -> None:
    draw.line([p1, p2], fill=fill, width=int(round(width)))
    r = width / 2
    for x, y in (p1, p2):
        draw.ellipse((x - r, y - r, x + r, y + r), fill=fill)


def cloud_mask(size: int, mono: bool = False) -> Image.Image:
    mask = Image.new("L", (size, size), 0)
    d = ImageDraw.Draw(mask)
    n = float(size)
    # Three lobes + a rounded base form a friendly, geometric cloud.
    d.ellipse((0.428 * n, 0.418 * n, 0.732 * n, 0.722 * n), fill=255)
    d.ellipse((0.318 * n, 0.505 * n, 0.560 * n, 0.747 * n), fill=255)
    d.ellipse((0.585 * n, 0.512 * n, 0.790 * n, 0.717 * n), fill=255)
    d.rounded_rectangle(
        (0.300 * n, 0.565 * n, 0.795 * n, 0.735 * n),
        radius=0.085 * n,
        fill=255,
    )
    return mask


def sun_mask(size: int) -> Image.Image:
    mask = Image.new("L", (size, size), 0)
    d = ImageDraw.Draw(mask)
    n = float(size)
    d.ellipse((0.235 * n, 0.230 * n, 0.495 * n, 0.490 * n), fill=255)
    return mask


def draw_glyph(size: int, mono: bool = False) -> Image.Image:
    """Render the HavaShenasab mark on a transparent square canvas."""
    key = (size, mono)
    cached = _GLYPH_CACHE.get(key)
    if cached is not None:
        return cached.copy()
    if size != _MASTER:
        master = draw_glyph(_MASTER, mono=mono)
        out = master.resize((size, size), Image.Resampling.LANCZOS)
        _GLYPH_CACHE[key] = out
        return out.copy()
    n = size
    img = Image.new("RGBA", (n, n), (0, 0, 0, 0))

    # Sun rays (behind the disc and cloud)
    rays = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    rd = ImageDraw.Draw(rays)
    cx, cy = 0.365 * n, 0.360 * n
    ray_color = WHITE if mono else GOLD_LIGHT
    for i in range(8):
        if i in (3, 4):
            continue
        angle = math.radians(-90 + i * 45)
        inner = 0.152 * n
        outer = 0.222 * n
        p1 = (cx + math.cos(angle) * inner, cy + math.sin(angle) * inner)
        p2 = (cx + math.cos(angle) * outer, cy + math.sin(angle) * outer)
        capsule(rd, p1, p2, 0.028 * n, rgb(ray_color))
    img = Image.alpha_composite(img, rays)

    # Warm glow behind the sun
    if not mono:
        glow = radial_glow(
            n,
            (cx, cy),
            radius=0.255 * n,
            color=(255, 214, 138),
            alpha=95,
        )
        img = Image.alpha_composite(img, glow)

    # Sun disc
    disc_mask = sun_mask(n)
    if mono:
        disc = Image.new("RGBA", (n, n), rgb(WHITE))
    else:
        disc = linear_gradient(n, GOLD_LIGHT, GOLD, angle=70)
    img = Image.composite(disc, img, disc_mask)

    # Cloud shadow for depth
    cm = cloud_mask(n, mono)
    shadow = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    shadow.putalpha(cm.filter(ImageFilter.GaussianBlur(0.018 * n)))
    shadow = Image.composite(
        Image.new("RGBA", (n, n), rgb((52, 30, 118), 82)),
        Image.new("RGBA", (n, n), (0, 0, 0, 0)),
        shadow.getchannel("A"),
    )
    shadow = ImageChops.offset(shadow, 0, int(0.020 * n))
    img = Image.alpha_composite(img, shadow)

    # Cloud body
    if mono:
        cloud = Image.new("RGBA", (n, n), rgb(WHITE))
    else:
        cloud = linear_gradient(n, WHITE, LAVENDER, angle=90)
    img = Image.composite(cloud, img, cm)

    # Wind streaks
    wind = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    wd = ImageDraw.Draw(wind)
    capsule(wd, (0.405 * n, 0.772 * n), (0.690 * n, 0.772 * n), 0.033 * n, rgb(WHITE, 235))
    capsule(
        wd,
        (0.480 * n, 0.826 * n),
        (0.620 * n, 0.826 * n),
        0.029 * n,
        rgb(WHITE if mono else CYAN, 245),
    )
    img = Image.alpha_composite(img, wind)

    if mono:
        # Carve a transparent gap around the cloud so the silhouette keeps its
        # internal shape when the system tints it.
        stroke = max(3, int(0.012 * n))
        dilated = cm.filter(ImageFilter.MaxFilter(stroke * 2 + 1))
        ring = ImageChops.subtract(dilated, cm)
        alpha = img.getchannel("A")
        alpha = ImageChops.subtract(alpha, ring)
        img.putalpha(alpha)

    # Trim to the artwork bounds, then center on a square canvas.
    bbox = img.getbbox()
    if bbox:
        img = img.crop(bbox)
        side = max(img.width, img.height)
        square = Image.new("RGBA", (side, side), (0, 0, 0, 0))
        square.paste(img, ((side - img.width) // 2, (side - img.height) // 2))
        img = square
    _GLYPH_CACHE[key] = img
    return img.copy()


def fit_art(art: Image.Image, canvas: int, fraction: float) -> Image.Image:
    target = int(canvas * fraction)
    scale = target / max(art.width, art.height)
    resized = art.resize(
        (max(1, int(art.width * scale)), max(1, int(art.height * scale))),
        Image.Resampling.LANCZOS,
    )
    out = Image.new("RGBA", (canvas, canvas), (0, 0, 0, 0))
    out.paste(resized, ((canvas - resized.width) // 2, (canvas - resized.height) // 2), resized)
    return out


def icon_background(size: int) -> Image.Image:
    cached = _BG_CACHE.get(size)
    if cached is not None:
        return cached.copy()
    img = linear_gradient(size, VIOLET_LIGHT, INDIGO, angle=45)
    img = Image.alpha_composite(
        img,
        radial_glow(size, (0.16 * size, 0.10 * size), 0.72 * size, (255, 255, 255), 64),
    )
    img = Image.alpha_composite(
        img,
        radial_glow(size, (0.92 * size, 0.92 * size), 0.55 * size, (94, 234, 255), 30),
    )
    # Soft diagonal glass streak
    streak = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    sd = ImageDraw.Draw(streak)
    sd.polygon(
        [
            (0.55 * size, 0),
            (0.82 * size, 0),
            (0.36 * size, size),
            (0.12 * size, size),
        ],
        fill=(255, 255, 255, 16),
    )
    out = Image.alpha_composite(img, streak)
    _BG_CACHE[size] = out
    return out.copy()


def make_app_icon(size: int, *, rounded: bool, fraction: float = 0.68) -> Image.Image:
    canvas = max(size * SS, 512)
    bg = icon_background(canvas)
    art = draw_glyph(canvas)
    art = fit_art(art, canvas, fraction)
    icon = Image.alpha_composite(bg, art)
    if rounded:
        icon.putalpha(rounded_mask(canvas, 0.225 * canvas))
    # Subtle inner edge highlight
    edge = Image.new("RGBA", (canvas, canvas), (0, 0, 0, 0))
    ed = ImageDraw.Draw(edge)
    ed.rounded_rectangle(
        (2 * SS, 2 * SS, canvas - 2 * SS, canvas - 2 * SS),
        radius=0.225 * canvas if rounded else 0,
        outline=(255, 255, 255, 46),
        width=max(2, SS * 2),
    )
    if rounded:
        edge.putalpha(ImageChops.multiply(edge.getchannel("A"), rounded_mask(canvas, 0.225 * canvas)))
    icon = Image.alpha_composite(icon, edge)
    return icon.resize((size, size), Image.Resampling.LANCZOS)


def make_round_icon(size: int) -> Image.Image:
    canvas = max(size * SS, 512)
    bg = icon_background(canvas)
    art = fit_art(draw_glyph(canvas), canvas, 0.62)
    icon = Image.alpha_composite(bg, art)
    mask = Image.new("L", (canvas, canvas), 0)
    ImageDraw.Draw(mask).ellipse((0, 0, canvas - 1, canvas - 1), fill=255)
    icon.putalpha(mask)
    return icon.resize((size, size), Image.Resampling.LANCZOS)


def make_foreground(size: int, mono: bool = False) -> Image.Image:
    canvas = max(size * SS, 512)
    art = draw_glyph(canvas, mono=mono)
    return fit_art(art, canvas, 0.60).resize((size, size), Image.Resampling.LANCZOS)


def make_splash_logo(size: int, fraction: float = 0.78) -> Image.Image:
    canvas = max(size * SS, 512)
    art = draw_glyph(canvas)
    art = fit_art(art, canvas, fraction)
    glow = Image.new("RGBA", (canvas, canvas), (0, 0, 0, 0))
    glow.paste(art, (0, 0), art)
    glow = glow.filter(ImageFilter.GaussianBlur(0.012 * canvas))
    glow.putalpha(glow.getchannel("A").point(lambda v: int(v * 0.38)))
    out = Image.alpha_composite(glow, art)
    return out.resize((size, size), Image.Resampling.LANCZOS)


def save(img: Image.Image, path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    img.save(path, optimize=True)
    print("wrote", path.relative_to(ROOT), flush=True)


def load_font(name: str, size: int) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(str(FONT_DIR / name), size)


def fa(text: str) -> str:
    if arabic_reshaper is None or get_display is None:
        return text
    return get_display(arabic_reshaper.reshape(text))


def draw_rtl(
    draw: ImageDraw.ImageDraw,
    xy: tuple[float, float],
    text: str,
    font: ImageFont.FreeTypeFont,
    fill,
    *,
    anchor: str = "ra",
) -> None:
    draw.text(xy, fa(text), font=font, fill=fill, anchor=anchor)


def make_feature(width: int, height: int) -> Image.Image:
    scale = 2
    w, h = width * scale, height * scale
    img = linear_gradient(max(w, h), VIOLET_LIGHT, INDIGO, angle=35).resize((w, h))
    img = Image.alpha_composite(
        img,
        radial_glow(max(w, h), (0.18 * w, 0.12 * h), 0.75 * w, (255, 255, 255), 58).resize((w, h)),
    )
    img = Image.alpha_composite(
        img,
        radial_glow(max(w, h), (0.90 * w, 0.92 * h), 0.62 * w, (94, 234, 255), 34).resize((w, h)),
    )

    # Decorative rings
    deco = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    dd = ImageDraw.Draw(deco)
    dd.ellipse((-0.18 * w, 0.55 * h, 0.30 * w, 1.35 * h), outline=(255, 255, 255, 20), width=3 * scale)
    dd.ellipse((0.78 * w, -0.45 * h, 1.25 * w, 0.32 * h), outline=(255, 255, 255, 18), width=3 * scale)
    img = Image.alpha_composite(img, deco)

    # Glass tile with the mark
    tile = int(0.56 * h)
    tile_x = int(0.055 * w)
    tile_y = (h - tile) // 2
    glass = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glass)
    gd.rounded_rectangle(
        (tile_x, tile_y, tile_x + tile, tile_y + tile),
        radius=int(tile * 0.26),
        fill=(255, 255, 255, 26),
        outline=(255, 255, 255, 46),
        width=2 * scale,
    )
    img = Image.alpha_composite(img, glass)
    mark = make_splash_logo(tile, fraction=0.72)
    img.alpha_composite(mark, (tile_x, tile_y))

    text_x = int(0.955 * w)
    name_size = int(0.175 * h)
    tag_size = int(0.068 * h)
    small_size = int(0.046 * h)
    name_font = load_font("Vazirmatn-Black.ttf", name_size)
    tag_font = load_font("Vazirmatn-Medium.ttf", tag_size)
    small_font = load_font("Vazirmatn-Medium.ttf", small_size)

    draw_rtl(
        ImageDraw.Draw(img),
        (text_x, int(0.20 * h)),
        "هواشناسب",
        name_font,
        rgb(WHITE),
    )
    draw_rtl(
        ImageDraw.Draw(img),
        (text_x, int(0.45 * h)),
        "هوای امروز، فردا و ۷ روز آینده",
        tag_font,
        rgb(WHITE, 225),
    )
    draw_rtl(
        ImageDraw.Draw(img),
        (text_x, int(0.61 * h)),
        "پیش‌بینی ساعتی  •  تاریخ شمسی  •  تم روشن و تیره",
        small_font,
        rgb(WHITE, 190),
    )

    # English lockup
    eng_font = load_font("Vazirmatn-Bold.ttf", int(0.042 * h))
    d = ImageDraw.Draw(img)
    d.text(
        (text_x, int(0.80 * h)),
        "H A V A S H E N A S A B",
        font=eng_font,
        fill=rgb(WHITE, 170),
        anchor="ra",
    )
    return img.resize((width, height), Image.Resampling.LANCZOS)


def main() -> None:
    for directory in (BRAND, STORE, DOCS, APP_ASSETS):
        directory.mkdir(parents=True, exist_ok=True)

    # Master artwork
    logo = make_app_icon(1024, rounded=True)
    save(logo, BRAND / "logo_1024.png")
    save(logo, APP_ASSETS / "logo.png")
    save(make_app_icon(512, rounded=False), STORE / "icon-512.png")
    save(make_app_icon(512, rounded=False), DOCS / "icon-512.png")
    save(make_app_icon(1024, rounded=False), BRAND / "icon_square_1024.png")
    save(make_splash_logo(1024), BRAND / "logo_mark_1024.png")
    save(make_splash_logo(1024), APP_ASSETS / "logo_mark.png")
    save(make_foreground(1024, mono=True), BRAND / "logo_monochrome_1024.png")
    save(make_splash_logo(512, fraction=0.9), APP_ASSETS / "splash_logo.png")

    # Android legacy launcher icons
    legacy = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}
    for density, size in legacy.items():
        folder = RES / f"mipmap-{density}"
        save(make_app_icon(size, rounded=True), folder / "ic_launcher.png")
        save(make_round_icon(size), folder / "ic_launcher_round.png")
    adaptive = {"mdpi": 108, "hdpi": 162, "xhdpi": 216, "xxhdpi": 324, "xxxhdpi": 432}
    for density, size in adaptive.items():
        folder = RES / f"mipmap-{density}"
        save(make_foreground(size), folder / "ic_launcher_foreground.png")
        save(make_foreground(size, mono=True), folder / "ic_launcher_monochrome.png")

    # Splash art: pre-Android-12 bitmap and Android 12+ large icon
    splash_sizes = {"mdpi": 96, "hdpi": 144, "xhdpi": 192, "xxhdpi": 288, "xxxhdpi": 384}
    for density, size in splash_sizes.items():
        save(make_splash_logo(size), RES / f"drawable-{density}" / "splash_logo.png")
    save(make_splash_logo(1152, fraction=0.72), RES / "drawable-xxxhdpi" / "splash_icon.png")

    # Store graphics
    save(make_feature(1024, 500), STORE / "feature-graphic-1024x500.png")
    save(make_feature(1024, 500), DOCS / "feature-graphic-1024x500.png")
    save(make_feature(720, 288), STORE / "header-720x288.png")
    save(make_feature(1152, 648), STORE / "promo-1152x648.png")


if __name__ == "__main__":
    main()

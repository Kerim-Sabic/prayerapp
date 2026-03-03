from __future__ import annotations

import math
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter


ROOT = Path(__file__).resolve().parents[1]
OUT_DIR = ROOT / "assets" / "branding"

OBSIDIAN = (7, 16, 20, 255)
MIDNIGHT = (10, 23, 29, 255)
BRASS = (216, 171, 96, 255)
JADE = (75, 123, 116, 255)
CLAY = (188, 106, 82, 255)
PARCHMENT = (248, 240, 222, 255)
INK = (17, 27, 33, 255)


def lerp(a: int, b: int, t: float) -> int:
    return round(a + (b - a) * t)


def blend(
    c1: tuple[int, int, int, int], c2: tuple[int, int, int, int], t: float
) -> tuple[int, int, int, int]:
    return tuple(lerp(c1[i], c2[i], t) for i in range(4))


def vertical_background(size: int) -> Image.Image:
    image = Image.new("RGBA", (size, size), OBSIDIAN)
    pixels = image.load()

    for y in range(size):
        t = y / max(1, size - 1)
        row = blend((14, 30, 38, 255), OBSIDIAN, min(1.0, t * 1.1))
        for x in range(size):
            pixels[x, y] = row

    overlay = Image.new("RGBA", (size, size), (0, 0, 0, 0))

    for cx, cy, rx, ry, color, blur in (
        (size * 0.5, size * 0.22, size * 0.28, size * 0.18, (216, 171, 96, 86), size * 0.08),
        (size * 0.2, size * 0.72, size * 0.22, size * 0.18, (75, 123, 116, 58), size * 0.1),
        (size * 0.82, size * 0.84, size * 0.18, size * 0.14, (188, 106, 82, 42), size * 0.09),
    ):
        glow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        draw = ImageDraw.Draw(glow)
        draw.ellipse((cx - rx, cy - ry, cx + rx, cy + ry), fill=color)
        overlay = Image.alpha_composite(
            overlay, glow.filter(ImageFilter.GaussianBlur(radius=blur))
        )

    arch = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(arch)
    line_color = (248, 240, 222, 34)
    brass_line = (216, 171, 96, 42)
    for index, top in enumerate((0.18, 0.3, 0.44, 0.62)):
        inset = size * (0.08 + index * 0.05)
        draw.arc(
            (inset, size * top, size - inset, size * (1.24 - top * 0.45)),
            205,
            335,
            fill=brass_line if index == 1 else line_color,
            width=max(2, size // 180),
        )

    for x in range(size // 14, size, size // 11):
        for y in range(size // 12, size, size // 12):
            if size * 0.16 < x < size * 0.84 and y < size * 0.32:
                continue
            radius = max(1, size // 260)
            draw.ellipse((x - radius, y - radius, x + radius, y + radius), fill=(248, 240, 222, 20))

    vignette = Image.new("L", (size, size), 0)
    vignette_draw = ImageDraw.Draw(vignette)
    vignette_draw.ellipse(
        (-size * 0.18, -size * 0.04, size * 1.18, size * 1.2),
        fill=220,
    )
    vignette = ImageChops.invert(vignette).filter(ImageFilter.GaussianBlur(radius=size * 0.08))
    vignette_rgba = Image.new("RGBA", (size, size), (0, 0, 0, 96))
    overlay = Image.alpha_composite(overlay, Image.composite(vignette_rgba, Image.new("RGBA", (size, size), (0, 0, 0, 0)), vignette))

    return Image.alpha_composite(Image.alpha_composite(image, overlay), arch)


def ring_layer(size: int, monochrome: bool = False) -> Image.Image:
    image = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)
    center = size / 2
    outer = size * 0.365
    brass = (255, 255, 255, 240) if monochrome else BRASS
    parchment = (250, 250, 250, 180) if monochrome else (248, 240, 222, 176)
    draw.ellipse(
        (center - outer, center - outer, center + outer, center + outer),
        outline=brass,
        width=max(12, size // 54),
    )
    draw.ellipse(
        (
            center - outer * 0.86,
            center - outer * 0.86,
            center + outer * 0.86,
            center + outer * 0.86,
        ),
        outline=parchment,
        width=max(5, size // 112),
    )
    return image


def crescent_mask(size: int) -> Image.Image:
    mask = Image.new("L", (size, size), 0)
    draw = ImageDraw.Draw(mask)
    center = size / 2
    draw.ellipse(
        (center - size * 0.12, center - size * 0.24, center + size * 0.12, center + size * 0.02),
        fill=255,
    )
    cutout = Image.new("L", (size, size), 0)
    cutout_draw = ImageDraw.Draw(cutout)
    cutout_draw.ellipse(
        (center - size * 0.02, center - size * 0.235, center + size * 0.18, center + size * 0.02),
        fill=255,
    )
    return ImageChops.subtract(mask, cutout)


def star_points(
    cx: float, cy: float, outer: float, inner: float, points: int = 8
) -> list[tuple[float, float]]:
    result: list[tuple[float, float]] = []
    for index in range(points):
        outer_angle = math.radians(-90 + index * 360 / points)
        inner_angle = math.radians(-90 + (index + 0.5) * 360 / points)
        result.append((cx + math.cos(outer_angle) * outer, cy + math.sin(outer_angle) * outer))
        result.append((cx + math.cos(inner_angle) * inner, cy + math.sin(inner_angle) * inner))
    return result


def mihrab_layer(size: int, monochrome: bool = False) -> Image.Image:
    image = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)
    center = size / 2
    brass = (255, 255, 255, 255) if monochrome else BRASS
    jade = (235, 235, 235, 255) if monochrome else JADE
    parchment = (252, 252, 252, 255) if monochrome else PARCHMENT

    pointed_arch = [
        (center - size * 0.16, center + size * 0.14),
        (center - size * 0.16, center - size * 0.04),
        (center - size * 0.07, center - size * 0.22),
        (center, center - size * 0.3),
        (center + size * 0.07, center - size * 0.22),
        (center + size * 0.16, center - size * 0.04),
        (center + size * 0.16, center + size * 0.14),
    ]
    draw.polygon(pointed_arch, fill=jade)

    draw.rounded_rectangle(
        (center - size * 0.07, center - size * 0.04, center + size * 0.07, center + size * 0.18),
        radius=size * 0.04,
        fill=INK if not monochrome else (40, 40, 40, 255),
    )
    draw.rectangle(
        (center - size * 0.02, center - size * 0.18, center + size * 0.02, center - size * 0.04),
        fill=brass,
    )
    draw.polygon(
        [
            (center - size * 0.045, center - size * 0.18),
            (center, center - size * 0.26),
            (center + size * 0.045, center - size * 0.18),
        ],
        fill=brass,
    )
    draw.polygon(
        star_points(center + size * 0.14, center - size * 0.11, size * 0.042, size * 0.019),
        fill=parchment,
    )
    return image


def brand_mark(size: int, transparent: bool = False, monochrome: bool = False) -> Image.Image:
    base = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    if not transparent:
        base = vertical_background(size)

    ring = ring_layer(size, monochrome=monochrome)
    ring = ring.filter(ImageFilter.GaussianBlur(radius=size * 0.005))
    base = Image.alpha_composite(base, ring)

    crescent = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    crescent_fill = Image.new(
        "RGBA", (size, size), (255, 255, 255, 255) if monochrome else BRASS
    )
    crescent = Image.composite(crescent_fill, crescent, crescent_mask(size))
    base = Image.alpha_composite(base, crescent)

    base = Image.alpha_composite(base, mihrab_layer(size, monochrome=monochrome))

    accents = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(accents)
    accent_color = (235, 235, 235, 210) if monochrome else (248, 240, 222, 170)
    for dx, dy in ((-0.21, -0.16), (0.21, -0.16), (-0.23, 0.2), (0.23, 0.2)):
        r = size * 0.012
        cx = size * 0.5 + size * dx
        cy = size * 0.5 + size * dy
        draw.ellipse((cx - r, cy - r, cx + r, cy + r), fill=accent_color)
    base = Image.alpha_composite(base, accents)
    return base


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    brand_mark(1024).save(OUT_DIR / "launcher_icon.png")
    brand_mark(1024, transparent=True).save(OUT_DIR / "adaptive_foreground.png")
    brand_mark(1024, transparent=True, monochrome=True).save(OUT_DIR / "monochrome_icon.png")
    brand_mark(960, transparent=True).save(OUT_DIR / "splash_icon.png")
    brand_mark(512).save(OUT_DIR / "brand_preview.png")


if __name__ == "__main__":
    main()

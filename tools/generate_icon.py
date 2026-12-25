#!/usr/bin/env python3
"""Generate illustrated Rocket in Space launcher icons for Android and Web.

Requires Pillow (PIL). Renders at 4x supersampling (1024px) for smooth edges.
"""

import math
import os
import random
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(__file__))


def draw_star(draw: ImageDraw.ImageDraw, cx: float, cy: float, r_outer: float, r_inner: float, fill: tuple) -> None:
    pts = []
    for i in range(10):
        ang = -math.pi / 2 + i * math.pi / 5
        r = r_outer if i % 2 == 0 else r_inner
        pts.append((cx + math.cos(ang) * r, cy + math.sin(ang) * r))
    draw.polygon(pts, fill=fill)


def build_master_icon(size: int = 1024) -> Image.Image:
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # Space gradient background (deep indigo to royal violet-blue).
    grad = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    gdraw = ImageDraw.Draw(grad)
    top = (16, 28, 78)
    mid = (36, 56, 134)
    bot = (78, 128, 224)
    for y in range(size):
        t = y / (size - 1)
        if t < 0.55:
            u = t / 0.55
            c = tuple(int(top[i] + (mid[i] - top[i]) * u) for i in range(3)) + (255,)
        else:
            u = (t - 0.55) / 0.45
            c = tuple(int(mid[i] + (bot[i] - mid[i]) * u) for i in range(3)) + (255,)
        gdraw.line([(0, y), (size, y)], fill=c)

    # Rounded square mask for crisp launcher appearance.
    mask = Image.new("L", (size, size), 0)
    mdraw = ImageDraw.Draw(mask)
    mdraw.rounded_rectangle([24, 24, size - 24, size - 24], radius=210, fill=255)
    img.paste(grad, (0, 0), mask)

    # Stars & soft sparkles.
    rng = random.Random(2026)
    star_layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    sdraw = ImageDraw.Draw(star_layer)
    for _ in range(36):
        sx = rng.randint(80, size - 80)
        sy = rng.randint(70, int(size * 0.68))
        sr = rng.randint(6, 15)
        alpha = rng.randint(150, 255)
        sdraw.ellipse([sx - sr, sy - sr, sx + sr, sy + sr], fill=(255, 250, 210, alpha))

    draw_star(sdraw, 195, 240, 44, 19, (255, 228, 94, 255))
    draw_star(sdraw, 830, 190, 36, 16, (255, 245, 160, 255))
    draw_star(sdraw, 820, 460, 28, 12, (168, 232, 255, 255))
    draw_star(sdraw, 170, 520, 26, 11, (255, 190, 220, 255))
    img = Image.alpha_composite(img, star_layer)

    # Curved glowing Earth at bottom.
    earth_layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    edraw = ImageDraw.Draw(earth_layer)
    ecx, ecy, er = size // 2, int(size * 1.44), int(size * 0.72)
    edraw.ellipse([ecx - er - 28, ecy - er - 28, ecx + er + 28, ecy + er + 28], fill=(96, 220, 255, 150))
    earth_layer = earth_layer.filter(ImageFilter.GaussianBlur(18))
    edraw = ImageDraw.Draw(earth_layer)
    edraw.ellipse([ecx - er, ecy - er, ecx + er, ecy + er], fill=(38, 156, 242, 255))
    # Continents (organic overlapping lobes).
    edraw.ellipse([ecx - 340, ecy - er + 32, ecx - 110, ecy - er + 185], fill=(82, 206, 118, 255))
    edraw.ellipse([ecx - 210, ecy - er + 82, ecx - 55, ecy - er + 215], fill=(70, 194, 108, 255))
    edraw.ellipse([ecx + 110, ecy - er + 44, ecx + 340, ecy - er + 205], fill=(82, 206, 118, 255))
    edraw.ellipse([ecx + 190, ecy - er + 120, ecx + 390, ecy - er + 250], fill=(70, 194, 108, 255))
    edraw.ellipse([ecx - 105, ecy - er + 160, ecx + 85, ecy - er + 265], fill=(96, 214, 124, 255))
    # Soft cloud puffs.
    edraw.rounded_rectangle([ecx - 240, ecy - er + 18, ecx - 90, ecy - er + 56], radius=19, fill=(255, 255, 255, 215))
    edraw.ellipse([ecx - 210, ecy - er + 2, ecx - 140, ecy - er + 48], fill=(255, 255, 255, 215))
    edraw.rounded_rectangle([ecx + 120, ecy - er + 92, ecx + 290, ecy - er + 130], radius=19, fill=(255, 255, 255, 205))
    edraw.ellipse([ecx + 165, ecy - er + 76, ecx + 235, ecy - er + 122], fill=(255, 255, 255, 205))

    # Clip Earth cleanly to rounded square.
    earth_masked = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    earth_masked.paste(earth_layer, (0, 0), mask)
    img = Image.alpha_composite(img, earth_masked)

    # Plump storybook rocket rotated slightly toward top-right.
    rocket = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    rdraw = ImageDraw.Draw(rocket)
    cx, cy = size // 2, size // 2 - 42

    # Flame plume behind nozzle.
    rdraw.polygon(
        [(cx - 64, cy + 205), (cx + 64, cy + 205), (cx, cy + 402)],
        fill=(255, 112, 40, 255),
    )
    rdraw.polygon(
        [(cx - 42, cy + 205), (cx + 42, cy + 205), (cx, cy + 345)],
        fill=(255, 214, 58, 255),
    )
    rdraw.polygon(
        [(cx - 22, cy + 205), (cx + 22, cy + 205), (cx, cy + 286)],
        fill=(255, 252, 215, 255),
    )

    # Swept fins (coral red).
    rdraw.polygon([(cx - 98, cy + 72), (cx - 196, cy + 218), (cx - 76, cy + 190)], fill=(255, 86, 78, 255))
    rdraw.polygon([(cx + 98, cy + 72), (cx + 196, cy + 218), (cx + 76, cy + 190)], fill=(255, 86, 78, 255))

    # Nozzle.
    rdraw.polygon([(cx - 56, cy + 175), (cx + 56, cy + 175), (cx + 76, cy + 222), (cx - 76, cy + 222)], fill=(96, 112, 138, 255))

    # Main cream fuselage with soft shading + masked nose cone and yellow stripe.
    body_mask = Image.new("L", (size, size), 0)
    ImageDraw.Draw(body_mask).ellipse([cx - 118, cy - 230, cx + 118, cy + 210], fill=255)
    body = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    b_draw = ImageDraw.Draw(body)
    b_draw.rectangle([cx - 140, cy - 250, cx + 140, cy + 230], fill=(255, 250, 238, 255))
    # Right-side soft shadow for rounded 3D storybook feel.
    b_draw.rectangle([cx + 42, cy - 250, cx + 140, cy + 230], fill=(230, 224, 212, 170))
    # Coral nose cone.
    b_draw.rectangle([cx - 140, cy - 260, cx + 140, cy - 102], fill=(255, 92, 82, 255))
    b_draw.rectangle([cx + 42, cy - 260, cx + 140, cy - 102], fill=(228, 66, 58, 170))
    # Sunny yellow stripe.
    b_draw.rectangle([cx - 140, cy + 114, cx + 140, cy + 150], fill=(255, 214, 58, 255))
    # Apply body mask onto transparent canvas and composite onto rocket.
    clipped_body = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    clipped_body.paste(body, (0, 0), body_mask)
    rocket = Image.alpha_composite(rocket, clipped_body)
    rdraw = ImageDraw.Draw(rocket)

    # Center mini fin in front of lower body.
    rdraw.rounded_rectangle([cx - 18, cy + 122, cx + 18, cy + 230], radius=16, fill=(238, 70, 62, 255))

    # Big cute porthole with sky reflection and smiling little astronaut helmet.
    pr = 68
    pcy = cy - 12
    rdraw.ellipse([cx - pr - 16, pcy - pr - 16, cx + pr + 16, pcy + pr + 16], fill=(56, 118, 224, 255))
    rdraw.ellipse([cx - pr, pcy - pr, cx + pr, pcy + pr], fill=(138, 224, 255, 255))
    # Astronaut face inside porthole.
    rdraw.ellipse([cx - 38, pcy - 22, cx + 38, pcy + 46], fill=(255, 214, 178, 255))
    rdraw.ellipse([cx - 20, pcy - 2, cx - 8, pcy + 12], fill=(40, 44, 62, 255))
    rdraw.ellipse([cx + 8, pcy - 2, cx + 20, pcy + 12], fill=(40, 44, 62, 255))
    rdraw.arc([cx - 18, pcy + 10, cx + 18, pcy + 34], start=10, end=170, fill=(40, 44, 62, 255), width=6)
    # Porthole highlight gloss.
    rdraw.arc([cx - pr + 12, pcy - pr + 12, cx + pr - 12, pcy + pr - 12], start=195, end=255, fill=(255, 255, 255, 220), width=12)

    rocket = rocket.rotate(-22, resample=Image.Resampling.BICUBIC, center=(cx, cy + 20))
    img = Image.alpha_composite(img, rocket)

    # Crisp subtle border around rounded tile.
    border = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    bdraw = ImageDraw.Draw(border)
    bdraw.rounded_rectangle([24, 24, size - 24, size - 24], radius=210, outline=(255, 255, 255, 85), width=14)
    img = Image.alpha_composite(img, border)
    return img


def save_resized(master: Image.Image, rel_path: str, px: int) -> None:
    out_path = os.path.join(ROOT, rel_path)
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    resized = master.resize((px, px), Image.Resampling.LANCZOS)
    resized.save(out_path, "PNG")
    print(f"wrote {rel_path} ({px}x{px})")


def main() -> None:
    master = build_master_icon(1024)
    targets = [
        ("android/app/src/main/res/mipmap-mdpi/ic_launcher.png", 48),
        ("android/app/src/main/res/mipmap-hdpi/ic_launcher.png", 72),
        ("android/app/src/main/res/mipmap-xhdpi/ic_launcher.png", 96),
        ("android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png", 144),
        ("android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png", 192),
        ("web/icons/Icon-192.png", 192),
        ("web/icons/Icon-512.png", 512),
        ("web/icons/Icon-maskable-192.png", 192),
        ("web/icons/Icon-maskable-512.png", 512),
        ("web/favicon.png", 64),
    ]
    for path, px in targets:
        save_resized(master, path, px)


if __name__ == "__main__":
    main()

"""Cut the cat sticker out of its black background and build the 1024x1024 app icon.

Usage: python -I make_app_icon.py <source.jpg> <cutout_out.png> <icon_out.png>
"""
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

SIZE = 1024


def cut_out(src):
    rgb = src.convert("RGB")
    w, h = rgb.size
    arr = np.asarray(rgb).astype(int)
    # 1. Non-black pixels -> 255. The sticker has a white outline, so it is one big connected blob.
    nonblack = (arr.max(axis=2) > 45).astype(np.uint8) * 255
    blob = Image.fromarray(nonblack, "L").copy()
    # 2. Keep only the blob under the image centre (drops the "•••" and home-bar artefacts).
    ImageDraw.floodfill(blob, (w // 2, int(h * 0.55)), 128)
    sticker = (np.asarray(blob) == 128).astype(np.uint8) * 255
    # 3. Fill holes (dark pupils etc.): anything not reachable from the border is part of the sticker.
    outside = Image.fromarray(sticker, "L").copy()
    ImageDraw.floodfill(outside, (0, 0), 100)
    mask = (np.asarray(outside) != 100).astype(np.uint8) * 255
    # 4. Pull the edge in 2px and feather it so no dark fringe from the black background remains.
    m = Image.fromarray(mask, "L").filter(ImageFilter.MinFilter(5)).filter(ImageFilter.GaussianBlur(1.2))
    out = rgb.convert("RGBA")
    out.putalpha(m)
    return out.crop(m.getbbox())


def background():
    y, x = np.mgrid[0:SIZE, 0:SIZE].astype(float)
    # Vertical ocean gradient: light sky blue at the top -> deep ocean blue at the bottom.
    t = y / (SIZE - 1)
    top, bottom = np.array([86, 170, 255]), np.array([11, 61, 145])
    img = top[None, None, :] * (1 - t[..., None]) + bottom[None, None, :] * t[..., None]
    # Soft light halo behind the head.
    d = np.sqrt((x - SIZE * 0.5) ** 2 + (y - SIZE * 0.44) ** 2) / (SIZE * 0.42)
    glow = np.clip(1 - d, 0, 1) ** 1.6 * 0.38
    img = img * (1 - glow[..., None]) + np.array([255, 255, 255])[None, None, :] * glow[..., None]
    return Image.fromarray(img.clip(0, 255).astype(np.uint8), "RGB")


def main():
    src_path, cutout_path, icon_path = sys.argv[1:4]
    cat = cut_out(Image.open(src_path))
    cat.save(cutout_path)

    icon = background()
    target_w = 960
    scale = target_w / cat.width
    cat_s = cat.resize((target_w, round(cat.height * scale)), Image.LANCZOS)
    x = (SIZE - target_w) // 2
    y = SIZE - cat_s.height + 46  # let the flat bottom edge run off the icon

    # Soft drop shadow so the sticker lifts off the blue.
    shadow = Image.new("RGBA", cat_s.size, (6, 30, 80, 0))
    shadow.putalpha(cat_s.getchannel("A").point(lambda a: int(a * 0.45)))
    shadow = shadow.filter(ImageFilter.GaussianBlur(14))
    base = icon.convert("RGBA")
    base.alpha_composite(shadow, (x, y + 14))
    base.alpha_composite(cat_s, (x, y))
    base.convert("RGB").save(icon_path)  # iOS app icons must not have an alpha channel
    print("cutout", cat.size, "icon", base.size, "cat placed at", (x, y), "scaled", cat_s.size)


if __name__ == "__main__":
    main()

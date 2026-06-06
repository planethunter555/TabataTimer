from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont


ROOT = Path("/Users/go/Projects/TabataTimer")
OUT_DIR = ROOT / "IconConcepts"
OUT_DIR.mkdir(exist_ok=True)


PALETTES = {
    "Light": {
        "bg": ((248, 250, 255), (226, 234, 246)),
        "ink": (8, 12, 18, 255),
        "soft": (52, 61, 76, 255),
        "muted": (154, 163, 178, 255),
        "red": (255, 64, 92, 255),
        "blue": (37, 178, 235, 255),
        "gold": (255, 193, 42, 255),
        "white": (255, 255, 255, 255),
        "shadow": (22, 32, 46, 65),
    },
    "Dark": {
        "bg": ((4, 6, 10), (0, 0, 0)),
        "ink": (245, 247, 250, 255),
        "soft": (40, 45, 56, 255),
        "muted": (104, 112, 130, 255),
        "red": (255, 42, 55, 255),
        "blue": (19, 137, 255, 255),
        "gold": (255, 169, 24, 255),
        "white": (255, 255, 255, 255),
        "shadow": (0, 0, 0, 120),
    },
    "Tinted": {
        "bg": ((3, 3, 4), (0, 0, 0)),
        "ink": (250, 250, 252, 255),
        "soft": (42, 42, 46, 255),
        "muted": (142, 142, 148, 255),
        "red": (190, 190, 196, 255),
        "blue": (220, 220, 224, 255),
        "gold": (238, 238, 241, 255),
        "white": (255, 255, 255, 255),
        "shadow": (0, 0, 0, 110),
    },
}


def gradient(size, top, bottom):
    im = Image.new("RGB", (size, size), top)
    draw = ImageDraw.Draw(im)
    for y in range(size):
        t = y / (size - 1)
        col = tuple(int(top[i] * (1 - t) + bottom[i] * t) for i in range(3))
        draw.line((0, y, size, y), fill=col)
    return im.convert("RGBA")


def arc(draw, box, start, end, fill, width):
    draw.arc(box, start=start, end=end, fill=fill, width=width)


def rounded_arc(im, c, r, width, start, end, color, glow_alpha=0):
    size = im.size[0]
    outer = r + width / 2
    inner = r - width / 2
    mask = Image.new("L", im.size, 0)
    md = ImageDraw.Draw(mask)
    md.pieslice((c[0] - outer, c[1] - outer, c[0] + outer, c[1] + outer), start=start, end=end, fill=255)
    md.pieslice((c[0] - inner, c[1] - inner, c[0] + inner, c[1] + inner), start=start - 1, end=end + 1, fill=0)
    for a in (start, end):
        rad = np.deg2rad(a)
        x = c[0] + np.cos(rad) * r
        y = c[1] + np.sin(rad) * r
        md.ellipse((x - width / 2, y - width / 2, x + width / 2, y + width / 2), fill=255)
    if glow_alpha:
        glow_mask = mask.filter(ImageFilter.GaussianBlur(width // 5))
        glow = Image.new("RGBA", im.size, color[:3] + (glow_alpha,))
        glow.putalpha(glow_mask)
        im.alpha_composite(glow)
    layer = Image.new("RGBA", im.size, color)
    layer.putalpha(mask)
    im.alpha_composite(layer)


def add_shadow(im, box, color, blur):
    layer = Image.new("RGBA", im.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    d.ellipse(box, fill=color)
    im.alpha_composite(layer.filter(ImageFilter.GaussianBlur(blur)))


def concept_a(p):
    im = gradient(1024, *p["bg"])
    c = (512, 512)
    add_shadow(im, (160, 150, 864, 890), p["shadow"], 42)
    for s, e, col in [(205, 275, p["red"]), (292, 350, p["soft"]), (10, 58, p["blue"]), (72, 118, p["gold"]), (132, 186, p["soft"])]:
        rounded_arc(im, c, 354, 68, s, e, col, 70)
    d = ImageDraw.Draw(im)
    d.ellipse((226, 226, 798, 798), fill=(3, 5, 9, 255), outline=p["muted"], width=5)
    d.ellipse((452, 452, 572, 572), fill=p["white"])
    d.line((520, 470, 720, 292), fill=p["white"], width=36)
    return im


def concept_b(p):
    im = gradient(1024, *p["bg"])
    d = ImageDraw.Draw(im)
    add_shadow(im, (194, 194, 830, 850), p["shadow"], 44)
    d.rounded_rectangle((440, 118, 584, 194), radius=30, fill=p["soft"])
    d.rounded_rectangle((608, 180, 706, 246), radius=28, fill=p["blue"])
    d.ellipse((210, 190, 814, 794), fill=(3, 5, 9, 255), outline=p["muted"], width=8)
    arc(d, (270, 250, 754, 734), 205, 275, p["red"], 52)
    arc(d, (270, 250, 754, 734), 292, 350, p["blue"], 52)
    arc(d, (270, 250, 754, 734), 66, 118, p["gold"], 52)
    d.ellipse((456, 456, 568, 568), fill=p["white"])
    d.line((512, 512, 680, 384), fill=p["white"], width=34)
    return im


def concept_c(p):
    im = gradient(1024, *p["bg"])
    d = ImageDraw.Draw(im)
    add_shadow(im, (180, 200, 844, 824), p["shadow"], 40)
    d.rounded_rectangle((205, 245, 815, 755), radius=118, fill=(3, 5, 9, 255), outline=p["muted"], width=6)
    x = 258
    widths = [92, 48, 92, 48, 92, 48, 92]
    colors = [p["red"], p["soft"], p["blue"], p["soft"], p["gold"], p["soft"], p["red"]]
    for w, col in zip(widths, colors):
        d.rounded_rectangle((x, 330, x + w, 670), radius=30, fill=col)
        x += w + 18
    d.rounded_rectangle((310, 700, 714, 736), radius=18, fill=p["muted"])
    d.rounded_rectangle((310, 700, 492, 736), radius=18, fill=p["ink"])
    return im


def concept_d(p):
    im = gradient(1024, *p["bg"])
    d = ImageDraw.Draw(im)
    add_shadow(im, (182, 158, 842, 842), p["shadow"], 42)
    d.ellipse((210, 184, 814, 788), fill=(3, 5, 9, 255), outline=p["muted"], width=7)
    for r, col, start in [(255, p["red"], 205), (202, p["blue"], 300), (149, p["gold"], 55)]:
        arc(d, (512 - r, 512 - r, 512 + r, 512 + r), start, start + 72, col, 42)
    d.ellipse((447, 447, 577, 577), fill=p["white"])
    d.line((512, 512, 638, 318), fill=p["white"], width=34)
    return im


def concept_e(p):
    im = gradient(1024, *p["bg"])
    d = ImageDraw.Draw(im)
    add_shadow(im, (192, 190, 832, 824), p["shadow"], 40)
    d.rounded_rectangle((286, 210, 738, 790), radius=226, fill=(3, 5, 9, 255), outline=p["muted"], width=7)
    d.rounded_rectangle((386, 138, 638, 224), radius=38, fill=p["soft"])
    for y, col, w in [(318, p["red"], 332), (444, p["blue"], 260), (570, p["gold"], 188)]:
        d.rounded_rectangle((342, y, 342 + w, y + 72), radius=36, fill=col)
    d.ellipse((452, 684, 572, 804), fill=p["white"])
    return im


CONCEPTS = [
    ("A", "Gauge ring", concept_a),
    ("B", "Stopwatch", concept_b),
    ("C", "Interval bars", concept_c),
    ("D", "Pulse rings", concept_d),
    ("E", "Stack timer", concept_e),
]


def main():
    thumbs = []
    for code, name, fn in CONCEPTS:
        row = []
        for mode, palette in PALETTES.items():
            icon = fn(palette)
            path = OUT_DIR / f"concept-{code}-{mode}.png"
            icon.save(path)
            row.append((mode, icon.resize((256, 256), Image.Resampling.LANCZOS)))
        thumbs.append((code, name, row))

    sheet = Image.new("RGB", (1120, 1580), "#f3f5f8")
    draw = ImageDraw.Draw(sheet)
    try:
        font_big = ImageFont.truetype("/System/Library/Fonts/Supplemental/Arial Bold.ttf", 34)
        font = ImageFont.truetype("/System/Library/Fonts/Supplemental/Arial.ttf", 24)
    except OSError:
        font_big = font = None
    draw.text((40, 28), "TabataTimer Icon Concepts", fill="#111827", font=font_big)
    draw.text((270, 88), "Light", fill="#374151", font=font)
    draw.text((520, 88), "Dark", fill="#374151", font=font)
    draw.text((760, 88), "Tinted", fill="#374151", font=font)
    y = 124
    for code, name, row in thumbs:
        draw.text((40, y + 92), f"{code}. {name}", fill="#111827", font=font_big)
        x = 300
        for _, img in row:
            sheet.paste(img.convert("RGB"), (x, y))
            x += 246
        y += 292
    sheet.save(OUT_DIR / "icon-concepts-sheet.png")


if __name__ == "__main__":
    main()

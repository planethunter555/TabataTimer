from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter


ROOT = Path("/Users/go/Projects/TabataTimer")
ICONSET = ROOT / "TabataTimer/Assets.xcassets/AppIcon.appiconset"
EXPORT_ROOT = ROOT / "AppIconExports"

SIZES = [
    ("iphone-notification-20@2x.png", 40),
    ("iphone-notification-20@3x.png", 60),
    ("iphone-settings-29@2x.png", 58),
    ("iphone-settings-29@3x.png", 87),
    ("iphone-spotlight-40@2x.png", 80),
    ("iphone-spotlight-40@3x.png", 120),
    ("iphone-app-60@2x.png", 120),
    ("iphone-app-60@3x.png", 180),
    ("ipad-notification-20@1x.png", 20),
    ("ipad-notification-20@2x.png", 40),
    ("ipad-settings-29@1x.png", 29),
    ("ipad-settings-29@2x.png", 58),
    ("ipad-spotlight-40@1x.png", 40),
    ("ipad-spotlight-40@2x.png", 80),
    ("ipad-app-76@1x.png", 76),
    ("ipad-app-76@2x.png", 152),
    ("ipad-pro-app-83.5@2x.png", 167),
    ("app-store-1024@1x.png", 1024),
]

PALETTES = {
    "Light": {
        "bg_top": (248, 250, 255),
        "bg_bottom": (225, 234, 247),
        "shadow": (22, 30, 46, 58),
        "case": (5, 8, 14, 255),
        "outline": (88, 98, 118, 210),
        "button": (48, 56, 70, 255),
        "red": (255, 64, 92, 255),
        "blue": (39, 183, 235, 255),
        "gold": (255, 197, 42, 255),
        "hand": (255, 255, 255, 255),
    },
    "Dark": {
        "bg_top": (4, 6, 10),
        "bg_bottom": (0, 0, 0),
        "shadow": (0, 0, 0, 115),
        "case": (4, 6, 11, 255),
        "outline": (92, 102, 126, 220),
        "button": (43, 48, 60, 255),
        "red": (255, 45, 58, 255),
        "blue": (21, 140, 255, 255),
        "gold": (255, 170, 24, 255),
        "hand": (255, 255, 255, 255),
    },
    "Tinted": {
        "bg_top": (3, 3, 4),
        "bg_bottom": (0, 0, 0),
        "shadow": (0, 0, 0, 105),
        "case": (3, 4, 7, 255),
        "outline": (150, 150, 156, 215),
        "button": (46, 46, 50, 255),
        "red": (202, 202, 207, 255),
        "blue": (226, 226, 231, 255),
        "gold": (238, 238, 242, 255),
        "hand": (255, 255, 255, 255),
    },
}


def gradient_background(size, top, bottom):
    image = Image.new("RGB", (size, size), top)
    draw = ImageDraw.Draw(image)
    for y in range(size):
        t = y / (size - 1)
        color = tuple(int(top[i] * (1 - t) + bottom[i] * t) for i in range(3))
        draw.line([(0, y), (size, y)], fill=color)
    return image.convert("RGBA")


def add_shadow(image, box, color, blur):
    layer = Image.new("RGBA", image.size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)
    draw.ellipse(box, fill=color)
    image.alpha_composite(layer.filter(ImageFilter.GaussianBlur(blur)))


def draw_stopwatch(palette):
    scale = 4
    output_size = 1024
    size = output_size * scale
    s = scale

    image = gradient_background(size, palette["bg_top"], palette["bg_bottom"])
    draw = ImageDraw.Draw(image)

    def box(x1, y1, x2, y2):
        return (x1 * s, y1 * s, x2 * s, y2 * s)

    add_shadow(image, box(184, 184, 840, 850), palette["shadow"], 38 * s)

    draw.rounded_rectangle(box(438, 116, 586, 196), radius=30 * s, fill=palette["button"])
    draw.rounded_rectangle(box(606, 176, 714, 250), radius=30 * s, fill=palette["blue"])
    draw.rounded_rectangle(box(310, 176, 418, 250), radius=30 * s, fill=palette["red"])

    draw.ellipse(box(210, 190, 814, 794), fill=palette["case"])
    draw.ellipse(box(210, 190, 814, 794), outline=palette["outline"], width=8 * s)
    draw.ellipse(box(262, 242, 762, 742), outline=palette["button"], width=4 * s)

    arc_box = box(278, 258, 746, 726)
    draw.arc(arc_box, start=204, end=276, fill=palette["red"], width=52 * s)
    draw.arc(arc_box, start=294, end=352, fill=palette["blue"], width=52 * s)
    draw.arc(arc_box, start=68, end=116, fill=palette["gold"], width=52 * s)

    draw.ellipse(box(454, 454, 570, 570), fill=palette["hand"])
    draw.line((512 * s, 512 * s, 690 * s, 376 * s), fill=palette["hand"], width=34 * s)

    # Crisp highlight accents: short enough to survive small iOS icon sizes.
    draw.arc(box(230, 210, 794, 774), start=218, end=318, fill=(255, 255, 255, 28), width=5 * s)
    draw.arc(box(454, 454, 570, 570), start=205, end=306, fill=(255, 255, 255, 70), width=4 * s)

    return image.convert("RGB").resize((output_size, output_size), Image.Resampling.LANCZOS)


def save_exports(label, image):
    target = EXPORT_ROOT / label
    target.mkdir(parents=True, exist_ok=True)
    for filename, size in SIZES:
        image.resize((size, size), Image.Resampling.LANCZOS).save(target / filename)


def main():
    for label, palette in PALETTES.items():
        image = draw_stopwatch(palette)
        image.save(ICONSET / f"AppIcon-{label}-1024.png")
        save_exports(label, image)


if __name__ == "__main__":
    main()

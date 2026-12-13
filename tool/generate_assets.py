"""Generate the local category illustrations used by Image.asset.

The drawings are intentionally simple geometric shapes. They are generated
locally so the course project does not depend on downloaded artwork.
"""

from pathlib import Path
import math
import random

from PIL import Image, ImageDraw, ImageFilter

OUT = Path(__file__).resolve().parents[1] / "assets" / "images"
SIZE = (900, 620)


def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def background(start, end, seed):
    image = Image.new("RGB", SIZE, start)
    pixels = image.load()
    for y in range(SIZE[1]):
        for x in range(SIZE[0]):
            t = (x / SIZE[0] * 0.65) + (y / SIZE[1] * 0.35)
            pixels[x, y] = lerp(start, end, t)

    glow = Image.new("RGBA", SIZE, (0, 0, 0, 0))
    draw = ImageDraw.Draw(glow)
    rng = random.Random(seed)
    for _ in range(34):
        x = rng.randint(-80, SIZE[0])
        y = rng.randint(-80, SIZE[1])
        r = rng.randint(18, 130)
        draw.ellipse((x - r, y - r, x + r, y + r), fill=(255, 255, 255, 22))
    glow = glow.filter(ImageFilter.GaussianBlur(28))
    image.paste(glow, (0, 0), glow)
    return image


def rounded(draw, box, radius, fill, outline=None, width=1):
    draw.rounded_rectangle(box, radius=radius, fill=fill, outline=outline, width=width)


def draw_text(draw):
    rounded(draw, (210, 105, 690, 515), 42, (255, 255, 255, 235))
    for i, width in enumerate((360, 300, 390, 240)):
        y = 175 + i * 72
        rounded(draw, (275, y, 275 + width, y + 28), 14, (10, 105, 115, 255))
    draw.polygon([(635, 430), (755, 520), (610, 525)], fill=(255, 176, 66, 255))
    draw.ellipse((585, 390, 665, 470), fill=(255, 107, 107, 255))


def draw_image(draw):
    rounded(draw, (165, 95, 735, 525), 44, (255, 255, 255, 235))
    draw.ellipse((565, 145, 665, 245), fill=(255, 176, 66, 255))
    draw.polygon([(215, 470), (390, 255), (520, 470)], fill=(31, 122, 140, 255))
    draw.polygon([(405, 470), (555, 300), (690, 470)], fill=(20, 184, 166, 255))
    rounded(draw, (215, 145, 390, 190), 20, (255, 107, 107, 255))


def draw_audio(draw):
    rounded(draw, (365, 75, 535, 365), 85, (255, 255, 255, 245))
    for i in range(5):
        y = 135 + i * 42
        rounded(draw, (405, y, 495, y + 18), 9, (124, 58, 237, 255))
    draw.arc((285, 205, 615, 535), 15, 165, fill=(255, 255, 255, 255), width=24)
    rounded(draw, (438, 455, 462, 545), 12, (255, 255, 255, 255))
    rounded(draw, (345, 535, 555, 562), 14, (255, 176, 66, 255))
    for x, h in ((205, 90), (250, 150), (650, 150), (695, 90)):
        rounded(draw, (x, 310 - h // 2, x + 24, 310 + h // 2), 12, (255, 255, 255, 210))


def draw_text_to_speech(draw):
    rounded(draw, (125, 135, 500, 485), 44, (255, 255, 255, 240))
    for i, width in enumerate((255, 300, 205)):
        y = 205 + i * 78
        rounded(draw, (180, y, 180 + width, y + 30), 15, (8, 145, 178, 255))
    draw.polygon([(535, 275), (650, 190), (650, 430), (535, 345)], fill=(255, 209, 102, 255))
    rounded(draw, (500, 270, 545, 350), 18, (255, 209, 102, 255))
    for radius in (70, 120, 170):
        draw.arc((610 - radius, 310 - radius, 610 + radius, 310 + radius), -55, 55, fill=(255, 255, 255, 235), width=22)


def draw_image_classification(draw):
    rounded(draw, (145, 90, 755, 530), 44, (255, 255, 255, 238))
    draw.ellipse((310, 180, 590, 460), fill=(251, 191, 36, 255))
    draw.polygon([(350, 220), (390, 105), (455, 190)], fill=(251, 191, 36, 255))
    draw.polygon([(445, 190), (515, 105), (550, 220)], fill=(251, 191, 36, 255))
    draw.ellipse((390, 285, 430, 325), fill=(30, 41, 59, 255))
    draw.ellipse((475, 285, 515, 325), fill=(30, 41, 59, 255))
    draw.polygon([(435, 350), (470, 350), (452, 380)], fill=(244, 114, 182, 255))
    for x, y in ((205, 150), (650, 150), (205, 455), (650, 455)):
        rounded(draw, (x, y, x + 70, y + 24), 12, (20, 184, 166, 255))
    rounded(draw, (555, 405, 725, 485), 24, (255, 107, 107, 255))
    draw.line((590, 445, 625, 470), fill=(255, 255, 255, 255), width=16)
    draw.line((625, 470, 690, 425), fill=(255, 255, 255, 255), width=16)


def draw_arabic(draw):
    # Abstract calligraphy-like strokes and dots, without relying on a font.
    draw.arc((205, 150, 560, 505), 300, 205, fill=(255, 255, 255, 255), width=42)
    draw.arc((390, 105, 735, 450), 95, 330, fill=(255, 209, 102, 255), width=36)
    draw.line((285, 470, 650, 190), fill=(255, 255, 255, 235), width=34)
    for x, y, r, color in (
        (300, 145, 28, (255, 107, 107, 255)),
        (610, 455, 34, (45, 212, 191, 255)),
        (690, 145, 22, (255, 255, 255, 255)),
    ):
        draw.ellipse((x - r, y - r, x + r, y + r), fill=color)


def draw_translation(draw):
    rounded(draw, (145, 120, 500, 390), 48, (255, 255, 255, 240))
    draw.polygon([(245, 385), (205, 485), (355, 390)], fill=(255, 255, 255, 240))
    rounded(draw, (405, 245, 760, 515), 48, (255, 209, 102, 245))
    draw.polygon([(650, 510), (700, 595), (545, 515)], fill=(255, 209, 102, 245))
    for i, width in enumerate((230, 175)):
        y = 190 + i * 68
        rounded(draw, (205, y, 205 + width, y + 30), 15, (14, 116, 144, 255))
    for i, width in enumerate((220, 160)):
        y = 320 + i * 68
        rounded(draw, (465, y, 465 + width, y + 30), 15, (146, 64, 14, 255))


def draw_summary(draw):
    rounded(draw, (205, 70, 620, 550), 38, (255, 255, 255, 240))
    for i, width in enumerate((300, 345, 270, 330, 220)):
        y = 135 + i * 62
        rounded(draw, (265, y, 265 + width, y + 24), 12, (71, 85, 105, 255))
    rounded(draw, (500, 355, 760, 535), 42, (255, 107, 107, 255))
    for i, width in enumerate((165, 120)):
        y = 405 + i * 58
        rounded(draw, (545, y, 545 + width, y + 26), 13, (255, 255, 255, 255))
    draw.ellipse((155, 420, 255, 520), fill=(255, 209, 102, 255))
    draw.line((185, 470, 225, 505), fill=(15, 118, 110, 255), width=18)
    draw.line((225, 505, 285, 430), fill=(15, 118, 110, 255), width=18)


def draw_hero(draw):
    # A small neural-network motif for the home header.
    layers = [
        [(190, 170), (190, 310), (190, 450)],
        [(390, 120), (390, 240), (390, 380), (390, 500)],
        [(590, 180), (590, 310), (590, 440)],
        [(745, 310)],
    ]
    for left, right in zip(layers, layers[1:]):
        for a in left:
            for b in right:
                draw.line((a, b), fill=(255, 255, 255, 105), width=5)
    colors = [(255, 209, 102), (45, 212, 191), (255, 107, 107), (255, 255, 255)]
    for points, color in zip(layers, colors):
        for x, y in points:
            r = 42
            draw.ellipse((x - r, y - r, x + r, y + r), fill=color + (255,))
            draw.ellipse((x - 14, y - 14, x + 14, y + 14), fill=(15, 23, 42, 90))


ASSETS = {
    "hero.png": ((7, 59, 76), (13, 148, 136), draw_hero),
    "text_generation.png": ((8, 47, 73), (14, 116, 144), draw_text),
    "image_generation.png": ((49, 46, 129), (14, 165, 164), draw_image),
    "speech_recognition.png": ((76, 29, 149), (219, 39, 119), draw_audio),
    "text_to_speech.png": ((8, 47, 73), (8, 145, 178), draw_text_to_speech),
    "image_classification.png": ((21, 128, 61), (245, 158, 11), draw_image_classification),
    "arabic_models.png": ((6, 78, 59), (245, 158, 11), draw_arabic),
    "translation.png": ((12, 74, 110), (2, 132, 199), draw_translation),
    "summarization.png": ((127, 29, 29), (249, 115, 22), draw_summary),
}


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for index, (name, (start, end, painter)) in enumerate(ASSETS.items()):
        image = background(start, end, seed=42 + index)
        overlay = Image.new("RGBA", SIZE, (0, 0, 0, 0))
        painter(ImageDraw.Draw(overlay))
        image.paste(overlay, (0, 0), overlay)
        image.save(OUT / name, optimize=True)
        print(f"created {name}")


if __name__ == "__main__":
    main()

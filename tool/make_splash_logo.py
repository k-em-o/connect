"""Builds the Android launch logo: the white rounded card + app icon, exactly
the way the Flutter splash page paints it (170dp card, 10dp padding, 150dp
icon, radii 38/30). One PNG per density bucket so the native window and the
Flutter first frame line up pixel-for-pixel."""

import pathlib

from PIL import Image, ImageDraw

ROOT = pathlib.Path('/home/kemo/Documents/code/flutter/connect')
SRC = ROOT / 'assets/icon/app_icon.png'
RES = ROOT / 'android/app/src/main/res'

# logical dp -> density scale
BUCKETS = {
    'mdpi': 1.0,
    'hdpi': 1.5,
    'xhdpi': 2.0,
    'xxhdpi': 3.0,
    'xxxhdpi': 4.0,
}
CARD_DP = 170.0
PAD_DP = 10.0
CARD_RADIUS_DP = 38.0
ICON_RADIUS_DP = 30.0


def rounded_mask(size: int, radius: float) -> Image.Image:
    mask = Image.new('L', (size, size), 0)
    draw = ImageDraw.Draw(mask)
    draw.rounded_rectangle([0, 0, size - 1, size - 1], radius=radius, fill=255)
    return mask


def build(scale: float) -> Image.Image:
    card = round(CARD_DP * scale)
    pad = round(PAD_DP * scale)
    inner = card - 2 * pad
    out = Image.new('RGBA', (card, card), (0, 0, 0, 0))
    out.paste((255, 255, 255, 255), (0, 0, card, card),
              rounded_mask(card, CARD_RADIUS_DP * scale))
    icon = Image.open(SRC).convert('RGBA').resize((inner, inner), Image.LANCZOS)
    out.paste(icon, (pad, pad), rounded_mask(inner, ICON_RADIUS_DP * scale))
    return out


for bucket, scale in BUCKETS.items():
    dest_dir = RES / f'drawable-{bucket}'
    dest_dir.mkdir(parents=True, exist_ok=True)
    image = build(scale)
    dest = dest_dir / 'splash_logo.png'
    image.save(dest)
    print(f'{dest.relative_to(ROOT)}  {image.width}x{image.height}')

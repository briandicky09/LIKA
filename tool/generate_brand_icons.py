"""Crop transparent padding from the official Figma assets/images/logo_lika.png
and generate bold, high-contrast Android launcher icons, Adaptive Icons,
Android 12 native splash assets, and iOS AppIcons.
"""

from __future__ import annotations

from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
FIGMA_LOGO_PATH = ROOT / "assets" / "images" / "logo_lika.png"
DEEP_AGRO_GREEN = (20, 71, 24, 255)  # #144718


def _load_clean_cropped_figma_logo() -> Image.Image:
    im = Image.open(FIGMA_LOGO_PATH).convert("RGBA")
    alpha = im.getchannel("A")
    # Threshold out faint near-zero stray alpha noise at canvas edges
    mask = alpha.point(lambda p: 255 if p > 24 else 0)
    bbox = mask.getbbox()
    if bbox:
        pad = 12
        left = max(0, bbox[0] - pad)
        top = max(0, bbox[1] - pad)
        right = min(im.width, bbox[2] + pad)
        bottom = min(im.height, bbox[3] + pad)
        im = im.crop((left, top, right, bottom))
    return im


def _fit_centered(
    logo: Image.Image,
    canvas_size: int,
    fill_ratio: float,
    bg_color: tuple[int, int, int, int],
) -> Image.Image:
    canvas = Image.new("RGBA", (canvas_size, canvas_size), bg_color)
    target = max(1, round(canvas_size * fill_ratio))
    scale = min(target / logo.width, target / logo.height)
    new_w = max(1, round(logo.width * scale))
    new_h = max(1, round(logo.height * scale))
    resized = logo.resize((new_w, new_h), Image.Resampling.LANCZOS)
    x = (canvas_size - new_w) // 2
    y = (canvas_size - new_h) // 2
    canvas.paste(resized, (x, y), resized)
    return canvas


def _rounded_badge(logo: Image.Image, size: int, logo_ratio: float = 0.80) -> Image.Image:
    tile = _fit_centered(logo, size, logo_ratio, DEEP_AGRO_GREEN)
    mask = Image.new("L", (size, size), 0)
    pad = max(1, round(size * 0.03))
    rad = max(2, round(size * 0.24))
    ImageDraw.Draw(mask).rounded_rectangle(
        [pad, pad, size - 1 - pad, size - 1 - pad],
        radius=rad,
        fill=255,
    )
    out = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    out.paste(tile, (0, 0), mask)
    return out


def _android12_splash(logo: Image.Image, size: int) -> Image.Image:
    # Android 12 circular splash mask safe zone is 2/3 of icon box (~60% badge fits cleanly)
    badge_sz = max(1, round(size * 0.60))
    badge = _rounded_badge(logo, badge_sz, logo_ratio=0.80)
    out = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    off = (size - badge_sz) // 2
    out.paste(badge, (off, off), badge)
    return out


def main() -> None:
    logo = _load_clean_cropped_figma_logo()
    # Persist tightly-cropped clean Figma logo back to assets/images/logo_lika.png
    logo.save(FIGMA_LOGO_PATH, "PNG")

    res = ROOT / "android" / "app" / "src" / "main" / "res"

    android_mipmap = {
        "mipmap-mdpi": 48,
        "mipmap-hdpi": 72,
        "mipmap-xhdpi": 96,
        "mipmap-xxhdpi": 144,
        "mipmap-xxxhdpi": 192,
    }
    for folder, px in android_mipmap.items():
        out = res / folder / "ic_launcher.png"
        out.parent.mkdir(parents=True, exist_ok=True)
        _rounded_badge(logo, px, logo_ratio=0.80).save(out, "PNG")

    adaptive_fg = {
        "drawable-mdpi": 108,
        "drawable-hdpi": 162,
        "drawable-xhdpi": 216,
        "drawable-xxhdpi": 324,
        "drawable-xxxhdpi": 432,
    }
    for folder, px in adaptive_fg.items():
        out = res / folder / "ic_launcher_foreground.png"
        out.parent.mkdir(parents=True, exist_ok=True)
        _fit_centered(logo, px, 0.64, (0, 0, 0, 0)).save(out, "PNG")

    splash_sizes = {
        "drawable-mdpi": 288,
        "drawable-hdpi": 432,
        "drawable-xhdpi": 576,
        "drawable-xxhdpi": 864,
        "drawable-xxxhdpi": 1152,
    }
    for folder, px in splash_sizes.items():
        out = res / folder / "android12splash.png"
        out.parent.mkdir(parents=True, exist_ok=True)
        _android12_splash(logo, px).save(out, "PNG")

    splash_mark = res / "drawable" / "splash_mark.png"
    _rounded_badge(logo, 240, logo_ratio=0.80).save(splash_mark, "PNG")

    ios_dir = ROOT / "ios" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset"
    ios_icons = {
        "Icon-App-20x20@1x.png": 20,
        "Icon-App-20x20@2x.png": 40,
        "Icon-App-20x20@3x.png": 60,
        "Icon-App-29x29@1x.png": 29,
        "Icon-App-29x29@2x.png": 58,
        "Icon-App-29x29@3x.png": 87,
        "Icon-App-40x40@1x.png": 40,
        "Icon-App-40x40@2x.png": 80,
        "Icon-App-40x40@3x.png": 120,
        "Icon-App-60x60@2x.png": 120,
        "Icon-App-60x60@3x.png": 180,
        "Icon-App-76x76@1x.png": 76,
        "Icon-App-76x76@2x.png": 152,
        "Icon-App-83.5x83.5@2x.png": 167,
        "Icon-App-1024x1024@1x.png": 1024,
    }
    for filename, px in ios_icons.items():
        _fit_centered(logo, px, 0.80, DEEP_AGRO_GREEN).convert("RGB").save(
            ios_dir / filename,
            "PNG",
        )

    print(
        f"Cropped logo_lika.png to {logo.size} and regenerated all bold Android/iOS icons."
    )


if __name__ == "__main__":
    main()

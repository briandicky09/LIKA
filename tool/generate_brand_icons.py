"""Generate Android launcher icons, adaptive foregrounds, Android 12 splash,
and iOS AppIcons directly from the official Figma assets/images/logo_lika.png.
"""

from __future__ import annotations

from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
FIGMA_LOGO_PATH = ROOT / "assets" / "images" / "logo_lika.png"


def _load_trimmed_figma_logo() -> Image.Image:
    im = Image.open(FIGMA_LOGO_PATH).convert("RGBA")
    bbox = im.getbbox()
    if bbox:
        im = im.crop(bbox)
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


def main() -> None:
    logo = _load_trimmed_figma_logo()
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
        _fit_centered(logo, px, 0.78, (255, 255, 255, 255)).save(out, "PNG")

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
        _fit_centered(logo, px, 0.56, (0, 0, 0, 0)).save(out, "PNG")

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
        _fit_centered(logo, px, 0.52, (0, 0, 0, 0)).save(out, "PNG")

    splash_mark = res / "drawable" / "splash_mark.png"
    _fit_centered(logo, 240, 0.85, (0, 0, 0, 0)).save(splash_mark, "PNG")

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
        _fit_centered(logo, px, 0.78, (255, 255, 255, 255)).convert("RGB").save(
            ios_dir / filename,
            "PNG",
        )

    print("Generated Android & iOS launcher/splash icons from Figma logo_lika.png.")


if __name__ == "__main__":
    main()

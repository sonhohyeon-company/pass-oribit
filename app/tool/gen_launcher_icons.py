"""합격궤도 런처 아이콘(PNG)을 만든다.

Android 8 이상은 벡터로 된 적응형 아이콘(res/mipmap-anydpi-v26)을 쓰고,
그보다 낮은 버전과 스토어 등록용으로만 PNG 가 필요하다.
모양과 비율은 lib/core/widgets/orbit_logo.dart 와 같다.

    python3 tool/gen_launcher_icons.py
"""

from __future__ import annotations

import math
from pathlib import Path

from PIL import Image, ImageDraw

APP = Path(__file__).resolve().parent.parent
RES = APP / "android" / "app" / "src" / "main" / "res"
STORE_ICON = APP.parent / "docs" / "brand" / "play_store_icon_512.png"

BACKGROUND = (0x24, 0x40, 0x6E, 255)
CORE = (255, 255, 255, 255)
ORBIT = (255, 255, 255, int(255 * 0.6))
SATELLITE = (0x93, 0xB4, 0xEA, 255)

DENSITIES = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}
SUPERSAMPLE = 8


def draw_symbol(size: int, logo_ratio: float) -> Image.Image:
    """투명 배경에 심벌만 그린다. logo_ratio 는 캔버스 대비 심벌 크기."""
    big = size * SUPERSAMPLE
    s = big * logo_ratio
    center = big / 2

    # 궤도와 위성은 가로로 그린 뒤 30도 기울인다.
    layer = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    pen = ImageDraw.Draw(layer)
    rx, ry = s * 0.94 / 2, s * 0.5 / 2
    pen.ellipse(
        (center - rx, center - ry, center + rx, center + ry),
        outline=ORBIT,
        width=max(1, round(s * 0.055)),
    )
    angle = -math.pi / 5
    sx, sy = center + rx * math.cos(angle), center + ry * math.sin(angle)
    r = s * 0.085
    pen.ellipse((sx - r, sy - r, sx + r, sy + r), fill=SATELLITE)
    layer = layer.rotate(30, resample=Image.Resampling.BICUBIC)

    pen = ImageDraw.Draw(layer)
    r = s * 0.17
    pen.ellipse((center - r, center - r, center + r, center + r), fill=CORE)
    return layer


def icon(size: int, corner_ratio: float) -> Image.Image:
    big = size * SUPERSAMPLE
    base = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    ImageDraw.Draw(base).rounded_rectangle(
        (0, 0, big - 1, big - 1), radius=big * corner_ratio, fill=BACKGROUND
    )
    base.alpha_composite(draw_symbol(size, logo_ratio=0.62))
    return base.resize((size, size), Image.Resampling.LANCZOS)


def main() -> None:
    for density, size in DENSITIES.items():
        target = RES / f"mipmap-{density}" / "ic_launcher.png"
        icon(size, corner_ratio=0.22).save(target, optimize=True)
        print(target.relative_to(APP))

    # 스토어 등록용: 모서리는 스토어가 깎으므로 꽉 찬 정사각형으로 만든다.
    STORE_ICON.parent.mkdir(parents=True, exist_ok=True)
    icon(512, corner_ratio=0).save(STORE_ICON, optimize=True)
    print(STORE_ICON.relative_to(APP.parent))


if __name__ == "__main__":
    main()

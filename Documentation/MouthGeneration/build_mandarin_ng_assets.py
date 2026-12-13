from __future__ import annotations

import json
from pathlib import Path

import cv2
import numpy as np
from PIL import Image

from build_saylume_mouth_assets import ASSETS, audio_file, frame_files, make_sheet, resize_frame
from build_english_clean_assets import exact_segments


def clean_side(path: Path):
    rgb = np.asarray(Image.open(path).convert("RGB")).copy()
    mask = np.zeros(rgb.shape[:2], dtype=np.uint8)
    mask[78:252, 4:128] = 255
    bgr = cv2.cvtColor(rgb, cv2.COLOR_RGB2BGR)
    cleaned = cv2.inpaint(bgr, mask, 7, cv2.INPAINT_TELEA)
    return Image.fromarray(cv2.cvtColor(cleaned, cv2.COLOR_BGR2RGB))


def clean_front(path: Path):
    rgb = np.asarray(Image.open(path).convert("RGB")).copy()
    mask = np.zeros(rgb.shape[:2], dtype=np.uint8)
    mask[255:312, 170:345] = 255
    bgr = cv2.cvtColor(rgb, cv2.COLOR_RGB2BGR)
    cleaned = cv2.inpaint(bgr, mask, 7, cv2.INPAINT_TELEA)
    return Image.fromarray(cv2.cvtColor(cleaned, cv2.COLOR_BGR2RGB))


def save_asset(orientation: str, sheet: Image.Image):
    prefix = "MouthFrontMandarin" if orientation == "front" else "MouthSideMandarin"
    imageset = ASSETS / f"{prefix}-ng.imageset"
    imageset.mkdir(parents=True, exist_ok=True)
    filename = f"{prefix}-ng.png"
    target = imageset / filename
    sheet.quantize(
        colors=224,
        method=Image.Quantize.FASTOCTREE,
        dither=Image.Dither.FLOYDSTEINBERG,
    ).save(target, format="PNG", optimize=True)
    (imageset / "Contents.json").write_text(
        json.dumps(
            {
                "images": [
                    {"filename": filename, "idiom": "universal", "scale": "1x"}
                ],
                "info": {"author": "xcode", "version": 1},
            },
            ensure_ascii=False,
            indent=2,
        )
        + "\n",
        encoding="utf-8",
    )


def main():
    for orientation, prefix in (
        ("front", "front_mandarin_ng"),
        ("side", "side_mandarin_ng"),
    ):
        files = frame_files(prefix)
        _, spans = exact_segments(
            audio_file(prefix),
            expected=3,
            merge_gap=0.24,
            min_frames=10,
            collapse_duplicates=True,
        )
        images = []
        for path in files:
            image = clean_side(path) if orientation == "side" else clean_front(path)
            images.append(resize_frame(image))
        start, end = spans[0]
        first = int(round((start + (end - start) * 0.68) * 24)) - 3
        first = max(0, min(len(images) - 8, first))
        indices = list(range(first, first + 8))
        save_asset(orientation, make_sheet([images[index] for index in indices]))
        print(orientation, spans[0], indices)


if __name__ == "__main__":
    main()

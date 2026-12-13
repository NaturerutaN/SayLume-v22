from __future__ import annotations

import json
import math
from pathlib import Path

import cv2
import numpy as np
from PIL import Image, ImageDraw

from build_saylume_mouth_assets import (
    ASSETS,
    PREVIEW,
    audio_file,
    frame_files,
    make_sheet,
    resize_frame,
)
from build_english_clean_assets import exact_segments


GROUPS = [
    (
        "front",
        "front_english_vowels_1",
        ["v-i", "v-e", "v-ae", "v-a"],
        True,
        None,
    ),
    (
        "front",
        "front_english_vowels_2",
        ["v-o", "v-u", "v-er"],
        True,
        [0, 2, 3],
    ),
    (
        "side",
        "side_english_vowels_1",
        ["v-i", "v-e", "v-ae", "v-a"],
        True,
        None,
    ),
    (
        "side",
        "side_english_vowels_2",
        ["v-o", "v-u", "v-er"],
        True,
        None,
    ),
    (
        "front",
        "front_mandarin_vowels_1",
        ["v-a", "v-o", "v-e", "v-i"],
        True,
        None,
    ),
    (
        "front",
        "front_mandarin_vowels_2",
        ["v-u", "v-v", "v-er"],
        True,
        None,
    ),
    (
        "side",
        "side_mandarin_vowels_1",
        ["v-a", "v-o", "v-e", "v-i"],
        True,
        None,
    ),
    (
        "side",
        "side_mandarin_vowels_2",
        ["v-u", "v-v", "v-er"],
        True,
        None,
    ),
]


OVERRIDES = [
    ("front", "english", "v-i", "front_words_B", 4, 3, "center"),
    ("front", "english", "v-e", "front_words_C", 4, 3, "center"),
    ("front", "english", "v-ae", "front_words_D", 4, 0, "center"),
    ("front", "english", "v-a", "front_words_E", 4, 0, "center"),
    ("front", "english", "v-o", "front_words_C", 4, 0, "center"),
    ("front", "english", "v-u", "front_words_A", 4, 0, "center"),
    ("front", "english", "v-er", "front_words_F", 4, 2, "late"),
    ("side", "english", "v-i", "side_words_B_notext", 4, 3, "center"),
    ("side", "english", "v-e", "side_words_C", 4, 3, "center"),
    ("side", "english", "v-ae", "side_words_D_again", 4, 0, "center"),
    ("side", "english", "v-a", "side_words_E", 4, 0, "center"),
    ("side", "english", "v-o", "side_words_C", 4, 0, "center"),
    ("side", "english", "v-u", "side_words_A", 4, 0, "center"),
    ("side", "english", "v-er", "side_words_F", 4, 3, "late"),
    ("front", "mandarin", "v-o", "front_mandarin_1", 8, 0, "center"),
    ("front", "mandarin", "v-e", "front_mandarin_1", 8, 4, "center"),
    ("front", "mandarin", "v-i", "front_mandarin_2", 8, 3, "center"),
    ("front", "mandarin", "v-u", "front_mandarin_vowels_2", 3, 0, "center"),
    ("front", "mandarin", "v-v", "front_mandarin_vowels_2", 3, 1, "center"),
    ("front", "mandarin", "v-er", "front_mandarin_vowels_2", 3, 2, "center"),
    ("side", "mandarin", "v-o", "side_mandarin_clean_A", 4, 2, "center"),
    ("side", "mandarin", "v-u", "side_mandarin_clean_F", 3, 2, "center"),
    ("side", "mandarin", "v-v", "side_words_A", 4, 0, "center"),
]


def load_clean_frame(
    path: Path,
    orientation: str,
    language: str,
    clean_text: bool,
) -> Image.Image:
    image = Image.open(path).convert("RGB")
    if clean_text:
        rgb = np.asarray(image).copy()
        mask = np.zeros(rgb.shape[:2], dtype=np.uint8)
        if orientation == "front":
            if language == "mandarin":
                hsv = cv2.cvtColor(rgb, cv2.COLOR_RGB2HSV)
                value = hsv[:, :, 2]
                saturation = hsv[:, :, 1]
                region = np.zeros_like(value, dtype=bool)
                region[245:315, 155:355] = True
                text_pixels = region & (
                    ((value > 170) & (saturation < 100)) | (value < 60)
                )
                mask[text_pixels] = 255
                kernel = np.ones((5, 5), np.uint8)
                mask = cv2.dilate(mask, kernel, iterations=1)
            else:
                return resize_frame(image)
        else:
            mask[78:252, 4:128] = 255
        bgr = cv2.cvtColor(rgb, cv2.COLOR_RGB2BGR)
        cleaned = cv2.inpaint(bgr, mask, 7, cv2.INPAINT_TELEA)
        image = Image.fromarray(cv2.cvtColor(cleaned, cv2.COLOR_BGR2RGB))
    return resize_frame(image)


def center_frames(start: float, end: float, count: int, fps: float = 24.0):
    center = int(round(((start + end) * 0.5) * fps))
    first = max(0, min(count - 8, center - 4))
    return list(range(first, first + 8))


def save_asset(orientation: str, language: str, slug: str, sheet: Image.Image):
    prefix = "MouthFront" if orientation == "front" else "MouthSide"
    if language == "mandarin":
        prefix += "Mandarin"
    imageset = ASSETS / f"{prefix}-{slug}.imageset"
    imageset.mkdir(parents=True, exist_ok=True)
    filename = f"{prefix}-{slug}.png"
    target = imageset / filename
    sheet.quantize(
        colors=224,
        method=Image.Quantize.FASTOCTREE,
        dither=Image.Dither.FLOYDSTEINBERG,
    ).save(target, format="PNG", optimize=True)
    contents = {
        "images": [
            {
                "filename": filename,
                "idiom": "universal",
                "scale": "1x",
            }
        ],
        "info": {"author": "xcode", "version": 1},
    }
    (imageset / "Contents.json").write_text(
        json.dumps(contents, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    return target


def main():
    manifest = []
    installed = []
    for orientation, prefix, slugs, clean_text, selected_events in GROUPS:
        files = frame_files(prefix)
        if len(files) != 226:
            raise RuntimeError(f"{prefix}: expected 226 frames, found {len(files)}")
        duration, spans = exact_segments(
            audio_file(prefix),
            expected=len(slugs) if selected_events is None else max(selected_events) + 1,
            merge_gap=0.24,
            min_frames=10,
            collapse_duplicates=True,
        )
        print(
            f"{prefix}: {duration:.3f}s · {len(spans)} vowel events",
            flush=True,
        )
        language = "mandarin" if "mandarin" in prefix else "english"
        images = [
            load_clean_frame(path, orientation, language, clean_text)
            for path in files
        ]
        contact = Image.new("RGB", (320 * 2, 232 * 2), (24, 24, 26))
        draw = ImageDraw.Draw(contact)
        if selected_events is not None:
            spans = [spans[index] for index in selected_events]
        for index, (slug, (start, end)) in enumerate(zip(slugs, spans)):
            indices = center_frames(start, end, len(images))
            sheet = make_sheet([images[frame] for frame in indices])
            sheet.save(PREVIEW / f"{orientation}_{language}_{slug}_sheet.png")
            installed.append(save_asset(orientation, language, slug, sheet))
            manifest.append(
                {
                    "orientation": orientation,
                    "language": language,
                    "symbol": slug,
                    "sourceGroup": prefix,
                    "start": round(start, 4),
                    "end": round(end, 4),
                    "frameIndices": [value + 1 for value in indices],
                }
            )
            x = (index % 2) * 320
            y = (index // 2) * 232
            target_index = indices[len(indices) // 2]
            contact.paste(images[target_index], (x, y))
            draw.text(
                (x + 8, y + 204),
                f"{slug} {start:.2f}-{end:.2f}s f{target_index + 1}",
                fill="white",
            )
        contact.save(PREVIEW / f"{prefix}_contact.png")

    for orientation, language, slug, source_prefix, expected, event_index, mode in OVERRIDES:
        files = frame_files(source_prefix)
        images = [
            load_clean_frame(
                path,
                orientation,
                language,
                orientation == "side" or source_prefix == "front_mandarin_vowels_1",
            )
            for path in files
        ]
        _, spans = exact_segments(
            audio_file(source_prefix),
            expected=expected,
            merge_gap=0.08 if language == "mandarin" else 0.24,
            min_frames=8 if language == "mandarin" else 10,
            collapse_duplicates=True,
        )
        start, end = spans[event_index]
        if mode == "late":
            first = int(round((start + (end - start) * 0.7) * 24)) - 2
            first = max(0, min(len(images) - 8, first))
            indices = list(range(first, first + 8))
        else:
            indices = center_frames(start, end, len(images))
            if language == "mandarin" and slug == "v-v":
                indices = [
                    max(0, min(len(images) - 1, value + 2))
                    for value in indices
                ]
        sheet = make_sheet([images[index] for index in indices])
        sheet.save(PREVIEW / f"{orientation}_{language}_{slug}_sheet.png")
        installed.append(save_asset(orientation, language, slug, sheet))
        manifest.append(
            {
                "orientation": orientation,
                "language": language,
                "symbol": slug,
                "sourceGroup": source_prefix,
                "start": round(start, 4),
                "end": round(end, 4),
                "frameIndices": [value + 1 for value in indices],
                "override": True,
            }
        )

    (PREVIEW / "vowel_manifest.json").write_text(
        json.dumps(manifest, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    print(f"installed {len(installed)} MiniMax vowel sprite sheets")


if __name__ == "__main__":
    main()

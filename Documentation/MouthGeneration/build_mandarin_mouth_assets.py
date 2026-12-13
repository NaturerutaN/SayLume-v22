from __future__ import annotations

import json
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
from build_english_clean_assets import articulation_frames, exact_segments


GROUPS = [
    ("front", "front_mandarin_1", ["b", "p", "m", "f", "d", "t", "n", "l"]),
    ("front", "front_mandarin_2", ["g", "k", "h", "j", "q", "x", "zh", "ch"]),
    ("front", "front_mandarin_3", ["sh", "r", "z", "c", "s", "y", "w"]),
    ("side", "side_mandarin_clean_A", ["b", "p", "m", "f"]),
    ("side", "side_mandarin_clean_B", ["d", "t", "n", "l"]),
    ("side", "side_mandarin_2", ["g", "k", "h", "j", "q", "x", "zh", "ch"]),
    ("side", "side_mandarin_clean_E", ["sh", "r", "z", "c"]),
    ("side", "side_mandarin_clean_F", ["s", "y", "w"]),
]


def save_asset(orientation: str, slug: str, sheet: Image.Image) -> Path:
    prefix = "MouthFrontMandarin" if orientation == "front" else "MouthSideMandarin"
    imageset = ASSETS / f"{prefix}-{slug}.imageset"
    imageset.mkdir(parents=True, exist_ok=True)
    filename = f"{prefix}-{slug}.png"
    target = imageset / filename
    palette = sheet.quantize(
        colors=224,
        method=Image.Quantize.FASTOCTREE,
        dither=Image.Dither.FLOYDSTEINBERG,
    )
    palette.save(target, format="PNG", optimize=True)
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


def load_clean_frame(path: Path, prefix: str) -> Image.Image:
    image = Image.open(path).convert("RGB")
    if prefix.startswith("side_mandarin_clean_"):
        rgb = np.asarray(image).copy()
        mask = np.zeros(rgb.shape[:2], dtype=np.uint8)
        mask[78:252, 8:158] = 255
        bgr = cv2.cvtColor(rgb, cv2.COLOR_RGB2BGR)
        cleaned = cv2.inpaint(bgr, mask, 7, cv2.INPAINT_TELEA)
        image = Image.fromarray(cv2.cvtColor(cleaned, cv2.COLOR_BGR2RGB))
    return resize_frame(image)


def main():
    PREVIEW.mkdir(parents=True, exist_ok=True)
    manifest = []
    all_frames = {}

    for orientation, prefix, phonemes in GROUPS:
        files = frame_files(prefix)
        if len(files) < 200:
            raise RuntimeError(f"{prefix}: expected >=200 frames, found {len(files)}")
        expected = len(phonemes)
        speaking_mode = prefix.startswith("side_mandarin_clean_")
        duration, spans = exact_segments(
            audio_file(prefix),
            expected=expected,
            merge_gap=0.24 if speaking_mode else 0.08,
            min_frames=10 if speaking_mode else 8,
            collapse_duplicates=True,
        )
        print(
            f"{prefix}: {len(files)} frames · {duration:.3f}s · "
            f"{len(spans)} speech spans for {expected} initials"
        )
        loaded_images = [load_clean_frame(path, prefix) for path in files]
        contact = Image.new("RGB", (320 * 3, 232 * 3), (24, 24, 26))
        draw = ImageDraw.Draw(contact)

        for index, (phoneme, (start, end)) in enumerate(zip(phonemes, spans)):
            indices = articulation_frames(
                phoneme,
                start,
                end,
                len(loaded_images),
                prefix,
            )
            target_index = indices[len(indices) // 2]
            sampled = [loaded_images[frame_index] for frame_index in indices]
            sheet = make_sheet(sampled)
            sheet.save(PREVIEW / f"{orientation}_mandarin_{phoneme}_sheet.png")
            all_frames[(orientation, phoneme)] = sheet
            manifest.append(
                {
                    "orientation": orientation,
                    "phoneme": phoneme,
                    "start": round(start, 4),
                    "end": round(end, 4),
                    "frameIndices": [frame_index + 1 for frame_index in indices],
                    "sourceGroup": prefix,
                }
            )

            x = (index % 3) * 320
            y = (index // 3) * 232
            contact.paste(loaded_images[target_index], (x, y))
            draw.text(
                (x + 8, y + 204),
                f"zh-{phoneme}  {start:.2f}-{end:.2f}s  f{target_index + 1}",
                fill="white",
            )

        contact.save(PREVIEW / f"{prefix}_contact.png")

    installed = []
    for (orientation, slug), sheet in sorted(all_frames.items()):
        installed.append(str(save_asset(orientation, slug, sheet)))

    (PREVIEW / "mandarin_manifest.json").write_text(
        json.dumps(manifest, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    print(f"installed {len(installed)} Mandarin sprite sheets")


if __name__ == "__main__":
    main()

from __future__ import annotations

import json
import math
from pathlib import Path

import librosa
import cv2
import numpy as np
import soundfile as sf
from PIL import Image, ImageDraw

from build_saylume_mouth_assets import (
    ASSETS,
    PREVIEW,
    audio_file,
    frame_files,
    make_sheet,
    resize_frame,
)


GROUPS = [
    ("front", "front_words_A", ["m", "p", "b", "f"]),
    ("front", "front_words_B", ["v", "th", "dh", "t"]),
    ("front", "front_words_C", ["d", "n", "l", "r"]),
    ("front", "front_words_D", ["k", "g", "ng", "h"]),
    ("front", "front_words_E", ["s", "z", "sh", "zh"]),
    ("front", "front_words_F", ["ch", "jh", "w", "y"]),
    ("side", "side_words_A", ["m", "p", "b", "f"]),
    ("side", "side_words_B_notext", ["v", "th", "dh", "t"]),
    ("side", "side_words_C", ["d", "n", "l", "r"]),
    ("side", "side_words_D_again", ["k", "g", "ng", "h"]),
    ("side", "side_words_E", ["s", "z", "sh", "zh"]),
    ("side", "side_words_F", ["ch", "jh", "w", "y"]),
]


def exact_segments(
    audio_path: Path,
    expected: int,
    merge_gap: float = 0.24,
    min_frames: int = 10,
    collapse_duplicates: bool = True,
):
    audio, sr = sf.read(audio_path)
    mono = audio.mean(axis=1) if audio.ndim > 1 else audio
    mono = mono.astype(np.float32)
    mono /= max(1e-8, float(np.max(np.abs(mono))))

    hop = max(1, int(sr * 0.01))
    frame = hop * 3
    count = max(1, (len(mono) - frame) // hop + 1)
    rms = np.array(
        [
            np.sqrt(np.mean(mono[index * hop:index * hop + frame] ** 2))
            for index in range(count)
        ]
    )
    noise = float(np.percentile(rms, 15))
    peak = float(np.percentile(rms, 95))
    threshold = max(noise * 2.8, peak * 0.07, 1e-5)
    active = rms > threshold

    raw = []
    start = None
    last = None
    for index, value in enumerate(active):
        if value:
            if start is None:
                start = index
            last = index
        elif start is not None and index - last > 5:
            raw.append((start, last))
            start = None
            last = None
    if start is not None:
        raw.append((start, last))

    spans = []
    for start, end in raw:
        if end - start < min_frames:
            continue
        span = (start * 0.01, (end + 3) * 0.01)
        if spans and span[0] - spans[-1][1] < merge_gap:
            spans[-1] = (spans[-1][0], span[1])
        else:
            spans.append(span)

    while collapse_duplicates and len(spans) > expected:
        candidate = None
        best_similarity = -1.0
        for index in range(len(spans) - 1):
            first_start, first_end = spans[index]
            second_start, second_end = spans[index + 1]
            if second_start - first_end > 1.7:
                continue
            first = mono[int(first_start * sr):int(first_end * sr)]
            second = mono[int(second_start * sr):int(second_end * sr)]
            if len(first) < sr * 0.08 or len(second) < sr * 0.08:
                continue
            first_mfcc = librosa.feature.mfcc(y=first, sr=sr, n_mfcc=20).mean(axis=1)
            second_mfcc = librosa.feature.mfcc(y=second, sr=sr, n_mfcc=20).mean(axis=1)
            denominator = max(
                1e-8,
                float(np.linalg.norm(first_mfcc) * np.linalg.norm(second_mfcc)),
            )
            similarity = float(np.dot(first_mfcc, second_mfcc) / denominator)
            if similarity > best_similarity:
                best_similarity = similarity
                candidate = index
        if candidate is None or best_similarity < 0.82:
            break
        spans.pop(candidate + 1)

    if len(spans) != expected:
        raise RuntimeError(
            f"{audio_path.name}: expected {expected} separated words, "
            f"detected {len(spans)} at {spans}"
        )
    for start, end in spans:
        if not 0.12 <= end - start <= 2.2:
            raise RuntimeError(
                f"{audio_path.name}: implausible sound span {start:.3f}-{end:.3f}s"
            )
    return len(mono) / sr, spans


def articulation_frames(
    phoneme: str,
    start: float,
    end: float,
    frame_count: int,
    group_prefix: str,
    fps: float = 24.0,
):
    onset = max(0, int(math.floor(start * fps)) - 1)
    offset = min(frame_count - 1, int(math.ceil(end * fps)) + 1)
    if phoneme == "ng":
        first = offset - 7
    elif phoneme == "g" and group_prefix == "side_words_D_again":
        first = int(round((start + (end - start) * 0.55) * fps)) - 4
    elif phoneme == "zh":
        first = int(round((start + (end - start) * 0.66) * fps)) - 4
    else:
        first = onset
    first = max(0, min(frame_count - 8, first))
    return list(range(first, first + 8))


def save_asset(orientation: str, slug: str, sheet: Image.Image) -> Path:
    prefix = "MouthFront" if orientation == "front" else "MouthSide"
    imageset = ASSETS / f"{prefix}-{slug}.imageset"
    target = imageset / f"{prefix}-{slug}.png"
    palette = sheet.quantize(
        colors=224,
        method=Image.Quantize.FASTOCTREE,
        dither=Image.Dither.FLOYDSTEINBERG,
    )
    palette.save(target, format="PNG", optimize=True)
    return target


def load_clean_frame(path: Path, prefix: str) -> Image.Image:
    image = Image.open(path).convert("RGB")
    if prefix in {
        "side_words_D_notext",
        "side_words_D_gum",
        "side_words_D_bag",
        "side_words_D_again",
    }:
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
        if len(files) != 226:
            raise RuntimeError(f"{prefix}: expected 226 frames, found {len(files)}")
        duration, spans = exact_segments(audio_file(prefix), expected=len(phonemes))
        print(
            f"{prefix}: {duration:.3f}s · exact {len(spans)} sounds · "
            + ", ".join(f"{a:.2f}-{b:.2f}" for a, b in spans)
        )

        loaded_images = [load_clean_frame(path, prefix) for path in files]
        contact = Image.new("RGB", (320 * 2, 232 * 2), (24, 24, 26))
        draw = ImageDraw.Draw(contact)

        for index, (phoneme, (start, end)) in enumerate(zip(phonemes, spans)):
            indices = articulation_frames(
                phoneme,
                start,
                end,
                len(loaded_images),
                prefix,
            )
            sampled = [loaded_images[frame_index] for frame_index in indices]
            sheet = make_sheet(sampled)
            sheet.save(PREVIEW / f"{orientation}_{phoneme}_clean_sheet.png")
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

            x = (index % 2) * 320
            y = (index // 2) * 232
            target_index = indices[len(indices) // 2]
            contact.paste(loaded_images[target_index], (x, y))
            draw.text(
                (x + 8, y + 204),
                f"{phoneme}  {start:.2f}-{end:.2f}s  f{target_index + 1}",
                fill="white",
            )

        contact.save(PREVIEW / f"{prefix}_contact.png")

    if len(all_frames) != 48:
        raise RuntimeError(f"expected 48 English sheets, built {len(all_frames)}")

    installed = []
    for (orientation, slug), sheet in sorted(all_frames.items()):
        installed.append(str(save_asset(orientation, slug, sheet)))
    (PREVIEW / "english_clean_manifest.json").write_text(
        json.dumps(manifest, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    print(f"installed {len(installed)} strictly aligned English sprite sheets")


if __name__ == "__main__":
    main()

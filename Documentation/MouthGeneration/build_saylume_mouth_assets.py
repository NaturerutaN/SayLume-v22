from __future__ import annotations

import argparse
import json
import math
import shutil
from pathlib import Path

import numpy as np
import soundfile as sf
from PIL import Image, ImageDraw, ImageEnhance


WORK = Path(__file__).resolve().parent
RAW = WORK / "comfy-minimax-raw"
PROJECT = WORK / "saylume-ios-v12-final" / "SayLume-iOS"
ASSETS = PROJECT / "SayLume" / "Resources" / "Assets.xcassets"
PREVIEW = WORK / "mouth-minimax-preview"

GROUP_A = ["m", "p", "b", "f", "v", "th", "dh", "t", "d", "n", "l", "r"]
GROUP_B = ["k", "g", "ng", "h", "s", "z", "sh", "zh", "ch", "jh", "w", "y"]

GROUPS = [
    ("front", "front_speech_A", GROUP_A),
    ("front", "front_speech_B", GROUP_B),
    ("side", "side_speech_A", GROUP_A),
    ("side", "side_speech_B", GROUP_B),
]


def detect_segments(audio_path: Path, expected: int):
    audio, sr = sf.read(audio_path)
    mono = audio.mean(axis=1) if audio.ndim > 1 else audio
    hop = max(1, int(sr * 0.01))
    frame = hop * 3
    count = max(1, (len(mono) - frame) // hop + 1)
    rms = np.array([
        np.sqrt(np.mean(mono[i * hop:i * hop + frame] ** 2))
        for i in range(count)
    ])
    threshold = max(float(np.percentile(rms, 95)) * 0.10, 1e-6)
    active = rms > threshold
    spans = []
    start = None
    last = None
    for index, value in enumerate(active):
        if value:
            if start is None:
                start = index
            last = index
        elif start is not None and index - last > 12:
            spans.append((start, last))
            start = None
            last = None
    if start is not None:
        spans.append((start, last))
    spans = [
        (a * 0.01, (b + 3) * 0.01)
        for a, b in spans
        if (b - a) >= 5
    ]

    while len(spans) > expected:
        gaps = [
            spans[i + 1][0] - spans[i][1]
            for i in range(len(spans) - 1)
        ]
        index = int(np.argmin(gaps))
        spans[index:index + 2] = [(spans[index][0], spans[index + 1][1])]

    if len(spans) != expected:
        # Fall back to an even split within the central speech region.
        first = spans[0][0] if spans else 0.2
        last = spans[-1][1] if spans else len(mono) / sr - 0.2
        step = (last - first) / expected
        spans = [
            (first + index * step, first + (index + 1) * step)
            for index in range(expected)
        ]
    return len(mono) / sr, spans


def frame_files(prefix: str):
    return sorted(RAW.glob(prefix + "_[0-9][0-9][0-9][0-9][0-9]_.png"))


def audio_file(prefix: str):
    files = sorted(RAW.glob(prefix + "_audio_*.flac"))
    if not files:
        raise FileNotFoundError(prefix + " audio")
    return files[0]


def resize_frame(image: Image.Image):
    rgb = image.convert("RGB").resize((320, 200), Image.Resampling.LANCZOS)
    rgb = rgb.crop((0, 5, 320, 195))
    rgb = ImageEnhance.Contrast(rgb).enhance(1.06)
    rgb = ImageEnhance.Color(rgb).enhance(1.025)
    rgb = ImageEnhance.Sharpness(rgb).enhance(1.14)
    return rgb


def segment_window(images, start, end, fps=24.0):
    first = max(0, int(math.floor(start * fps)) - 1)
    last = min(len(images) - 1, int(math.ceil(end * fps)) + 1)
    if last - first + 1 < 8:
        missing = 8 - (last - first + 1)
        first = max(0, first - missing // 2)
        last = min(len(images) - 1, first + 7)
        first = max(0, last - 7)

    roi = (0, 52, 320, 190)
    best_start = first
    best_score = -1.0
    for candidate in range(first, last - 6):
        score = 0.0
        previous = None
        for index in range(candidate, candidate + 8):
            frame = np.asarray(images[index], dtype=np.float32)[roi[1]:roi[3], roi[0]:roi[2]]
            if previous is not None:
                score += float(np.mean(np.abs(frame - previous)))
            previous = frame
        if score > best_score:
            best_score = score
            best_start = candidate

    window = list(range(best_start, best_start + 8))
    neutral = np.asarray(images[0], dtype=np.float32)[roi[1]:roi[3], roi[0]:roi[2]]
    target = max(
        window,
        key=lambda index: float(
            np.mean(
                np.abs(
                    np.asarray(images[index], dtype=np.float32)[roi[1]:roi[3], roi[0]:roi[2]]
                    - neutral
                )
            )
        ),
    )
    return window, target


def make_sheet(frames):
    sheet = Image.new("RGB", (320 * 8, 190), (18, 18, 20))
    for index, image in enumerate(frames):
        sheet.paste(image, (index * 320, 0))
    return sheet


def save_asset(orientation, slug, sheet):
    prefix = "MouthFront" if orientation == "front" else "MouthSide"
    imageset = ASSETS / f"{prefix}-{slug}.imageset"
    imageset.mkdir(parents=True, exist_ok=True)
    target = imageset / f"{prefix}-{slug}.png"
    palette = sheet.quantize(
        colors=224,
        method=Image.Quantize.FASTOCTREE,
        dither=Image.Dither.FLOYDSTEINBERG,
    )
    palette.save(target, format="PNG", optimize=True)
    return target


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--install", action="store_true")
    args = parser.parse_args()

    PREVIEW.mkdir(parents=True, exist_ok=True)
    manifest = []
    all_frames = {}

    for orientation, prefix, phonemes in GROUPS:
        files = frame_files(prefix)
        if len(files) < 200:
            raise RuntimeError(f"{prefix}: expected >=200 frames, found {len(files)}")
        duration, spans = detect_segments(audio_file(prefix), expected=12)
        print(f"{prefix}: {len(files)} frames · {duration:.3f}s · {len(spans)} speech spans")
        loaded_images = [resize_frame(Image.open(path)) for path in files]
        contact = Image.new("RGB", (320 * 3, 232 * 4), (24, 24, 26))
        draw = ImageDraw.Draw(contact)

        for index, (phoneme, (start, end)) in enumerate(zip(phonemes, spans)):
            indices, target_index = segment_window(loaded_images, start, end)
            sampled = [loaded_images[frame_index] for frame_index in indices]
            sheet = make_sheet(sampled)
            output = PREVIEW / f"{orientation}_{phoneme}_sheet.png"
            sheet.save(output)
            all_frames[(orientation, phoneme)] = sheet
            manifest.append({
                "orientation": orientation,
                "phoneme": phoneme,
                "start": round(start, 4),
                "end": round(end, 4),
                "frameIndices": [index + 1 for index in indices],
                "sourceGroup": prefix,
            })

            x = (index % 3) * 320
            y = (index // 3) * 232
            contact.paste(loaded_images[target_index], (x, y))
            draw.text(
                (x + 8, y + 204),
                f"{phoneme}  {start:.2f}-{end:.2f}s  f{target_index + 1}",
                fill="white",
            )

        contact_path = PREVIEW / f"{prefix}_contact.png"
        contact.save(contact_path)
        print(f"  contact {contact_path}")

    if args.install:
        # A separate backup is created by the caller before installation.
        installed = []
        for (orientation, slug), sheet in sorted(all_frames.items()):
            installed.append(str(save_asset(orientation, slug, sheet)))
        (PREVIEW / "manifest.json").write_text(
            json.dumps(manifest, ensure_ascii=False, indent=2),
            encoding="utf-8",
        )
        print(f"installed {len(installed)} sprite sheets")
    else:
        print("preview only; rerun with --install to replace app assets")


if __name__ == "__main__":
    main()

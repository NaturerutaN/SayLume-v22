from __future__ import annotations

import json
import re
from pathlib import Path

from faster_whisper import WhisperModel


RAW = Path(__file__).resolve().parent / "comfy-minimax-raw"
OUT = Path(__file__).resolve().parent / "mouth-alignment-audit"
MODEL_DIR = Path.home() / ".cache" / "faster-whisper"

EXPECTED = {
    "A": ["moon", "pie", "boy", "fish"],
    "B": ["van", "think", "this", "tea"],
    "C": ["dog", "no", "lip", "red"],
    "D": ["cat", "go", "sing", "hat"],
    "E": ["sun", "zoo", "shoe", "vision"],
    "F": ["chair", "judge", "water", "yes"],
}

SIDE_PREFIX = {
    "A": "side_words_A",
    "B": "side_words_B_notext",
    "C": "side_words_C",
    "D": "side_words_D_again",
    "E": "side_words_E",
    "F": "side_words_F",
}


def normalize(text: str):
    return re.findall(r"[a-z]+", text.lower())


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    model = WhisperModel(
        "small",
        device="cpu",
        compute_type="int8",
        download_root=str(MODEL_DIR),
    )
    report = []
    for orientation in ("front", "side"):
        for group, expected in EXPECTED.items():
            prefix = (
                f"front_words_{group}"
                if orientation == "front"
                else SIDE_PREFIX[group]
            )
            expected = (
                ["cat", "again", "sing", "hat"]
                if orientation == "side" and group == "D"
                else EXPECTED[group]
            )
            audio = next(RAW.glob(prefix + "_audio_*.flac"))
            segments, _ = model.transcribe(
                str(audio),
                language="en",
                beam_size=5,
                vad_filter=False,
                condition_on_previous_text=False,
            )
            text = " ".join(segment.text for segment in segments)
            words = normalize(text)
            present = [word for word in expected if word in words]
            report.append(
                {
                    "prefix": prefix,
                    "expected": expected,
                    "transcript": text.strip(),
                    "detectedWords": words,
                    "expectedPresent": present,
                    "allExpectedPresent": len(present) == len(expected),
                }
            )
            print(prefix, present, repr(text.strip()), flush=True)

    target = OUT / "english_word_audio_asr.json"
    target.write_text(
        json.dumps(report, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    print(target)


if __name__ == "__main__":
    main()

from __future__ import annotations

from comfy_minimax_client import generate


GROUPS = [
    ("A", ["bō", "pō", "mō", "fō"], 640421),
    ("B", ["dē", "tē", "nē", "lē"], 640422),
    ("C", ["gē", "kē", "hē", "jī"], 640423),
    ("D", ["qī", "xī", "zhī", "chī"], 640424),
    ("E", ["shī", "rī", "zī", "cī"], 640425),
    ("F", ["sī", "yī", "wū"], 640426),
]


def main():
    for group, sounds, seed in GROUPS:
        spoken = "、".join(f"“{item}”" for item in sounds)
        prompt = (
            "Photorealistic Mandarin pronunciation teaching reference using the supplied "
            "90-degree side cutaway as the exact first frame. Camera fixed and identical "
            "throughout. Keep the transparent side view, visible natural teeth, tongue and "
            "palate, and warm realistic lips. Friendly premium medical-teaching style, never "
            "creepy or exaggerated. The tongue must stay naturally inside the mouth behind "
            "the teeth and must never protrude beyond the lips. She pronounces only these "
            f"Mandarin pinyin syllables once each, in this exact order: {spoken}. Put a clear "
            "silent pause of about 0.65 seconds between syllables. Do not merge, repeat or "
            "change them. Use a natural neutral Mandarin vowel. The generated Mandarin voice "
            "and visible lip, jaw, tongue and teeth movement must be exactly synchronized. "
            "This is spoken audio only. Do not render captions, subtitles, Chinese characters, "
            "labels, words, letters, typography or any written text on screen. Background must "
            "stay clean and empty. No music, no background sound."
        )
        generate(
            image_name="saylume_side_cutaway.png",
            prompt=prompt,
            prefix=f"side_mandarin_clean_{group}",
            seed=seed,
            width=512,
            height=320,
            length=226,
        )


if __name__ == "__main__":
    main()

from __future__ import annotations

from comfy_minimax_client import generate


ENGLISH = [
    ("1", ["see", "bed", "cat", "father"], 750421),
    ("2", ["dog", "moon", "bird"], 750422),
]

MANDARIN = [
    ("1", ["啊", "哦", "鹅", "衣"], 760421),
    ("2", ["乌", "鱼", "儿"], 760422),
]


def english_prompt(words, side):
    spoken = "、".join(f"“{word}”" for word in words)
    if side:
        opening = (
            "Photorealistic educational pronunciation reference using the supplied "
            "90-degree side cutaway as the exact first frame. Camera fixed and identical "
            "throughout. Keep the transparent side view, natural teeth, tongue and palate, "
            "and warm realistic lips. The tongue remains naturally inside the mouth and "
            "never protrudes beyond the lips. Friendly medical-teaching style, never creepy. "
        )
    else:
        opening = (
            "Photorealistic educational pronunciation reference using the supplied front "
            "macro-crop as the exact first frame. Camera fixed, same identity, crop, lighting "
            "and background throughout. Eyes remain outside the frame. Friendly natural "
            "movement, never creepy or exaggerated. "
        )
    return (
        opening
        + "She clearly says only these English words once each, in this exact order: "
        + spoken
        + ". Put a clear silent pause of about 0.65 seconds between words. Do not merge, "
        + "repeat or change them. The generated voice and mouth movement must stay exactly "
        + "synchronized. Spoken audio only: do not render captions, subtitles, labels, "
        + "words, letters or typography on screen. Background stays clean. No music."
    )


def mandarin_prompt(syllables, side):
    spoken = "、".join(f"“{item}”" for item in syllables)
    if side:
        opening = (
            "Photorealistic Mandarin pronunciation reference using the supplied 90-degree "
            "side cutaway as the exact first frame. Camera fixed and identical throughout. "
            "Keep the transparent side view, natural teeth, tongue and palate, and warm "
            "realistic lips. The tongue stays inside the mouth behind the teeth and never "
            "protrudes beyond the lips. Friendly teaching style, never creepy. "
        )
    else:
        opening = (
            "Photorealistic Mandarin pronunciation reference using the supplied front "
            "macro-crop as the exact first frame. Camera fixed, same identity and lighting "
            "throughout. Eyes remain outside the frame. Friendly natural movement. "
        )
    return (
        opening
        + "She clearly pronounces only these Mandarin syllables once each, in this exact "
        + f"order: {spoken}. Put a clear silent pause of about 0.65 seconds between syllables. "
        + "Do not merge, repeat or change them. Voice, lips, jaw and tongue must stay exactly "
        + "synchronized. Spoken audio only: do not render captions, subtitles, Chinese "
        + "characters, pinyin, labels or any written text on screen. Background stays clean."
    )


def main():
    for orientation, image_name in (
        ("front", "saylume_front_ready.png"),
        ("side", "saylume_side_cutaway.png"),
    ):
        for group, words, seed in ENGLISH:
            generate(
                image_name=image_name,
                prompt=english_prompt(words, orientation == "side"),
                prefix=f"{orientation}_english_vowels_{group}",
                seed=seed,
                width=512,
                height=320,
                length=226,
            )
        for group, syllables, seed in MANDARIN:
            generate(
                image_name=image_name,
                prompt=mandarin_prompt(syllables, orientation == "side"),
                prefix=f"{orientation}_mandarin_vowels_{group}",
                seed=seed,
                width=512,
                height=320,
                length=226,
            )


if __name__ == "__main__":
    main()

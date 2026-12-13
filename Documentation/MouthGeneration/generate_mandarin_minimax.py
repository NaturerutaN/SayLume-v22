from __future__ import annotations

from comfy_minimax_client import generate


GROUPS = [
    ["b", "p", "m", "f", "d", "t", "n", "l"],
    ["g", "k", "h", "j", "q", "x", "zh", "ch"],
    ["sh", "r", "z", "c", "s", "y", "w"],
]

SPOKEN = {
    "b": "bō",
    "p": "pō",
    "m": "mō",
    "f": "fō",
    "d": "dē",
    "t": "tē",
    "n": "nē",
    "l": "lē",
    "g": "gē",
    "k": "kē",
    "h": "hē",
    "j": "jī",
    "q": "qī",
    "x": "xī",
    "zh": "zhī",
    "ch": "chī",
    "sh": "shī",
    "r": "rī",
    "z": "zī",
    "c": "cī",
    "s": "sī",
    "y": "yī",
    "w": "wū",
}


def prompt_for(items: list[str], side: bool) -> str:
    phrases = "、".join(f"“{SPOKEN[item]}”" for item in items)
    if side:
        opening = (
            "Photorealistic Mandarin pronunciation teaching reference using the supplied "
            "90-degree side cutaway image as the exact first frame. Keep the transparent "
            "side profile, natural teeth, tongue and palate visible, and warm realistic lips. "
            "Camera fixed, same identity, crop, lighting and background throughout. "
        )
    else:
        opening = (
            "Photorealistic Mandarin pronunciation teaching reference using the supplied "
            "front macro-crop image as the exact first frame. Camera fixed, same identity, "
            "crop, lighting, skin tone and background throughout. The eyes remain outside "
            "the frame. "
        )
    return (
        opening
        + "Friendly, calm, anatomically accurate adult mouth movement; realistic and clear, "
        + "never creepy, uncanny or exaggerated. She pronounces the following Mandarin pinyin "
        + "initials once each, in this exact order, with a clear short pause between every item: "
        + phrases
        + ". Use a natural neutral Mandarin Chinese vowel carrier for each initial. The generated "
        + "Mandarin voice and the visible lip, jaw, tongue and teeth movement must be synchronized. "
        + "Do not say English letter names, do not add words, no music, no background sound. "
        + "Keep each articulation clear enough for a beginner to imitate."
    )


def main():
    seed = 920421
    for orientation, image_name in (
        ("front", "saylume_front_ready.png"),
        ("side", "saylume_side_cutaway.png"),
    ):
        for group_index, items in enumerate(GROUPS, 1):
            prefix = f"{orientation}_mandarin_{group_index}"
            print(f"GENERATE {prefix}: {items}", flush=True)
            generate(
                image_name=image_name,
                prompt=prompt_for(items, side=(orientation == "side")),
                prefix=prefix,
                seed=seed,
                width=512,
                height=320,
                length=226,
            )
            seed += 1


if __name__ == "__main__":
    main()

from __future__ import annotations

from comfy_minimax_client import generate


GROUPS = [
    ("A", ["m", "p", "b", "f"], ["moon", "pie", "boy", "fish"]),
    ("B", ["v", "th", "dh", "t"], ["van", "think", "this", "tea"]),
    ("C", ["d", "n", "l", "r"], ["dog", "no", "lip", "red"]),
    ("D", ["k", "g", "ng", "h"], ["cat", "go", "sing", "hat"]),
    ("E", ["s", "z", "sh", "zh"], ["sun", "zoo", "shoe", "vision"]),
    ("F", ["ch", "jh", "w", "y"], ["chair", "judge", "water", "yes"]),
]


def prompt_for(words: list[str], side: bool) -> str:
    phrases = ", ".join(f"“{item}”" for item in words)
    if side:
        opening = (
            "Photorealistic educational pronunciation reference using the supplied "
            "90-degree side cutaway as the exact first frame. Camera completely fixed "
            "and identical throughout. Keep the transparent side view, visible natural "
            "teeth, tongue and palate, and warm realistic lips. Friendly premium "
            "medical-teaching style, never creepy or exaggerated. "
        )
    else:
        opening = (
            "Photorealistic educational pronunciation reference using the supplied image "
            "as the exact first frame. Camera completely fixed, exact same identity, crop, "
            "lighting, skin tone and background throughout. The eyes are outside the frame. "
            "Friendly, natural, anatomically accurate mouth movement; never creepy or "
            "exaggerated. "
        )
    return (
        opening
        + "She clearly says only these four English words, once each, in this exact "
        + f"order: {phrases}. Put a clear silent pause of about 0.65 seconds between every "
        + "word. Do not merge, repeat or change them. The generated voice and the visible "
        + "lips, jaw, tongue and teeth must stay exactly synchronized with the requested word. "
        + "Do not say letter names, do not add words, no music, no background sound. "
        + "Use a natural, friendly adult voice and keep every articulation clear."
    )


def main():
    seed = 120421
    for orientation, image_name in (
        ("front", "saylume_front_ready.png"),
        ("side", "saylume_side_cutaway.png"),
    ):
        for group_id, _phonemes, words in GROUPS:
            prefix = f"{orientation}_words_{group_id}"
            print(f"GENERATE {prefix}: {words}", flush=True)
            generate(
                image_name=image_name,
                prompt=prompt_for(words, side=(orientation == "side")),
                prefix=prefix,
                seed=seed,
                width=512,
                height=320,
                length=226,
            )
            seed += 1


if __name__ == "__main__":
    main()

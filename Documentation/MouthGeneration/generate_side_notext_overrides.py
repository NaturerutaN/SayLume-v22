from __future__ import annotations

from comfy_minimax_client import generate


GROUPS = [
    ("B", ["van", "think", "this", "tea"], 440421),
    ("D", ["cat", "go", "sing", "hat"], 440422),
]


def prompt_for(words: list[str]) -> str:
    phrases = ", ".join(f"“{word}”" for word in words)
    return (
        "Photorealistic educational pronunciation reference using the supplied 90-degree "
        "side cutaway as the exact first frame. Camera completely fixed and identical "
        "throughout. Keep the transparent side view, visible natural teeth, tongue and "
        "palate, and warm realistic lips. Friendly premium medical-teaching style, never "
        "creepy or exaggerated. She clearly says only these four English words, once each, "
        f"in this exact order: {phrases}. Put a clear silent pause of about 0.65 seconds "
        "between every word. Do not merge, repeat or change them. The generated voice and "
        "the visible lips, jaw, tongue and teeth must stay exactly synchronized with the "
        "requested word. This is spoken audio only. Do not render captions, subtitles, "
        "labels, words, letters, typography, logos or any written text anywhere on screen. "
        "The entire background must remain clean and empty. No music, no background sound."
    )


def main():
    for group, words, seed in GROUPS:
        prefix = f"side_words_{group}_notext"
        print(f"GENERATE {prefix}: {words}", flush=True)
        generate(
            image_name="saylume_side_cutaway.png",
            prompt=prompt_for(words),
            prefix=prefix,
            seed=seed,
            width=512,
            height=320,
            length=226,
        )


if __name__ == "__main__":
    main()

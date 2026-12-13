from __future__ import annotations

from comfy_minimax_client import generate


WORDS = ["cat", "again", "sing", "hat"]


def main():
    phrases = ", ".join(f"“{word}”" for word in WORDS)
    prompt = (
        "Photorealistic educational pronunciation reference using the supplied 90-degree "
        "side cutaway as the exact first frame. Camera completely fixed and identical "
        "throughout. Keep the transparent side view, visible natural teeth, tongue and "
        "palate, and warm realistic lips. Friendly premium medical-teaching style, never "
        "creepy or exaggerated. The tongue must remain naturally inside the mouth and must "
        "never protrude beyond the lips. She clearly says only these four English words, "
        f"once each, in this exact order: {phrases}. Put a clear silent pause of about 0.65 "
        "seconds between every word. Do not merge, repeat or change them. The generated voice "
        "and the visible lips, jaw, tongue and teeth must stay exactly synchronized. This is "
        "spoken audio only. Do not render captions, subtitles, labels, words, letters, "
        "typography, logos or any written text anywhere on screen. The background must remain "
        "clean and empty. No music, no background sound."
    )
    generate(
        image_name="saylume_side_cutaway.png",
        prompt=prompt,
        prefix="side_words_D_again",
        seed=440499,
        width=512,
        height=320,
        length=226,
    )


if __name__ == "__main__":
    main()

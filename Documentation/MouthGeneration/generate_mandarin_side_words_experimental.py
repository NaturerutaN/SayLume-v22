from __future__ import annotations

from comfy_minimax_client import generate


GROUPS = [
    ("1", ["八", "趴", "妈", "发", "搭", "他", "拿", "拉"], 630421),
    ("2", ["哥", "科", "喝", "鸡", "七", "西", "知", "吃"], 630422),
    ("3", ["狮", "日", "资", "词", "思", "衣", "乌"], 630423),
]


def main():
    for group, syllables, seed in GROUPS:
        spoken = "、".join(syllables)
        prompt = (
            "Photorealistic Mandarin pronunciation teaching reference using the supplied "
            "90-degree side cutaway as the exact first frame. Camera completely fixed and "
            "identical throughout. Keep the transparent side view, visible natural teeth, "
            "tongue and palate, and warm realistic lips. Friendly premium medical-teaching "
            "style, never creepy or exaggerated. The tongue must stay naturally inside the "
            "mouth and must never protrude beyond the lips. She clearly pronounces the "
            f"following Mandarin syllables once each, in this exact order: {spoken}. Put a "
            "clear silent pause of about 0.35 seconds between every syllable. Do not merge, "
            "repeat or change them. The generated Mandarin voice and the visible lips, jaw, "
            "tongue and teeth must stay exactly synchronized. This is spoken audio only. "
            "Do not render captions, subtitles, Chinese characters, labels, words, letters, "
            "typography, logos or any written text anywhere on screen. The background must "
            "remain clean and empty. No music, no background sound."
        )
        generate(
            image_name="saylume_side_cutaway.png",
            prompt=prompt,
            prefix=f"side_mandarin_words_{group}",
            seed=seed,
            width=512,
            height=320,
            length=226,
        )


if __name__ == "__main__":
    main()

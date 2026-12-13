from __future__ import annotations

from comfy_minimax_client import generate


def main():
    for orientation, image_name, seed in (
        ("front", "saylume_front_ready.png", 770421),
        ("side", "saylume_side_cutaway.png", 770422),
    ):
        prompt = (
            "Photorealistic Mandarin pronunciation reference using the supplied image as "
            "the exact first frame. Camera fixed and identical throughout. "
            + (
                "Keep the transparent 90-degree side cutaway, visible teeth, tongue and "
                "palate, with the tongue staying naturally inside the mouth. "
                if orientation == "side"
                else "Keep the realistic frontal mouth macro-crop with eyes outside the frame. "
            )
            + "She clearly pronounces the Mandarin syllables “帮”、“风”、“东” once each, "
            "in that order, with a clear pause between them. The final velar nasal ng in "
            "each syllable must be visible and synchronized with the voice. Spoken audio "
            "only. Do not render captions, subtitles, Chinese characters, pinyin, letters, "
            "labels or any written text on screen. Friendly natural movement, never creepy."
        )
        generate(
            image_name=image_name,
            prompt=prompt,
            prefix=f"{orientation}_mandarin_ng",
            seed=seed,
            width=512,
            height=320,
            length=226,
        )


if __name__ == "__main__":
    main()

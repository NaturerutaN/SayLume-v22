# Mouth Generation Sequence

1. Run `generate_english_clean_minimax.py` for the 12 base English word
   groups.
2. Run `generate_side_notext_overrides.py` to replace side B without captions.
3. Run `generate_side_g_fix.py` to replace side D with `cat, again, sing, hat`
   and an intervocalic `/g/` that keeps the tongue naturally inside the mouth.
4. Run `build_english_clean_assets.py`. It requires exactly four separated
   audio events per group and aborts rather than using uniform fallback timing.
5. Run `audit_english_word_audio.py` to verify all target words with Faster
   Whisper Small.

The Mandarin sequence is `generate_mandarin_minimax.py` for the three frontal
groups and `generate_mandarin_side_clean.py` for the six compact side groups,
followed by `build_mandarin_mouth_assets.py`. The build strict-checks speech
spans and masks any unwanted text from the empty side background. Clean
MiniMax sheets are retained for the small set of retroflex/palatal initials
whose newly generated motion protruded the tongue outside the lips.

For complete word and sentence motion, run `generate_vowel_minimax.py` and
`build_vowel_mouth_assets.py`, then `generate_mandarin_ng.py` and
`build_mandarin_ng_assets.py`. These add seven English vowels, seven Mandarin
finals and the Mandarin `ng` final in both frontal and side views.

Finally run `audit_full_utterance_plan.py`. It verifies that every database
word and sentence resolves to at least two existing MiniMax visemes and that
there are no missing mouth assets.

`comfy_minimax_client.py` and `build_saylume_mouth_assets.py` are shared local
tools. They call only the local ComfyUI API at `127.0.0.1:8188`.

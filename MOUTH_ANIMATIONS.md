# SayLume Mouth Animations

The app bundles 124 MiniMax-generated sprite sheets:

- 31 English front views: 24 consonants + 7 vowel groups
- 31 English 90-degree side cutaways
- 31 Mandarin front views: 23 initials + 7 finals + `ng`
- 31 Mandarin 90-degree side cutaways

Every sheet is an eight-frame, `320 x 190` montage assembled into a
`2560 x 190` PNG. Sound items use `LocalMouthAnimationView`; words and sentences
use `UtteranceMouthAnimationView`, which plays a complete IPA/pinyin sequence of
MiniMax visemes from the first sound to the last.

## Generation

All source videos were generated locally in ComfyUI `0.39.0` with
MiniMax H3 Turbo:

- Model: `MiniMax-H3/minimax_h3_fl2va_pruned_w6a8.safetensors`
- Turbo LoRA: `MiniMax-H3/minimax_h3_turbo_v4_step600_ema.safetensors`
- Video VAE: `minimax_h3_video_vae_int8_convrot.safetensors`
- Audio VAE: `minimax_h3_audio_vae_fp32.safetensors`
- Output: 226 frames and one synchronized FLAC track per generated group

The frontal source is a realistic adult mouth macro-crop with the eyes outside
the frame. The side source is a fixed 90-degree profile cutaway with visible
teeth, tongue, palate and lips. Prompts require restrained, friendly,
anatomically accurate movement and prohibit exaggerated or uncanny motion.
Reproducible local generation scripts and prompt builders are included under
`Documentation/MouthGeneration`.

### English groups

- A: `moon, pie, boy, fish`
- B: `van, think, this, tea`
- C: `dog, no, lip, red`
- D front: `cat, go, sing, hat`
- D side: `cat, again, sing, hat`
- E: `sun, zoo, shoe, vision`
- F: `chair, judge, water, yes`

Each prompt requests four clear words with about 0.65 seconds of silence
between them. The strict build step requires exactly four separated audio
events, aborts instead of averaging timing when that check fails, and selects
the frames around the requested consonant. A local Whisper Small audit
confirmed that every expected target word appears in all 12 English source
groups. Side D uses the intervocalic `/g/` in `again`, avoiding an exaggerated
protruding-tongue result from the model.

Two side groups originally acquired unwanted on-screen captions. Side B was
regenerated with a no-text prompt. In side D, captions were isolated to the
empty background left of the face and removed with a mask-and-inpaint cleanup,
without altering the mouth, teeth or tongue.

### Mandarin groups

Mandarin uses exact pinyin initials rather than approximating `j/q/x` as
English `sh` or `z/c` as English `s`.

- Front 1: `b, p, m, f, d, t, n, l`
- Front 2: `g, k, h, j, q, x, zh, ch`
- Front 3: `sh, r, z, c, s, y, w`
- Side A: `b, p, m, f`
- Side B: `d, t, n, l`
- Side C: `g, k, h, j, q, x, zh, ch`
- Side D: `sh, r, z, c`
- Side E: `s, y, w`

The Mandarin prompts use the neutral-vowel carrier syllables `bō, pō, mō,
fō, dē, tē, nē, lē, gē, kē, hē, jī, qī, xī, zhī, chī, shī, rī, zī, cī,
sī, yī, wū`. The source voice, lips, jaw, tongue and teeth are generated
together. Every retained source group has an auditable speech-span count.

Some Mandarin retroflex/palatal generations protruded the tongue unnaturally
outside the lips. For `g, k, h, j, q, x, zh, ch`, the clean eight-sound
MiniMax group is retained. For `sh, r, z`, clean MiniMax mouth motion is
retained rather than using a visually unacceptable regenerated version.
No static drawing or SVG is substituted.

### Complete vowel and final groups

Seven English vowel mouth shapes and seven Mandarin final mouth shapes were
generated front and side with MiniMax. Mandarin also has a dedicated `ng`
final asset. Where a generated preview contained model-added text or an
unnatural tongue position, the builder substitutes clean MiniMax frames from
another source group. Text cleanup is limited to the empty background and
never paints over the mouth, teeth or tongue.

The runtime sequence planner uses the item's real IPA or pinyin, maps consonants,
vowels, diphthongs and syllable endings to visemes, then plays them in order.
Across the bundled catalogue:

- English words: 2 to 9 gestures
- English sentences: 7 to 45 gestures
- Mandarin words: 3 to 9 gestures
- Mandarin sentences: 9 to 48 gestures

## Runtime routing

- English content uses the `MouthFront-*` and `MouthSide-*` assets.
- Chinese content uses the `MouthFrontMandarin-*` and `MouthSideMandarin-*`
  assets.
- `LanguageDatabase.json` v2 maps all 944 Chinese and English sounds, words and
  sentences to an available generated mouth symbol. No database entry is mapped
  to a missing asset.

Validation requires 124 distinct sprite sheets, all at `2560 x 190`, with no
duplicate hashes and no missing Mandarin or English focus assets.

## Provenance audit

The final v21 audit maps all 124 assets back through 27 MiniMax H3 source
groups. It checks every retained asset frame against every frame in its
declared raw group, excluding the decorative side background from the image
difference. All 124 assets passed with a worst mouth-region mean absolute
difference of `5.300` on an 8-bit image scale. The ComfyUI PNG metadata for
every source group references the MiniMax H3 UNET and MiniMax H3 Turbo LoRA.
There are no HTML, SVG, GIF, WebP, MP4 or MOV mouth assets in the project.

The v21 animation pass adds a 45 ms cross-fade at phoneme boundaries and uses
ping-pong playback for isolated sound loops. The mouth demonstration is now
bound to the model audio playback state, so the sequence starts and stops with
the spoken example instead of running on an independent timer.

The v22 recording flow starts the front-camera face video with the microphone
take. As soon as the take stops, the completed face video is presented
automatically and looped until the learner closes the sheet.

Machine-readable results are in
`Documentation/MiniMaxProvenanceAudit.json` (frame-by-frame source indices,
MAE and correlation) and `Documentation/AssetProvenanceAudit.json` (raw-group
metadata and match summary). `Documentation/FullUtterancePlanAudit.json`
records full-sequence coverage for all 944 database entries.

This Windows environment cannot run `xcodebuild`, sign the app, or verify
playback on a physical iPhone. Those checks still need Xcode on macOS.

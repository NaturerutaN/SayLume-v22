# Third-Party and Media Notices

## Mouth Animations

SayLume uses 124 bundled sprite-sheet animations stored in
`SayLume/Resources/Assets.xcassets`:

- 31 English front-view sequences named `MouthFront-*`
- 31 English side-view sequences named `MouthSide-*`
- 31 Mandarin front-view sequences named `MouthFrontMandarin-*`
- 31 Mandarin side-view sequences named `MouthSideMandarin-*`

All 124 sprite sheets were generated locally for SayLume with the user's
installed ComfyUI MiniMax H3 Turbo image-to-video workflow. The source videos
used a realistic frontal mouth close-up and a 90-degree side cutaway with
visible teeth, tongue and palate. The app bundles only the resulting eight-frame
sprite sheets. No YouTube, icSpeech, SpeechSTAR, Rhubarb, or remote generation
service frames are included, and no user recording is sent to MiniMax.

## Speech Synthesis

For lessons without a bundled recording, model speech uses Apple's on-device `AVSpeechSynthesizer`. Availability and voice
quality depend on the voices installed on the user's iPhone.

## No Pronunciation-Accuracy Scoring

SayLume does not use a third-party speech-recognition or pronunciation-score
SDK. Guidance compares timing, voicing, pitch and spectral features locally.


## Reference audio

Free Spoken Digit Dataset (FSDD) — Jakobovski and contributors
Source: https://github.com/Jakobovski/free-spoken-digit-dataset
Dataset license: Creative Commons Attribution-ShareAlike 4.0 International
https://creativecommons.org/licenses/by-sa/4.0/
20 original, unmodified WAV recordings: 0 to 9, speakers jackson and nicolas, take 0.
See manifest.json for the exact file URLs, text, speaker IDs, language, sample rates and SHA-256 checksums.
The original recordings remain available under CC BY-SA 4.0. No endorsement is implied.

Eight original Mandarin syllable MP3s (ma1–4, ba1–4) from
https://github.com/davinfifield/mp3-chinese-pinyin-sound
The repository publishes the Unlicense. See PINYIN-LICENSE.txt and tones.json.
Speakers are not identified. These examples illustrate tone patterns.

## Bundled language database

`LanguageDatabase.json` contains 944 offline practice entries for Mandarin and
English sounds, words and sentences.

- CMU Pronouncing Dictionary, BSD-style license:
  https://github.com/cmusphinx/cmudict
- CC-CEDICT, Creative Commons Attribution-ShareAlike 3.0:
  https://www.mdbg.net/chinese/dictionary?page=cedict
- Tatoeba filtered sentence subsets, Creative Commons Attribution 2.0 France:
  https://tatoeba.org/

Source sentence IDs are retained in the catalogue. No endorsement by the
dataset authors or Tatoeba contributors is implied.

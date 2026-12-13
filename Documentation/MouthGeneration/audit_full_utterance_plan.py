from __future__ import annotations

import json
import unicodedata
from collections import Counter
from pathlib import Path


WORK = Path(__file__).resolve().parent
PROJECT = WORK / "saylume-ios-v12-final" / "SayLume-iOS"
DATABASE = PROJECT / "SayLume" / "Resources" / "LanguageDatabase.json"
ASSETS = PROJECT / "SayLume" / "Resources" / "Assets.xcassets"

ENGLISH_MAP = [
    ("tʃ", ["ch"]), ("dʒ", ["jh"]), ("eɪ", ["v-e", "v-i"]),
    ("aɪ", ["v-a", "v-i"]), ("ɔɪ", ["v-o", "v-i"]),
    ("oʊ", ["v-o", "v-u"]), ("aʊ", ["v-a", "v-u"]),
    ("ɪɹ", ["v-i", "r"]), ("ɛɹ", ["v-e", "r"]), ("ʊɹ", ["v-u", "r"]),
    ("i", ["v-i"]), ("ɪ", ["v-i"]), ("ɛ", ["v-e"]), ("æ", ["v-ae"]),
    ("ɑ", ["v-a"]), ("ɒ", ["v-o"]), ("ɔ", ["v-o"]), ("ʊ", ["v-u"]),
    ("u", ["v-u"]), ("ʌ", ["v-a"]), ("ə", ["v-er"]), ("ɚ", ["v-er"]),
    ("ɝ", ["v-er"]), ("ɜ", ["v-er"]), ("ɐ", ["v-a"]), ("ɘ", ["v-er"]),
    ("ɵ", ["v-o"]), ("ɤ", ["v-o"]), ("ɨ", ["v-i"]), ("ʉ", ["v-u"]),
    ("ɯ", ["v-u"]), ("e", ["v-e"]), ("a", ["v-a"]), ("o", ["v-o"]),
    ("θ", ["th"]), ("ð", ["dh"]), ("ʃ", ["sh"]), ("ʒ", ["zh"]),
    ("ŋ", ["ng"]), ("ɹ", ["r"]), ("ɡ", ["g"]), ("j", ["y"]),
    ("p", ["p"]), ("b", ["b"]), ("t", ["t"]), ("d", ["d"]),
    ("k", ["k"]), ("g", ["g"]), ("f", ["f"]), ("v", ["v"]),
    ("s", ["s"]), ("z", ["z"]), ("h", ["h"]), ("m", ["m"]),
    ("n", ["n"]), ("ɲ", ["n"]), ("ɳ", ["n"]), ("ɴ", ["ng"]),
    ("l", ["l"]), ("ɫ", ["l"]), ("r", ["r"]), ("ɾ", ["t"]),
    ("w", ["w"]), ("ʍ", ["w"]), ("ʔ", ["h"]), ("y", ["y"]),
]
ENGLISH_MAP.sort(key=lambda item: len(item[0]), reverse=True)

MANDARIN_INITIALS = [
    "zh", "ch", "sh", "b", "p", "m", "f", "d", "t", "n", "l",
    "g", "k", "h", "j", "q", "x", "r", "z", "c", "s", "y", "w",
]


def english_plan(text):
    normalized = text.replace("ɡ", "g").replace("ɹ", "r")
    ignored = set("/[]().ˈˌː‿- \n\t")
    normalized = "".join(char for char in normalized if char not in ignored)
    result = []
    index = 0
    while index < len(normalized):
        for token, symbols in ENGLISH_MAP:
            if normalized.startswith(token, index):
                result.extend(symbols)
                index += len(token)
                break
        else:
            index += 1
    return result


def normalize_pinyin(text):
    text = (
        text.replace("ü", "v")
        .replace("ǖ", "v")
        .replace("ǘ", "v")
        .replace("ǚ", "v")
        .replace("ǜ", "v")
        .replace("u:", "v")
    )
    text = "".join(
        char for char in unicodedata.normalize("NFD", text)
        if unicodedata.category(char) != "Mn"
    )
    return text.lower()


def final_plan(final):
    if final == "er":
        return ["v-er"]
    result = []
    index = 0
    while index < len(final):
        if final.startswith("ng", index):
            result.append("ng")
            index += 2
            continue
        char = final[index]
        result.append(
            {
                "a": "v-a",
                "o": "v-o",
                "e": "v-e",
                "i": "v-i",
                "u": "v-u",
                "v": "v-v",
                "n": "n",
                "m": "m",
                "r": "v-er",
            }.get(char)
        )
        result = [item for item in result if item]
        index += 1
    return result


def mandarin_plan(text):
    normalized = normalize_pinyin(text)
    syllables = [
        token for token in "".join(
            char if char.isalpha() else " " for char in normalized
        ).split()
        if token
    ]
    result = []
    for syllable in syllables:
        if syllable == "er":
            result.append("v-er")
            continue
        if syllable.startswith("yu"):
            result.extend(["y", "v-v"])
            syllable = syllable[2:]
        elif syllable.startswith("y"):
            syllable = syllable[1:]
        elif syllable.startswith("w"):
            result.append("w")
            syllable = syllable[1:]
        else:
            initial = next(
                (value for value in MANDARIN_INITIALS if syllable.startswith(value)),
                None,
            )
            if initial:
                result.append(initial)
                syllable = syllable[len(initial):]
                if initial in {"j", "q", "x"} and syllable.startswith("u"):
                    syllable = "v" + syllable[1:]
        result.extend(final_plan(syllable))
    return result


def merged_count(symbols):
    previous = None
    count = 0
    for symbol in symbols:
        if symbol != previous:
            count += 1
            previous = symbol
    return count


def main():
    data = json.loads(DATABASE.read_text(encoding="utf-8"))
    available = {
        "english": {
            path.name.split(".imageset")[0].replace("MouthFront-", "")
            for path in ASSETS.glob("MouthFront-*.imageset")
        },
        "mandarin": {
            path.name.split(".imageset")[0].replace("MouthFrontMandarin-", "")
            for path in ASSETS.glob("MouthFrontMandarin-*.imageset")
        },
    }
    errors = []
    stats = {}
    used_symbols = {"english": Counter(), "mandarin": Counter()}
    for language in ("english", "mandarin"):
        database_language = "chinese" if language == "mandarin" else "english"
        for category in ("sounds", "words", "sentences"):
            counts = []
            for item in data[database_language][category]:
                plan = (
                    english_plan(item["phonetic"])
                    if language == "english"
                    else mandarin_plan(item["phonetic"])
                )
                if item["kind"] == "sound":
                    plan = [item["focusSound"]]
                elif len(plan) < 2:
                    plan = [item["focusSound"]]
                used_symbols[language].update(plan)
                missing = sorted(set(plan) - available[language])
                if missing:
                    errors.append(f"{item['id']}: missing {missing}")
                count = merged_count(plan)
                counts.append(count)
                if category != "sounds" and count < 2:
                    errors.append(f"{item['id']}: incomplete plan {plan}")
            stats[f"{language}/{category}"] = {
                "items": len(counts),
                "minGestures": min(counts, default=0),
                "maxGestures": max(counts, default=0),
                "averageGestures": round(sum(counts) / max(1, len(counts)), 2),
            }

    payload = {
        "availableAssetCounts": {
            language: len(values) for language, values in available.items()
        },
        "stats": stats,
        "usedSymbols": {
            language: sorted(counter) for language, counter in used_symbols.items()
        },
        "errors": errors,
    }
    output = WORK / "mouth-alignment-audit" / "full_utterance_plan_audit.json"
    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_text(
        json.dumps(payload, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    payload["output"] = str(output)
    print(json.dumps(payload, ensure_ascii=False, indent=2))
    if errors:
        raise SystemExit(1)


if __name__ == "__main__":
    main()

import Foundation

struct UserProfile: Codable, Equatable {
    var name: String
    var age: Int
}

enum PracticeKind: String, Codable, Hashable {
    case sound
    case word
    case sentence
}

enum PitchMode: String, Codable, CaseIterable, Hashable {
    case say
    case ask
    case hold
    case both
    case turn

    var label: String {
        switch self {
        case .say: return "Say it"
        case .ask: return "Ask it"
        case .hold: return "Hold note"
        case .both: return "Say it / Ask it"
        case .turn: return "Turn"
        }
    }
}

struct PracticeItem: Identifiable, Hashable {
    private static let unvoicedSymbols: Set<String> = [
        "p", "t", "k", "f", "θ", "s", "ʃ", "tʃ", "h"
    ]
    private static let shortBurstSymbols: Set<String> = [
        "p", "b", "t", "d", "k", "g", "tʃ", "dʒ"
    ]

    let id: String
    let kind: PracticeKind
    let title: String
    let phonetic: String
    let cue: String
    let hint: String
    let focusSound: String
    let speechText: String
    let mode: PitchMode
    let joinSummary: String?

    var cueLabel: String {
        switch kind {
        case .sound: return "Sound"
        case .word: return "Word cue"
        case .sentence: return "Sentence cue"
        }
    }

    var subtitle: String {
        switch kind {
        case .sound: return "\(phonetic) · \(cue)"
        case .word: return "\(phonetic) · \(cue)"
        case .sentence: return joinSummary ?? "sentence"
        }
    }

    var isUnvoicedSound: Bool {
        kind == .sound && Self.unvoicedSymbols.contains(focusSound)
    }

    var isShortBurstSound: Bool {
        kind == .sound && Self.shortBurstSymbols.contains(focusSound)
    }
}

enum ContentLibrary {
    private static let soundSpeech: [String: String] = [
        "m": "mmm", "p": "puh", "b": "buh", "f": "fff", "v": "vvv",
        "θ": "th", "ð": "the", "t": "tuh", "d": "duh", "n": "nnn",
        "l": "lll", "s": "sss", "z": "zzz", "ʃ": "sh", "ʒ": "zh",
        "tʃ": "ch", "dʒ": "juh", "k": "kuh", "g": "guh", "ŋ": "ng",
        "r": "rrr", "w": "wuh", "j": "yuh", "h": "huh"
    ]

    private static let wordFocus: [String: String] = [
        "more": "m", "see": "s", "juice": "dʒ", "sun": "s",
        "apple": "p", "mama": "m", "pop": "p", "no": "n",
        "look": "l", "shoe": "ʃ", "key": "k", "go": "g",
        "red": "r", "we": "w", "yes": "j", "hat": "h",
        "think": "θ", "dog": "d"
    ]

    static let sounds: [PracticeItem] = [
        makeSound("m", "/m/", "lips together · hum", "hum it with the lips closed, air out of the nose"),
        makeSound("p", "/p/", "lips pop · one puff", "close the lips, hold the air, let it pop"),
        makeSound("b", "/b/", "lips pop · voice on", "the same pop, with the voice already on"),
        makeSound("f", "/f/", "teeth on lip · keep blowing", "top teeth on the bottom lip, and the air keeps going"),
        makeSound("v", "/v/", "teeth on lip · voice on", "the same shape, with the voice on"),
        makeSound("θ", "/θ/", "tongue between teeth · blow", "the tip out between the teeth, thin air"),
        makeSound("ð", "/ð/", "tongue between teeth · voice", "the same, with the voice on"),
        makeSound("t", "/t/", "tongue on the ridge · one tap", "the tip on the bump behind the teeth, one clean tap"),
        makeSound("d", "/d/", "tongue on the ridge · voice", "the same tap, voice on from the start"),
        makeSound("n", "/n/", "tongue on the ridge · nose", "tip up, and the air goes out of the nose"),
        makeSound("l", "/l/", "tongue up · air at the sides", "tip up, air around the sides of the tongue"),
        makeSound("s", "/s/", "tongue near the ridge · thin air", "the tip close to the ridge, a thin line of air"),
        makeSound("z", "/z/", "same as /s/ · voice on", "hold the /s/ shape and turn the voice on"),
        makeSound("ʃ", "/ʃ/", "lips a little round · tongue back", "pull the tongue back, round the lips a little"),
        makeSound("ʒ", "/ʒ/", "same as /ʃ/ · voice on", "the /ʃ/ shape with the voice on"),
        makeSound("tʃ", "/tʃ/", "t then ʃ · one movement", "start with a t, finish with a ʃ, no gap"),
        makeSound("dʒ", "/dʒ/", "d then ʒ · one movement", "start with a d, finish with a ʒ, no gap"),
        makeSound("k", "/k/", "back of tongue up · one puff", "the back of the tongue to the back, one puff"),
        makeSound("g", "/g/", "back of tongue up · voice", "the same, with the voice on"),
        makeSound("ŋ", "/ŋ/", "back up · hum through the nose", "the back closes, the air goes through the nose"),
        makeSound("r", "/r/", "tongue curled · no touch", "curl the tip back, and let it touch nothing"),
        makeSound("w", "/w/", "lips round · then open", "start round, then open into the vowel"),
        makeSound("j", "/j/", "tongue high · then open", "the tongue up to the roof, then open"),
        makeSound("h", "/h/", "open mouth · warm air", "the mouth is open and nothing blocks the air")
    ]

    static let words: [PracticeItem] = [
        makeWord("more", "/mɔːr/", "lips close", .both),
        makeWord("see", "/siː/", "long vowel", .say),
        makeWord("juice", "/dʒuːs/", "rounded", .say),
        makeWord("sun", "/sʌn/", "the groove", .say),
        makeWord("apple", "/ˈæpəl/", "open jaw", .say),
        makeWord("mama", "/ˈmɑːmɑː/", "lips together, twice", .say),
        makeWord("pop", "/pɒp/", "one puff out", .say),
        makeWord("no", "/nəʊ/", "nose, then round", .say),
        makeWord("look", "/lʊk/", "tongue up, short", .say),
        makeWord("shoe", "/ʃuː/", "lips forward", .say),
        makeWord("key", "/kiː/", "back of the tongue up", .say),
        makeWord("go", "/ɡəʊ/", "voice on, then round", .say),
        makeWord("red", "/red/", "tongue curled", .say),
        makeWord("we", "/wiː/", "round, then spread", .say),
        makeWord("yes", "/jes/", "tongue high, then open", .say),
        makeWord("hat", "/hæt/", "warm air, jaw open", .say),
        makeWord("think", "/θɪŋk/", "tongue between the teeth", .say),
        makeWord("dog", "/dɒɡ/", "one tap, voice on", .say)
    ]

    static let sentences: [PracticeItem] = [
        makeSentence("Do you want some juice", "5 words · hold two together · a sound disappears", .ask, "hold the two together"),
        makeSentence("Can I have some apple juice", "7 words · two holds · one small join", .ask, "keep it one line"),
        makeSentence("Do you want some? — Yes please", "turn · two lines · one sound disappears", .turn, "turn, then answer"),
        makeSentence("I want more", "3 words · one hold", .say, "one clear landing"),
        makeSentence("Look at the sun", "4 words · two holds", .say, "keep the beat even"),
        makeSentence("My shoe is red", "4 words · two holds", .say, "keep the ending open"),
        makeSentence("Can I have it please", "5 words · three holds", .ask, "keep the middle light")
    ]

    static let chineseSounds: [PracticeItem] = [
        makeLocalizedSound("妈", "mā", "m", "双唇闭合后张开", "先双唇闭合，再放松张开，保持高平调", "妈"),
        makeLocalizedSound("麻", "má", "m", "双唇闭合后张开", "双唇闭合再张开，声音向上抬", "麻"),
        makeLocalizedSound("马", "mǎ", "m", "双唇闭合后张开", "双唇闭合再张开，先降一点再抬起", "马"),
        makeLocalizedSound("骂", "mà", "m", "双唇闭合后张开", "双唇闭合再张开，声音向下降", "骂"),
        makeLocalizedSound("八", "bā", "b", "双唇轻碰", "双唇轻碰一下，马上张开", "八"),
        makeLocalizedSound("拔", "bá", "b", "双唇轻碰", "短促碰唇，随后向上抬", "拔"),
        makeLocalizedSound("把", "bǎ", "b", "双唇轻碰", "短促碰唇，先降再抬", "把"),
        makeLocalizedSound("爸", "bà", "b", "双唇轻碰", "短促碰唇，声音向下降", "爸"),
        makeLocalizedSound("低", "dī", "d", "舌尖碰上牙龈", "舌尖轻碰上门牙后方，保持高平调", "低"),
        makeLocalizedSound("敌", "dí", "d", "舌尖碰上牙龈", "舌尖轻碰后迅速放开，声音向上抬", "敌"),
        makeLocalizedSound("底", "dǐ", "d", "舌尖碰上牙龈", "舌尖轻碰后放开，先降再抬", "底"),
        makeLocalizedSound("弟", "dì", "d", "舌尖碰上牙龈", "舌尖轻碰后放开，声音向下降", "弟"),
        makeLocalizedSound("知", "zhī", "zh", "舌尖向后卷", "舌尖略向后卷，保持平稳高音", "知"),
        makeLocalizedSound("直", "zhí", "zh", "舌尖向后卷", "舌尖向后卷，声音向上抬", "直"),
        makeLocalizedSound("纸", "zhǐ", "zh", "舌尖向后卷", "舌尖向后卷，先降再抬", "纸"),
        makeLocalizedSound("志", "zhì", "zh", "舌尖向后卷", "舌尖向后卷，声音向下降", "志")
    ]

    static let chineseWords: [PracticeItem] = [
        makeLocalizedWord("妈妈", "māma", "m", "双唇先闭合"),
        makeLocalizedWord("爸爸", "bàba", "b", "双唇轻碰"),
        makeLocalizedWord("你好", "nǐ hǎo", "n", "舌尖抵住上牙龈"),
        makeLocalizedWord("小马", "xiǎo mǎ", "m", "最后双唇闭合"),
        makeLocalizedWord("大米", "dà mǐ", "d", "舌尖轻碰上牙龈"),
        makeLocalizedWord("兔子", "tùzi", "t", "舌尖短促放开"),
        makeLocalizedWord("苹果", "píngguǒ", "p", "双唇先闭合再放开"),
        makeLocalizedWord("葡萄", "pútao", "p", "双唇短促放开"),
        makeLocalizedWord("月亮", "yuèliang", "y", "舌面抬高再打开"),
        makeLocalizedWord("红色", "hóngsè", "h", "口腔打开送气"),
        makeLocalizedWord("小狗", "xiǎogǒu", "g", "舌根抬起"),
        makeLocalizedWord("头发", "tóufa", "t", "舌尖轻碰上牙龈"),
        makeLocalizedWord("开心", "kāixīn", "k", "舌根短促放开"),
        makeLocalizedWord("朋友", "péngyou", "p", "双唇先闭合再放开")
    ]

    static let chineseSentences: [PracticeItem] = [
        makeLocalizedSentence("你好吗？", "nǐ hǎo ma", "n", "三声加轻声，结尾向上问"),
        makeLocalizedSentence("我很好。", "wǒ hěn hǎo", "h", "三个三声连读，节奏放稳"),
        makeLocalizedSentence("请给我水。", "qǐng gěi wǒ shuǐ", "g", "先轻后重，最后慢下来"),
        makeLocalizedSentence("我喜欢苹果。", "wǒ xǐhuan píngguǒ", "p", "中间连紧，最后双唇闭合"),
        makeLocalizedSentence("今天天气很好。", "jīntiān tiānqì hěn hǎo", "t", "分成两个短句，保持平稳"),
        makeLocalizedSentence("我们一起去公园。", "wǒmen yìqǐ qù gōngyuán", "g", "一口气说完，最后放慢"),
        makeLocalizedSentence("谢谢你的帮助。", "xièxie nǐ de bāngzhù", "n", "先轻声道谢，再清楚收尾")
    ]

    static let allItems =
        sounds + words + sentences + chineseSounds + chineseWords + chineseSentences +
        BundledLanguageDatabase.chineseSounds + BundledLanguageDatabase.chineseWords +
        BundledLanguageDatabase.chineseSentences + BundledLanguageDatabase.englishSounds +
        BundledLanguageDatabase.englishWords + BundledLanguageDatabase.englishSentences

    static func sounds(for language: String) -> [PracticeItem] {
        if language == "中文", !BundledLanguageDatabase.chineseSounds.isEmpty {
            return BundledLanguageDatabase.chineseSounds
        }
        if language != "中文", !BundledLanguageDatabase.englishSounds.isEmpty {
            return BundledLanguageDatabase.englishSounds
        }
        return language == "中文" ? chineseSounds : sounds
    }

    static func words(for language: String) -> [PracticeItem] {
        if language == "中文", !BundledLanguageDatabase.chineseWords.isEmpty {
            return BundledLanguageDatabase.chineseWords
        }
        if language != "中文", !BundledLanguageDatabase.englishWords.isEmpty {
            return BundledLanguageDatabase.englishWords
        }
        return language == "中文" ? chineseWords : words
    }

    static func sentences(for language: String) -> [PracticeItem] {
        if language == "中文", !BundledLanguageDatabase.chineseSentences.isEmpty {
            return BundledLanguageDatabase.chineseSentences
        }
        if language != "中文", !BundledLanguageDatabase.englishSentences.isEmpty {
            return BundledLanguageDatabase.englishSentences
        }
        return language == "中文" ? chineseSentences : sentences
    }

    static func items(for language: String) -> [PracticeItem] {
        if language == "中文" {
            return sounds(for: language) + words(for: language) + sentences(for: language) + LabTarget.mandarin.map(\.item)
        }
        return sounds(for: language) + words(for: language) + sentences(for: language) + LabTarget.digits.map(\.item)
    }

    static func item(id: String) -> PracticeItem? {
        allItems.first { $0.id == id } ?? LabTarget.additional.first { $0.id == id }?.item
    }

    private static func makeSound(_ symbol: String, _ ipa: String, _ cue: String, _ hint: String) -> PracticeItem {
        return PracticeItem(
            id: "sound-\(symbol)",
            kind: .sound,
            title: symbol,
            phonetic: ipa,
            cue: cue,
            hint: hint,
            focusSound: symbol,
            speechText: soundSpeech[symbol] ?? symbol,
            mode: .hold,
            joinSummary: nil
        )
    }

    private static func makeLocalizedSound(
        _ title: String,
        _ phonetic: String,
        _ focus: String,
        _ cue: String,
        _ hint: String,
        _ speechText: String
    ) -> PracticeItem {
        PracticeItem(
            id: "zh-sound-\(title)",
            kind: .sound,
            title: title,
            phonetic: phonetic,
            cue: cue,
            hint: hint,
            focusSound: focus,
            speechText: speechText,
            mode: .hold,
            joinSummary: nil
        )
    }

    private static func makeWord(_ title: String, _ ipa: String, _ cue: String, _ mode: PitchMode) -> PracticeItem {
        let sound = wordFocus[title] ?? "m"
        return PracticeItem(
            id: "word-\(title)",
            kind: .word,
            title: title,
            phonetic: ipa,
            cue: cue,
            hint: cue,
            focusSound: sound,
            speechText: title,
            mode: mode,
            joinSummary: nil
        )
    }

    private static func makeLocalizedWord(
        _ title: String,
        _ phonetic: String,
        _ focus: String,
        _ cue: String
    ) -> PracticeItem {
        PracticeItem(
            id: "zh-word-\(title)",
            kind: .word,
            title: title,
            phonetic: phonetic,
            cue: cue,
            hint: cue,
            focusSound: focus,
            speechText: title,
            mode: .say,
            joinSummary: nil
        )
    }

    private static func makeSentence(_ title: String, _ cue: String, _ mode: PitchMode, _ hint: String) -> PracticeItem {
        let focus = sentenceFocus(title)
        return PracticeItem(
            id: "sentence-\(title)",
            kind: .sentence,
            title: title,
            phonetic: "",
            cue: cue,
            hint: hint,
            focusSound: focus,
            speechText: title.replacingOccurrences(of: "—", with: ","),
            mode: mode,
            joinSummary: cue
        )
    }

    private static func makeLocalizedSentence(
        _ title: String,
        _ phonetic: String,
        _ focus: String,
        _ cue: String
    ) -> PracticeItem {
        PracticeItem(
            id: "zh-sentence-\(title)",
            kind: .sentence,
            title: title,
            phonetic: phonetic,
            cue: cue,
            hint: cue,
            focusSound: focus,
            speechText: title,
            mode: title.hasSuffix("？") ? .ask : .say,
            joinSummary: phonetic
        )
    }

    private static func sentenceFocus(_ title: String) -> String {
        let lower = title.lowercased()
        if lower.hasPrefix("do") { return "d" }
        if lower.hasPrefix("can") { return "k" }
        if lower.hasPrefix("i") { return "w" }
        if lower.hasPrefix("look") { return "l" }
        if lower.hasPrefix("my") { return "m" }
        return "m"
    }
}

private struct BundledLanguageDatabasePayload: Decodable {
    let chinese: BundledLanguageDatabaseSection
    let english: BundledLanguageDatabaseSection
}

private struct BundledLanguageDatabaseSection: Decodable {
    let sounds: [BundledLanguageDatabaseItem]
    let words: [BundledLanguageDatabaseItem]
    let sentences: [BundledLanguageDatabaseItem]
}

private struct BundledLanguageDatabaseItem: Decodable {
    let id: String
    let kind: String
    let title: String
    let phonetic: String
    let cue: String
    let hint: String
    let focusSound: String
    let speechText: String
    let mode: String
    let joinSummary: String?

    var practiceItem: PracticeItem? {
        guard
            let practiceKind = PracticeKind(rawValue: kind),
            let pitchMode = PitchMode(rawValue: mode),
            !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        else { return nil }
        return PracticeItem(
            id: id,
            kind: practiceKind,
            title: title,
            phonetic: phonetic,
            cue: cue,
            hint: hint,
            focusSound: focusSound.isEmpty ? "h" : focusSound,
            speechText: speechText.isEmpty ? title : speechText,
            mode: pitchMode,
            joinSummary: joinSummary
        )
    }
}

private enum BundledLanguageDatabase {
    static let payload: BundledLanguageDatabasePayload? = {
        guard
            let url = Bundle.main.url(forResource: "LanguageDatabase", withExtension: "json"),
            let data = try? Data(contentsOf: url)
        else { return nil }
        return try? JSONDecoder().decode(BundledLanguageDatabasePayload.self, from: data)
    }()

    static let chineseSounds = payload?.chinese.sounds.compactMap(\.practiceItem) ?? []
    static let chineseWords = payload?.chinese.words.compactMap(\.practiceItem) ?? []
    static let chineseSentences = payload?.chinese.sentences.compactMap(\.practiceItem) ?? []
    static let englishSounds = payload?.english.sounds.compactMap(\.practiceItem) ?? []
    static let englishWords = payload?.english.words.compactMap(\.practiceItem) ?? []
    static let englishSentences = payload?.english.sentences.compactMap(\.practiceItem) ?? []
}

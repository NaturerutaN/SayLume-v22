import Combine
import AVFoundation
import Foundation
import SwiftUI
import UIKit

enum MouthAnimationKind {
    case front
    case side

    func assetPrefix(language: MouthAnimationLanguage) -> String {
        switch (self, language) {
        case (.front, .english): return "MouthFront"
        case (.side, .english): return "MouthSide"
        case (.front, .mandarin): return "MouthFrontMandarin"
        case (.side, .mandarin): return "MouthSideMandarin"
        }
    }
}

enum MouthAnimationLanguage: Equatable {
    case english
    case mandarin
}

private struct MouthGesturePlan {
    let symbols: [String]
    let durations: [TimeInterval]
    let starts: [TimeInterval]
    let totalDuration: TimeInterval

    struct Pose {
        let symbol: String
        let frame: Int
        let nextSymbol: String
        let nextFrame: Int
        let blend: Double
    }

    func pose(at elapsed: TimeInterval) -> Pose {
        guard !symbols.isEmpty else {
            return Pose(symbol: "h", frame: 0, nextSymbol: "h", nextFrame: 0, blend: 0)
        }
        let time = max(0, elapsed)
        if time >= totalDuration {
            let last = symbols[symbols.count - 1]
            return Pose(symbol: last, frame: 7, nextSymbol: last, nextFrame: 7, blend: 0)
        }
        var lower = 0
        var upper = starts.count - 1
        while lower < upper {
            let middle = (lower + upper + 1) / 2
            if starts[middle] <= time {
                lower = middle
            } else {
                upper = middle - 1
            }
        }
        let local = max(0, time - starts[lower])
        let progress = min(0.999, local / max(0.03, durations[lower]))
        let frame = min(7, max(0, Int(progress * 8)))
        guard lower + 1 < symbols.count else {
            return Pose(
                symbol: symbols[lower],
                frame: frame,
                nextSymbol: symbols[lower],
                nextFrame: frame,
                blend: 0
            )
        }

        // MiniMax sheets are continuous eight-frame clips, but switching between
        // phonemes is a new clip. A short overlap hides the hard cut without
        // making the mouth look like it is sliding between unrelated faces.
        let transition: TimeInterval = 0.045
        let remaining = max(0, durations[lower] - local)
        let blend = remaining < transition
            ? min(1, max(0, 1 - remaining / transition))
            : 0
        return Pose(
            symbol: symbols[lower],
            frame: frame,
            nextSymbol: symbols[lower + 1],
            nextFrame: 0,
            blend: blend
        )
    }
}

private enum MouthGesturePlanner {
    private static let mandarinInitials = [
        "zh", "ch", "sh", "b", "p", "m", "f", "d", "t", "n", "l",
        "g", "k", "h", "j", "q", "x", "r", "z", "c", "s", "y", "w",
    ]

    private static let englishMappings: [(String, [String])] = [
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
        ("w", ["w"]), ("ʍ", ["w"]), ("ʔ", ["h"]),
        ("y", ["y"]),
    ]
    private static let sortedEnglishMappings = englishMappings.sorted {
        $0.0.count > $1.0.count
    }

    static func plan(
        for item: PracticeItem,
        language: MouthAnimationLanguage,
        playbackDuration: TimeInterval? = nil
    ) -> MouthGesturePlan {
        let raw: [String]
        switch language {
        case .mandarin:
            raw = mandarinGestures(from: item.phonetic)
        case .english:
            raw = englishGestures(from: item.phonetic)
        }
        let fallback = item.focusSound.isEmpty ? "h" : item.focusSound
        let source = raw.count >= 2 || item.kind == .sound ? raw : [fallback]
        let symbols = source.isEmpty ? [fallback] : source

        var mergedSymbols: [String] = []
        var durations: [TimeInterval] = []
        for symbol in symbols {
            if mergedSymbols.last == symbol {
                durations[durations.count - 1] += 0.025
            } else {
                mergedSymbols.append(symbol)
                durations.append(weight(for: symbol))
            }
        }

        let estimatedDuration = durations.reduce(0, +)
        if let playbackDuration,
           playbackDuration > 0.08,
           estimatedDuration > 0 {
            let scale = min(2.25, max(0.45, playbackDuration / estimatedDuration))
            durations = durations.map { $0 * scale }
        }

        var starts: [TimeInterval] = []
        var cursor: TimeInterval = 0
        for duration in durations {
            starts.append(cursor)
            cursor += duration
        }
        return MouthGesturePlan(
            symbols: mergedSymbols,
            durations: durations,
            starts: starts,
            totalDuration: cursor
        )
    }

    private static func weight(for symbol: String) -> TimeInterval {
        if symbol.hasPrefix("v-") { return 0.16 }
        switch symbol {
        case "p", "b", "t", "d", "k", "g": return 0.075
        case "f", "v", "s", "z", "sh", "zh", "th", "dh", "h": return 0.11
        case "ch", "jh": return 0.13
        case "m", "n", "ng": return 0.115
        case "l", "r", "w", "y": return 0.105
        default: return 0.10
        }
    }

    private static func englishGestures(from phonetic: String) -> [String] {
        var text = phonetic
            .replacingOccurrences(of: "ɡ", with: "g")
            .replacingOccurrences(of: "ɹ", with: "r")
        let ignored = CharacterSet(charactersIn: "/[]().ˈˌː‿-")
            .union(.whitespacesAndNewlines)
        text = text.unicodeScalars
            .filter { !ignored.contains($0) }
            .map(String.init)
            .joined()

        var result: [String] = []
        var index = text.startIndex
        while index < text.endIndex {
            var matched = false
            for (token, symbols) in sortedEnglishMappings {
                if text[index...].hasPrefix(token) {
                    result.append(contentsOf: symbols)
                    index = text.index(index, offsetBy: token.count)
                    matched = true
                    break
                }
            }
            if !matched {
                index = text.index(after: index)
            }
        }
        return result
    }

    private static func mandarinGestures(from phonetic: String) -> [String] {
        var normalized = phonetic
            .replacingOccurrences(of: "ü", with: "v")
            .replacingOccurrences(of: "ǖ", with: "v")
            .replacingOccurrences(of: "ǘ", with: "v")
            .replacingOccurrences(of: "ǚ", with: "v")
            .replacingOccurrences(of: "ǜ", with: "v")
            .replacingOccurrences(of: "u:", with: "v")
        normalized = normalized.folding(
            options: [.diacriticInsensitive, .caseInsensitive],
            locale: Locale(identifier: "zh_CN")
        )
        let syllables = normalized
            .components(separatedBy: CharacterSet.letters.inverted)
            .filter { !$0.isEmpty }

        var result: [String] = []
        for var syllable in syllables {
            if syllable == "er" {
                result.append("v-er")
                continue
            }
            if syllable.hasPrefix("yu") {
                result.append(contentsOf: ["y", "v-v"])
                syllable = String(syllable.dropFirst(2))
            } else if syllable.hasPrefix("y") {
                syllable = String(syllable.dropFirst())
            } else if syllable.hasPrefix("w") {
                result.append("w")
                syllable = String(syllable.dropFirst())
            } else {
                if let initial = mandarinInitials.first(where: { syllable.hasPrefix($0) }) {
                    result.append(initial)
                    syllable = String(syllable.dropFirst(initial.count))
                    if ["j", "q", "x"].contains(initial), syllable.hasPrefix("u") {
                        syllable = "v" + String(syllable.dropFirst())
                    }
                }
            }
            result.append(contentsOf: finalGestures(syllable))
        }
        return result
    }

    private static func finalGestures(_ final: String) -> [String] {
        if final == "er" { return ["v-er"] }
        var result: [String] = []
        var index = final.startIndex
        while index < final.endIndex {
            let scalar = final[index]
            if scalar == "n", final.index(after: index) < final.endIndex,
               final[final.index(after: index)] == "g" {
                result.append("ng")
                index = final.index(index, offsetBy: 2)
                continue
            }
            switch scalar {
            case "a": result.append("v-a")
            case "o": result.append("v-o")
            case "e": result.append("v-e")
            case "i": result.append("v-i")
            case "u": result.append("v-u")
            case "v": result.append("v-v")
            case "n": result.append("n")
            case "m": result.append("m")
            case "r": result.append("v-er")
            default: break
            }
            index = final.index(after: index)
        }
        return result
    }
}

private enum MouthFrameCache {
    static let images: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        cache.countLimit = 96
        return cache
    }()
}

private enum MouthImageLoader {
    static func frame(
        symbol: String,
        kind: MouthAnimationKind,
        language: MouthAnimationLanguage,
        index: Int
    ) -> UIImage? {
        let frameCount = 8
        let safeIndex = max(0, min(frameCount - 1, index))
        let name = "\(kind.assetPrefix(language: language))-\(assetSlug(symbol, language: language))"
        let cacheKey = "\(name)-\(safeIndex)" as NSString
        if let cached = MouthFrameCache.images.object(forKey: cacheKey) {
            return cached
        }
        guard let sheet = UIImage(named: name)?.cgImage else { return nil }
        let width = sheet.width / frameCount
        guard width > 0 else { return nil }
        let crop = CGRect(
            x: CGFloat(safeIndex * width),
            y: 0,
            width: CGFloat(width),
            height: CGFloat(sheet.height)
        )
        guard let image = sheet.cropping(to: crop) else { return nil }
        let frame = UIImage(cgImage: image, scale: 1, orientation: .up)
        MouthFrameCache.images.setObject(frame, forKey: cacheKey)
        return frame
    }

    private static func assetSlug(
        _ symbol: String,
        language: MouthAnimationLanguage
    ) -> String {
        if language == .mandarin || symbol.hasPrefix("v-") {
            return symbol
        }
        switch symbol {
        case "θ": return "th"
        case "ð": return "dh"
        case "ʃ": return "sh"
        case "ʒ": return "zh"
        case "tʃ": return "ch"
        case "dʒ": return "jh"
        case "ŋ": return "ng"
        case "j": return "y"
        default: return symbol
        }
    }
}

struct LocalMouthAnimationView: View {
    let symbol: String
    let kind: MouthAnimationKind
    let language: MouthAnimationLanguage
    let isPlaying: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private let frameCount = 8

    var body: some View {
        TimelineView(.animation(
            minimumInterval: 1.0 / 10.0,
            paused: !isPlaying || reduceMotion
        )) { timeline in
            Canvas { context, size in
                let tick = Int(timeline.date.timeIntervalSinceReferenceDate * 10)
                let cycle = frameCount * 2 - 2
                let phase = tick % cycle
                let frameIndex = isPlaying && !reduceMotion
                    ? (phase < frameCount ? phase : cycle - phase)
                    : 0
                guard let frame = MouthImageLoader.frame(
                    symbol: symbol,
                    kind: kind,
                    language: language,
                    index: frameIndex
                ) else { return }
                let frameSize = frame.size
                let scale = max(
                    size.width / max(1, frameSize.width),
                    size.height / max(1, frameSize.height)
                )
                let drawSize = CGSize(
                    width: frameSize.width * scale,
                    height: frameSize.height * scale
                )
                let rect = CGRect(
                    x: (size.width - drawSize.width) / 2,
                    y: (size.height - drawSize.height) / 2,
                    width: drawSize.width,
                    height: drawSize.height
                )
                context.draw(Image(uiImage: frame), in: rect)
            }
        }
        .accessibilityHidden(true)
    }
}

struct UtteranceMouthAnimationView: View {
    let item: PracticeItem
    let kind: MouthAnimationKind
    let language: MouthAnimationLanguage
    let isPlaying: Bool
    var playbackDuration: TimeInterval? = nil

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var startedAt = Date()

    var body: some View {
        let plan = MouthGesturePlanner.plan(
            for: item,
            language: language,
            playbackDuration: playbackDuration
        )
        TimelineView(.animation(
            minimumInterval: 1.0 / 30.0,
            paused: !isPlaying || reduceMotion
        )) { timeline in
            Canvas { context, size in
                let elapsed = isPlaying && !reduceMotion
                    ? timeline.date.timeIntervalSince(startedAt)
                    : 0
                let pose = plan.pose(at: elapsed)
                guard let frame = MouthImageLoader.frame(
                    symbol: pose.symbol,
                    kind: kind,
                    language: language,
                    index: pose.frame
                ) else { return }
                let rect = drawRect(for: frame, in: size)
                var blended = context
                if pose.blend > 0.001,
                   let next = MouthImageLoader.frame(
                       symbol: pose.nextSymbol,
                       kind: kind,
                       language: language,
                       index: pose.nextFrame
                   ) {
                    blended.opacity = 1 - pose.blend
                    blended.draw(Image(uiImage: frame), in: rect)
                    blended.opacity = pose.blend
                    blended.draw(Image(uiImage: next), in: rect)
                } else {
                    blended.draw(Image(uiImage: frame), in: rect)
                }
            }
        }
        .onChange(of: isPlaying) { _, playing in
            if playing { startedAt = Date() }
        }
        .onChange(of: item.id) { _, _ in
            startedAt = Date()
        }
        .accessibilityHidden(true)
    }

    private func drawRect(for frame: UIImage, in size: CGSize) -> CGRect {
        let frameSize = frame.size
        let scale = max(
            size.width / max(1, frameSize.width),
            size.height / max(1, frameSize.height)
        )
        let drawSize = CGSize(
            width: frameSize.width * scale,
            height: frameSize.height * scale
        )
        return CGRect(
            x: (size.width - drawSize.width) / 2,
            y: (size.height - drawSize.height) / 2,
            width: drawSize.width,
            height: drawSize.height
        )
    }
}

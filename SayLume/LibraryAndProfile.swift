import SwiftUI
import UIKit

struct SoundLibraryView: View {
    @AppStorage("lab.language") private var language = LabTarget.defaultLanguage
    private var chinese: Bool { language == "中文" }
    private var sounds: [PracticeItem] { ContentLibrary.sounds(for: language) }
    @State private var query = ""
    private var visibleSounds: [PracticeItem] {
        guard !query.isEmpty else { return sounds }
        return sounds.filter {
            $0.title.localizedCaseInsensitiveContains(query) ||
            $0.phonetic.localizedCaseInsensitiveContains(query) ||
            $0.cue.localizedCaseInsensitiveContains(query)
        }
    }
    private let columns = [
        GridItem(.adaptive(minimum: 70, maximum: 96), spacing: 10)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(chinese ? "中文单音" : "English sounds")
                        .font(.system(.title, design: .default, weight: .bold))
                        .tracking(-1.3)
                    Text(chinese ? "从 \(sounds.count) 个带声调的音节中选一个" : "\(sounds.count) phonemes · choose one to practise.")
                        .font(.subheadline)
                        .foregroundStyle(SayLumeTheme.creamMuted)
                }

                LazyVGrid(columns: columns, spacing: 10) {
                    ForEach(visibleSounds) { item in
                        NavigationLink {
                            GuidedPracticeView(item: item)
                        } label: {
                            VStack(spacing: 5) {
                                Text(item.title)
                                    .font(.system(.title2, design: .default, weight: .semibold))
                                    .foregroundStyle(SayLumeTheme.cream)
                                if item.phonetic != item.title {
                                    Text(item.phonetic)
                                        .font(.caption2)
                                        .foregroundStyle(SayLumeTheme.creamMuted)
                                }
                            }
                            .frame(maxWidth: .infinity, minHeight: 68)
                            .background {
                                ContentSurface(
                                    shape: RoundedRectangle(cornerRadius: 19, style: .continuous),
                                    tint: Color.white.opacity(0.01)
                                )
                            }
                        }
                        .buttonStyle(SoftPressButtonStyle())
                    }
                }

                Text(chinese ? "选择一个音开始跟练。" : "Tap any sound to practise it.")
                    .font(.footnote)
                    .foregroundStyle(SayLumeTheme.creamMuted)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 26)
        }
        .background(AmbientBackground())
        .navigationTitle(chinese ? "单音" : "Sounds")
        .navigationBarTitleDisplayMode(.inline)
        .sayLumeNavigationBarGlassFallback()
        .toolbarColorScheme(.dark, for: .navigationBar)
        .searchable(text: $query, prompt: Text(chinese ? "搜索单音或拼音" : "Search sounds or IPA"))
    }
}

struct WordLibraryView: View {
    @AppStorage("lab.language") private var language = LabTarget.defaultLanguage
    private var chinese: Bool { language == "中文" }
    @EnvironmentObject private var model: AppModel
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    private var words: [PracticeItem] { ContentLibrary.words(for: language) }
    @State private var query = ""
    private var visibleWords: [PracticeItem] {
        guard !query.isEmpty else { return words }
        return words.filter {
            $0.title.localizedCaseInsensitiveContains(query) ||
            $0.phonetic.localizedCaseInsensitiveContains(query) ||
            $0.cue.localizedCaseInsensitiveContains(query)
        }
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 10) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(chinese ? "中文词语" : "English words")
                        .font(.system(.title, design: .default, weight: .bold))
                        .tracking(-1.3)
                    Text(chinese ? "从 \(words.count) 个中文词语中选一个跟练" : "\(words.count) words · tap one to watch its mouth model.")
                        .font(.subheadline)
                        .foregroundStyle(SayLumeTheme.creamMuted)
                }
                .padding(.bottom, 8)

                ForEach(visibleWords) { item in
                    NavigationLink {
                        GuidedPracticeView(item: item)
                    } label: {
                        HStack(alignment: .center, spacing: 14) {
                            VStack(alignment: .leading, spacing: 5) {
                                Text(chinese ? item.title : item.title.capitalized)
                                    .font(.system(.title2, design: .default, weight: .semibold))
                                    .tracking(-0.6)
                                    .foregroundStyle(SayLumeTheme.cream)
                                HStack(alignment: .firstTextBaseline, spacing: 8) {
                                    Text(item.phonetic)
                                        .font(.system(.footnote, design: .default, weight: .medium))
                                        .foregroundStyle(SayLumeTheme.creamMuted)
                                    Text("·")
                                        .foregroundStyle(SayLumeTheme.cream.opacity(0.28))
                                    Text(LocalizedStringKey(item.cue))
                                        .font(.footnote)
                                        .foregroundStyle(SayLumeTheme.creamMuted)
                                }
                            }
                            Spacer(minLength: 12)
                            Text(model.isPractised(item) ? (chinese ? "已练习" : "Practised") : (chinese ? "新内容" : "New"))
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(
                                    model.isPractised(item)
                                        ? SayLumeTheme.amber
                                        : SayLumeTheme.cream.opacity(0.54)
                                )
                                .padding(.horizontal, 9)
                                .padding(.vertical, 6)
                                .background(
                                    (model.isPractised(item) ? SayLumeTheme.amber : SayLumeTheme.cream)
                                        .opacity(0.075),
                                    in: Capsule()
                                )
                        }
                        .frame(
                            minHeight: dynamicTypeSize.isAccessibilitySize ? 92 : 76,
                            alignment: .leading
                        )
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background {
                            ContentSurface(
                                shape: RoundedRectangle(cornerRadius: 21, style: .continuous),
                                tint: Color.white.opacity(0.01)
                            )
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(SoftPressButtonStyle())
                    .accessibilityLabel(
                        "\(item.title), \(item.phonetic), \(item.cue), \(model.isPractised(item) ? (chinese ? "已练习" : "Practised") : (chinese ? "新内容" : "New"))"
                    )
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 26)
        }
        .background(AmbientBackground())
        .navigationTitle(chinese ? "词语" : "Words")
        .navigationBarTitleDisplayMode(.inline)
        .sayLumeNavigationBarGlassFallback()
        .toolbarColorScheme(.dark, for: .navigationBar)
        .searchable(text: $query, prompt: Text(chinese ? "搜索词语或拼音" : "Search words or IPA"))
    }
}

struct SentenceLibraryView: View {
    @AppStorage("lab.language") private var language = LabTarget.defaultLanguage
    private var chinese: Bool { language == "中文" }
    private var sentences: [PracticeItem] { ContentLibrary.sentences(for: language) }
    @State private var query = ""
    private var visibleSentences: [PracticeItem] {
        guard !query.isEmpty else { return sentences }
        return sentences.filter {
            $0.title.localizedCaseInsensitiveContains(query) ||
            $0.phonetic.localizedCaseInsensitiveContains(query) ||
            $0.cue.localizedCaseInsensitiveContains(query)
        }
    }
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(chinese ? "中文句子" : "English phrases")
                        .font(.system(.title, design: .default, weight: .bold))
                        .tracking(-1.3)
                    Text(chinese ? "从 \(sentences.count) 个中文句子中选一句" : "\(sentences.count) lines · choose a rhythm to copy.")
                        .font(.subheadline)
                        .foregroundStyle(SayLumeTheme.creamMuted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, 4)

                ForEach(visibleSentences) { item in
                    NavigationLink {
                        GuidedPracticeView(item: item)
                    } label: {
                        ContentCard {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Text(item.kind == .sentence ? sentenceLength(item.title) : "")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(SayLumeTheme.creamMuted)
                                    Spacer()
                                    Text(modeName(item.mode))
                                        .font(.caption2.weight(.bold))
                                        .foregroundStyle(SayLumeTheme.amber)
                                        .padding(.horizontal, 9)
                                        .padding(.vertical, 6)
                                        .background(SayLumeTheme.amber.opacity(0.10), in: Capsule())
                                }
                                Text(item.title)
                                    .font(.system(.title3, design: .default, weight: .semibold))
                                    .tracking(-0.3)
                                    .foregroundStyle(SayLumeTheme.cream)
                                    .multilineTextAlignment(.leading)
                                HStack {
                                    Text(LocalizedStringKey(item.cue))
                                        .font(.caption)
                                        .foregroundStyle(SayLumeTheme.creamMuted)
                                    Spacer()
                                    Text(modeSymbol(item.mode))
                                        .font(.title3.weight(.semibold))
                                        .foregroundStyle(SayLumeTheme.jade)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .buttonStyle(SoftPressButtonStyle())
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .background(AmbientBackground())
        .navigationTitle(chinese ? "句子" : "Sentences")
        .navigationBarTitleDisplayMode(.inline)
        .sayLumeNavigationBarGlassFallback()
        .toolbarColorScheme(.dark, for: .navigationBar)
        .searchable(text: $query, prompt: Text(chinese ? "搜索句子或拼音" : "Search phrases or IPA"))
    }

    private func sentenceLength(_ title: String) -> String {
        if chinese { return "\(title.count) 个字" }
        let count = title.split(whereSeparator: { $0.isWhitespace }).count
        return "\(count) words"
    }

    private func modeSymbol(_ mode: PitchMode) -> String {
        switch mode {
        case .ask: return "↗"
        case .turn: return "↗↘"
        default: return "↘"
        }
    }

    private func modeName(_ mode: PitchMode) -> String {
        switch mode {
        case .ask: return chinese ? "升调" : "RISE"
        case .turn: return chinese ? "转调" : "TURN"
        default: return chinese ? "降调" : "FALL"
        }
    }
}

struct ProgressScreen: View {
    @AppStorage("lab.language") private var language = LabTarget.defaultLanguage
    private var chinese: Bool { language == "中文" }
    @EnvironmentObject private var model: AppModel
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private struct DailyActivity: Identifiable {
        let date: Date
        let count: Int
        var id: Date { date }
    }

    private struct AchievementItem: Identifiable {
        let id: String
        let symbol: String
        let title: String
        let unlocked: Bool
    }

    private struct RecentPractice: Identifiable {
        let item: PracticeItem
        let takes: Int
        let lastDate: Date
        var id: String { item.id }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                progressHeader
                weeklyOverviewCard
                weekActivityCard
                categoryBreakdownCard
                achievementSection
                recentPracticeSection
            }
            .padding(.horizontal, 20)
            .padding(.top, 14)
            .padding(.bottom, 28)
        }
        .background(AmbientBackground())
        .navigationBarHidden(true)
    }

    private func progressRow(_ title: String, value: Double, label: String) -> some View {
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(LocalizedStringKey(title))
                            .font(.subheadline.weight(.medium))
                        Spacer()
                        Text(label)
                            .font(.caption)
                    }
                    .foregroundStyle(SayLumeTheme.creamMuted)
                    progressBar(value)
                }
            } else {
                HStack(spacing: 10) {
                    Text(LocalizedStringKey(title))
                        .font(.caption)
                        .foregroundStyle(SayLumeTheme.creamMuted)
                        .frame(width: 62, alignment: .leading)
                    progressBar(value)
                    Text(label)
                        .font(.caption2)
                        .foregroundStyle(SayLumeTheme.creamMuted)
                        .frame(width: 46, alignment: .trailing)
                }
            }
        }
        .frame(minHeight: 30)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(
            chinese
                ? "\(title)，\(Int((value * 100).rounded()))%"
                : "\(title), \(Int((value * 100).rounded())) percent"
        )
        .accessibilityValue(label)
    }

    private func progressBar(_ value: Double) -> some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.white.opacity(0.10))
                Capsule()
                    .fill(SayLumeTheme.amber)
                    .frame(width: proxy.size.width * CGFloat(value))
            }
        }
        .frame(height: 6)
        .accessibilityHidden(true)
    }

    private var progressHeader: some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(alignment: .leading, spacing: 5) {
                Text(chinese ? "练习进度" : "Progress")
                    .font(.system(.title, design: .default, weight: .bold))
                    .tracking(-1.2)
                Text(chinese ? "\(model.learnerName)的练习趋势与成就" : "Trends, balance and milestones for \(model.learnerName).")
                    .font(.subheadline)
                    .foregroundStyle(SayLumeTheme.creamMuted)
            }
            Spacer(minLength: 8)
            Label(
                model.voiceRange == "—"
                    ? (chinese ? "音域未测" : "Range not set")
                    : model.voiceRange,
                systemImage: "waveform"
            )
            .font(.caption2.weight(.semibold))
            .foregroundStyle(SayLumeTheme.jade)
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(SayLumeTheme.jade.opacity(0.10), in: Capsule())
        }
    }

    private var weeklyOverviewCard: some View {
        ContentCard {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .center, spacing: 18) {
                    weeklyGoalRing
                    overviewMetrics
                }
                VStack(alignment: .leading, spacing: 16) {
                    weeklyGoalRing
                    overviewMetrics
                }
            }
        }
    }

    private var weeklyGoalRing: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.09), lineWidth: 10)
            Circle()
                .trim(from: 0, to: max(0.015, weekGoalProgress))
                .stroke(
                    AngularGradient(
                        colors: [SayLumeTheme.jade, SayLumeTheme.amber, SayLumeTheme.coral, SayLumeTheme.jade],
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: 10, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
            VStack(spacing: 1) {
                Text("\(weeklyTotal)")
                    .font(.system(.title2, design: .default, weight: .bold))
                    .monospacedDigit()
                Text(chinese ? "本周" : "THIS WEEK")
                    .font(.system(size: 8, weight: .bold, design: .rounded))
                    .tracking(0.6)
                    .foregroundStyle(SayLumeTheme.creamMuted)
            }
        }
        .frame(width: 112, height: 112)
        .accessibilityLabel(chinese ? "本周练习 \(weeklyTotal) 遍，目标 \(weekGoal) 遍" : "\(weeklyTotal) takes this week out of a goal of \(weekGoal)")
    }

    private var overviewMetrics: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(goalHeadline)
                        .font(.headline.weight(.semibold))
                    Text(weekComparisonText)
                        .font(.caption)
                        .foregroundStyle(SayLumeTheme.creamMuted)
                }
                Spacer()
            }

            LazyVGrid(
                columns: [
                    GridItem(.flexible(), alignment: .leading),
                    GridItem(.flexible(), alignment: .leading)
                ],
                spacing: 12
            ) {
                metricCell(value: "\(currentStreak)", title: chinese ? "连续天数" : "Day streak", color: SayLumeTheme.coral)
                metricCell(value: "\(activeDaysThisWeek)", title: chinese ? "本周活跃" : "Active days", color: SayLumeTheme.jade)
                metricCell(value: "\(totalRecordCount)", title: chinese ? "历史记录" : "Stored takes", color: SayLumeTheme.amber)
                metricCell(value: "\(uniqueItemCount)", title: chinese ? "练过内容" : "Unique items", color: SayLumeTheme.cream)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func metricCell(value: String, title: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(value)
                .font(.title3.weight(.bold))
                .monospacedDigit()
                .foregroundStyle(color)
            Text(title)
                .font(.caption2)
                .foregroundStyle(SayLumeTheme.creamMuted)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .accessibilityElement(children: .combine)
    }

    private var weekActivityCard: some View {
        let maxCount = max(1, lastSevenDays.map(\.count).max() ?? 1)
        return ContentCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(chinese ? "最近 7 天" : "Last 7 days")
                            .font(.headline.weight(.semibold))
                        Text(chinese ? "每天完成的录音次数" : "Completed takes by day")
                            .font(.caption)
                            .foregroundStyle(SayLumeTheme.creamMuted)
                    }
                    Spacer()
                    Text("\(lastSevenDays.reduce(0) { $0 + $1.count }) \(chinese ? "遍" : "takes")")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(SayLumeTheme.amber)
                }

                HStack(alignment: .bottom, spacing: 7) {
                    ForEach(lastSevenDays) { day in
                        VStack(spacing: 6) {
                            Text(day.count == 0 ? "" : "\(day.count)")
                                .font(.caption2.weight(.semibold).monospacedDigit())
                                .foregroundStyle(SayLumeTheme.creamMuted)
                                .frame(height: 14)
                            ZStack(alignment: .bottom) {
                                Capsule()
                                    .fill(Color.white.opacity(0.07))
                                Capsule()
                                    .fill(
                                        LinearGradient(
                                            colors: [SayLumeTheme.jade, SayLumeTheme.amber],
                                            startPoint: .bottom,
                                            endPoint: .top
                                        )
                                    )
                                    .frame(
                                        height: day.count == 0
                                            ? 4
                                            : max(8, CGFloat(day.count) / CGFloat(maxCount) * 62)
                                    )
                                    .opacity(day.count == 0 ? 0.22 : 1)
                            }
                            .frame(height: 64)
                            Text(day.date.formatted(.dateTime.weekday(.narrow)))
                                .font(.caption2.weight(calendar.isDateInToday(day.date) ? .bold : .medium))
                                .foregroundStyle(
                                    calendar.isDateInToday(day.date)
                                        ? SayLumeTheme.amber
                                        : SayLumeTheme.creamMuted
                                )
                        }
                        .frame(maxWidth: .infinity)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(
                            "\(day.date.formatted(.dateTime.weekday(.wide)))，\(day.count) \(chinese ? "遍" : "takes")"
                        )
                    }
                }
            }
        }
    }

    private var categoryBreakdownCard: some View {
        ContentCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(chinese ? "本周练习分布" : "Weekly balance")
                            .font(.headline.weight(.semibold))
                        Text(chinese ? "看看重心是否过于集中" : "See whether your practice is balanced")
                            .font(.caption)
                            .foregroundStyle(SayLumeTheme.creamMuted)
                    }
                    Spacer()
                    Text(weekComparisonText)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(weekDeltaColor)
                }
                categoryRow(.sound, title: chinese ? "单音" : "Sounds", color: SayLumeTheme.jade)
                categoryRow(.word, title: chinese ? "词语" : "Words", color: SayLumeTheme.amber)
                categoryRow(.sentence, title: chinese ? "句子" : "Sentences", color: SayLumeTheme.coral)
            }
        }
    }

    private func categoryRow(_ kind: PracticeKind, title: String, color: Color) -> some View {
        let count = model.weeklyCount(for: kind)
        let fraction = weeklyTotal == 0 ? 0 : Double(count) / Double(weeklyTotal)
        return HStack(spacing: 11) {
            Image(systemName: categorySymbol(kind))
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(color)
                .frame(width: 32, height: 32)
                .background(color.opacity(0.10), in: Circle())
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(title)
                        .font(.subheadline.weight(.medium))
                    Spacer()
                    Text("\(count) \(chinese ? "遍" : "takes")")
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(SayLumeTheme.creamMuted)
                }
                GeometryReader { proxy in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.white.opacity(0.08))
                        Capsule()
                            .fill(color)
                            .frame(width: max(3, proxy.size.width * CGFloat(fraction)))
                    }
                }
                .frame(height: 5)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title)，\(count) \(chinese ? "遍" : "takes")")
    }

    private var achievementSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(chinese ? "练习成就" : "Milestones")
                    .font(.headline.weight(.semibold))
                Spacer()
                Text(chinese ? "\(achievements.filter(\.unlocked).count)/\(achievements.count)" : "\(achievements.filter(\.unlocked).count)/\(achievements.count)")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(SayLumeTheme.creamMuted)
            }
            ScrollView(.horizontal) {
                HStack(spacing: 10) {
                    ForEach(achievements) { achievement in
                        VStack(alignment: .leading, spacing: 9) {
                            Image(systemName: achievement.symbol)
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundStyle(achievement.unlocked ? SayLumeTheme.amber : SayLumeTheme.creamMuted)
                                .frame(width: 38, height: 38)
                                .background(
                                    (achievement.unlocked ? SayLumeTheme.amber : SayLumeTheme.cream)
                                        .opacity(achievement.unlocked ? 0.12 : 0.045),
                                    in: Circle()
                                )
                            Text(achievement.title)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(achievement.unlocked ? SayLumeTheme.cream : SayLumeTheme.creamMuted)
                                .lineLimit(2)
                        }
                        .frame(width: 118, height: 100, alignment: .topLeading)
                        .padding(12)
                        .background {
                            ContentSurface(
                                shape: RoundedRectangle(cornerRadius: 20, style: .continuous),
                                tint: achievement.unlocked ? SayLumeTheme.amber.opacity(0.035) : .clear
                            )
                        }
                        .opacity(achievement.unlocked ? 1 : 0.62)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(
                            "\(achievement.title)，\(achievement.unlocked ? (chinese ? "已解锁" : "Unlocked") : (chinese ? "未解锁" : "Locked"))"
                        )
                    }
                }
                .padding(.horizontal, 1)
            }
            .scrollIndicators(.hidden)
        }
    }

    private var recentPracticeSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(chinese ? "最近练习" : "Recent practice")
                        .font(.headline.weight(.semibold))
                    Text(chinese ? "点一条继续跟练" : "Tap an item to practise again")
                        .font(.caption)
                        .foregroundStyle(SayLumeTheme.creamMuted)
                }
                Text("\(recentPractices.count)")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(SayLumeTheme.creamMuted)
            }

            if recentPractices.isEmpty {
                ContentCard {
                    HStack(spacing: 12) {
                        Image(systemName: "waveform.badge.plus")
                            .font(.title3)
                            .foregroundStyle(SayLumeTheme.jade)
                        Text(chinese ? "完成第一次跟练后，这里会显示最近内容。" : "Your most recent practice will appear here after the first take.")
                            .font(.subheadline)
                            .foregroundStyle(SayLumeTheme.creamMuted)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            } else {
                ForEach(recentPractices) { entry in
                    NavigationLink(value: entry.item) {
                        recentPracticeRow(entry)
                    }
                    .buttonStyle(SoftPressButtonStyle())
                }
            }
        }
    }

    private func recentPracticeRow(_ entry: RecentPractice) -> some View {
        HStack(spacing: 12) {
            Image(systemName: categorySymbol(entry.item.kind))
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(categoryColor(entry.item.kind))
                .frame(width: 40, height: 40)
                .background(categoryColor(entry.item.kind).opacity(0.10), in: Circle())
            VStack(alignment: .leading, spacing: 3) {
                Text(chinese ? entry.item.title : entry.item.title.capitalized)
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(SayLumeTheme.cream)
                    .lineLimit(1)
                Text(entry.item.phonetic)
                    .font(.caption)
                    .foregroundStyle(SayLumeTheme.creamMuted)
                    .lineLimit(1)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(entry.takes) \(chinese ? "遍" : entry.takes == 1 ? "take" : "takes")")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(SayLumeTheme.amber)
                Text(entry.lastDate.formatted(.relative(presentation: .named)))
                    .font(.caption2)
                    .foregroundStyle(SayLumeTheme.creamMuted)
            }
            Image(systemName: "chevron.right")
                .font(.caption.weight(.bold))
                .foregroundStyle(SayLumeTheme.creamMuted)
        }
        .padding(13)
        .background {
            ContentSurface(
                shape: RoundedRectangle(cornerRadius: 20, style: .continuous),
                tint: Color.white.opacity(0.012)
            )
        }
        .contentShape(Rectangle())
    }

    private var calendar: Calendar {
        Calendar.current
    }

    private var weekGoal: Int { 12 }

    private var weekGoalProgress: Double {
        min(1, Double(weeklyTotal) / Double(weekGoal))
    }

    private var totalRecordCount: Int {
        model.practiceRecords.count
    }

    private var uniqueItemCount: Int {
        Set(model.practiceRecords.map(\.itemID)).count
    }

    private var currentWeekRecords: [PracticeRecord] {
        guard let interval = calendar.dateInterval(of: .weekOfYear, for: .now) else { return [] }
        return model.practiceRecords.filter { interval.contains($0.date) }
    }

    private var previousWeekTotal: Int {
        guard
            let current = calendar.dateInterval(of: .weekOfYear, for: .now),
            let start = calendar.date(byAdding: .weekOfYear, value: -1, to: current.start)
        else { return 0 }
        let interval = DateInterval(start: start, end: current.start)
        return model.practiceRecords.filter { interval.contains($0.date) }.count
    }

    private var activeDaysThisWeek: Int {
        Set(currentWeekRecords.map { calendar.startOfDay(for: $0.date) }).count
    }

    private var currentStreak: Int {
        let activeDays = Set(model.practiceRecords.map { calendar.startOfDay(for: $0.date) })
        guard !activeDays.isEmpty else { return 0 }
        var day = calendar.startOfDay(for: .now)
        if !activeDays.contains(day) {
            guard let yesterday = calendar.date(byAdding: .day, value: -1, to: day) else { return 0 }
            day = yesterday
        }
        var streak = 0
        while activeDays.contains(day) {
            streak += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
        }
        return streak
    }

    private var lastSevenDays: [DailyActivity] {
        let today = calendar.startOfDay(for: .now)
        let counts = Dictionary(grouping: model.practiceRecords) {
            calendar.startOfDay(for: $0.date)
        }
        return (0..<7).compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: offset - 6, to: today) else { return nil }
            return DailyActivity(date: day, count: counts[day]?.count ?? 0)
        }
    }

    private var weekDelta: Int {
        weeklyTotal - previousWeekTotal
    }

    private var weekDeltaColor: Color {
        weekDelta >= 0 ? SayLumeTheme.jade : SayLumeTheme.coral
    }

    private var weekComparisonText: String {
        if weeklyTotal == 0 {
            return chinese ? "本周还没有录音" : "No takes yet this week"
        }
        if previousWeekTotal == 0 {
            return chinese ? "本周开始建立节奏" : "A new weekly rhythm"
        }
        if weekDelta == 0 {
            return chinese ? "与上周相同" : "Same as last week"
        }
        if weekDelta > 0 {
            return chinese ? "比上周多 \(weekDelta) 遍" : "\(weekDelta) more than last week"
        }
        return chinese ? "比上周少 \(-weekDelta) 遍" : "\(-weekDelta) fewer than last week"
    }

    private var goalHeadline: String {
        if weeklyTotal >= weekGoal {
            return chinese ? "本周目标已完成" : "Weekly goal complete"
        }
        let remaining = max(0, weekGoal - weeklyTotal)
        return chinese ? "还差 \(remaining) 遍达到目标" : "\(remaining) takes to your goal"
    }

    private var recentPractices: [RecentPractice] {
        let currentIDs = Set(ContentLibrary.items(for: language).map(\.id))
        return model.recentPractisedItems
            .filter { currentIDs.contains($0.item.id) }
            .prefix(4)
            .map { RecentPractice(item: $0.item, takes: $0.takes, lastDate: $0.lastDate) }
    }

    private var achievements: [AchievementItem] {
        let activeKinds = Set(currentWeekRecords.map(\.kind)).count
        return [
            AchievementItem(
                id: "first",
                symbol: "flag.fill",
                title: chinese ? "第一次开口" : "First take",
                unlocked: totalRecordCount > 0
            ),
            AchievementItem(
                id: "streak3",
                symbol: "flame.fill",
                title: chinese ? "连续练习 3 天" : "3-day streak",
                unlocked: currentStreak >= 3
            ),
            AchievementItem(
                id: "week10",
                symbol: "calendar.badge.checkmark",
                title: chinese ? "一周练习 10 遍" : "10 takes in a week",
                unlocked: weeklyTotal >= 10
            ),
            AchievementItem(
                id: "balance",
                symbol: "circle.hexagongrid.fill",
                title: chinese ? "单音、词语和句子都练" : "Practice all three types",
                unlocked: activeKinds >= 3
            ),
            AchievementItem(
                id: "explore",
                symbol: "star.fill",
                title: chinese ? "练过 10 项内容" : "Explore 10 items",
                unlocked: uniqueItemCount >= 10
            )
        ]
    }

    private func categorySymbol(_ kind: PracticeKind) -> String {
        switch kind {
        case .sound: return "waveform"
        case .word: return "textformat"
        case .sentence: return "text.bubble"
        }
    }

    private func categoryColor(_ kind: PracticeKind) -> Color {
        switch kind {
        case .sound: return SayLumeTheme.jade
        case .word: return SayLumeTheme.amber
        case .sentence: return SayLumeTheme.coral
        }
    }

    private var weeklyTotal: Int {
        model.weeklyTotal
    }

    private var weeklyHeadline: String {
        let sound = model.weeklyCount(for: .sound)
        let word = model.weeklyCount(for: .word)
        let sentence = model.weeklyCount(for: .sentence)
        let leader = max(sound, max(word, sentence))
        let focus: String
        if leader == sentence && sentence > 0 {
            focus = "sentences"
        } else if leader == word && word > 0 {
            focus = "words"
        } else {
            focus = "sounds"
        }
        if chinese {
            let kind = focus == "sentences" ? "句子" : focus == "words" ? "单词和单字" : "单音"
            return "本周练习了 \(weeklyTotal) 遍，主要练的是\(kind)。"
        }
        return "\(weeklyTotal) takes this week · mostly \(focus)"
    }

    private var weeklyDetail: String {
        let days = model.practiceDaysThisMonth
        if chinese { return "每次先练一个地方。下次打开练习册，还可以再练同一个音。" }
        if days <= 1 {
            return "A first practice day is on the board. Come back tomorrow for a second one — short, regular takes add up."
        }
        return "\(days) practice days this month. SayLume keeps the counts on this device and never scores pronunciation accuracy."
    }
}

struct AlbumScreen: View {
    @AppStorage("lab.language") private var language = LabTarget.defaultLanguage
    private var chinese: Bool { language == "中文" }
    @EnvironmentObject private var model: AppModel
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var columns: [GridItem] {
        if dynamicTypeSize.isAccessibilitySize {
            return [GridItem(.flexible())]
        }
        return [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text(chinese ? "练习册" : "Album")
                    .font(.system(.title, design: .default, weight: .bold))
                    .tracking(-1.2)
                Text(
                    model.practiceRecords.isEmpty
                        ? (chinese ? "练过的内容会收在这里。" : "Your practised sounds will collect here.")
                        : (chinese ? "已经练过 \(entries.count) 项内容。" : "\(entries.count) sounds and lines you have worked on.")
                )
                    .font(.subheadline)
                    .foregroundStyle(SayLumeTheme.creamMuted)

                if entries.isEmpty {
                    ContentCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(chinese ? "还没有练习记录" : "Nothing collected yet")
                                .font(.title3.weight(.semibold))
                            Text(chinese ? "完成一次跟练后，对应的单音、词语或句子会出现在这里。" : "Finish a practice take and its sound, word or sentence will appear here. Album is built from your real practice takes on this device.")
                                .font(.body)
                                .foregroundStyle(SayLumeTheme.creamMuted)
                                .lineSpacing(3)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                } else {
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(entries, id: \.item.id) { entry in
                            NavigationLink(value: entry.item) {
                                albumCard(entry)
                            }
                            .buttonStyle(SoftPressButtonStyle())
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 14)
            .padding(.bottom, 28)
        }
        .background(AmbientBackground())
        .navigationBarHidden(true)
    }

    private struct Entry {
        let item: PracticeItem
        let takes: Int
        let lastDate: Date
    }

    private var entries: [Entry] {
        let currentIDs = Set(ContentLibrary.items(for: language).map(\.id))
        return model.recentPractisedItems.filter { currentIDs.contains($0.item.id) }.map {
            Entry(item: $0.item, takes: $0.takes, lastDate: $0.lastDate)
        }
    }

    private func albumCard(_ entry: Entry) -> some View {
        let tintColor = tint(for: entry.item.kind)
        return VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(entry.item.title)
                    .font(
                        entry.item.kind == .sentence
                            ? Font.system(.title2, design: .default, weight: .bold)
                            : Font.system(.title, design: .default, weight: .bold)
                    )
                    .tracking(-1.6)
                    .lineLimit(2)
                    .minimumScaleFactor(0.6)
                Spacer(minLength: 0)
            }
            Spacer(minLength: 4)
            Text(entry.item.kind == .sentence ? (chinese ? "句子练习" : "sentence line") : entry.item.cue)
                .font(.caption)
                .lineLimit(2)
                .foregroundStyle(SayLumeTheme.creamMuted)
            HStack(spacing: 6) {
                Text(chinese ? "练习 \(entry.takes) 遍" : "\(entry.takes) take\(entry.takes == 1 ? "" : "s")")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(SayLumeTheme.amber)
                Spacer()
                Text(entry.lastDate.formatted(.dateTime.month(.abbreviated).day()))
                    .font(.caption2)
                    .foregroundStyle(SayLumeTheme.creamMuted)
            }
        }
        .foregroundStyle(SayLumeTheme.cream)
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 178, alignment: .leading)
        .background {
            ContentSurface(
                shape: RoundedRectangle(cornerRadius: 20, style: .continuous),
                tint: tintColor.opacity(0.20)
            )
        }
    }

    private func tint(for kind: PracticeKind) -> Color {
        switch kind {
        case .sound: return Color(red: 0.40, green: 0.24, blue: 0.18)
        case .word: return Color(red: 0.18, green: 0.27, blue: 0.32)
        case .sentence: return Color(red: 0.26, green: 0.19, blue: 0.30)
        }
    }
}

struct GrownUpsView: View {
    @AppStorage("lab.language") private var language = LabTarget.defaultLanguage
    @EnvironmentObject private var model: AppModel
    @Environment(\.dismiss) private var dismiss
    @State private var showResetConfirmation = false
    private var chinese: Bool { language == "中文" }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(chinese ? "家长与陪同者" : "For grown-ups")
                        .font(.system(.title, design: .default, weight: .bold))
                        .tracking(-1.2)

                    ContentCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(chinese ? "\(model.learnerName) · \(model.age) 岁" : model.profileSummary)
                                .font(.headline)
                            Text(
                                model.practiceRecords.isEmpty
                                    ? (chinese ? "还没有录音记录。\(model.learnerName) 可以从今天页选择一个单音、词语或句子开始。" : "No takes recorded yet. \(model.learnerName) can start with a sound, a word or a sentence from Today.")
                                    : (chinese ? "\(model.learnerName) 本周练习了 \(model.weeklyTotal) 遍，本机累计 \(model.practiceRecords.count) 条记录。对照时每次只看一个变化。" : "\(model.learnerName) has \(model.weeklyTotal) takes this week and \(model.practiceRecords.count) in total on this device. Look for one change at a time when comparing turns.")
                            )
                                .font(.body)
                                .foregroundStyle(SayLumeTheme.creamMuted)
                                .lineSpacing(3)
                        }
                    }

                    ContentCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(chinese ? "关于口型视图" : "About the mouth views")
                                .font(.headline)
                            Text(chinese ? "先看口型示范，再尝试同样的声音。录音和对照都在本机完成。" : "Watch the mouth example, then try the same sound. Recording and comparison work on this device.")
                                .font(.body)
                                .foregroundStyle(SayLumeTheme.creamMuted)
                                .lineSpacing(3)
                        }
                    }

                    ContentCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(chinese ? "观察重点" : "What to notice")
                                .font(.headline)
                            Text(chinese ? "正视图显示嘴唇动作，侧视图帮助观察舌头位置。" : "The front view shows lip movements. The side drawing is an illustration of the example.")
                                .font(.body)
                                .foregroundStyle(SayLumeTheme.creamMuted)
                                .lineSpacing(3)
                        }
                    }

                    ContentCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(chinese ? "声音与隐私" : "Audio & privacy")
                                .font(.headline)
                            Text(chinese ? "当前练习可回放最近两遍录音。离开或切换练习后会移除录音，只保留练习进度。" : "Replay the two most recent turns during this exercise. Recordings are removed when you leave or switch exercises. Progress stores your practice history.")
                                .font(.body)
                                .foregroundStyle(SayLumeTheme.creamMuted)
                                .lineSpacing(3)
                        }
                    }

                    Button {
                        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
                        UIApplication.shared.open(url)
                    } label: {
                        Label(chinese ? "麦克风与摄像头设置" : "Microphone & camera settings", systemImage: "gearshape.fill")
                    }
                    .buttonStyle(SecondaryActionButtonStyle())

                    Button(chinese ? "重置设置" : "Reset setup") {
                        showResetConfirmation = true
                    }
                    .buttonStyle(SecondaryActionButtonStyle())
                }
                .padding(20)
            }
            .background(AmbientBackground())
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(chinese ? "完成" : "Done") {
                        dismiss()
                    }
                }
            }
            .confirmationDialog(
                Text(chinese ? "清除本机资料和首次设置状态？" : "Clear the local profile and onboarding state?"),
                isPresented: $showResetConfirmation,
                titleVisibility: .visible
            ) {
                Button(chinese ? "重置设置" : "Reset setup", role: .destructive) {
                    model.resetSetup()
                    dismiss()
                }
                Button(chinese ? "取消" : "Cancel", role: .cancel) {}
            }
        }
    }
}

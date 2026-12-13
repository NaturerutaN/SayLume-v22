import AVKit
import AVFoundation
import SwiftUI
import UIKit

struct GuidedPracticeView: View {
    @Environment(\.scenePhase) private var scene
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("lab.language") private var language = LabTarget.defaultLanguage
    @EnvironmentObject private var profile: AppModel
    @StateObject private var session = PracticeSession()
    @StateObject private var camera = CameraController()
    @State private var target: LabTarget
    @State private var speaker = "jackson"
    @State private var active = false
    @State private var showMouthReadyPrompt = false
    @State private var showFaceVideo = false
    @State private var pendingFaceReplay = false

    init(item: PracticeItem? = nil) {
        _target = State(initialValue: item.map(LabTarget.from) ?? LabTarget.mandarin[2])
    }
    private var chinese: Bool { language == "中文" }
    private func t(_ zh: String, _ en: String) -> String { chinese ? zh : en }
    private var recording: Bool { session.state == .recording }
    private var kindLabel: String {
        switch target.item.kind {
        case .sound: return chinese ? "中文单音" : "ENGLISH SOUND"
        case .word: return chinese ? "中文词语" : "ENGLISH WORD"
        case .sentence: return chinese ? "中文句子" : "ENGLISH PHRASE"
        }
    }
    private func displayTitle(_ value: String) -> String {
        guard !chinese, let first = value.first else { return value }
        return String(first).uppercased() + String(value.dropFirst())
    }

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    targetBar.id("exercise")
                    practiceRail
                    status
                    if session.hasPrevious && !session.busy { turnChooser }
                    if let map = session.map {
                        PronunciationMapView(map: map, previous: session.showingPrevious, recording: recording,
                                             cursor: reduceMotion ? nil : session.cursor, chinese: chinese)
                    }
                    inlineMouthSection
                    if let cue = session.retryCue {
                        Label(cue.value(chinese), systemImage: "arrow.clockwise")
                            .font(.body.weight(.medium))
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(15)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background {
                                ContentSurface(
                                    shape: RoundedRectangle(cornerRadius: 20, style: .continuous),
                                    tint: SayLumeTheme.amber.opacity(0.04)
                                )
                            }
                    }
                    if let report = session.result { feedback(report) }
                    if !session.busy && session.hasModel { playback }
                }
                .frame(maxWidth: 680, alignment: .leading)
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, 30)
                .frame(maxWidth: .infinity)
            }
            .onChange(of: session.completions) { _, _ in
                if active {
                    profile.recordCompletion(target.item)
                    scroll.scrollTo("exercise", anchor: .top)
                }
            }
            .onChange(of: session.state) { oldState, state in
                if state == .recording {
                    pendingFaceReplay = false
                    camera.startFaceRecording()
                    scroll.scrollTo("exercise", anchor: .top)
                } else if oldState == .recording {
                    pendingFaceReplay = state == .comparing
                    camera.stopFaceRecording()
                }
            }
            .onChange(of: camera.faceVideoURL) { _, url in
                guard url != nil, pendingFaceReplay else { return }
                pendingFaceReplay = false
                showFaceVideo = true
            }
        }
        .background(AmbientBackground())
        .safeAreaInset(edge: .bottom) {
            if session.hasModel { recordButton }
        }
        .navigationTitle(session.result == nil ? t("发音跟练","Practice") : t("发音对照","Compare"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbar(.hidden, for: .tabBar)
        .sayLumeNavigationBarGlassFallback()
        .toolbarColorScheme(.dark, for: .navigationBar)
        .alert(
            t("准备露出嘴型", "Show your mouth clearly"),
            isPresented: $showMouthReadyPrompt
        ) {
            Button(t("取消", "Cancel"), role: .cancel) {}
            Button(t("开始录音", "Start recording")) {
                session.record()
            }
        } message: {
            Text(t(
                "请把整张脸放进摄像头，头发、手或手机不要挡住嘴巴。开始后，麦克风录音的同时会录制你的面部口型视频；视频只保存在本机临时目录，离开本页后删除。",
                "Keep your whole face inside the camera and do not cover your mouth with your hair, hand, or phone. While the microphone records, the front camera also records your face and mouth. The video stays in temporary local storage and is deleted when you leave this page."
            ))
        }
        .sheet(isPresented: $showFaceVideo) {
            if let url = camera.faceVideoURL {
                FaceRecordingSheet(url: url, chinese: chinese)
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu(language) {
                    Button("中文") { language = "中文" }
                    Button("English") { language = "English" }
                }
            }
        }
        .onAppear {
            if !active {
                active = true
                load()
                camera.requestAndStart()
            }
        }
        .onDisappear {
            active = false
            pendingFaceReplay = false
            session.reset()
            camera.discardFaceRecording()
            camera.stop()
        }
        .onChange(of: target) { _,_ in load() }
        .onChange(of: speaker) { _,_ in load() }
        .onChange(of: language) { _, newLanguage in
            let shouldUseChinese = newLanguage == "中文"
            let targetIsChinese = target.item.id.hasPrefix("zh-")
            if shouldUseChinese != targetIsChinese,
               let first = ContentLibrary.words(for: newLanguage).first {
                target = LabTarget.from(first)
            }
        }
        .onChange(of: scene) { _, phase in
            if active && phase == .background {
                session.interrupt()
                camera.stopFaceRecording()
                camera.stop()
            } else if active && phase == .active {
                camera.requestAndStart()
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: AVAudioSession.routeChangeNotification)) { n in
            if active, let v = n.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt,
               v == AVAudioSession.RouteChangeReason.oldDeviceUnavailable.rawValue ||
               v == AVAudioSession.RouteChangeReason.newDeviceAvailable.rawValue { session.interrupt() }
        }
        .onReceive(NotificationCenter.default.publisher(for: AVAudioSession.interruptionNotification)) { n in
            if active, let v = n.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
               v == AVAudioSession.InterruptionType.began.rawValue { session.interrupt() }
        }
    }

    private func load() { session.load(target, speaker: speaker) }

    private var practiceRail: some View {
        HStack(spacing: 7) {
            practiceStep(
                number: 1,
                title: t("看示范", "Listen"),
                active: session.hasModel && !recording && !session.busy
            )
            rectangle
            practiceStep(
                number: 2,
                title: t("录音", "Speak"),
                active: recording
            )
            rectangle
            practiceStep(
                number: 3,
                title: t("对照", "Compare"),
                active: session.result != nil
            )
        }
        .padding(7)
        .background(.white.opacity(0.035), in: Capsule())
        .overlay {
            Capsule().stroke(Color.white.opacity(0.09), lineWidth: 1)
        }
    }

    private var rectangle: some View {
        Capsule()
            .fill(Color.white.opacity(0.12))
            .frame(height: 1)
    }

    private func practiceStep(number: Int, title: String, active: Bool) -> some View {
        HStack(spacing: 6) {
            Text("\(number)")
                .font(.caption2.weight(.bold))
                .frame(width: 18, height: 18)
                .foregroundStyle(active ? SayLumeTheme.ink : SayLumeTheme.creamMuted)
                .background(active ? SayLumeTheme.amber : Color.white.opacity(0.07), in: Circle())
            Text(title)
                .font(.caption.weight(active ? .semibold : .medium))
                .foregroundStyle(active ? SayLumeTheme.cream : SayLumeTheme.creamMuted)
                .lineLimit(1)
        }
    }

    private var targetBar: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text(kindLabel)
                    .font(.caption2.weight(.bold))
                    .tracking(0.9)
                    .foregroundStyle(SayLumeTheme.jade)
                Spacer()
                Text(chinese ? "教材示范" : "MODEL")
                    .font(.caption2.weight(.bold))
                    .tracking(0.7)
                    .foregroundStyle(SayLumeTheme.creamMuted)
            }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) { chooseTarget; Spacer(); listen }
                VStack(alignment: .leading, spacing: 10) { chooseTarget; listen }
            }
            if target.item.mode == .both {
                Picker(t("语气","Intonation"), selection: $target.question) {
                    Text(t("陈述","Say it")).tag(false)
                    Text(t("提问","Ask it")).tag(true)
                }.pickerStyle(.segmented).disabled(session.busy)
            }
            if target.digit != nil {
                Picker(t("示范人","Speaker"), selection: $speaker) {
                    Text("Jackson").tag("jackson")
                    Text("Nicolas").tag("nicolas")
                }.pickerStyle(.segmented).disabled(session.busy)
            }
            if target.item.kind == .sound {
                Text(t("系统读单音时可能多带一个音，可配合口型练习。","A system voice may add a vowel. Use the mouth cue as well."))
                    .font(.footnote).foregroundStyle(SayLumeTheme.creamMuted)
            }
        }
        .padding(18)
        .background {
            FloatingGlassSurface(
                shape: RoundedRectangle(cornerRadius: 28, style: .continuous),
                tint: SayLumeTheme.amber.opacity(0.035)
            )
        }
    }

    private var chooseTarget: some View {
        Menu {
            if chinese {
                Section("中文单音") {
                    choices(ContentLibrary.sounds(for: "中文").map(LabTarget.from))
                }
                Menu("中文词语") {
                    choices(ContentLibrary.words(for: "中文").map(LabTarget.from))
                }
                Menu("中文句子") {
                    choices(ContentLibrary.sentences(for: "中文").map(LabTarget.from))
                }
            } else {
                Section("English") {
                    Menu("Digits") { choices(LabTarget.digits) }
                    Menu("Sounds") { choices(ContentLibrary.sounds(for: "English").map(LabTarget.from)) }
                    Menu("Words") { choices(ContentLibrary.words(for: "English").map(LabTarget.from)) }
                    Menu("Phrases") { choices(ContentLibrary.sentences(for: "English").map(LabTarget.from)) }
                }
            }
        } label: {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(displayTitle(target.label))
                        .font(.system(.title2, design: .default, weight: .bold))
                        .tracking(-0.8)
                        .multilineTextAlignment(.leading)
                        .foregroundStyle(SayLumeTheme.cream)
                    Text(chinese ? "轻点更换练习" : "Tap to change exercise")
                        .font(.caption2)
                        .foregroundStyle(SayLumeTheme.creamMuted)
                }
                Image(systemName: "chevron.up.chevron.down")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(SayLumeTheme.creamMuted)
            }
            .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
            .contentShape(Rectangle())
        }
        .accessibilityHint(t("更换练习内容","Choose a new exercise"))
        .disabled(session.busy && session.state != .loading)
    }
    private func choices(_ items: [LabTarget]) -> some View {
        ForEach(items) { item in Button(displayTitle(item.label)) { target = item } }
    }
    @ViewBuilder private var listen: some View {
        if session.hasModel && !session.busy {
            let text = target.digit == nil && target.tone == nil ? t("听合成示范","Play system voice") : t("听示范","Play model")
            playButton(.model, title: text, icon: "speaker.wave.2.fill")
        }
    }

    @ViewBuilder private var status: some View {
        switch session.state {
        case .loading:
            statusCard(title: t("正在准备示范", "Preparing the model"), icon: "waveform.badge.magnifyingglass")
        case .comparing:
            statusCard(title: t("正在对照两次发音", "Comparing your voice"), icon: "arrow.triangle.2.circlepath")
        case .asking:
            statusCard(title: t("等待麦克风", "Waiting for the microphone"), icon: "mic")
        case .recording:
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(SayLumeTheme.coral.opacity(0.18))
                    Image(systemName: "waveform")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(SayLumeTheme.coral)
                }
                .frame(width: 38, height: 38)
                VStack(alignment: .leading, spacing: 2) {
                    Text(t("正在听你说话", "Listening now"))
                        .font(.subheadline.weight(.semibold))
                    Text(camera.isRecordingVideo
                         ? t("正在同步录制面部口型 · 说完后点下方按钮", "Recording face and voice together · tap finish when done")
                         : t("正在录音，说完后点下方按钮", "Recording voice · tap finish when you're done"))
                        .font(.caption)
                        .foregroundStyle(SayLumeTheme.creamMuted)
                }
                Spacer()
                Text("\(max(0, 20-session.seconds))s")
                    .font(.title3.weight(.bold))
                    .monospacedDigit()
                    .foregroundStyle(SayLumeTheme.coral)
            }
            .padding(14)
            .background(SayLumeTheme.coral.opacity(0.075), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(SayLumeTheme.coral.opacity(0.24), lineWidth: 1)
            }
        case .ready: EmptyView()
        }
        if let issue = session.issue {
            VStack(alignment: .leading, spacing: 4) {
                Label(message(issue), systemImage: "exclamationmark.circle")
                if issue == .reference {
                    Button(t("重新加载示范","Reload model")) { load() }.frame(minHeight: 44)
                }
                if issue == .microphone && session.microphoneDenied {
                    Button(t("打开设置","Open Settings")) {
                        if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
                    }.frame(minHeight: 44)
                }
                if session.hasRecording && issue != .playback {
                    Text(t("下方仍是之前成功录下的发音。","The last saved comparison remains below.")).font(.footnote)
                }
            }.foregroundStyle(SayLumeTheme.coral)
        }
    }

    private func statusCard(title: String, icon: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(SayLumeTheme.amber)
                .frame(width: 38, height: 38)
                .background(SayLumeTheme.amber.opacity(0.10), in: Circle())
            Text(title)
                .font(.subheadline.weight(.medium))
            Spacer()
            ProgressView()
                .tint(SayLumeTheme.cream)
        }
        .padding(14)
        .background(.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private func message(_ issue: PracticeSession.Issue) -> String {
        switch issue {
        case .clipped: return t("这次声音过强，把手机移远一点再说。","The recording was too loud. Move the phone away slightly.")
        case .silence: return t("没听清完整的声音。靠近一点，再说一次。","Too little clear sound. Move a little closer and try again.")
        case .reference: return t("示范暂时无法读取。可以换一个普通话单字或英语数字。","Model unavailable. Try a recorded Mandarin syllable or English digit.")
        case .microphone: return t("无法录音。请检查麦克风权限、设备连接和可用空间。","Can't record. Check microphone access, connections and storage.")
        case .interrupted: return t("录音中断了。确认麦克风连接后再试一次。","Recording interrupted. Check your microphone and try again.")
        case .read: return t("录音没有保存成功。请再说一次。","The take could not be saved. Please try again.")
        case .playback: return t("无法播放，请检查音频设备。","Check your output device and try again.")
        }
    }

    private var turnChooser: some View {
        HStack(spacing: 6) {
            turnButton(true, title: t("上一遍","Previous"))
            turnButton(false, title: t("这一次","Current"))
        }
        .padding(5)
        .background(.white.opacity(0.035), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.white.opacity(0.09), lineWidth: 1)
        }
    }
    private func turnButton(_ old: Bool, title: String) -> some View {
        let selected = session.showingPrevious == old
        return Button { session.select(previous: old) } label: {
            Text(title).font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity, minHeight: 44)
                .foregroundStyle(selected ? SayLumeTheme.ink : SayLumeTheme.cream)
                .background(
                    selected ? SayLumeTheme.cream : Color.clear,
                    in: RoundedRectangle(cornerRadius: 15, style: .continuous)
                )
        }.accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func feedback(_ r: PronunciationResult) -> some View {
        VStack(alignment: .leading, spacing: 13) {
            HStack(spacing: 11) {
                Image(systemName: r.close ? "checkmark" : "scope")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(r.close ? SayLumeTheme.jade : SayLumeTheme.amber)
                    .frame(width: 38, height: 38)
                    .background(
                        (r.close ? SayLumeTheme.jade : SayLumeTheme.amber).opacity(0.12),
                        in: Circle()
                    )
                Text(r.focusName.value(chinese))
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(r.close ? SayLumeTheme.jade : SayLumeTheme.amber)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Text(r.close ? t("很接近", "Close") : t("再练一处", "One focus"))
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(SayLumeTheme.creamMuted)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 6)
                    .background(.white.opacity(0.05), in: Capsule())
            }
            Text(r.finding.value(chinese)).fixedSize(horizontal: false, vertical: true)
            if !session.showingPrevious, let change = r.change {
                Text(change.value(chinese)).font(.subheadline.weight(.semibold))
                    .foregroundStyle(SayLumeTheme.cream)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(SayLumeTheme.jade.opacity(0.10), in: Capsule())
            }
            Divider().overlay(Color.white.opacity(0.09))
            VStack(alignment: .leading, spacing: 5) {
                Text(t("下一遍这样试","Try this next"))
                    .font(.caption.weight(.bold))
                    .foregroundStyle(SayLumeTheme.amber)
                Text(r.action.value(chinese))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background {
            ContentSurface(
                shape: RoundedRectangle(cornerRadius: 24, style: .continuous),
                tint: (r.close ? SayLumeTheme.jade : SayLumeTheme.amber).opacity(0.025)
            )
        }
    }

    private var playback: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 22) { playOptions }
            VStack(alignment: .leading) { playOptions }
        }
    }
    @ViewBuilder private var playOptions: some View {
        if !reduceMotion {
            playButton(.watch, title: t("看示范节奏","Watch rhythm"), icon: "play.circle")
        }
        if session.hasRecording {
            let label = session.showingPrevious ? t("回放上一遍","Replay previous") : t("回放这一次","Replay my turn")
            playButton(.mine, title: label, icon: "waveform.circle")
        }
    }
    private func playButton(_ mode: PracticeSession.Playing, title: String, icon: String) -> some View {
        let playing = session.playing == mode
        return Button { session.play(mode) } label: {
            Label(playing ? t("停止","Stop") : title, systemImage: playing ? "stop.circle.fill" : icon)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(SayLumeTheme.cream)
                .padding(.horizontal, 14)
                .frame(minHeight: 46)
                .background(.white.opacity(playing ? 0.10 : 0.05), in: Capsule())
                .overlay {
                    Capsule().stroke(Color.white.opacity(0.10), lineWidth: 1)
                }
        }
        .buttonStyle(SoftPressButtonStyle())
    }
    private var inlineMouthSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(t("口型与摄像头", "Mouth & camera"))
                        .font(.headline.weight(.semibold))
                    Text(t("进入本页后摄像头会自动开启，可同时看声音和面部动作。", "The front camera starts automatically so you can compare sound and face on one page."))
                        .font(.caption)
                        .foregroundStyle(SayLumeTheme.creamMuted)
                }
                Spacer()
                if camera.isReady {
                    Label(t("已开启", "LIVE"), systemImage: "video.fill")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(SayLumeTheme.jade)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 6)
                        .background(SayLumeTheme.jade.opacity(0.10), in: Capsule())
                }
            }

            MouthComparisonRow(
                item: target.item,
                camera: camera,
                isPlaying: session.playing == .model || session.playing == .watch,
                playbackDuration: session.modelSpeechDuration
            ) {
                if session.playing == .model {
                    session.stopPlayback()
                } else {
                    session.play(.model)
                }
            }

            HStack(spacing: 10) {
                if camera.isRecordingVideo {
                    Label(t("正在同步录制面部视频", "Recording face video"), systemImage: "record.circle")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(SayLumeTheme.coral)
                } else if camera.faceVideoURL != nil {
                    Button {
                        showFaceVideo = true
                    } label: {
                        Label(t("查看我的面部录像", "View my face recording"), systemImage: "play.rectangle.fill")
                            .font(.caption.weight(.semibold))
                    }
                    .buttonStyle(SoftPressButtonStyle())
                    .foregroundStyle(SayLumeTheme.cream)
                    .frame(minHeight: 44)
                } else if camera.faceVideoFailed {
                    Label(
                        t("面部视频未录制成功，请检查摄像头权限和设备。",
                          "Face video could not be recorded. Check camera access and the device."),
                        systemImage: "exclamationmark.triangle"
                    )
                    .font(.caption)
                    .foregroundStyle(SayLumeTheme.amber)
                } else {
                    Label(t("录音时会同步录制面部口型", "Face video records with each take"),
                          systemImage: "video")
                        .font(.caption)
                        .foregroundStyle(SayLumeTheme.creamMuted)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 4)
        }
        .padding(16)
        .background {
            FloatingGlassSurface(
                shape: RoundedRectangle(cornerRadius: 28, style: .continuous),
                tint: SayLumeTheme.jade.opacity(0.025)
            )
        }
    }
    private var recordButton: some View {
        VStack(spacing: 10) {
            if recording {
                HStack(spacing: 8) {
                    Circle()
                        .fill(SayLumeTheme.coral)
                        .frame(width: 7, height: 7)
                    Text(t("正在录音，准备好就结束", "Recording — finish when ready"))
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(SayLumeTheme.creamMuted)
                    Spacer()
                    Text("\(max(0, 20 - session.seconds))s")
                        .font(.caption.monospacedDigit().weight(.bold))
                        .foregroundStyle(SayLumeTheme.coral)
                }
                .padding(.horizontal, 4)
                Button { session.finish() } label: {
                    Label(t("说完了","Finish recording"), systemImage: "stop.fill")
                }.buttonStyle(StopActionButtonStyle())
            } else {
                Button {
                    showMouthReadyPrompt = true
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "mic.fill")
                        Text(session.hasRecording ? t("再说一次", "Try again") : t("轮到我说", "My turn"))
                        Spacer()
                        Image(systemName: "waveform")
                            .symbolEffect(.pulse, isActive: !session.busy)
                    }
                }.buttonStyle(PrimaryActionButtonStyle()).disabled(session.busy)
            }
        }
        .frame(maxWidth: 680)
        .padding(.horizontal, 18)
        .padding(.top, 10)
        .padding(.bottom, 8)
        .background(.ultraThinMaterial)
        .overlay(alignment: .top) {
            LinearGradient(
                colors: [.white.opacity(0.16), .clear],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 1)
        }
    }
}

private struct FaceRecordingSheet: View {
    let url: URL
    let chinese: Bool

    @Environment(\.dismiss) private var dismiss
    @State private var player: AVQueuePlayer
    @State private var looper: AVPlayerLooper?

    init(url: URL, chinese: Bool) {
        self.url = url
        self.chinese = chinese
        let queue = AVQueuePlayer()
        let loop = AVPlayerLooper(
            player: queue,
            templateItem: AVPlayerItem(url: url)
        )
        _player = State(initialValue: queue)
        _looper = State(initialValue: loop)
    }

    var body: some View {
        NavigationStack {
            VideoPlayer(player: player)
                .background(Color.black)
                .ignoresSafeArea(edges: .bottom)
                .onAppear {
                    player.seek(to: .zero)
                    player.play()
                }
                .onDisappear {
                    player.pause()
                    player.removeAllItems()
                }
                .safeAreaInset(edge: .bottom) {
                    Text(chinese ? "正在自动循环回放本次口型" : "Replaying this take on a loop")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.white.opacity(0.82))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(.black.opacity(0.42), in: Capsule())
                        .padding(.bottom, 14)
                }
                .navigationTitle(chinese ? "本次面部回放" : "This take")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button(chinese ? "重播" : "Replay") {
                            player.seek(to: .zero)
                            player.play()
                        }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button(chinese ? "完成" : "Done") {
                            player.pause()
                            dismiss()
                        }
                    }
                }
        }
        .preferredColorScheme(.dark)
    }
}

import AVFoundation
import SwiftUI
import UIKit

enum SayLumeTheme {
    static let cream = Color(red: 0.973, green: 0.957, blue: 0.925)
    static let creamMuted = Color(red: 0.72, green: 0.69, blue: 0.64)
    static let creamSubtle = Color(red: 0.56, green: 0.53, blue: 0.49)
    static let amber = Color(red: 0.949, green: 0.694, blue: 0.447)
    static let coral = Color(red: 0.906, green: 0.584, blue: 0.49)
    static let jade = Color(red: 0.659, green: 0.796, blue: 0.655)
    static let night = Color(red: 0.039, green: 0.039, blue: 0.047)
    static let ink = Color(red: 0.055, green: 0.047, blue: 0.039)
    static let surface = Color(red: 0.118, green: 0.112, blue: 0.102)
    static let surfaceRaised = Color(red: 0.153, green: 0.145, blue: 0.132)
    static let surfaceQuiet = Color(red: 0.086, green: 0.082, blue: 0.075)
    static let hairline = Color.white.opacity(0.11)
    static let glassHighlight = Color.white.opacity(0.22)
    static let glassEdge = Color.white.opacity(0.30)
    static let glassShadow = Color.black.opacity(0.30)
}

struct AmbientBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.092, green: 0.075, blue: 0.058),
                    SayLumeTheme.night,
                    Color(red: 0.016, green: 0.018, blue: 0.024)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            Circle()
                .fill(SayLumeTheme.amber.opacity(0.18))
                .frame(width: 390, height: 390)
                .blur(radius: 84)
                .offset(x: 118, y: -300)

            Circle()
                .fill(Color(red: 0.15, green: 0.27, blue: 0.32).opacity(0.24))
                .frame(width: 420, height: 420)
                .blur(radius: 92)
                .offset(x: -158, y: 96)

            Circle()
                .fill(SayLumeTheme.coral.opacity(0.13))
                .frame(width: 300, height: 300)
                .blur(radius: 78)
                .offset(x: 126, y: 344)

            RadialGradient(
                colors: [SayLumeTheme.jade.opacity(0.08), .clear],
                center: .topLeading,
                startRadius: 0,
                endRadius: 330
            )

            Canvas { context, size in
                for index in 0..<5 {
                    let inset = CGFloat(index) * 26
                    let rect = CGRect(
                        x: -size.width * 0.24 + inset,
                        y: size.height * 0.58 - inset * 0.4,
                        width: size.width * 1.36 - inset,
                        height: size.height * 0.36
                    )
                    let path = Path(ellipseIn: rect)
                    context.stroke(
                        path,
                        with: .color(
                            index.isMultiple(of: 2)
                                ? SayLumeTheme.amber.opacity(0.035)
                                : SayLumeTheme.jade.opacity(0.028)
                        ),
                        lineWidth: 1
                    )
                }
            }
            .blur(radius: 0.4)

            LinearGradient(
                colors: [.white.opacity(0.025), .clear, .black.opacity(0.42)],
                startPoint: .center,
                endPoint: .bottom
            )
        }
        .ignoresSafeArea()
    }
}

struct ContentSurface<S: Shape>: View {
    let shape: S
    var tint: Color = .clear
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorSchemeContrast) private var schemeContrast

    init(shape: S, tint: Color = .clear) {
        self.shape = shape
        self.tint = tint
    }

    var body: some View {
        ZStack {
            if reduceTransparency || schemeContrast == .increased {
                shape.fill(SayLumeTheme.surfaceRaised)
            } else {
                shape.fill(.thinMaterial)
                shape.fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.095),
                            Color.white.opacity(0.025),
                            tint
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            }
            shape.stroke(
                schemeContrast == .increased
                    ? SayLumeTheme.cream.opacity(0.34)
                    : SayLumeTheme.glassEdge,
                lineWidth: schemeContrast == .increased ? 1.5 : 1
            )
        }
        .compositingGroup()
        .shadow(color: SayLumeTheme.glassShadow.opacity(0.45), radius: 14, y: 8)
    }
}

struct FloatingGlassSurface<S: Shape>: View {
    let shape: S
    var tint: Color = .clear
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorSchemeContrast) private var schemeContrast

    init(shape: S, tint: Color = .clear) {
        self.shape = shape
        self.tint = tint
    }

    var body: some View {
        ZStack {
            if reduceTransparency || schemeContrast == .increased {
                shape.fill(SayLumeTheme.surfaceRaised)
            } else {
                shape.fill(.ultraThinMaterial)
                shape.fill(
                    LinearGradient(
                        colors: [
                            SayLumeTheme.glassHighlight,
                            Color.white.opacity(0.045),
                            tint
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                shape.fill(
                    RadialGradient(
                        colors: [Color.white.opacity(0.13), .clear],
                        center: .topLeading,
                        startRadius: 0,
                        endRadius: 190
                    )
                )
            }
            shape.stroke(
                SayLumeTheme.cream.opacity(schemeContrast == .increased ? 0.46 : 0.30),
                lineWidth: schemeContrast == .increased ? 1.5 : 1
            )
        }
        .compositingGroup()
        .shadow(color: SayLumeTheme.glassShadow, radius: 22, y: 12)
    }
}

struct ContentCard<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(18)
            .background {
                ContentSurface(
                    shape: RoundedRectangle(cornerRadius: 24, style: .continuous),
                    tint: Color.clear
                )
            }
    }
}

private enum ActionGlassKind {
    case primary
    case secondary
    case stop
}

private struct ActionGlassSurface<S: Shape>: View {
    let shape: S
    let kind: ActionGlassKind
    let pressed: Bool

    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorSchemeContrast) private var schemeContrast

    var body: some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *),
           !reduceTransparency,
           schemeContrast != .increased {
            shape
                .fill(.clear)
                .glassEffect(nativeGlass, in: shape)
        } else {
            fallback
        }
        #else
        fallback
        #endif
    }

    #if compiler(>=6.2)
    @available(iOS 26.0, *)
    private var nativeGlass: Glass {
        switch kind {
        case .primary:
            return .regular
                .tint(SayLumeTheme.cream.opacity(0.56))
                .interactive()
        case .secondary:
            return .regular.interactive()
        case .stop:
            return .regular
                .tint(SayLumeTheme.coral.opacity(0.46))
                .interactive()
        }
    }
    #endif

    @ViewBuilder
    private var fallback: some View {
        switch kind {
        case .primary:
            ZStack {
                shape.fill(.ultraThinMaterial)
                shape.fill(
                    LinearGradient(
                        colors: [
                            SayLumeTheme.cream.opacity(pressed ? 0.78 : 0.90),
                            SayLumeTheme.amber.opacity(pressed ? 0.78 : 0.90),
                            SayLumeTheme.coral.opacity(pressed ? 0.72 : 0.84)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                shape.fill(
                    LinearGradient(
                        colors: [.white.opacity(0.30), .clear, .black.opacity(0.05)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                shape.stroke(Color.white.opacity(0.50), lineWidth: 1)
            }
            .compositingGroup()
            .shadow(color: SayLumeTheme.amber.opacity(0.18), radius: 16, y: 8)
        case .secondary:
            ZStack {
                if reduceTransparency || schemeContrast == .increased {
                    shape.fill(SayLumeTheme.surfaceRaised)
                } else {
                    shape.fill(.ultraThinMaterial)
                    shape.fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.10),
                                Color.white.opacity(pressed ? 0.07 : 0.025)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                }
                shape.stroke(Color.white.opacity(0.24), lineWidth: 1)
            }
            .compositingGroup()
            .shadow(color: .black.opacity(0.20), radius: 14, y: 8)
        case .stop:
            ZStack {
                shape.fill(.ultraThinMaterial)
                shape.fill(SayLumeTheme.coral.opacity(pressed ? 0.72 : 0.86))
                shape.fill(
                    LinearGradient(
                        colors: [.white.opacity(0.24), .clear],
                        startPoint: .top,
                        endPoint: .center
                    )
                )
                shape.stroke(Color.white.opacity(0.42), lineWidth: 1)
            }
            .compositingGroup()
            .shadow(color: SayLumeTheme.coral.opacity(0.24), radius: 16, y: 8)
        }
    }
}

extension View {
    @ViewBuilder
    func sayLumeNavigationBarGlassFallback() -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            self
        } else {
            self
                .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
                .toolbarBackground(.visible, for: .navigationBar)
        }
        #else
        self
            .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        #endif
    }

    @ViewBuilder
    func sayLumeTabBarGlassFallback() -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            self
        } else {
            self
                .toolbarBackground(.ultraThinMaterial, for: .tabBar)
                .toolbarBackground(.visible, for: .tabBar)
        }
        #else
        self
            .toolbarBackground(.ultraThinMaterial, for: .tabBar)
            .toolbarBackground(.visible, for: .tabBar)
        #endif
    }
}

struct PrimaryActionButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.callout.weight(.semibold))
            .foregroundStyle(SayLumeTheme.ink)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background {
                ActionGlassSurface(
                    shape: RoundedRectangle(cornerRadius: 18, style: .continuous),
                    kind: .primary,
                    pressed: configuration.isPressed
                )
            }
            .opacity(configuration.isPressed ? 0.88 : 1)
            .scaleEffect(configuration.isPressed ? 0.975 : 1)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.14), value: configuration.isPressed)
    }
}

struct SecondaryActionButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(SayLumeTheme.cream)
            .frame(maxWidth: .infinity, minHeight: 50)
            .background {
                ActionGlassSurface(
                    shape: RoundedRectangle(cornerRadius: 17, style: .continuous),
                    kind: .secondary,
                    pressed: configuration.isPressed
                )
            }
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.975 : 1)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.14), value: configuration.isPressed)
    }
}

struct SoftPressButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.72 : 1)
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.985 : 1)
            .animation(
                reduceMotion ? nil : .easeOut(duration: 0.12),
                value: configuration.isPressed
            )
    }
}

struct StopActionButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.callout.weight(.semibold))
            .foregroundStyle(SayLumeTheme.ink)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background {
                ActionGlassSurface(
                    shape: RoundedRectangle(cornerRadius: 18, style: .continuous),
                    kind: .stop,
                    pressed: configuration.isPressed
                )
            }
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.975 : 1)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.14), value: configuration.isPressed)
    }
}

struct RootView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("lab.languageChosen") private var hasChosenLanguage = false

    var body: some View {
        ZStack {
            AmbientBackground()
            if model.isOnboarded && hasChosenLanguage {
                MainTabView()
                    .transition(
                        reduceMotion
                            ? AnyTransition.opacity
                            : AnyTransition.opacity.combined(with: .scale(scale: 0.985))
                    )
            } else {
                OnboardingView()
                    .transition(.opacity)
            }
        }
        .animation(
            reduceMotion ? nil : .easeInOut(duration: 0.32),
            value: model.isOnboarded && hasChosenLanguage
        )
    }
}

enum MainTab: Int {
    case today
    case progress
    case album
}

struct MainTabView: View {
    @AppStorage("lab.language") private var language = LabTarget.defaultLanguage
    @State private var selectedTab: MainTab = .today
    private var chinese: Bool { language == "中文" }

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                TodayView()
                    .navigationDestination(for: PracticeItem.self) { item in
                        GuidedPracticeView(item: item)
                    }
            }
            .tabItem {
                Label(chinese ? "今天" : "Today", systemImage: "house.fill")
            }
            .tag(MainTab.today)

            NavigationStack {
                ProgressScreen()
                    .navigationDestination(for: PracticeItem.self) { item in
                        GuidedPracticeView(item: item)
                    }
            }
            .tabItem {
                Label(chinese ? "进度" : "Progress", systemImage: "chart.bar.fill")
            }
            .tag(MainTab.progress)

            NavigationStack {
                AlbumScreen()
                    .navigationDestination(for: PracticeItem.self) { item in
                        GuidedPracticeView(item: item)
                    }
            }
            .tabItem {
                Label(chinese ? "练习册" : "Album", systemImage: "book.closed.fill")
            }
            .tag(MainTab.album)
        }
        .tint(SayLumeTheme.amber)
        .sayLumeTabBarGlassFallback()
        .toolbarColorScheme(.dark, for: .tabBar)
        .animation(.snappy(duration: 0.28), value: selectedTab)
    }
}

struct OnboardingView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("lab.language") private var language = LabTarget.defaultLanguage
    @AppStorage("lab.languageChosen") private var hasChosenLanguage = false
    @State private var step = 0
    @State private var name = ""
    @State private var age = 6
    @State private var permissionMessage = ""
    @FocusState private var nameFocused: Bool
    private var chinese: Bool { language == "中文" }

    private var microphoneDenied: Bool {
        AVAudioApplication.shared.recordPermission == .denied
    }

    private var cameraDenied: Bool {
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        return status == .denied || status == .restricted
    }

    private func openSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                if step > 0 {
                    Button {
                        changeStep(to: step - 1)
                    } label: {
                        Image(systemName: "chevron.left")
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(SoftPressButtonStyle())
                    .foregroundStyle(SayLumeTheme.cream)
                    .accessibilityLabel(chinese ? "返回" : "Back")
                } else {
                    Color.clear.frame(width: 44, height: 44)
                }

                Spacer()
                VStack(spacing: 6) {
                    Text("\(step + 1) / 5")
                        .font(.caption.weight(.semibold))
                        .tracking(0.8)
                        .foregroundStyle(SayLumeTheme.creamMuted)
                    Capsule()
                        .fill(Color.white.opacity(0.10))
                        .frame(width: 48, height: 3)
                        .overlay(alignment: .leading) {
                            Capsule()
                                .fill(SayLumeTheme.amber)
                                .frame(width: CGFloat(step + 1) / 5 * 48, height: 3)
                        }
                }
                Spacer()
                Color.clear.frame(width: 44, height: 44)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)

            ZStack {
                switch step {
                case 0:
                    languageStep
                        .transition(.opacity.combined(with: .scale(scale: 0.985)))
                case 1:
                    profileStep
                        .transition(.opacity.combined(with: .scale(scale: 0.985)))
                case 2:
                    microphoneStep
                        .transition(.opacity.combined(with: .scale(scale: 0.985)))
                case 3:
                    cameraStep
                        .transition(.opacity.combined(with: .scale(scale: 0.985)))
                default:
                    CalibrationStep { range in
                        model.updateVoiceRange(range)
                        model.finishOnboarding()
                    } onSkip: {
                        model.updateVoiceRange("—")
                        model.finishOnboarding()
                    }
                    .transition(.opacity.combined(with: .scale(scale: 0.985)))
                }
            }
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.25), value: step)
        }
        .background(AmbientBackground())
        .onAppear {
            name = model.profile?.name ?? ""
            age = model.profile?.age ?? 6
        }
        .onChange(of: step) { _, _ in
            permissionMessage = ""
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            if step == 2 {
                permissionMessage = microphoneDenied
                    ? (chinese ? "麦克风仍未打开。准备好后可在设置中开启。" : "Microphone is still off. Open Settings when you are ready.")
                    : (chinese ? "麦克风已准备好，可以继续。" : "Microphone is ready. Continue when you are ready.")
            } else if step == 3 {
                permissionMessage = cameraDenied
                    ? (chinese ? "摄像头仍未打开。准备好后可在设置中开启。" : "Camera is still off. Open Settings when you are ready.")
                    : (chinese ? "摄像头已准备好，可以继续。" : "Camera is ready. Continue when you are ready.")
            }
        }
    }

    private var languageStep: some View {
        ScrollView {
            VStack(spacing: 24) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [SayLumeTheme.jade.opacity(0.88), SayLumeTheme.amber.opacity(0.82)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    Image(systemName: "character.bubble.fill")
                        .font(.system(size: 42, weight: .regular))
                        .foregroundStyle(SayLumeTheme.ink)
                }
                .frame(width: 96, height: 96)
                .overlay {
                    Circle().stroke(Color.white.opacity(0.34), lineWidth: 1)
                }
                .shadow(color: SayLumeTheme.jade.opacity(0.18), radius: 24, y: 12)
                .padding(.top, 42)

                VStack(spacing: 9) {
                    Text(chinese ? "你想练习哪种语言？" : "Which language will you practise?")
                        .font(.system(.title, design: .default, weight: .bold))
                        .tracking(-1.2)
                        .multilineTextAlignment(.center)
                    Text(chinese
                         ? "整个 App 的界面、词语、句子和拼音都会使用你选择的语言。"
                         : "The whole app, including its words, sentences and phonetics, will use this language.")
                        .font(.subheadline)
                        .foregroundStyle(SayLumeTheme.creamMuted)
                        .multilineTextAlignment(.center)
                        .lineSpacing(3)
                }

                VStack(spacing: 12) {
                    languageChoice(
                        value: "中文",
                        title: "中文",
                        subtitle: "普通话 · 拼音 · 声调",
                        badge: "中"
                    )
                    languageChoice(
                        value: "English",
                        title: "English",
                        subtitle: "IPA · stress · connected speech",
                        badge: "Eng"
                    )
                }

                Label(
                    chinese ? "之后可以在设置中切换语言。" : "You can change this later in Settings.",
                    systemImage: "slider.horizontal.3"
                )
                .font(.caption)
                .foregroundStyle(SayLumeTheme.creamMuted)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 30)
        }
    }

    private func languageChoice(
        value: String,
        title: String,
        subtitle: String,
        badge: String
    ) -> some View {
        let selected = language == value
        return Button {
            language = value
            hasChosenLanguage = true
            changeStep(to: 1)
        } label: {
            HStack(spacing: 15) {
                Text(badge)
                    .font(.system(size: value == "English" ? 16 : 22, weight: .bold, design: .rounded))
                    .foregroundStyle(selected ? SayLumeTheme.ink : SayLumeTheme.amber)
                    .frame(width: 50, height: 50)
                    .background(
                        selected ? SayLumeTheme.cream : SayLumeTheme.amber.opacity(0.10),
                        in: Circle()
                    )
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(SayLumeTheme.cream)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(SayLumeTheme.creamMuted)
                }
                Spacer()
                Image(systemName: "arrow.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(selected ? SayLumeTheme.amber : SayLumeTheme.creamMuted)
            }
            .padding(17)
            .background {
                FloatingGlassSurface(
                    shape: RoundedRectangle(cornerRadius: 24, style: .continuous),
                    tint: selected ? SayLumeTheme.amber.opacity(0.055) : Color.white.opacity(0.012)
                )
            }
        }
        .buttonStyle(SoftPressButtonStyle())
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private var profileStep: some View {
        ScrollView {
            VStack(spacing: 22) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [SayLumeTheme.amber.opacity(0.85), SayLumeTheme.coral.opacity(0.82)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    Image(systemName: "person.crop.circle.fill")
                        .font(.system(size: 46, weight: .regular))
                        .foregroundStyle(SayLumeTheme.ink)
                }
                .frame(width: 94, height: 94)
                .overlay {
                    Circle().stroke(Color.white.opacity(0.34), lineWidth: 1)
                }
                .shadow(color: SayLumeTheme.amber.opacity(0.18), radius: 22, y: 10)
                .padding(.top, 30)

                VStack(spacing: 8) {
                    Text(chinese ? "谁在练习？" : "Who’s practising?")
                        .font(.system(.title, design: .default, weight: .bold))
                        .tracking(-1.2)
                        .multilineTextAlignment(.center)
                    Text(chinese
                         ? "先看示范，再录下自己的声音，每次只调整一个地方。"
                         : "See how your voice compares with a model and try one change at a time.")
                        .font(.subheadline)
                        .foregroundStyle(SayLumeTheme.creamMuted)
                        .multilineTextAlignment(.center)
                }

                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 7) {
                        Text(chinese ? "名字" : "Name")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(SayLumeTheme.creamMuted)
                        TextField(chinese ? "例如：小明" : "e.g. Maya", text: $name)
                            .textInputAutocapitalization(.words)
                            .autocorrectionDisabled()
                            .textContentType(.name)
                            .focused($nameFocused)
                            .padding(.horizontal, 15)
                            .frame(minHeight: 50)
                            .background {
                                ContentSurface(
                                    shape: RoundedRectangle(cornerRadius: 14),
                                    tint: Color.white.opacity(0.02)
                                )
                            }
                            .overlay {
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(
                                        nameFocused ? SayLumeTheme.amber : Color.clear,
                                        lineWidth: 1.5
                                    )
                            }
                    }

                    VStack(alignment: .leading, spacing: 7) {
                        Text(chinese ? "年龄" : "Age")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(SayLumeTheme.creamMuted)
                        HStack(spacing: 8) {
                            Button {
                                age = max(3, age - 1)
                            } label: {
                                Image(systemName: "minus")
                                    .frame(width: 48, height: 48)
                            }
                            .buttonStyle(SoftPressButtonStyle())
                            .disabled(age <= 3)
                            .opacity(age <= 3 ? 0.45 : 1)
                            .accessibilityLabel(chinese ? "减小年龄" : "Decrease age")
                            .background {
                                ContentSurface(
                                    shape: RoundedRectangle(cornerRadius: 14),
                                    tint: Color.white.opacity(0.015)
                                )
                            }

                            Text("\(age)")
                                .font(.title3.weight(.semibold))
                                .frame(maxWidth: .infinity, minHeight: 48)
                            .padding(.horizontal, 15)
                            .background {
                                ContentSurface(
                                    shape: RoundedRectangle(cornerRadius: 14),
                                    tint: Color.white.opacity(0.02)
                                )
                            }
                                .accessibilityLabel(chinese ? "年龄" : "Age")
                                .accessibilityValue("\(age)")

                            Button {
                                age = min(110, age + 1)
                            } label: {
                                Image(systemName: "plus")
                                    .frame(width: 48, height: 48)
                            }
                            .buttonStyle(SoftPressButtonStyle())
                            .disabled(age >= 110)
                            .opacity(age >= 110 ? 0.45 : 1)
                            .accessibilityLabel(chinese ? "增大年龄" : "Increase age")
                            .background {
                                ContentSurface(
                                    shape: RoundedRectangle(cornerRadius: 14),
                                    tint: Color.white.opacity(0.015)
                                )
                            }
                        }
                    }
                }
                .padding(18)
                .background {
                    FloatingGlassSurface(
                        shape: RoundedRectangle(cornerRadius: 26, style: .continuous),
                        tint: SayLumeTheme.amber.opacity(0.025)
                    )
                }

                Button(chinese ? "继续" : "Continue") {
                    let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !cleanName.isEmpty else {
                        nameFocused = true
                        return
                    }
                    model.saveProfile(name: cleanName, age: age)
                    changeStep(to: 2)
                }
                .buttonStyle(PrimaryActionButtonStyle())
                .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .opacity(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.55 : 1)

                Text(chinese ? "个人资料只保存在这台设备上。" : "Your profile stays on this device.")
                    .font(.caption)
                    .foregroundStyle(SayLumeTheme.creamMuted)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 28)
            .padding(.bottom, 30)
            .scrollDismissesKeyboard(.interactively)
        }
    }

    private var microphoneStep: some View {
        permissionStep(
            icon: "waveform",
            title: chinese ? "看见你的声音" : "See your sound",
            body: chinese ? "说话时，你的声音会出现在示范下方。录音只保留在本机。" : "Watch your voice appear below the model as you speak. Your recording stays on this device.",
            primaryTitle: microphoneDenied ? (chinese ? "麦克风已关闭" : "Microphone is off") : (chinese ? "允许使用麦克风" : "Allow microphone"),
            secondaryTitle: chinese ? "稍后再说" : "Not now",
            message: permissionMessage,
            showSettings: microphoneDenied
        ) {
            if microphoneDenied {
                openSettings()
                return
            }
            Task { @MainActor in
                let granted = await AVAudioApplication.requestRecordPermission()
                permissionMessage = granted
                    ? (chinese ? "麦克风已准备好。" : "Microphone ready.")
                    : (chinese ? "你可以在设置中开启麦克风。" : "You can enable the microphone in Settings.")
                if granted {
                    changeStep(to: 3)
                }
            }
        } secondaryAction: {
            changeStep(to: 3)
        }
    }

    private var cameraStep: some View {
        permissionStep(
            icon: "camera",
            title: chinese ? "对照你的口型" : "See your mouth",
            body: chinese ? "前置摄像头会和口型示范放在同一页，便于边看边练。跳过也可以继续练习。" : "Use the front camera to compare your lips with the example. You can practise without it.",
            primaryTitle: cameraDenied ? (chinese ? "摄像头已关闭" : "Camera is off") : (chinese ? "允许使用摄像头" : "Allow camera"),
            secondaryTitle: chinese ? "稍后再说" : "Not now",
            message: permissionMessage,
            showSettings: cameraDenied
        ) {
            if cameraDenied {
                openSettings()
                return
            }
            CameraController.requestPermission { _ in
                changeStep(to: 4)
            }
        } secondaryAction: {
            changeStep(to: 4)
        }
    }

    private func changeStep(to newStep: Int) {
        if reduceMotion {
            step = newStep
        } else {
            withAnimation(.easeInOut(duration: 0.25)) {
                step = newStep
            }
        }
    }

    private func permissionStep(
        icon: String,
        title: String,
        body: String,
        primaryTitle: String,
        secondaryTitle: String,
        message: String,
        showSettings: Bool = false,
        primaryAction: @escaping () -> Void,
        secondaryAction: @escaping () -> Void
    ) -> some View {
        VStack(spacing: 22) {
            Spacer(minLength: 30)
            Image(systemName: icon)
                .font(.system(size: 52, weight: .light))
                .foregroundStyle(SayLumeTheme.jade)
                .frame(width: 104, height: 104)
                .background {
                    ContentSurface(shape: Circle(), tint: Color.white.opacity(0.015))
                }

            Text(LocalizedStringKey(title))
                .font(.system(.title, design: .default, weight: .bold))
                .tracking(-1.2)
                .multilineTextAlignment(.center)
            Text(LocalizedStringKey(body))
                .font(.body)
                .foregroundStyle(SayLumeTheme.creamMuted)
                .multilineTextAlignment(.center)
                .lineSpacing(4)

            if showSettings {
                Text(chinese
                     ? "权限之前被关闭了。SayLume 需要它来完成声音和口型对照。"
                     : "Access was turned off earlier. SayLume needs it to draw your voice line.")
                    .font(.caption)
                    .foregroundStyle(SayLumeTheme.coral)
                    .multilineTextAlignment(.center)
            } else if !message.isEmpty {
                Text(LocalizedStringKey(message))
                    .font(.caption)
                    .foregroundStyle(SayLumeTheme.amber)
            }

            Spacer()
            Button(showSettings ? (chinese ? "打开设置" : "Open Settings") : primaryTitle, action: primaryAction)
                .buttonStyle(PrimaryActionButtonStyle())
            Button(secondaryTitle, action: secondaryAction)
                .buttonStyle(SecondaryActionButtonStyle())
        }
        .padding(.horizontal, 28)
        .padding(.bottom, 26)
    }
}

struct CalibrationStep: View {
    let onComplete: (String) -> Void
    let onSkip: () -> Void

    @AppStorage("lab.language") private var language = LabTarget.defaultLanguage
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @StateObject private var recorder = VoiceRecorder()
    @State private var finished = false
    @State private var measuredRange = "—"
    @State private var calibrationMessage = ""
    @State private var wasInterrupted = false
    private var chinese: Bool { language == "中文" }
    private func t(_ zh: String, _ en: String) -> String { chinese ? zh : en }

    var body: some View {
        VStack(spacing: 20) {
            Spacer(minLength: 24)
            Text(t("试一下麦克风", "Try your microphone"))
                .font(.system(.title, design: .default, weight: .bold))
                .tracking(-1.2)
            Text(t("用舒服的音高持续说“啊”，直到圆环填满。", "Say “ah” at a comfortable pitch until the circle fills."))
                .font(.body)
                .foregroundStyle(SayLumeTheme.creamMuted)
                .multilineTextAlignment(.center)

            ZStack {
                ContentSurface(shape: Circle(), tint: Color.white.opacity(0.012))
                Circle()
                    .stroke(Color.white.opacity(0.10), lineWidth: 12)
                Circle()
                    .trim(from: 0, to: recorder.isRecording ? recorder.progress : (finished ? 1 : 0))
                    .stroke(
                        SayLumeTheme.amber,
                        style: StrokeStyle(lineWidth: 8, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(
                        reduceMotion ? nil : .easeOut(duration: 0.15),
                        value: recorder.progress
                    )

                VStack(spacing: 6) {
                    Text(finished ? t("准备好了", "Ready") : t("啊", "ah"))
                        .font(.system(.title, design: .rounded, weight: .semibold))
                    Text(finished ? t("已检测到声音", "Voice detected") : t("继续发声", "Keep going"))
                        .font(.caption)
                        .foregroundStyle(SayLumeTheme.creamMuted)
                }
            }
            .frame(width: 184, height: 184)
            .padding(.vertical, 10)

            Text(t("保持声音平稳，等圆环填满。", "Keep the sound steady until the ring fills."))
                .font(.caption)
                .foregroundStyle(SayLumeTheme.creamMuted)

            if let error = recorder.errorMessage {
                Text(LocalizedStringKey(error))
                    .font(.caption)
                    .foregroundStyle(SayLumeTheme.coral)
                    .multilineTextAlignment(.center)
            }
            if !calibrationMessage.isEmpty {
                Text(LocalizedStringKey(calibrationMessage))
                    .font(.caption)
                    .foregroundStyle(SayLumeTheme.amber)
                    .multilineTextAlignment(.center)
            }

            Spacer()
            Button(finished ? t("继续", "Continue") : t("测试麦克风", "Try the microphone")) {
                if finished {
                    onComplete(measuredRange)
                } else {
                    recorder.clear()
                    calibrationMessage = ""
                    wasInterrupted = false
                    recorder.start(duration: 2.6)
                }
            }
            .buttonStyle(PrimaryActionButtonStyle())
            .disabled(recorder.isRecording)
            .opacity(recorder.isRecording ? 0.7 : 1)

            Button(t("暂时跳过", "Skip for now"), action: onSkip)
                .buttonStyle(SecondaryActionButtonStyle())
        }
        .padding(.horizontal, 28)
        .padding(.bottom, 24)
        .onChange(of: recorder.isRecording) { oldValue, newValue in
            guard oldValue, !newValue else { return }
            if wasInterrupted {
                wasInterrupted = false
                calibrationMessage = t("录音中断了，准备好后再试一次。", "Recording interrupted. Try again when you are ready.")
                finished = false
                return
            }
            if let measured = recorder.calibration {
                measuredRange = measured
                calibrationMessage = ""
                finished = true
            } else {
                calibrationMessage = t("靠近一点，再试一次平稳的“啊”。", "Move a little closer and try one steady “ah”.")
                finished = false
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active {
                wasInterrupted = recorder.isRecording
                recorder.stop()
            }
        }
        .onDisappear {
            recorder.stop()
            recorder.clear()
        }
    }

}

struct TodayView: View {
    @AppStorage("lab.language") private var language = LabTarget.defaultLanguage
    @EnvironmentObject private var model: AppModel
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showLearningTip = false
    @State private var showSettings = false
    @ScaledMetric(relativeTo: .largeTitle) private var heroFontSize: CGFloat = 56

    private var featured: PracticeItem {
        if language == "中文" {
            return LabTarget.mandarin[2].item
        }
        return ContentLibrary.words(for: "English").first ?? ContentLibrary.words[0]
    }

    private var featuredDescription: String {
        featured.id == "word-more" ? "when you want more" : featured.hint
    }

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    heroCard
                    modeSelector
                    weeklyCard
                    alternateLanguageLink
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 26)
                .frame(minHeight: max(0, proxy.size.height - 6), alignment: .top)
            }
            .scrollIndicators(.hidden)
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showSettings) {
            SettingsScreen()
                .environmentObject(model)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .overlay {
            if showLearningTip {
                LearningTipOverlay {
                    model.markTipSeen()
                    if reduceMotion {
                        showLearningTip = false
                    } else {
                        withAnimation(.easeOut(duration: 0.2)) {
                            showLearningTip = false
                        }
                    }
                }
            }
        }
        .onAppear {
            if !model.hasSeenLearningTip {
                showLearningTip = true
            }
        }
    }

    private var header: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .center, spacing: 12) {
                profileIdentity
                Spacer(minLength: 16)
                settingsButton
            }

            VStack(alignment: .leading, spacing: 10) {
                profileIdentity
                settingsButton
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
    }

    private var profileIdentity: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [SayLumeTheme.cream, SayLumeTheme.amber],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                Text(String(model.learnerName.prefix(1)).uppercased())
                    .font(.headline.weight(.bold))
                    .foregroundStyle(SayLumeTheme.ink)
            }
            .frame(width: 44, height: 44)
            .overlay {
                Circle().stroke(Color.white.opacity(0.38), lineWidth: 1)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(model.learnerName)
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(SayLumeTheme.cream)
                    .lineLimit(1)
                Text("\(model.age) \(language == "中文" ? "岁" : "years") · \(dateLine)")
                    .font(.caption)
                    .foregroundStyle(SayLumeTheme.creamMuted)
                    .lineLimit(2)
            }
        }
    }

    private var settingsButton: some View {
        Button {
            showSettings = true
        } label: {
            Image(systemName: "slider.horizontal.3")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(SayLumeTheme.cream)
                .frame(width: 46, height: 46)
                .background {
                    FloatingGlassSurface(
                        shape: Circle(),
                        tint: Color.white.opacity(0.018)
                    )
                }
        }
        .buttonStyle(SoftPressButtonStyle())
        .accessibilityHint(language == "中文" ? "编辑资料、权限和练习设置。" : "Edit profile, permissions and practice setup.")
    }

    private var dateLine: String {
        let day = Date.now.formatted(.dateTime.weekday(.wide))
        return language == "中文" ? "\(day) · 第 \(weekNumber) 周" : "\(day) · Week \(weekNumber)"
    }

    private var weekNumber: Int {
        Calendar.current.component(.weekOfYear, from: .now)
    }

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Label(language == "中文" ? "今日跟练" : "TODAY'S PRACTICE", systemImage: "sparkles")
                    .font(.caption2.weight(.bold))
                    .tracking(1.1)
                    .foregroundStyle(SayLumeTheme.amber)
                Spacer()
                Text(
                    language == "中文"
                        ? (featured.kind == .sound ? "单音" : featured.kind == .word ? "词语" : "句子")
                        : (featured.kind == .sound ? "SOUND" : featured.kind == .word ? "WORD" : "PHRASE")
                )
                    .font(.caption2.weight(.bold))
                    .tracking(1)
                    .foregroundStyle(SayLumeTheme.creamMuted)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(.white.opacity(0.055), in: Capsule())
            }

            HStack(alignment: .bottom, spacing: 12) {
                VStack(alignment: .leading, spacing: 7) {
                    Text(language == "中文" ? featured.title : featured.title.capitalized)
                        .font(.system(size: heroFontSize, weight: .bold, design: .default))
                        .tracking(-heroFontSize * 0.045)
                        .lineLimit(dynamicTypeSize.isAccessibilitySize ? 2 : 1)
                        .minimumScaleFactor(dynamicTypeSize.isAccessibilitySize ? 0.8 : 0.54)
                    if !featured.phonetic.isEmpty {
                        Text(featured.phonetic)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(SayLumeTheme.creamMuted)
                    }
                }
                Spacer(minLength: 8)
                ZStack {
                    Circle()
                        .fill(SayLumeTheme.jade.opacity(0.12))
                    Image(systemName: "waveform")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(SayLumeTheme.jade)
                }
                .frame(width: 52, height: 52)
                .overlay {
                    Circle().stroke(SayLumeTheme.jade.opacity(0.28), lineWidth: 1)
                }
            }

            HomePitchRibbon()
                .frame(height: 84)
                .accessibilityHidden(true)

            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "mouth")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(SayLumeTheme.amber)
                    .frame(width: 30, height: 30)
                    .background(SayLumeTheme.amber.opacity(0.10), in: Circle())
                VStack(alignment: .leading, spacing: 3) {
                    Text(language == "中文" ? "先看示范，再录你的声音" : "Listen first. Then try your voice.")
                        .font(.subheadline.weight(.semibold))
                    Text(language == "中文" ? "先轻轻往下，再抬起来。" : featuredDescription)
                        .font(.caption)
                        .foregroundStyle(SayLumeTheme.creamMuted)
                        .lineLimit(2)
                }
                Spacer(minLength: 0)
            }
            .padding(12)
            .background(.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 16, style: .continuous))

            NavigationLink(value: featured) {
                HStack(spacing: 9) {
                    Image(systemName: "mic.fill")
                    Text(language == "中文" ? "开始跟练" : "Start practice")
                    Spacer()
                    Image(systemName: "arrow.right")
                }
                .padding(.horizontal, 6)
            }
            .buttonStyle(PrimaryActionButtonStyle())
        }
        .padding(20)
        .background {
            FloatingGlassSurface(
                shape: RoundedRectangle(cornerRadius: 30, style: .continuous),
                tint: SayLumeTheme.amber.opacity(0.055)
            )
        }
        .overlay(alignment: .topTrailing) {
            Circle()
                .fill(SayLumeTheme.amber.opacity(0.09))
                .frame(width: 150, height: 150)
                .blur(radius: 42)
                .offset(x: 44, y: -48)
                .allowsHitTesting(false)
        }
    }

    private var modeSelector: some View {
        let sounds = ContentLibrary.sounds(for: language)
        let words = ContentLibrary.words(for: language)
        let sentences = ContentLibrary.sentences(for: language)
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: 10))
            : AnyLayout(HStackLayout(spacing: 10))

        return layout {
            modeLink(
                "Sounds",
                icon: "waveform",
                count: sounds.count,
                destination: SoundLibraryView()
            )
            modeLink(
                "Words",
                icon: "textformat",
                count: words.count,
                destination: WordLibraryView()
            )
            modeLink(
                "Sentences",
                icon: "text.bubble",
                count: sentences.count,
                destination: SentenceLibraryView()
            )
        }
    }

    private func modeLink<Destination: View>(
        _ title: String,
        icon: String,
        count: Int,
        destination: Destination
    ) -> some View {
        NavigationLink(destination: destination) {
            VStack(alignment: .leading, spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(SayLumeTheme.amber)
                    .frame(width: 34, height: 34)
                    .background(SayLumeTheme.amber.opacity(0.10), in: Circle())
                VStack(alignment: .leading, spacing: 2) {
                    Text(modeTitle(title))
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(SayLumeTheme.cream)
                        .lineLimit(1)
                        .minimumScaleFactor(0.72)
                    Text("\(count) \(language == "中文" ? "项" : "items")")
                        .font(.caption2)
                        .foregroundStyle(SayLumeTheme.creamMuted)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 112, alignment: .leading)
            .padding(14)
            .background {
                ContentSurface(
                    shape: RoundedRectangle(cornerRadius: 22, style: .continuous),
                    tint: Color.white.opacity(0.014)
                )
            }
        }
        .buttonStyle(SoftPressButtonStyle())
    }

    private func modeTitle(_ title: String) -> String {
        guard language == "中文" else { return title }
        switch title {
        case "Sounds": return "单音"
        case "Words": return "词语"
        default: return "句子"
        }
    }

    private var weeklyCard: some View {
        NavigationLink {
            ProgressScreen()
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.11), lineWidth: 5)
                    Circle()
                        .trim(from: 0, to: min(1, max(0.06, Double(model.weeklyTotal) / 10)))
                        .stroke(
                            LinearGradient(
                                colors: [SayLumeTheme.jade, SayLumeTheme.amber],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            style: StrokeStyle(lineWidth: 5, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                    Text("\(min(model.weeklyTotal, 99))")
                        .font(.caption.weight(.bold))
                        .monospacedDigit()
                }
                .frame(width: 48, height: 48)

                VStack(alignment: .leading, spacing: 4) {
                    Text(
                        model.practiceDaysThisMonth == 0
                            ? (language == "中文" ? "开始第一次练习" : "Start your first practice day")
                            : (language == "中文" ? "本月已练习 \(model.practiceDaysThisMonth) 天" : "\(model.practiceDaysThisMonth) practice days this month")
                    )
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(SayLumeTheme.cream)
                    HStack(spacing: 8) {
                        practiceDots
                        Text(language == "中文" ? "本周节奏" : "This week's rhythm")
                            .font(.caption)
                            .foregroundStyle(SayLumeTheme.creamMuted)
                    }
                }
                Spacer(minLength: 4)
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(SayLumeTheme.creamMuted)
            }
            .padding(16)
            .background {
                ContentSurface(
                    shape: RoundedRectangle(cornerRadius: 22, style: .continuous),
                    tint: Color.white.opacity(0.012)
                )
            }
        }
        .buttonStyle(SoftPressButtonStyle())
    }

    private var alternateLanguageLink: some View {
        NavigationLink {
            GuidedPracticeView(
                item: language == "中文"
                    ? ContentLibrary.words(for: "English")[0]
                    : ContentLibrary.chineseWords[1]
            )
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "character.bubble")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(SayLumeTheme.jade)
                    .frame(width: 36, height: 36)
                    .background(SayLumeTheme.jade.opacity(0.10), in: Circle())
                VStack(alignment: .leading, spacing: 2) {
                    Text(language == "中文" ? "换一种语言" : "Switch language")
                        .font(.subheadline.weight(.semibold))
                    Text(language == "中文" ? "英语单词跟练" : "练习中文词语「爸爸」")
                        .font(.caption)
                        .foregroundStyle(SayLumeTheme.creamMuted)
                }
                Spacer()
                Image(systemName: "arrow.up.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(SayLumeTheme.creamMuted)
            }
            .padding(14)
            .background(.white.opacity(0.035), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(Color.white.opacity(0.10), lineWidth: 1)
            }
        }
        .buttonStyle(SoftPressButtonStyle())
    }

    private var practiceDots: some View {
        HStack(spacing: 4) {
            ForEach(0..<5, id: \.self) { index in
                Capsule()
                    .fill(
                        index < min(5, model.weeklyTotal)
                            ? SayLumeTheme.jade
                            : Color.white.opacity(0.12)
                    )
                    .frame(width: index < min(5, model.weeklyTotal) ? 12 : 5, height: 5)
            }
        }
    }
}

private struct HomePitchRibbon: View {
    @AppStorage("lab.language") private var language = LabTarget.defaultLanguage

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(.black.opacity(0.16))

                ForEach([0.24, 0.5, 0.76], id: \.self) { y in
                    Path { path in
                        path.move(to: CGPoint(x: 14, y: proxy.size.height * y))
                        path.addLine(to: CGPoint(x: proxy.size.width - 14, y: proxy.size.height * y))
                    }
                    .stroke(Color.white.opacity(0.075), style: StrokeStyle(lineWidth: 1, dash: [3, 5]))
                }

                Path { path in
                    path.move(to: CGPoint(x: 14, y: proxy.size.height * 0.38))
                    path.addCurve(
                        to: CGPoint(x: proxy.size.width * 0.46, y: proxy.size.height * 0.72),
                        control1: CGPoint(x: proxy.size.width * 0.20, y: proxy.size.height * 0.48),
                        control2: CGPoint(x: proxy.size.width * 0.34, y: proxy.size.height * 0.78)
                    )
                    path.addCurve(
                        to: CGPoint(x: proxy.size.width - 14, y: proxy.size.height * 0.30),
                        control1: CGPoint(x: proxy.size.width * 0.60, y: proxy.size.height * 0.61),
                        control2: CGPoint(x: proxy.size.width * 0.82, y: proxy.size.height * 0.36)
                    )
                }
                .stroke(
                    LinearGradient(
                        colors: [SayLumeTheme.jade, SayLumeTheme.amber, SayLumeTheme.coral],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    style: StrokeStyle(lineWidth: 3.5, lineCap: .round, lineJoin: .round)
                )
                .shadow(color: SayLumeTheme.amber.opacity(0.45), radius: 8)

                HStack {
                    Text(language == "中文" ? "音高" : "PITCH")
                    Spacer()
                    Text(language == "中文" ? "时间 →" : "TIME →")
                }
                .font(.system(size: 8, weight: .bold, design: .rounded))
                .tracking(0.8)
                .foregroundStyle(SayLumeTheme.creamSubtle)
                .padding(.horizontal, 12)
                .frame(maxHeight: .infinity, alignment: .top)
                .padding(.top, 8)
            }
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Color.white.opacity(0.10), lineWidth: 1)
            }
        }
    }
}

struct SettingsScreen: View {
    @AppStorage("lab.language") private var language = LabTarget.defaultLanguage
    @EnvironmentObject private var model: AppModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var activeSheet: SettingsSheet?
    @State private var showLearningTip = false
    @State private var showResetConfirmation = false
    @State private var refreshToken = 0
    private func t(_ zh: String, _ en: String) -> String { language == "中文" ? zh : en }

    private enum SettingsSheet: String, Identifiable {
        case profile
        case calibration

        var id: String { rawValue }
    }

    private var cameraPermission: AVAuthorizationStatus {
        AVCaptureDevice.authorizationStatus(for: .video)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text(t("设置", "Settings"))
                            .font(.system(.title, design: .default, weight: .bold))
                            .tracking(-1.1)
                        Text(language == "中文" ? "个人资料、权限与练习设置" : "Profile, permissions and practice setup")
                            .font(.subheadline)
                            .foregroundStyle(SayLumeTheme.creamMuted)
                    }
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(SayLumeTheme.cream)
                            .frame(width: 44, height: 44)
                            .background {
                                FloatingGlassSurface(
                                    shape: Circle(),
                                    tint: Color.white.opacity(0.018)
                                )
                            }
                    }
                    .buttonStyle(SoftPressButtonStyle())
                    .accessibilityLabel(t("关闭设置", "Close Settings"))
                }

                ContentCard {
                    VStack(alignment: .leading, spacing: 15) {
                        ViewThatFits(in: .horizontal) {
                            HStack(spacing: 14) {
                                profileIcon
                                profileDescription
                                Spacer()
                                editProfileButton
                            }

                            VStack(alignment: .leading, spacing: 10) {
                                HStack(spacing: 14) {
                                    profileIcon
                                    profileDescription
                                }
                                editProfileButton
                                    .frame(maxWidth: .infinity, alignment: .trailing)
                            }
                        }

                        Divider().overlay(Color.white.opacity(0.08))
                        Picker(language == "中文" ? "界面语言" : "Language", selection: $language) {
                            Text("中文").tag("中文")
                            Text("English").tag("English")
                        }.pickerStyle(.segmented)
                        sectionTitle(t("权限", "Permissions"))

                        permissionRow(
                            icon: "mic.fill",
                            title: t("麦克风", "Microphone"),
                            detail: t("用于把录音和示范进行声音对照。", "Used to compare your voice with the model."),
                            status: microphoneStatusText,
                            allowed: microphoneAllowed,
                            action: microphoneAction
                        )
                        Divider().overlay(Color.white.opacity(0.08))
                        permissionRow(
                            icon: "camera.fill",
                            title: t("摄像头", "Camera"),
                            detail: t("用于同一页面中的正视图口型对照。", "Used only for the front-view mouth comparison."),
                            status: cameraStatusText,
                            allowed: cameraPermission == .authorized,
                            action: cameraAction
                        )

                        Divider().overlay(Color.white.opacity(0.08))
                        sectionTitle(t("练习设置", "Practice setup"))

                        HStack {
                            Label(t("麦克风检查", "Microphone check"), systemImage: "mic")
                                .font(.subheadline.weight(.medium))
                            Spacer()
                            Text(model.voiceRange == "—" ? t("尚未检查", "Not checked") : t("已就绪", "Ready"))
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(SayLumeTheme.amber)
                        }

                        Button {
                            activeSheet = .calibration
                        } label: {
                            HStack {
                                Label(t("重新检查", "Check again"), systemImage: "waveform")
                                    .font(.subheadline.weight(.medium))
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(SayLumeTheme.creamMuted)
                            }
                            .foregroundStyle(SayLumeTheme.cream)
                            .frame(minHeight: 44)
                        }
                        .buttonStyle(SoftPressButtonStyle())

                        Divider().overlay(Color.white.opacity(0.08))

                        HStack {
                            Label(t("学习提示", "Learning tip"), systemImage: "lightbulb")
                                .font(.subheadline.weight(.medium))
                            Spacer()
                            Button(model.hasSeenLearningTip ? t("再次显示", "Show again") : t("显示", "Show")) {
                                showLearningTip = true
                            }
                            .buttonStyle(SoftPressButtonStyle())
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(SayLumeTheme.amber)
                            .frame(minHeight: 44)
                        }
                        .frame(minHeight: 44)
                    }
                }
                .id(refreshToken)

                Button {
                    showResetConfirmation = true
                } label: {
                    Label(t("重置资料并重新进入设置引导", "Reset profile and run setup again"), systemImage: "arrow.counterclockwise")
                }
                .buttonStyle(SecondaryActionButtonStyle())

                Text(t("SayLume 会把个人资料和练习记录保存在本机，声音分析也在本机完成。", "SayLume keeps the profile and practice history on this device. Audio analysis happens locally."))
                    .font(.caption)
                    .foregroundStyle(SayLumeTheme.creamMuted)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 12)
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 28)
        }
        .background(AmbientBackground())
        .navigationBarHidden(true)
        .sheet(item: $activeSheet) { sheet in
            switch sheet {
            case .profile:
                ProfileEditorSheet(
                    initialName: model.profile?.name ?? "",
                    initialAge: model.age
                )
                .environmentObject(model)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
            case .calibration:
                CalibrationStep { range in
                    model.updateVoiceRange(range)
                    activeSheet = nil
                } onSkip: {
                    activeSheet = nil
                }
                .background(AmbientBackground())
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
            }
        }
        .confirmationDialog(
            Text(t("返回初始设置？", "Return to setup?")),
            isPresented: $showResetConfirmation,
            titleVisibility: .visible
        ) {
            Button(t("重置设置", "Reset setup"), role: .destructive) {
                model.resetSetup()
            }
            Button(t("取消", "Cancel"), role: .cancel) {}
        } message: {
            Text(t("这会清除个人资料和练习记录，并重新打开首次设置。", "This clears your profile and practice history and opens setup again."))
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                refreshToken += 1
            }
        }
        .overlay {
            if showLearningTip {
                LearningTipOverlay {
                    model.markTipSeen()
                    if reduceMotion {
                        showLearningTip = false
                    } else {
                        withAnimation(.easeOut(duration: 0.2)) {
                            showLearningTip = false
                        }
                    }
                }
            }
        }
    }

    private var microphoneAction: (() -> Void)? {
        switch AVAudioApplication.shared.recordPermission {
        case .undetermined:
            return {
                Task { @MainActor in
                    _ = await AVAudioApplication.requestRecordPermission()
                    refreshToken += 1
                }
            }
        case .denied:
            return openSystemSettings
        case .granted:
            return nil
        @unknown default:
            return openSystemSettings
        }
    }

    private var cameraAction: (() -> Void)? {
        switch cameraPermission {
        case .notDetermined:
            return {
                CameraController.requestPermission { _ in
                    refreshToken += 1
                }
            }
        case .denied, .restricted:
            return openSystemSettings
        case .authorized:
            return nil
        @unknown default:
            return openSystemSettings
        }
    }

    private func openSystemSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }

    private var microphoneAllowed: Bool {
        AVAudioApplication.shared.recordPermission == .granted
    }

    private var microphoneStatusText: String {
        switch AVAudioApplication.shared.recordPermission {
        case .granted: return t("已允许", "Allowed")
        case .denied: return t("已关闭", "Off")
        case .undetermined: return t("未设置", "Not set")
        @unknown default: return t("未知", "Unknown")
        }
    }

    private var cameraStatusText: String {
        switch cameraPermission {
        case .authorized: return t("已允许", "Allowed")
        case .denied, .restricted: return t("已关闭", "Off")
        case .notDetermined: return t("未设置", "Not set")
        @unknown default: return t("未知", "Unknown")
        }
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.caption.weight(.semibold))
            .tracking(0.8)
            .foregroundStyle(SayLumeTheme.creamMuted)
    }

    private func permissionRow(
        icon: String,
        title: String,
        detail: String,
        status: String,
        allowed: Bool,
        action: (() -> Void)?
    ) -> some View {
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 10) {
                    permissionIdentity(icon: icon, title: title, detail: detail, status: status, allowed: allowed)
                    if let action {
                        permissionAction(title: status, action: action)
                    }
                }
            } else {
                HStack(alignment: .top, spacing: 12) {
                    permissionIdentity(icon: icon, title: title, detail: detail, status: status, allowed: allowed)
                    Spacer(minLength: 6)
                    if let action {
                        permissionAction(title: status, action: action)
                    }
                }
            }
        }
        .padding(12)
        .background(.white.opacity(0.032), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.white.opacity(0.075), lineWidth: 1)
        }
        .accessibilityElement(children: .contain)
    }

    private var profileIcon: some View {
        ZStack {
            Circle().fill(
                LinearGradient(
                    colors: [SayLumeTheme.amber.opacity(0.85), SayLumeTheme.coral.opacity(0.8)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            Image(systemName: "person.fill")
                .font(.title2)
                .foregroundStyle(SayLumeTheme.ink)
        }
        .frame(width: 52, height: 52)
        .overlay {
            Circle().stroke(Color.white.opacity(0.30), lineWidth: 1)
        }
        .accessibilityHidden(true)
    }

    private var profileDescription: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(model.learnerName)
                .font(.title3.weight(.semibold))
                .lineLimit(2)
            Text(language == "中文" ? "\(model.age) 岁 · 保存在这台设备上" : "Age \(model.age) · stored on this iPhone")
                .font(.caption)
                .foregroundStyle(SayLumeTheme.creamMuted)
        }
    }

    private var editProfileButton: some View {
        Button(t("编辑", "Edit")) {
            activeSheet = .profile
        }
        .buttonStyle(SoftPressButtonStyle())
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(SayLumeTheme.amber)
        .frame(minWidth: 52, minHeight: 44)
        .accessibilityHint("Edit the learner name and age.")
    }

    private func permissionIdentity(
        icon: String,
        title: String,
        detail: String,
        status: String,
        allowed: Bool
    ) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(allowed ? SayLumeTheme.jade : SayLumeTheme.amber)
                .frame(width: 34, height: 34)
                .background {
                    Circle().fill(
                        (allowed ? SayLumeTheme.jade : SayLumeTheme.amber).opacity(0.10)
                    )
                }
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                Text(LocalizedStringKey(detail))
                    .font(.caption)
                    .foregroundStyle(SayLumeTheme.creamMuted)
                Text(status)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(allowed ? SayLumeTheme.jade : SayLumeTheme.amber)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title), \(status). \(detail)")
    }

    private func permissionAction(title: String, action: @escaping () -> Void) -> some View {
        Button(
            title == t("未设置", "Not set")
                ? t("允许", "Allow")
                : t("打开设置", "Open Settings"),
            action: action
        )
            .buttonStyle(SoftPressButtonStyle())
            .font(.caption.weight(.semibold))
            .foregroundStyle(SayLumeTheme.cream)
            .frame(
                maxWidth: dynamicTypeSize.isAccessibilitySize ? .infinity : 128,
                minHeight: 44
            )
            .padding(.horizontal, 10)
            .background {
                ContentSurface(
                    shape: Capsule(),
                    tint: SayLumeTheme.amber.opacity(0.04)
                )
            }
    }
}

struct ProfileEditorSheet: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dismiss) private var dismiss
    @AppStorage("lab.language") private var language = LabTarget.defaultLanguage
    @FocusState private var nameFocused: Bool
    @State private var name: String
    @State private var age: Int
    private var chinese: Bool { language == "中文" }

    init(initialName: String, initialAge: Int) {
        _name = State(initialValue: initialName)
        _age = State(initialValue: initialAge)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 7) {
                        Text(chinese ? "名字" : "Name")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(SayLumeTheme.creamMuted)
                        TextField(chinese ? "例如：小明" : "e.g. Maya", text: $name)
                            .textInputAutocapitalization(.words)
                            .autocorrectionDisabled()
                            .textContentType(.name)
                            .focused($nameFocused)
                            .padding(.horizontal, 15)
                            .frame(minHeight: 50)
                            .background {
                                ContentSurface(
                                    shape: RoundedRectangle(cornerRadius: 14),
                                    tint: Color.white.opacity(0.02)
                                )
                            }
                            .overlay {
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(
                                        nameFocused ? SayLumeTheme.amber : Color.clear,
                                        lineWidth: 1.5
                                    )
                            }
                    }

                    VStack(alignment: .leading, spacing: 7) {
                        Text(chinese ? "年龄" : "Age")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(SayLumeTheme.creamMuted)
                        HStack(spacing: 8) {
                            Button {
                                age = max(3, age - 1)
                            } label: {
                                Image(systemName: "minus")
                                    .frame(width: 50, height: 50)
                            }
                            .buttonStyle(SoftPressButtonStyle())
                            .disabled(age <= 3)
                            .accessibilityLabel(chinese ? "减小年龄" : "Decrease age")
                            .background {
                                ContentSurface(
                                    shape: RoundedRectangle(cornerRadius: 14),
                                    tint: Color.white.opacity(0.015)
                                )
                            }

                            Text("\(age)")
                                .font(.title2.weight(.semibold))
                                .frame(maxWidth: .infinity, minHeight: 50)
                                .background {
                                    ContentSurface(
                                        shape: RoundedRectangle(cornerRadius: 14),
                                        tint: Color.white.opacity(0.02)
                                    )
                                }

                            Button {
                                age = min(110, age + 1)
                            } label: {
                                Image(systemName: "plus")
                                    .frame(width: 50, height: 50)
                            }
                            .buttonStyle(SoftPressButtonStyle())
                            .disabled(age >= 110)
                            .accessibilityLabel(chinese ? "增大年龄" : "Increase age")
                            .background {
                                ContentSurface(
                                    shape: RoundedRectangle(cornerRadius: 14),
                                    tint: Color.white.opacity(0.015)
                                )
                            }
                        }
                    }

                    Text(chinese ? "这些信息只用于在本机个性化反馈。" : "These details are used only to personalize feedback on this device.")
                        .font(.caption)
                        .foregroundStyle(SayLumeTheme.creamMuted)
                }
                .padding(20)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(AmbientBackground())
            .navigationTitle(chinese ? "编辑资料" : "Edit profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(chinese ? "取消" : "Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(chinese ? "保存" : "Save") {
                        let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !cleanName.isEmpty else {
                            nameFocused = true
                            return
                        }
                        model.saveProfile(name: cleanName, age: age)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

struct LearningTipOverlay: View {
    let dismiss: () -> Void
    @AppStorage("lab.language") private var language = LabTarget.defaultLanguage
    private var chinese: Bool { language == "中文" }

    var body: some View {
        ZStack {
            Color.black.opacity(0.55)
                .ignoresSafeArea()
                .onTapGesture(perform: dismiss)

            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    ZStack {
                        Circle()
                            .fill(SayLumeTheme.amber.opacity(0.14))
                        Image(systemName: "sparkles")
                            .font(.system(size: 19, weight: .semibold))
                            .foregroundStyle(SayLumeTheme.amber)
                    }
                    .frame(width: 46, height: 46)
                    Spacer()
                    Button(action: dismiss) {
                        Image(systemName: "xmark")
                            .font(.system(size: 13, weight: .bold))
                            .frame(width: 34, height: 34)
                            .background(.white.opacity(0.06), in: Circle())
                    }
                    .buttonStyle(SoftPressButtonStyle())
                    .accessibilityLabel(chinese ? "关闭" : "Close")
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text(chinese ? "怎么练习" : "How it goes")
                        .font(.system(.title2, design: .default, weight: .bold))
                    Text(chinese ? "先看一条示范，再录下自己的声音，每次只比较一个变化。" : "Watch one model, record your voice and compare one change at a time.")
                        .font(.subheadline)
                        .foregroundStyle(SayLumeTheme.creamMuted)
                        .lineSpacing(3)
                }

                VStack(spacing: 9) {
                    tipRow(number: 1, icon: "play.fill", text: chinese ? "先听示范的音调走线。" : "Listen to the model line.")
                    tipRow(number: 2, icon: "mic.fill", text: chinese ? "开始录音，准备好后点“说完了”。" : "Record, then tap Finish when ready.")
                    tipRow(number: 3, icon: "arrow.triangle.2.circlepath", text: chinese ? "再说一次，对比这一次和上一遍。" : "Try once more to compare.")
                }

                Button(chinese ? "知道了" : "Got it", action: dismiss)
                    .buttonStyle(PrimaryActionButtonStyle())
            }
            .padding(22)
            .background {
                FloatingGlassSurface(
                    shape: RoundedRectangle(cornerRadius: 30, style: .continuous),
                    tint: SayLumeTheme.amber.opacity(0.035)
                )
            }
            .padding(22)
        }
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
    }

    private func tipRow(number: Int, icon: String, text: String) -> some View {
        HStack(spacing: 12) {
            Text("\(number)")
                .font(.caption.weight(.bold))
                .foregroundStyle(SayLumeTheme.ink)
                .frame(width: 24, height: 24)
                .background(SayLumeTheme.cream, in: Circle())
            Image(systemName: icon)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(SayLumeTheme.amber)
                .frame(width: 28, height: 28)
                .background(SayLumeTheme.amber.opacity(0.10), in: Circle())
            Text(text)
                .font(.subheadline)
            Spacer(minLength: 0)
        }
        .padding(11)
        .background(.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

}

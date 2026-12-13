import SwiftUI

/// All measurements, matching and the focus interval arrive in one value.
/// The canvas only scales normalized drawing coordinates into the available space.
struct PronunciationMapView: View {
    let map: UnifiedPronunciationMap
    let previous: Bool
    let recording: Bool
    let cursor: Double?
    let chinese: Bool
    @ScaledMetric(relativeTo: .caption) private var labelSize: CGFloat = 12

    private func t(_ zh: String, _ en: String) -> String { chinese ? zh : en }

    private var myLabel: String {
        if recording { return t("我 · 正在说", "Me · live") }
        return previous ? t("我 · 上一遍", "Me · previous") : t("我 · 这一次", "Me · current")
    }

    private var guide: String {
        if map.attempt == nil {
            return recording
                ? t("等待声音，准备好就开口。", "Start speaking when you're ready.")
                : t("先看示范的走向，再录你的声音。", "Watch the model, then record your voice.")
        }
        if map.emphasis != nil {
            return t("先看高亮区，上下两条线在哪里不同？", "Look at the highlighted region first.")
        }
        return map.hasTrace
            ? t("看两条线往哪走。颜色越暖，响度越高。", "Follow each line. Warmer colors mean louder sound.")
            : t("看亮的地方从哪里开始，在哪里结束。", "Notice where the bright parts begin and end.")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(t("音调与响度", "Pitch & loudness"))
                        .font(.headline.weight(.semibold))
                    Text(t("横轴是时间，纵轴是音调", "Time across · pitch up and down"))
                        .font(.caption)
                        .foregroundStyle(SayLumeTheme.creamMuted)
                }
                Spacer()
                if recording {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(SayLumeTheme.coral)
                            .frame(width: 7, height: 7)
                        Text(t("实时", "LIVE"))
                            .font(.caption2.weight(.bold))
                            .tracking(0.8)
                    }
                    .foregroundStyle(SayLumeTheme.coral)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(SayLumeTheme.coral.opacity(0.11), in: Capsule())
                } else {
                    Text(map.elapsedTime ? t("实际时长", "REAL TIME") : t("对齐", "ALIGNED"))
                        .font(.caption2.weight(.bold))
                        .tracking(0.7)
                        .foregroundStyle(SayLumeTheme.creamMuted)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)
                        .background(.white.opacity(0.05), in: Capsule())
                }
            }

            HStack(spacing: 8) {
                Text(t("开头", "Start"))
                Spacer()
                Text(t("中间", "Middle"))
                Spacer()
                Text(t("收尾", "End"))
            }
            .font(.caption2.weight(.semibold))
            .foregroundStyle(SayLumeTheme.creamMuted)
            .padding(.leading, 27)

            VStack(spacing: 10) {
                laneView(
                    map.reference,
                    title: t("示范", "Model"),
                    symbol: "diamond.fill",
                    color: SayLumeTheme.jade,
                    model: true
                )
                laneView(
                    map.attempt,
                    title: myLabel,
                    symbol: "circle.fill",
                    color: SayLumeTheme.amber,
                    model: false
                )
            }

            HStack(spacing: 8) {
                Text(t("响度", "LOUDNESS"))
                    .font(.system(size: 9, weight: .bold, design: .rounded))
                    .tracking(0.8)
                    .foregroundStyle(SayLumeTheme.creamMuted)
                HStack(spacing: 4) {
                    ForEach(0..<9, id: \.self) { index in
                        Capsule()
                            .fill(loudnessColor(Double(index) / 8.0, model: false))
                            .frame(width: 13, height: 4)
                    }
                }
                Text(t("轻", "Soft"))
                Spacer()
                Text(t("强", "Strong"))
            }
            .font(.caption2)
            .foregroundStyle(SayLumeTheme.creamMuted)

            VStack(alignment: .leading, spacing: 5) {
                Text(guide)
                    .font(.subheadline.weight(.medium))
                    .fixedSize(horizontal: false, vertical: true)
                Text(
                    map.hasTrace
                        ? t("断线表示当时音高不够清楚，不代表一定发错。", "A break means pitch was unclear at that moment.")
                        : t("光亮区域表示声音能量，彩色线表示音高。", "Bright areas show energy. Colored lines show pitch.")
                )
                .font(.caption)
                .foregroundStyle(SayLumeTheme.creamMuted)
                .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(18)
        .background {
            FloatingGlassSurface(
                shape: RoundedRectangle(cornerRadius: 28, style: .continuous),
                tint: SayLumeTheme.jade.opacity(0.028)
            )
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(t("上方是示范，下方是", "Model above. Below, ") + myLabel + t("。", ". ") + guide)
    }

    private func laneView(
        _ lane: UnifiedPronunciationMap.Lane?,
        title: String,
        symbol: String,
        color: Color,
        model: Bool
    ) -> some View {
        HStack(spacing: 8) {
            VStack {
                Text(t("高", "High"))
                Spacer()
                Text(t("低", "Low"))
            }
            .font(.system(size: max(8, labelSize * 0.72), weight: .medium))
            .foregroundStyle(SayLumeTheme.creamSubtle)
            .frame(width: 22, height: 122)

            ZStack(alignment: .topLeading) {
                Canvas { context, size in
                    drawLane(lane, in: CGRect(origin: .zero, size: size), model: model, context: &context)
                }

                if let lane {
                    Text(title)
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(color)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 5)
                        .background(.black.opacity(0.26), in: Capsule())
                        .padding(9)
                }

                if lane == nil {
                    VStack(spacing: 7) {
                        Image(systemName: "waveform.path")
                            .font(.system(size: 22, weight: .light))
                        Text(recording ? t("等你开口", "Ready when you are") : t("在这里看见你的声音", "Your voice will appear here"))
                            .font(.caption)
                    }
                    .foregroundStyle(SayLumeTheme.creamMuted)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .frame(height: 122)
            .clipShape(RoundedRectangle(cornerRadius: 17, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 17, style: .continuous)
                    .stroke(Color.white.opacity(model ? 0.10 : 0.16), lineWidth: 1)
            }
        }
    }

    private func drawLane(
        _ lane: UnifiedPronunciationMap.Lane?,
        in rect: CGRect,
        model: Bool,
        context: inout GraphicsContext
    ) {
        context.fill(
            Path(roundedRect: rect, cornerRadius: 17),
            with: .color(.black.opacity(model ? 0.18 : 0.24))
        )

        for fraction in [CGFloat(1) / 4, CGFloat(2) / 4, CGFloat(3) / 4] {
            var horizontal = Path()
            horizontal.move(to: CGPoint(x: 0, y: rect.height * fraction))
            horizontal.addLine(to: CGPoint(x: rect.width, y: rect.height * fraction))
            context.stroke(
                horizontal,
                with: .color(.white.opacity(0.065)),
                style: StrokeStyle(lineWidth: 1, dash: [2, 5])
            )
        }
        for fraction in [CGFloat(1) / 3, CGFloat(2) / 3] {
            var vertical = Path()
            vertical.move(to: CGPoint(x: rect.width * fraction, y: 0))
            vertical.addLine(to: CGPoint(x: rect.width * fraction, y: rect.height))
            context.stroke(
                vertical,
                with: .color(.white.opacity(0.065)),
                style: StrokeStyle(lineWidth: 1, dash: [2, 5])
            )
        }

        guard let lane, !lane.cells.isEmpty else { return }

        let dx = rect.width / CGFloat(max(1, lane.cells.count))
        let dy = rect.height / 24
        for (columnIndex, column) in lane.cells.enumerated() {
            for (band, value) in column.enumerated() where value >= 8 {
                let amount = min(1, Double(value) / 255)
                let cell = CGRect(
                    x: CGFloat(columnIndex) * dx,
                    y: rect.maxY - CGFloat(band + 1) * dy,
                    width: dx + 0.4,
                    height: dy + 0.4
                )
                var cellPath = Path()
                cellPath.addRect(cell)
                context.fill(
                    cellPath,
                    with: .color(
                        (model ? SayLumeTheme.jade : SayLumeTheme.amber)
                            .opacity(0.018 + amount * amount * 0.12)
                    )
                )
            }
        }

        if let span = map.emphasis {
            let highlight = CGRect(
                x: rect.width * CGFloat(span.lowerBound),
                y: 0,
                width: max(3, rect.width * CGFloat(span.upperBound - span.lowerBound)),
                height: rect.height
            )
            let outline = Path(roundedRect: highlight.insetBy(dx: 1, dy: 2), cornerRadius: 10)
            context.fill(outline, with: .color(SayLumeTheme.amber.opacity(model ? 0.045 : 0.085)))
            context.stroke(outline, with: .color(SayLumeTheme.cream.opacity(0.82)), lineWidth: 1.4)
        }

        for index in 0..<max(0, lane.contour.count - 1) {
            guard
                let firstHeight = lane.contour[index],
                let secondHeight = lane.contour[index + 1]
            else { continue }

            let first = CGPoint(
                x: (CGFloat(index) + 0.5) * dx,
                y: rect.maxY - 8 - CGFloat(firstHeight) * (rect.height - 16)
            )
            let second = CGPoint(
                x: (CGFloat(index + 1) + 0.5) * dx,
                y: rect.maxY - 8 - CGFloat(secondHeight) * (rect.height - 16)
            )
            var segment = Path()
            segment.move(to: first)
            segment.addLine(to: second)

            let level = loudness(lane, index: index)
            let color = loudnessColor(level, model: model)
            context.stroke(
                segment,
                with: .color(.black.opacity(model ? 0.35 : 0.52)),
                style: StrokeStyle(lineWidth: model ? 5 : 6, lineCap: .round, lineJoin: .round)
            )
            context.stroke(
                segment,
                with: .color(color),
                style: StrokeStyle(lineWidth: model ? 2.5 : 3.5, lineCap: .round, lineJoin: .round)
            )
        }

        if lane.end > 0 {
            let endCap = CGRect(
                x: max(0, rect.width * CGFloat(lane.end) - 1.5),
                y: 8,
                width: 3,
                height: rect.height - 16
            )
            context.fill(
                Path(roundedRect: endCap, cornerRadius: 1.5),
                with: .color((model ? SayLumeTheme.jade : SayLumeTheme.amber).opacity(0.75))
            )
        }

        if let cursor {
            let x = rect.width * CGFloat(cursor)
            let line = CGRect(x: x - 1, y: 0, width: 2, height: rect.height)
            var cursorPath = Path()
            cursorPath.addRect(line)
            context.fill(cursorPath, with: .color(.white.opacity(0.86)))
            context.fill(
                Path(ellipseIn: CGRect(x: x - 4, y: 4, width: 8, height: 8)),
                with: .color(.white)
            )
        }
    }

    private func loudness(_ lane: UnifiedPronunciationMap.Lane, index: Int) -> Double {
        guard lane.cells.indices.contains(index), let peak = lane.cells[index].max() else { return 0.15 }
        return min(1, pow(Double(peak) / 255, 0.65))
    }

    private func loudnessColor(_ amount: Double, model: Bool) -> Color {
        let value = min(1, max(0, amount))
        let base: Color
        if value < 0.34 {
            base = SayLumeTheme.jade
        } else if value < 0.67 {
            base = SayLumeTheme.amber
        } else {
            base = SayLumeTheme.coral
        }
        return model ? base.opacity(0.80) : base
    }
}

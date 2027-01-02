import SwiftUI

// MARK: - Recovery Ring (WHOOP-Style Solid Circular Gauge)

#if !os(watchOS)
public struct RecoveryRing: View {

    public var score: Double
    public var supporting: String?
    public var diameter: CGFloat
    public var lineWidth: CGFloat
    public var showsLabel: Bool
    public var showsWordmark: Bool
    public var showsHover: Bool
    public var valueFormat: (Double) -> String

    public init(
        score: Double,
        supporting: String? = nil,
        diameter: CGFloat = 240,
        lineWidth: CGFloat = 14,
        showsLabel: Bool = true,
        showsWordmark: Bool = false,
        showsHover: Bool = true,
        valueFormat: @escaping (Double) -> String = { "Recovery \(Int($0.rounded()))%" }
    ) {
        self.score = score
        self.supporting = supporting
        self.diameter = diameter
        self.lineWidth = lineWidth
        self.showsLabel = showsLabel
        self.showsWordmark = showsWordmark
        self.showsHover = showsHover
        self.valueFormat = valueFormat
    }

    @State private var hoverPoint: CGPoint? = nil
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var animatedFraction: Double = 0

    private var fraction: Double { min(max(score / 100.0, 0), 1) }

    // WHOOP strict 3-zone color logic (Green >= 67, Yellow 34-66, Red < 34)
    private var whoopColor: Color {
        if score >= 67 {
            return Color(hex: "#16EC06")
        } else if score >= 34 {
            return Color(hex: "#FFDE00")
        } else {
            return Color(hex: "#FF0026")
        }
    }

    private var stateWord: String {
        if score >= 67 { return "HIGH" }
        if score >= 34 { return "MODERATE" }
        return "LOW"
    }

    private var effectiveLineWidth: CGFloat {
        max(lineWidth, diameter * 0.075)
    }

    public var body: some View {
        ZStack {
            // Subtle dark track
            Circle()
                .stroke(Color.white.opacity(0.10), lineWidth: effectiveLineWidth)
                .padding(effectiveLineWidth / 2)

            // Crisp flat WHOOP progress arc (full 360° starting from 12 o'clock)
            Circle()
                .trim(from: 0, to: CGFloat(animatedFraction))
                .stroke(
                    whoopColor,
                    style: StrokeStyle(lineWidth: effectiveLineWidth, lineCap: .round)
                                    )
                .rotationEffect(.degrees(-90))
                .padding(effectiveLineWidth / 2)

            if showsLabel {
                VStack(spacing: diameter * 0.015) {
                    Text("\(Int(score.rounded()))%")
                        .font(.system(size: diameter * 0.25, weight: .bold))
                        .monospacedDigit()
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)

                    Text("RECOVERY")
                        .font(.system(size: max(9, diameter * 0.06), weight: .bold))
                        .tracking(1.6)
                        .foregroundStyle(whoopColor)

                    if let supporting, !supporting.isEmpty, diameter >= 160 {
                        Text(supporting)
                            .font(.system(size: max(9, diameter * 0.048), weight: .medium))
                            .foregroundStyle(Color(hex: "#8E8E93"))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, diameter * 0.14)
                            .padding(.top, 2)
                            .lineLimit(2)
                    }
                }
            }

            if showsHover, let pt = hoverPoint {
                PositionedTooltip(
                    anchor: pt,
                    container: CGSize(width: diameter, height: diameter),
                    tooltip: ChartTooltip(
                        value: valueFormat(score),
                        label: stateWord,
                        accent: whoopColor
                    )
                )
                .animation(StrandMotion.fade, value: hoverPoint == nil)
            }
        }
        .frame(width: diameter, height: diameter)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(valueFormat(score)))
        .accessibilityValue(Text(stateWord))
        .contentShape(Rectangle())
        .onContinuousHover(coordinateSpace: .local) { phase in
            guard showsHover else { return }
            switch phase {
            case .active(let location): hoverPoint = location
            case .ended: hoverPoint = nil
            }
        }
        .onAppear {
            withAnimation(StrandMotion.drawIn(reduced: reduceMotion)) {
                animatedFraction = fraction
            }
        }
        .onChangeCompat(of: score) { _ in
            withAnimation(StrandMotion.drawIn(reduced: reduceMotion)) {
                animatedFraction = fraction
            }
        }
    }
}
#endif

// MARK: - Arc Shape (kept intact for BevelGauge / BrandMark)

public struct RecoveryArc: Shape {
    public var startAngle: Angle
    public var spanDegrees: Double
    public var fraction: Double
    public var lineWidth: CGFloat

    public var animatableData: Double {
        get { fraction }
        set { fraction = newValue }
    }

    public func path(in rect: CGRect) -> Path {
        let radius = (min(rect.width, rect.height) - lineWidth) / 2
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let end = Angle.degrees(startAngle.degrees + spanDegrees * min(max(fraction, 0), 1))
        var path = Path()
        path.addArc(
            center: center,
            radius: radius,
            startAngle: startAngle,
            endAngle: end,
            clockwise: false
        )
        return path
    }
}

#if DEBUG && !os(watchOS)
#Preview("RecoveryRing — WHOOP style") {
    HStack(spacing: 24) {
        RecoveryRing(score: 28, diameter: 140)
        RecoveryRing(score: 58, diameter: 140)
        RecoveryRing(score: 84, diameter: 140)
    }
    .padding(32)
    .background(Color.black)
    .preferredColorScheme(.dark)
}
#endif

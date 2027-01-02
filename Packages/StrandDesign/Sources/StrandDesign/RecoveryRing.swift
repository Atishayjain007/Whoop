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

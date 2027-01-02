#if !os(watchOS)
import SwiftUI

// MARK: - Strain Gauge (WHOOP-Style Solid Circular Gauge)

public struct StrainGauge: View {

    public var strain: Double
    public var outOf: Double
    public var supporting: String?
    public var diameter: CGFloat
    public var lineWidth: CGFloat
    public var showsLabel: Bool
    public var showsHover: Bool
    public var valueFormat: (Double) -> String

    public init(
        strain: Double,
        outOf: Double = 21,
        supporting: String? = nil,
        diameter: CGFloat = 200,
        lineWidth: CGFloat = 14,
        showsLabel: Bool = true,
        showsHover: Bool = true,
        valueFormat: @escaping (Double) -> String = { String(format: "Strain %.1f", $0) }
    ) {
        self.strain = strain
        self.outOf = outOf
        self.supporting = supporting
        self.diameter = diameter
        self.lineWidth = lineWidth
        self.showsLabel = showsLabel
        self.showsHover = showsHover
        self.valueFormat = valueFormat
    }

    @State private var hoverPoint: CGPoint? = nil
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var animatedFraction: Double = 0

    public static func stateLabel(forFraction fraction: Double) -> String {
        switch min(max(fraction, 0), 1) {
        case ..<(6.0 / 21):   return String(localized: "LIGHT", bundle: .module)
        case ..<(10.0 / 21):  return String(localized: "MODERATE", bundle: .module)
        case ..<(14.0 / 21):  return String(localized: "STRENUOUS", bundle: .module)
        case ..<(18.0 / 21):  return String(localized: "HIGH", bundle: .module)
        default:              return String(localized: "ALL-OUT", bundle: .module)
        }
    }

    private var fraction: Double { min(max(strain / outOf, 0), 1) }
    private var strainWord: String { Self.stateLabel(forFraction: fraction) }

    // WHOOP signature electric blue for Strain
    private let whoopBlue = Color(hex: "#0091FF")

    private var effectiveLineWidth: CGFloat {
        max(lineWidth, diameter * 0.075)
    }

    private var strainString: String {
        String(format: "%.1f", strain)
    }

    public var body: some View {
        ZStack {
            // Subtle dark track
            Circle()
                .stroke(Color.white.opacity(0.10), lineWidth: effectiveLineWidth)
                .padding(effectiveLineWidth / 2)

            // Crisp flat WHOOP electric-blue progress arc (full 360° from 12 o'clock)
            Circle()
                .trim(from: 0, to: CGFloat(animatedFraction))
                .stroke(
                    whoopBlue,
                    style: StrokeStyle(lineWidth: effectiveLineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .padding(effectiveLineWidth / 2)

            if showsLabel {
                VStack(spacing: diameter * 0.015) {
                    Text(strainString)
                        .font(.system(size: diameter * 0.25, weight: .bold))
                        .monospacedDigit()
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)

                    Text("STRAIN")
                        .font(.system(size: max(9, diameter * 0.06), weight: .bold))
                        .tracking(1.6)
                        .foregroundStyle(whoopBlue)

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
                        value: valueFormat(strain),
                        label: strainWord,
                        accent: whoopBlue
                    )
                )
                            .animation(StrandMotion.fade, value: showsHover)
        }
    }
    }
}
#endif

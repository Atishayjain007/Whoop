import SwiftUI

// MARK: - Hex Color Helper

public extension Color {
    static func sRGBComponents(hex: String) -> (r: Double, g: Double, b: Double, a: Double) {
        let raw = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: raw).scanHexInt64(&int)
        switch raw.count {
        case 8: // RRGGBBAA
            return (Double((int >> 24) & 0xFF) / 255.0, Double((int >> 16) & 0xFF) / 255.0,
                    Double((int >> 8) & 0xFF) / 255.0, Double(int & 0xFF) / 255.0)
        default: // RRGGBB (6) and any fallback
            return (Double((int >> 16) & 0xFF) / 255.0, Double((int >> 8) & 0xFF) / 255.0,
                    Double(int & 0xFF) / 255.0, 1.0)
        }
    }

    init(hex: String) {
        let c = Color.sRGBComponents(hex: hex)
        self.init(.sRGB, red: c.r, green: c.g, blue: c.b, opacity: c.a)
    }

    init(light: String, dark: String) {
        let components = (light: Color.sRGBComponents(hex: light), dark: Color.sRGBComponents(hex: dark))
        #if os(watchOS)
        self.init(.sRGB, red: components.dark.r, green: components.dark.g,
                  blue: components.dark.b, opacity: components.dark.a)
        #elseif canImport(UIKit)
        self.init(UIColor { trait in
            let c = trait.userInterfaceStyle == .dark ? components.dark : components.light
            return UIColor(red: CGFloat(c.r), green: CGFloat(c.g), blue: CGFloat(c.b), alpha: CGFloat(c.a))
        })
        #elseif canImport(AppKit)
        self.init(nsColor: NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
            let c = isDark ? components.dark : components.light
            return NSColor(srgbRed: CGFloat(c.r), green: CGFloat(c.g), blue: CGFloat(c.b), alpha: CGFloat(c.a))
        })
        #else
        self.init(.sRGB, red: components.dark.r, green: components.dark.g,
                  blue: components.dark.b, opacity: components.dark.a)
        #endif
    }
}

// MARK: - Strand Palette (WHOOP-Style Dark Telemetry Re-skin)

public enum StrandPalette {

    // MARK: Surfaces
    public static let surfaceBase    = NoopVisualStyle.canvas
    public static let surfaceRaised  = NoopVisualStyle.surface
    public static let surfaceOverlay = NoopVisualStyle.surfaceTop
    public static let surfaceInset   = NoopVisualStyle.inset
    public static let hairline       = NoopVisualStyle.border
    public static let hairlineStrong = NoopVisualStyle.borderHighlight

    // MARK: Text
    public static let textPrimary    = NoopVisualStyle.primaryText
    public static let textSecondary  = NoopVisualStyle.secondaryText
    public static let textTertiary   = NoopVisualStyle.tertiaryText

    // MARK: Text ON a permanently-dark surface
    public static let onDarkPrimary   = Color(hex: "#FFFFFF")
    public static let onDarkSecondary = Color(hex: "#B5B5BD")
    public static let onDarkTertiary  = Color(hex: "#7E7E86")

    // MARK: Liquid hero card surface — WHOOP flat matte charcoal
    public static let heroFill   = Color(light: "FFFFFFD9", dark: "141414E6")
    public static let heroBorder = Color(light: "0000001A", dark: "FFFFFF14")

    // MARK: Glow
    public static let glowAmbient    = NoopVisualStyle.mintGlow.opacity(0.22)

    // MARK: Accent
    public static var accentChoice: AccentColor = .mint
    public static var customAccentHex: String = AccentColor.defaultCustomHex
    public static var accent: Color { accentChoice.accent }
    public static var accentHover: Color { accentChoice.accentHover }
    public static var accentMuted: Color { accentChoice.accentMuted }
    public static var focusRing: Color { accentChoice.focusRing }
    public static let disabledOpacity: Double = 0.45
    public static let liquidHeart = Color(light: "#D94C64", dark: "#FF0026")

    // MARK: - Chart style
    public static var chartStyle: ChartStyle = .titanium
    @inline(__always) static var isClassic: Bool { chartStyle == .classic }

    // MARK: Classic data ramps (WHOOP-aligned)
    static let cRecovery000 = Color(light: "#D00020", dark: "#FF0026")
    static let cRecovery030 = Color(light: "#E05A00", dark: "#FF5E1A")
    static let cRecovery055 = Color(light: "#C9A800", dark: "#FFDE00")
    static let cRecovery078 = Color(light: "#5BB800", dark: "#86EE00")
    static let cRecovery100 = Color(light: "#0FA804", dark: "#16EC06")
    static let cRecoveryStops: [Gradient.Stop] = [
        .init(color: cRecovery000, location: 0.00), .init(color: cRecovery030, location: 0.30),
        .init(color: cRecovery055, location: 0.55), .init(color: cRecovery078, location: 0.78),
        .init(color: cRecovery100, location: 1.00),
    ]
    static let cStrain000 = Color(light: "#4A8CE0", dark: "#38A8FF")
    static let cStrain033 = Color(light: "#2278DC", dark: "#0091FF")
    static let cStrain066 = Color(light: "#0A60C2", dark: "#0074E0")
    static let cStrain100 = Color(light: "#004699", dark: "#0055B8")
    static let cStrainStops: [Gradient.Stop] = [
        .init(color: cStrain000, location: 0.00), .init(color: cStrain033, location: 0.33),
        .init(color: cStrain066, location: 0.66), .init(color: cStrain100, location: 1.00),
    ]
    static let cSleepAwake = Color(light: "#8C95A3", dark: "#CAC8CB")
    static let cSleepLight = Color(light: "#5C78C4", dark: "#7B8898")
    static let cSleepDeep  = Color(light: "#304B80", dark: "#4A6FA5")
    static let cSleepREM   = Color(light: "#6A4FC0", dark: "#9D6BFF")
    static let cZone1 = Color(light: "#828D9B", dark: "#8E8E93")
    static let cZone2 = Color(light: "#0FA804", dark: "#16EC06")
    static let cZone3 = Color(light: "#C9A800", dark: "#FFDE00")
    static let cZone4 = Color(light: "#E05A00", dark: "#FF7A00")
    static let cZone5 = Color(light: "#D00020", dark: "#FF0026")
    static let cStressStops: [Gradient.Stop] = [
        .init(color: Color(light: "#0FA804", dark: "#16EC06"), location: 0.0),
        .init(color: Color(light: "#C9A800", dark: "#FFDE00"), location: 0.5),
        .init(color: Color(light: "#D00020", dark: "#FF0026"), location: 1.0),
    ]

    // MARK: Recovery / Charge gradient — WHOOP Red → Yellow → Green
    public static let recovery000 = Color(light: "#D00020", dark: "#FF0026")
    public static let recovery030 = Color(light: "#E05A00", dark: "#FF5E1A")
    public static let recovery055 = Color(light: "#C9A800", dark: "#FFDE00")
    public static let recovery078 = Color(light: "#5BB800", dark: "#86EE00")
    public static let recovery100 = Color(light: "#0FA804", dark: "#16EC06")

    public static var recoveryStops: [Gradient.Stop] {
        isClassic ? cRecoveryStops : [
            .init(color: recovery000, location: 0.00),
            .init(color: recovery030, location: 0.30),
            .init(color: recovery055, location: 0.55),
            .init(color: recovery078, location: 0.78),
            .init(color: recovery100, location: 1.00),
        ]
    }

    public static var recoveryGradient: Gradient { Gradient(stops: recoveryStops) }

    // MARK: Strain / Effort ramp — WHOOP Electric Blue
    public static let strain000 = Color(light: "#4A8CE0", dark: "#38A8FF")
    public static let strain033 = Color(light: "#2278DC", dark: "#0091FF")
    public static let strain066 = Color(light: "#0A60C2", dark: "#0074E0")
    public static let strain100 = Color(light: "#004699", dark: "#0055B8")

    public static var strainStops: [Gradient.Stop] {
        isClassic ? cStrainStops : [
            .init(color: strain000, location: 0.00),
            .init(color: strain033, location: 0.33),
            .init(color: strain066, location: 0.66),
            .init(color: strain100, location: 1.00),
        ]
    }

    public static var strainGradient: Gradient { Gradient(stops: strainStops) }

    // MARK: Sleep stages
    public static var sleepAwake: Color { isClassic ? cSleepAwake : Color(light: "#8E949E", dark: "#CAC8CB") }
    public static var sleepLight: Color { isClassic ? cSleepLight : Color(light: "#7B78E0", dark: "#A7A4F4") }
    public static var sleepDeep:  Color { isClassic ? cSleepDeep  : Color(light: "#C13EC1", dark: "#FD96FD") }
    public static var sleepREM:   Color { isClassic ? cSleepREM   : Color(light: "#8E3BD6", dark: "#AE5BEF") }

    // MARK: HR zones
    public static var zone1: Color { isClassic ? cZone1 : Color(light: "#6E737D", dark: "#8E8E93") }
    public static var zone2: Color { isClassic ? cZone2 : Color(light: "#1E88E5", dark: "#0091FF") }
    public static var zone3: Color { isClassic ? cZone3 : Color(light: "#0FA804", dark: "#16EC06") }
    public static var zone4: Color { isClassic ? cZone4 : Color(light: "#E09600", dark: "#FFDE00") }
    public static var zone5: Color { isClassic ? cZone5 : Color(light: "#D00020", dark: "#FF0026") }

    public static var hrZones: [Color] { [zone1, zone1, zone2, zone3, zone4, zone5] }

    // MARK: Status
    public static var statusPositive: Color { Color(light: "#0FA804", dark: "#16EC06") }
    public static var statusWarning:  Color { Color(light: "#C9A800", dark: "#FFDE00") }
    public static var statusCritical: Color { Color(light: "#D00020", dark: "#FF0026") }

    // MARK: Per-metric accents
    public static var metricCyan:   Color { Color(light: "#0082C8", dark: "#0091FF") }
    public static var metricPurple: Color { isClassic ? Color(light: "#6A4FC0", dark: "#8E6FD6") : Color(light: "#3A80D6", dark: "#4A90E2") }
    public static var metricAmber:  Color { Color(light: "#C9A800", dark: "#FFDE00") }
    public static var metricRose:   Color { Color(light: "#D00020", dark: "#FF0026") }

    // MARK: - Domain colour worlds (WHOOP-aligned)
    public static var chargeColor: Color  { Color(light: "#0FA804", dark: "#16EC06") }
    public static var chargeDeep: Color   { Color(light: "#0B7D03", dark: "#0EB804") }
    public static var chargeBright: Color { Color(light: "#4DD642", dark: "#5DFF4F") }
    public static var chargeGlow: Color   { Color(light: "#0FA804", dark: "#16EC06") }
    public static var chargeGradient: Gradient { Gradient(colors: [chargeDeep, chargeBright]) }

    public static var effortColor: Color  { Color(light: "#0074E0", dark: "#0091FF") }
    public static var effortDeep: Color   { Color(light: "#0055B8", dark: "#006AD1") }
    public static var effortBright: Color { Color(light: "#38A8FF", dark: "#52B5FF") }
    public static var effortGlow: Color   { Color(light: "#0074E0", dark: "#0091FF") }
    public static var effortGradient: Gradient { Gradient(colors: [effortDeep, effortBright]) }

    public static var restColor: Color    { Color(light: "#5E7896", dark: "#7B8898") }
    public static var restDeep: Color     { Color(light: "#234F9E", dark: "#3A5F8A") }
    public static var restBright: Color   { Color(light: "#5790DA", dark: "#8BB0D6") }
    public static var restGlow: Color     { Color(light: "#3A80D6", dark: "#7B8898") }
    public static var restLine: Color     { isClassic ? restColor : restBright }
    public static var restGradient: Gradient { Gradient(colors: [restDeep, restBright]) }

    public static var stressColor: Color  { Color(light: "#C9A800", dark: "#FFDE00") }
    public static var stressDeep: Color   { Color(light: "#0FA804", dark: "#16EC06") }
    public static var stressBright: Color { Color(light: "#D00020", dark: "#FF0026") }
    public static var stressGlow: Color   { Color(light: "#C9A800", dark: "#FFDE00") }
    public static var stressGradient: Gradient { Gradient(colors: [stressDeep, stressColor, stressBright]) }

    // MARK: Scenic background — true black canvas
    public static let scenicCenter     = Color(light: "#FBF6EA", dark: "#0D0D0D")
    public static let scenicEdge       = Color(light: "#EDE6D6", dark: "#000000")
    public static let scenicStar       = Color(light: "#D8CDB6", dark: "#3A3A3C")

    // MARK: Card tint endpoints — flat matte dark charcoal
    public static let cardFillTop      = Color(light: "#FFFFFF", dark: "#141414")
    public static let cardFillBottom   = Color(light: "#FAF7F0", dark: "#0F0F0F")

    // MARK: - Core tokens
    public static let gold          = Color(light: "#0074E0", dark: "#0091FF")
    public static let goldLight     = Color(light: "#38A8FF", dark: "#52B5FF")
    public static let goldDeep      = Color(light: "#0055B8", dark: "#006AD1")
    public static let goldDeepText  = Color(hex: "#FFFFFF")
    public static let tipCore       = Color(light: "#241B06", dark: "#FFFFFF")
    public static let signalYellow  = Color(light: "#E8A800", dark: "#FFDE00")
    public static let goldGradient  = Gradient(colors: [goldLight, gold, goldDeep])

    public static let titaniumTop   = Color(light: "#DDE1E6", dark: "#E5E5EA")
    public static let titaniumMid   = Color(light: "#BBC2C9", dark: "#AEAEB2")
    public static let titaniumLow   = Color(light: "#98A0A8", dark: "#636366")
    public static let titaniumDeep  = Color(hex: "#2C2C2E")
    public static let titaniumGradient = Gradient(colors: [titaniumTop, titaniumMid, titaniumLow, titaniumDeep])

    // MARK: - Sampling helpers
    public static func recoveryColor(_ score: Double) -> Color {
        sample(stops: recoveryStops, at: score / 100.0)
    }

    public static func strainColor(_ strain: Double) -> Color {
        sample(stops: strainStops, at: strain / 100.0)
    }

    public static func effortTint(fraction: Double) -> Color {
        sample(stops: strainStops, at: min(max(fraction, 0), 1))
    }

    public static func recoveryState(_ score: Double) -> String {
        switch score {
        case ..<25:  return String(localized: "DEPLETED", bundle: .module)
        case ..<50:  return String(localized: "LOW", bundle: .module)
        case ..<70:  return String(localized: "MODERATE", bundle: .module)
        case ..<88:  return String(localized: "PRIMED", bundle: .module)
        default:     return String(localized: "PEAK", bundle: .module)
        }
    }

    public static func hrZoneColor(_ zone: Int) -> Color {
        let z = max(1, min(5, zone))
        return hrZones[z]
    }

    public static func sleepStageColor(_ stage: SleepStage) -> Color {
        switch stage {
        case .awake: return sleepAwake
        case .light: return sleepLight
        case .deep:  return sleepDeep
        case .rem:   return sleepREM
        }
    }

    static let oSleepAwake = Color(light: BrandSleepRamp.ouraAwake.light, dark: BrandSleepRamp.ouraAwake.dark)
    static let oSleepREM   = Color(light: BrandSleepRamp.ouraREM.light,   dark: BrandSleepRamp.ouraREM.dark)
    static let oSleepLight = Color(light: BrandSleepRamp.ouraLight.light, dark: BrandSleepRamp.ouraLight.dark)
    static let oSleepDeep  = Color(light: BrandSleepRamp.ouraDeep.light,  dark: BrandSleepRamp.ouraDeep.dark)
    static let gSleepAwake = Color(light: BrandSleepRamp.garminAwake.light, dark: BrandSleepRamp.garminAwake.dark)
    static let gSleepREM   = Color(light: BrandSleepRamp.garminREM.light,   dark: BrandSleepRamp.garminREM.dark)
    static let gSleepLight = Color(light: BrandSleepRamp.garminLight.light, dark: BrandSleepRamp.garminLight.dark)
    static let gSleepDeep  = Color(light: BrandSleepRamp.garminDeep.light,  dark: BrandSleepRamp.garminDeep.dark)

    enum BrandSleepRamp {
        static let ouraAwake   = (light: "#AD9153", dark: "#EAE3D3")
        static let ouraREM     = (light: "#1A8AC2", dark: "#90D0F0")
        static let ouraLight   = (light: "#176B8E", dark: "#40B0E0")
        static let ouraDeep    = (light: "#12374A", dark: "#206080")
        static let garminAwake = (light: "#EF52E3", dark: "#F26FE8")
        static let garminREM   = (light: "#D91EC7", dark: "#E22DD0")
        static let garminLight = (light: "#3099F0", dark: "#4AA6F2")
        static let garminDeep  = (light: "#2168C5", dark: "#2472D8")

        static let oura   = [ouraAwake, ouraREM, ouraLight, ouraDeep]
        static let garmin = [garminAwake, garminREM, garminLight, garminDeep]
    }

    public static func sleepStageColor(_ stage: SleepStage, palette: SleepStagePalette) -> Color {
        switch palette {
        case .noop: return sleepStageColor(stage)
        case .oura:
            switch stage {
            case .awake: return oSleepAwake
            case .light: return oSleepLight
            case .deep:  return oSleepDeep
            case .rem:   return oSleepREM
            }
        case .garmin:
            switch stage {
            case .awake: return gSleepAwake
            case .light: return gSleepLight
            case .deep:  return gSleepDeep
            case .rem:   return gSleepREM
            }
        }
    }

    // MARK: - Linear gradient stop interpolation
    public static func sample(stops: [Gradient.Stop], at position: Double) -> Color {
        guard let first = stops.first else { return .clear }
        guard stops.count > 1 else { return first.color }
        let t = min(max(position, 0.0), 1.0)

        var lower = stops[0]
        var upper = stops[stops.count - 1]
        for i in 0..<(stops.count - 1) {
            let a = stops[i]
            let b = stops[i + 1]
            if t >= a.location && t <= b.location {
                lower = a
                upper = b
                break
            }
        }
        let span = upper.location - lower.location
        let localT = span > 0 ? (t - lower.location) / span : 0
        return interpolate(lower.color, upper.color, localT)
    }

    static func interpolate(_ a: Color, _ b: Color, _ t: Double) -> Color {
        let ca = ColorComponentCache.components(of: a)
        let cb = ColorComponentCache.components(of: b)
        let tt = min(max(t, 0.0), 1.0)
        return Color(
            .sRGB,
            red:   ca.r + (cb.r - ca.r) * tt,
            green: ca.g + (cb.g - ca.g) * tt,
            blue:  ca.b + (cb.b - ca.b) * tt,
            opacity: ca.a + (cb.a - ca.a) * tt
        )
    }
}

enum ColorComponentCache {
    private static var store: [Key: (r: Double, g: Double, b: Double, a: Double)] = [:]
    private static let lock = NSLock()

    private struct Key: Hashable {
        let color: Color
        let appearance: Int
    }

    private static var appearanceToken: Int {
        #if os(watchOS)
        return 1
        #elseif canImport(UIKit)
        return UITraitCollection.current.userInterfaceStyle == .dark ? 1 : 0
        #elseif canImport(AppKit)
        let match = NSAppearance.currentDrawing().bestMatch(from: [.aqua, .darkAqua])
        return match == .darkAqua ? 1 : 0
        #else
        return 0
        #endif
    }

    static func components(of color: Color) -> (r: Double, g: Double, b: Double, a: Double) {
        let key = Key(color: color, appearance: appearanceToken)
        lock.lock()
        if let hit = store[key] {
            lock.unlock()
            return hit
        }
        lock.unlock()
        let resolved = color.rgbaComponents
        lock.lock()
        if store.count > 512 { store.removeAll(keepingCapacity: true) }
        store[key] = resolved
        lock.unlock()
        return resolved
    }
}

// MARK: - Sleep stage enum

public enum SleepStage: String, CaseIterable, Sendable {
    case awake
    case light
    case deep
    case rem

    public var label: String {
        switch self {
        case .awake: return String(localized: "Awake", bundle: .module)
        case .light: return String(localized: "Light", bundle: .module)
        case .deep:  return String(localized: "Deep", bundle: .module)
        case .rem:   return "REM"
        }
    }

    public var bandRank: Int {
        switch self {
        case .awake: return 0
        case .rem:   return 1
        case .light: return 2
        case .deep:  return 3
        }
    }
}

// MARK: - Color component extraction

extension Color {
    var rgbaComponents: (r: Double, g: Double, b: Double, a: Double) {
        #if canImport(AppKit)
        let ns = NSColor(self).usingColorSpace(.sRGB) ?? NSColor(self)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        ns.getRed(&r, green: &g, blue: &b, alpha: &a)
        return (Double(r), Double(g), Double(b), Double(a))
        #elseif canImport(UIKit)
        let ui = UIColor(self)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        ui.getRed(&r, green: &g, blue: &b, alpha: &a)
        return (Double(r), Double(g), Double(b), Double(a))
        #else
        return (0, 0, 0, 1)
        #endif
    }
}

#if DEBUG
#Preview("Palette") {
    ScrollView {
        VStack(alignment: .leading, spacing: 24) {
            swatchRow("Surfaces", [
                ("base", StrandPalette.surfaceBase),
                ("raised", StrandPalette.surfaceRaised),
                ("overlay", StrandPalette.surfaceOverlay),
                ("inset", StrandPalette.surfaceInset),
                ("hairline", StrandPalette.hairline),
                ("hairline.strong", StrandPalette.hairlineStrong),
            ])
            swatchRow("Text", [
                ("primary", StrandPalette.textPrimary),
                ("secondary", StrandPalette.textSecondary),
                ("tertiary", StrandPalette.textTertiary),
            ])
            swatchRow("Accent", [
                ("accent", StrandPalette.accent),
                ("hover", StrandPalette.accentHover),
                ("muted", StrandPalette.accentMuted),
            ])
            swatchRow("Gold", [
                ("gold", StrandPalette.gold),
                ("light", StrandPalette.goldLight),
                ("deep", StrandPalette.goldDeep),
                ("deepText", StrandPalette.goldDeepText),
                ("signal", StrandPalette.signalYellow),
            ])
            swatchRow("Titanium", [
                ("top", StrandPalette.titaniumTop),
                ("mid", StrandPalette.titaniumMid),
                ("low", StrandPalette.titaniumLow),
                ("deep", StrandPalette.titaniumDeep),
            ])
            VStack(alignment: .leading, spacing: 8) {
                Text("RECOVERY GRADIENT").font(.caption).foregroundStyle(StrandPalette.textTertiary)
                LinearGradient(gradient: StrandPalette.recoveryGradient, startPoint: .leading, endPoint: .trailing)
                    .frame(height: 36).clipShape(RoundedRectangle(cornerRadius: 8))
            }
            VStack(alignment: .leading, spacing: 8) {
                Text("STRAIN RAMP").font(.caption).foregroundStyle(StrandPalette.textTertiary)
                LinearGradient(gradient: StrandPalette.strainGradient, startPoint: .leading, endPoint: .trailing)
                    .frame(height: 36).clipShape(RoundedRectangle(cornerRadius: 8))
            }
            swatchRow("Sleep stages", [
                ("awake", StrandPalette.sleepAwake),
                ("light", StrandPalette.sleepLight),
                ("deep", StrandPalette.sleepDeep),
                ("REM", StrandPalette.sleepREM),
            ])
            swatchRow("HR zones", [
                ("Z1", StrandPalette.zone1), ("Z2", StrandPalette.zone2),
                ("Z3", StrandPalette.zone3), ("Z4", StrandPalette.zone4),
                ("Z5", StrandPalette.zone5),
            ])
        }
        .padding(24)
    }
    .frame(width: 520, height: 760)
    .background(StrandPalette.surfaceBase)
    .preferredColorScheme(.dark)
}

@ViewBuilder
private func swatchRow(_ title: String, _ items: [(String, Color)]) -> some View {
    VStack(alignment: .leading, spacing: 8) {
        Text(title.uppercased())
            .font(.caption)
            .foregroundStyle(StrandPalette.textTertiary)
        HStack(spacing: 10) {
            ForEach(items, id: \.0) { name, color in
                VStack(spacing: 6) {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(color)
                        .frame(width: 64, height: 48)
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(StrandPalette.hairline, lineWidth: 1))
                    Text(name).font(.system(size: 9)).foregroundStyle(StrandPalette.textSecondary)
                }
            }
        }
    }
}
#endif

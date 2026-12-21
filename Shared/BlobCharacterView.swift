import SwiftUI

/// Asymmetric hand-drawn dome silhouette matching the custom icy-blue blob ("моё пятно").
struct BlobShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.58, y: h * 0.05))
        path.addCurve(
            to: CGPoint(x: w * 0.94, y: h * 0.48),
            control1: CGPoint(x: w * 0.79, y: h * 0.05),
            control2: CGPoint(x: w * 0.92, y: h * 0.24)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.91, y: h * 0.80),
            control1: CGPoint(x: w * 0.96, y: h * 0.62),
            control2: CGPoint(x: w * 0.96, y: h * 0.72)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.48, y: h * 0.95),
            control1: CGPoint(x: w * 0.83, y: h * 0.93),
            control2: CGPoint(x: w * 0.66, y: h * 0.96)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.08, y: h * 0.79),
            control1: CGPoint(x: w * 0.28, y: h * 0.94),
            control2: CGPoint(x: w * 0.12, y: h * 0.90)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.07, y: h * 0.49),
            control1: CGPoint(x: w * 0.04, y: h * 0.67),
            control2: CGPoint(x: w * 0.03, y: h * 0.57)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.58, y: h * 0.05),
            control1: CGPoint(x: w * 0.14, y: h * 0.21),
            control2: CGPoint(x: w * 0.34, y: h * 0.05)
        )
        path.closeSubpath()
        return path
    }
}

/// Slightly irregular hand-drawn solid eye blob (no white sclera).
private struct OrganicEyeShape: Shape {
    let isRight: Bool

    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        if isRight {
            path.move(to: CGPoint(x: w * 0.52, y: h * 0.03))
            path.addCurve(
                to: CGPoint(x: w * 0.96, y: h * 0.52),
                control1: CGPoint(x: w * 0.82, y: h * 0.04),
                control2: CGPoint(x: w * 0.97, y: h * 0.22)
            )
            path.addCurve(
                to: CGPoint(x: w * 0.48, y: h * 0.96),
                control1: CGPoint(x: w * 0.95, y: h * 0.81),
                control2: CGPoint(x: w * 0.75, y: h * 0.97)
            )
            path.addCurve(
                to: CGPoint(x: w * 0.04, y: h * 0.49),
                control1: CGPoint(x: w * 0.19, y: h * 0.95),
                control2: CGPoint(x: w * 0.04, y: h * 0.78)
            )
            path.addCurve(
                to: CGPoint(x: w * 0.52, y: h * 0.03),
                control1: CGPoint(x: w * 0.04, y: h * 0.21),
                control2: CGPoint(x: w * 0.23, y: h * 0.03)
            )
        } else {
            path.move(to: CGPoint(x: w * 0.48, y: h * 0.04))
            path.addCurve(
                to: CGPoint(x: w * 0.95, y: h * 0.50),
                control1: CGPoint(x: w * 0.79, y: h * 0.03),
                control2: CGPoint(x: w * 0.96, y: h * 0.24)
            )
            path.addCurve(
                to: CGPoint(x: w * 0.47, y: h * 0.96),
                control1: CGPoint(x: w * 0.94, y: h * 0.79),
                control2: CGPoint(x: w * 0.76, y: h * 0.96)
            )
            path.addCurve(
                to: CGPoint(x: w * 0.05, y: h * 0.48),
                control1: CGPoint(x: w * 0.19, y: h * 0.95),
                control2: CGPoint(x: w * 0.03, y: h * 0.77)
            )
            path.addCurve(
                to: CGPoint(x: w * 0.48, y: h * 0.04),
                control1: CGPoint(x: w * 0.06, y: h * 0.20),
                control2: CGPoint(x: w * 0.20, y: h * 0.06)
            )
        }
        path.closeSubpath()
        return path
    }
}

/// Hand-drawn flat matte teardrop overlapping the bottom-left edge of the left eye.
private struct TeardropShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        // Slightly left-leaning rounded tip at top, plump right-leaning bottom belly
        path.move(to: CGPoint(x: w * 0.42, y: h * 0.04))
        path.addCurve(
            to: CGPoint(x: w * 0.94, y: h * 0.62),
            control1: CGPoint(x: w * 0.62, y: h * 0.24),
            control2: CGPoint(x: w * 0.96, y: h * 0.44)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.46, y: h * 0.96),
            control1: CGPoint(x: w * 0.93, y: h * 0.85),
            control2: CGPoint(x: w * 0.72, y: h * 0.97)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.06, y: h * 0.68),
            control1: CGPoint(x: w * 0.20, y: h * 0.95),
            control2: CGPoint(x: w * 0.05, y: h * 0.84)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.42, y: h * 0.04),
            control1: CGPoint(x: w * 0.07, y: h * 0.46),
            control2: CGPoint(x: w * 0.26, y: h * 0.20)
        )
        path.closeSubpath()
        return path
    }
}

/// Thick chunky diagonal frowning/open bean mouth matching the custom blob.
private struct OrganicMouthShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.94, y: h * 0.14))
        path.addCurve(
            to: CGPoint(x: w * 0.64, y: h * 0.68),
            control1: CGPoint(x: w * 1.03, y: h * 0.34),
            control2: CGPoint(x: w * 0.86, y: h * 0.56)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.09, y: h * 0.94),
            control1: CGPoint(x: w * 0.43, y: h * 0.79),
            control2: CGPoint(x: w * 0.28, y: h * 0.99)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.11, y: h * 0.62),
            control1: CGPoint(x: w * 0.00, y: h * 0.91),
            control2: CGPoint(x: w * 0.00, y: h * 0.72)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.62, y: h * 0.11),
            control1: CGPoint(x: w * 0.29, y: h * 0.46),
            control2: CGPoint(x: w * 0.40, y: h * 0.24)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.94, y: h * 0.14),
            control1: CGPoint(x: w * 0.76, y: h * 0.02),
            control2: CGPoint(x: w * 0.89, y: h * 0.02)
        )
        path.closeSubpath()
        return path
    }
}

/// Soft wide squishy mochi silhouette with a tiny top tuft.
struct ChubbyMochiShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.50, y: h * 0.08))
        path.addCurve(
            to: CGPoint(x: w * 0.62, y: h * 0.14),
            control1: CGPoint(x: w * 0.54, y: h * 0.02),
            control2: CGPoint(x: w * 0.59, y: h * 0.08)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.96, y: h * 0.58),
            control1: CGPoint(x: w * 0.85, y: h * 0.16),
            control2: CGPoint(x: w * 0.97, y: h * 0.36)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.84, y: h * 0.90),
            control1: CGPoint(x: w * 0.96, y: h * 0.78),
            control2: CGPoint(x: w * 0.91, y: h * 0.86)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.16, y: h * 0.90),
            control1: CGPoint(x: w * 0.66, y: h * 0.97),
            control2: CGPoint(x: w * 0.34, y: h * 0.97)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.04, y: h * 0.58),
            control1: CGPoint(x: w * 0.09, y: h * 0.86),
            control2: CGPoint(x: w * 0.04, y: h * 0.78)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.38, y: h * 0.14),
            control1: CGPoint(x: w * 0.03, y: h * 0.36),
            control2: CGPoint(x: w * 0.15, y: h * 0.16)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.50, y: h * 0.08),
            control1: CGPoint(x: w * 0.42, y: h * 0.08),
            control2: CGPoint(x: w * 0.46, y: h * 0.02)
        )
        path.closeSubpath()
        return path
    }
}

/// Floating cloud/wisp silhouette with gentle scalloped bottom edge.
struct GhostWispShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.50, y: h * 0.05))
        path.addCurve(
            to: CGPoint(x: w * 0.90, y: h * 0.46),
            control1: CGPoint(x: w * 0.77, y: h * 0.05),
            control2: CGPoint(x: w * 0.91, y: h * 0.24)
        )
        path.addLine(to: CGPoint(x: w * 0.92, y: h * 0.86))
        path.addQuadCurve(to: CGPoint(x: w * 0.72, y: h * 0.88), control: CGPoint(x: w * 0.83, y: h * 0.98))
        path.addQuadCurve(to: CGPoint(x: w * 0.50, y: h * 0.89), control: CGPoint(x: w * 0.61, y: h * 0.78))
        path.addQuadCurve(to: CGPoint(x: w * 0.28, y: h * 0.88), control: CGPoint(x: w * 0.39, y: h * 0.98))
        path.addQuadCurve(to: CGPoint(x: w * 0.08, y: h * 0.86), control: CGPoint(x: w * 0.17, y: h * 0.78))
        path.addLine(to: CGPoint(x: w * 0.10, y: h * 0.46))
        path.addCurve(
            to: CGPoint(x: w * 0.50, y: h * 0.05),
            control1: CGPoint(x: w * 0.09, y: h * 0.24),
            control2: CGPoint(x: w * 0.23, y: h * 0.05)
        )
        path.closeSubpath()
        return path
    }
}

/// Slightly rounded silhouette frame used for the user's future custom artwork slot.
struct CustomPlaceholderShape: Shape {
    func path(in rect: CGRect) -> Path {
        RoundedRectangle(cornerRadius: min(rect.width, rect.height) * 0.38, style: .continuous)
            .path(in: rect.insetBy(dx: rect.width * 0.06, dy: rect.height * 0.06))
    }
}

private struct AnyCharacterShape: Shape {
    let skin: CharacterSkin

    func path(in rect: CGRect) -> Path {
        switch skin {
        case .classicBlob: return BlobShape().path(in: rect)
        case .chubbyMochi: return ChubbyMochiShape().path(in: rect)
        case .ghostWisp: return GhostWispShape().path(in: rect)
        case .customSlot: return CustomPlaceholderShape().path(in: rect)
        }
    }
}

private enum CustomSkinAsset {
    static func hasArtwork(named name: String) -> Bool {
        #if canImport(UIKit)
        return UIImage(named: name) != nil
        #elseif canImport(AppKit)
        return NSImage(named: NSImage.Name(name)) != nil
        #else
        return false
        #endif
    }
}

struct BlobCharacterView: View {
    let palette: BlobPalette
    let mood: PetMood
    let gazeOffset: CGSize
    var headTiltDegrees: Double = 0
    var isSleeping: Bool = false
    var showTear: Bool = true
    var size: CGFloat = 118
    var monochrome: Bool = false
    var skin: CharacterSkin = .classicBlob
    var isBlinking: Bool = false
    var inDarkness: Bool = false
    var resolvedPalette: ResolvedPalette? = nil

    private var activePalette: ResolvedPalette {
        resolvedPalette ?? ResolvedPalette.from(palette)
    }

    private var strokeWidth: CGFloat {
        max(1.8, size * 0.032)
    }

    private var inkColor: Color {
        if monochrome {
            return Color.primary
        }
        return inDarkness ? Color(hex: 0xE2F1FF) : activePalette.outline
    }

    private var bodyShape: AnyCharacterShape {
        AnyCharacterShape(skin: skin)
    }

    private var faceX: CGFloat {
        gazeOffset.width * size * 0.072
    }

    private var faceY: CGFloat {
        gazeOffset.height * size * 0.058
    }

    private var eyeExtraX: CGFloat {
        gazeOffset.width * size * 0.018
    }

    private var eyeExtraY: CGFloat {
        gazeOffset.height * size * 0.014
    }

    private var mouthX: CGFloat {
        faceX * 0.78
    }

    private var mouthY: CGFloat {
        faceY * 0.78
    }

    var body: some View {
        ZStack {
            if !monochrome {
                Ellipse()
                    .fill(Color.black.opacity(activePalette.isFlat ? 0.18 : (inDarkness ? 0.55 : 0.36)))
                    .frame(width: size * 0.78, height: size * 0.14)
                    .offset(y: size * 0.44)
                    .blur(radius: size * 0.04)
            }

            ZStack {
                if let assetName = skin.assetName, CustomSkinAsset.hasArtwork(named: assetName), !monochrome {
                    Image(assetName)
                        .resizable()
                        .scaledToFit()
                        .opacity(inDarkness ? 0.32 : 1.0)
                } else if monochrome {
                    bodyShape
                        .fill(Color.primary.opacity(0.24))
                        .overlay(
                            bodyShape
                                .stroke(
                                    Color.primary,
                                    style: skin == .customSlot
                                        ? StrokeStyle(lineWidth: strokeWidth, dash: [max(3, size * 0.05), max(2, size * 0.035)])
                                        : StrokeStyle(lineWidth: strokeWidth)
                                )
                        )
                } else if activePalette.isFlat {
                    // Pure flat solid color with zero gradient fade or rim glow (matches Sleep Focus screenshot)
                    bodyShape
                        .fill(activePalette.fill)
                } else {
                    bodyShape
                        .fill(
                            RadialGradient(
                                colors: inDarkness
                                    ? [Color(hex: 0x263142), Color(hex: 0x161D2B), Color(hex: 0x0D1119)]
                                    : [activePalette.highlight, activePalette.fill, activePalette.shadow],
                                center: UnitPoint(x: 0.42, y: 0.28),
                                startRadius: size * 0.05,
                                endRadius: size * 0.78
                            )
                        )
                        .overlay(
                            bodyShape
                                .stroke(
                                    inDarkness
                                        ? Color(hex: 0x9AD2FF).opacity(0.32)
                                        : (skin == .customSlot
                                            ? Color.white.opacity(0.42)
                                            : (activePalette.rimColor ?? Color.clear)),
                                    style: skin == .customSlot
                                        ? StrokeStyle(lineWidth: max(1.6, size * 0.02), dash: [max(4, size * 0.06), max(3, size * 0.04)])
                                        : StrokeStyle(lineWidth: max(1.2, size * 0.015))
                                )
                        )
                }

                faceLayer
                    .clipShape(bodyShape)
            }
            .frame(width: size, height: size * 0.96)
            .shadow(
                color: (monochrome || activePalette.isFlat)
                    ? .clear
                    : (inDarkness ? Color(hex: 0x3ABCF6).opacity(0.16) : Color.black.opacity(0.32)),
                radius: size * 0.05,
                y: size * 0.03
            )
            .rotationEffect(.degrees(isSleeping ? -5 : headTiltDegrees))
        }
        .frame(width: size * 1.12, height: size * 1.04)
    }

    private var faceLayer: some View {
        let eyeShiftX = faceX + eyeExtraX
        let eyeShiftY = faceY + eyeExtraY

        return ZStack {
            // Left eye (slightly lower and smaller)
            eyeView(isRight: false)
                .offset(x: -size * 0.095 + eyeShiftX, y: -size * 0.055 + eyeShiftY)

            // Right eye (distinctly higher and slightly larger)
            eyeView(isRight: true)
                .offset(x: size * 0.165 + eyeShiftX, y: -size * 0.125 + eyeShiftY)

            // Flat matte cyan teardrop (#37BEF6) overlapping the bottom-left edge of the LEFT eye
            if showTear && !isSleeping && !monochrome {
                let tearScale: CGFloat = mood == .sad ? 1.14 : 1.0
                TeardropShape()
                    .fill(activePalette.tearColor)
                    .frame(width: size * 0.078 * tearScale, height: size * 0.112 * tearScale)
                    .offset(x: -size * 0.140 + eyeShiftX, y: size * 0.028 + eyeShiftY)
            }

            mouthView
                .offset(x: size * 0.088 + mouthX, y: size * 0.205 + mouthY)
        }
        .frame(width: size, height: size * 0.96)
    }

    @ViewBuilder
    private func eyeView(isRight: Bool) -> some View {
        let eyeW = isRight ? size * 0.166 : size * 0.155
        let eyeH = isRight ? size * 0.178 : size * 0.162

        if isSleeping || mood == .sleepy {
            ArcShape(startAngle: .degrees(18), endAngle: .degrees(162))
                .stroke(inkColor, style: StrokeStyle(lineWidth: max(2.8, size * 0.044), lineCap: .round))
                .frame(width: eyeW * 0.95, height: eyeH * 0.58)
                .offset(y: -eyeH * 0.06)
        } else if isBlinking {
            Capsule()
                .fill(inkColor)
                .frame(width: eyeW * 0.96, height: max(2.4, size * 0.032))
                .offset(y: eyeH * 0.05)
        } else if mood == .happy {
            ArcShape(startAngle: .degrees(200), endAngle: .degrees(340))
                .stroke(inkColor, style: StrokeStyle(lineWidth: max(2.8, size * 0.046), lineCap: .round))
                .frame(width: eyeW * 0.95, height: eyeH * 0.62)
                .offset(y: eyeH * 0.10)
        } else if mood == .hungry {
            ZStack {
                OrganicEyeShape(isRight: isRight)
                    .fill(inkColor)
                    .frame(width: eyeW * 1.08, height: eyeH * 1.12)
                if !monochrome {
                    Circle()
                        .fill(Color.white.opacity(0.92))
                        .frame(width: eyeW * 0.28, height: eyeW * 0.28)
                        .offset(x: -eyeW * 0.16, y: -eyeH * 0.18)
                    Circle()
                        .fill(Color.white.opacity(0.65))
                        .frame(width: eyeW * 0.13, height: eyeW * 0.13)
                        .offset(x: eyeW * 0.16, y: eyeH * 0.18)
                }
            }
        } else if mood == .yawning {
            OrganicEyeShape(isRight: isRight)
                .fill(inkColor)
                .frame(width: eyeW * 0.94, height: eyeH * 0.56)
                .offset(y: eyeH * 0.05)
        } else if mood == .focused {
            OrganicEyeShape(isRight: isRight)
                .fill(inkColor)
                .frame(width: eyeW * 0.96, height: eyeH * 0.72)
                .offset(y: eyeH * 0.04)
        } else if mood == .sad {
            OrganicEyeShape(isRight: isRight)
                .fill(inkColor)
                .frame(width: eyeW, height: eyeH * 0.84)
                .rotationEffect(.degrees(isRight ? 14 : -14))
                .offset(y: eyeH * 0.06)
        } else {
            let scale: CGFloat = mood == .surprised ? 0.88 : 1.0
            OrganicEyeShape(isRight: isRight)
                .fill(inkColor)
                .frame(width: eyeW * scale, height: eyeH * scale)
                .shadow(color: inDarkness && !monochrome ? Color(hex: 0x9AD2FF).opacity(0.65) : .clear, radius: size * 0.06)
        }
    }

    @ViewBuilder
    private var mouthView: some View {
        if isSleeping || mood == .sleepy {
            Capsule()
                .fill(inkColor)
                .frame(width: size * 0.10, height: max(2.5, size * 0.03))
        } else if mood == .happy {
            ArcShape(startAngle: .degrees(18), endAngle: .degrees(162))
                .stroke(inkColor, style: StrokeStyle(lineWidth: max(3.0, size * 0.048), lineCap: .round))
                .frame(width: size * 0.24, height: size * 0.12)
        } else if mood == .hungry {
            ArcShape(startAngle: .degrees(200), endAngle: .degrees(340))
                .stroke(inkColor, style: StrokeStyle(lineWidth: max(2.6, size * 0.040), lineCap: .round))
                .frame(width: size * 0.20, height: size * 0.11)
                .offset(y: size * 0.03)
        } else if mood == .yawning {
            Ellipse()
                .fill(inkColor)
                .frame(width: size * 0.19, height: size * 0.25)
                .offset(y: size * 0.02)
        } else if mood == .sad {
            ArcShape(startAngle: .degrees(202), endAngle: .degrees(338))
                .stroke(inkColor, style: StrokeStyle(lineWidth: max(2.8, size * 0.044), lineCap: .round))
                .frame(width: size * 0.24, height: size * 0.13)
                .offset(y: size * 0.04)
        } else if mood == .focused {
            Capsule()
                .fill(inkColor)
                .frame(width: size * 0.14, height: max(2.6, size * 0.036))
                .rotationEffect(.degrees(-8))
        } else if mood == .nom || mood == .surprised {
            Ellipse()
                .fill(inkColor)
                .frame(width: size * 0.14, height: size * 0.13)
        } else {
            OrganicMouthShape()
                .fill(inkColor)
                .frame(width: size * 0.35, height: size * 0.27)
        }
    }
}

private struct ArcShape: Shape {
    let startAngle: Angle
    let endAngle: Angle

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addArc(
            center: CGPoint(x: rect.midX, y: rect.midY),
            radius: rect.width / 2,
            startAngle: startAngle,
            endAngle: endAngle,
            clockwise: false
        )
        return path
    }
}

// MARK: - Feed Fish Icon

private struct FishBodyShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var p = Path()
        p.move(to: CGPoint(x: w * 0.94, y: h * 0.52))
        p.addCurve(
            to: CGPoint(x: w * 0.28, y: h * 0.52),
            control1: CGPoint(x: w * 0.82, y: h * 0.18),
            control2: CGPoint(x: w * 0.42, y: h * 0.16)
        )
        p.addCurve(
            to: CGPoint(x: w * 0.94, y: h * 0.52),
            control1: CGPoint(x: w * 0.42, y: h * 0.86),
            control2: CGPoint(x: w * 0.82, y: h * 0.84)
        )
        p.closeSubpath()
        return p
    }
}

private struct FishTailShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var p = Path()
        p.move(to: CGPoint(x: w * 0.34, y: h * 0.52))
        p.addQuadCurve(to: CGPoint(x: w * 0.08, y: h * 0.24), control: CGPoint(x: w * 0.18, y: h * 0.26))
        p.addQuadCurve(to: CGPoint(x: w * 0.16, y: h * 0.52), control: CGPoint(x: w * 0.13, y: h * 0.42))
        p.addQuadCurve(to: CGPoint(x: w * 0.08, y: h * 0.80), control: CGPoint(x: w * 0.13, y: h * 0.62))
        p.addQuadCurve(to: CGPoint(x: w * 0.34, y: h * 0.52), control: CGPoint(x: w * 0.18, y: h * 0.78))
        p.closeSubpath()
        return p
    }
}

struct FeedFishIconView: View {
    var size: CGFloat = 22

    var body: some View {
        ZStack {
            // Dorsal fin
            Ellipse()
                .fill(Color(hex: 0xF472B6))
                .frame(width: size * 0.30, height: size * 0.20)
                .rotationEffect(.degrees(-18))
                .offset(x: size * 0.04, y: -size * 0.24)
            // Tail fin
            FishTailShape()
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0xF9A8D4), Color(hex: 0xEC4899)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            // Fish body
            FishBodyShape()
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0x67E8F9), Color(hex: 0x0EA5E9), Color(hex: 0x0284C7)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            // Belly sheen
            Capsule()
                .fill(Color.white.opacity(0.36))
                .frame(width: size * 0.34, height: size * 0.10)
                .offset(x: size * 0.08, y: size * 0.12)
            // Eye with glint
            ZStack {
                Circle()
                    .fill(Color(hex: 0x0F172A))
                    .frame(width: max(2.2, size * 0.12), height: max(2.2, size * 0.12))
                Circle()
                    .fill(Color.white)
                    .frame(width: max(0.9, size * 0.045), height: max(0.9, size * 0.045))
                    .offset(x: -size * 0.02, y: -size * 0.02)
            }
            .offset(x: size * 0.24, y: -size * 0.03)
        }
        .frame(width: size, height: size)
        .shadow(color: Color.black.opacity(0.32), radius: max(1.5, size * 0.08), y: max(1, size * 0.04))
    }
}

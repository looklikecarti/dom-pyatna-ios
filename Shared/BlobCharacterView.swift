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

/// Classic pointed-top teardrop hanging beneath the left eye.
private struct TeardropShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.48, y: h * 0.02))
        path.addCurve(
            to: CGPoint(x: w * 0.96, y: h * 0.64),
            control1: CGPoint(x: w * 0.64, y: h * 0.26),
            control2: CGPoint(x: w * 0.96, y: h * 0.46)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.50, y: h * 0.98),
            control1: CGPoint(x: w * 0.96, y: h * 0.84),
            control2: CGPoint(x: w * 0.75, y: h * 0.98)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.04, y: h * 0.64),
            control1: CGPoint(x: w * 0.24, y: h * 0.98),
            control2: CGPoint(x: w * 0.04, y: h * 0.84)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.48, y: h * 0.02),
            control1: CGPoint(x: w * 0.04, y: h * 0.46),
            control2: CGPoint(x: w * 0.32, y: h * 0.26)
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

struct BlobCharacterView: View {
    let palette: BlobPalette
    let mood: PetMood
    let gazeOffset: CGSize
    var headTiltDegrees: Double = 0
    var isSleeping: Bool = false
    var showTear: Bool = true
    var size: CGFloat = 118
    var monochrome: Bool = false

    private var strokeWidth: CGFloat {
        max(1.8, size * 0.032)
    }

    private var inkColor: Color {
        monochrome ? Color.primary : palette.outline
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
                    .fill(Color.black.opacity(0.36))
                    .frame(width: size * 0.78, height: size * 0.14)
                    .offset(y: size * 0.44)
                    .blur(radius: size * 0.04)
            }

            ZStack {
                if monochrome {
                    BlobShape()
                        .fill(Color.primary.opacity(0.24))
                        .overlay(
                            BlobShape()
                                .stroke(Color.primary, lineWidth: strokeWidth)
                        )
                } else {
                    BlobShape()
                        .fill(
                            RadialGradient(
                                colors: [palette.highlight, palette.fill, palette.shadow],
                                center: UnitPoint(x: 0.42, y: 0.28),
                                startRadius: size * 0.05,
                                endRadius: size * 0.78
                            )
                        )
                }

                faceLayer
                    .clipShape(BlobShape())
            }
            .frame(width: size, height: size * 0.96)
            .shadow(
                color: monochrome ? .clear : Color.black.opacity(0.32),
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

            // Cyan teardrop hanging from the bottom-left edge of the LEFT eye
            if showTear && !isSleeping && !monochrome {
                TeardropShape()
                    .fill(palette.tearColor)
                    .frame(width: size * 0.068, height: size * 0.100)
                    .overlay(
                        Ellipse()
                            .fill(Color.white.opacity(0.28))
                            .frame(width: size * 0.016, height: size * 0.028)
                            .offset(x: -size * 0.010, y: size * 0.008)
                    )
                    .rotationEffect(.degrees(4))
                    .offset(x: -size * 0.132 + eyeShiftX, y: size * 0.038 + eyeShiftY)
            }

            if mood == .happy && !isSleeping && !monochrome {
                Ellipse()
                    .fill(Color(hex: 0xF472B6).opacity(0.36))
                    .frame(width: size * 0.12, height: size * 0.06)
                    .offset(x: -size * 0.19 + faceX, y: size * 0.06 + faceY)
                Ellipse()
                    .fill(Color(hex: 0xF472B6).opacity(0.36))
                    .frame(width: size * 0.12, height: size * 0.06)
                    .offset(x: size * 0.25 + faceX, y: -size * 0.01 + faceY)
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
        } else if mood == .happy {
            ArcShape(startAngle: .degrees(200), endAngle: .degrees(340))
                .stroke(inkColor, style: StrokeStyle(lineWidth: max(2.8, size * 0.046), lineCap: .round))
                .frame(width: eyeW * 0.95, height: eyeH * 0.62)
                .offset(y: eyeH * 0.10)
        } else {
            let scale: CGFloat = mood == .surprised ? 0.88 : 1.0
            OrganicEyeShape(isRight: isRight)
                .fill(inkColor)
                .frame(width: eyeW * scale, height: eyeH * scale)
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

/// Crisp pixel-art corner prop drawn natively with SwiftUI rectangles.
struct PixelItemView: View {
    let item: CornerItem
    var size: CGFloat = 22

    private var grid: [[Int]] {
        switch item {
        case .boot:
            // Iconic orange pixel L-shaped boot matching the Home Screen reference
            return [
                [0, 0, 0, 2, 1],
                [0, 0, 0, 1, 1],
                [0, 0, 0, 1, 1],
                [2, 1, 1, 1, 1],
                [1, 1, 1, 1, 1]
            ]
        case .fish:
            return [
                [0, 0, 1, 1, 0],
                [2, 0, 1, 3, 1],
                [2, 1, 1, 1, 1],
                [2, 0, 1, 1, 0],
                [0, 0, 0, 0, 0]
            ]
        case .heart:
            return [
                [0, 1, 0, 1, 0],
                [1, 2, 1, 1, 1],
                [1, 1, 1, 1, 1],
                [0, 1, 1, 1, 0],
                [0, 0, 1, 0, 0]
            ]
        case .star:
            return [
                [0, 0, 1, 0, 0],
                [0, 1, 2, 1, 0],
                [1, 1, 1, 1, 1],
                [0, 1, 1, 1, 0],
                [1, 0, 0, 0, 1]
            ]
        case .coffee:
            return [
                [0, 2, 0, 2, 0],
                [1, 1, 1, 1, 0],
                [1, 1, 1, 1, 1],
                [1, 1, 1, 1, 0],
                [0, 1, 1, 0, 0]
            ]
        }
    }

    private func color(for value: Int) -> Color {
        switch (item, value) {
        case (.boot, 1): return Color(hex: 0xE67E22)
        case (.boot, 2): return Color(hex: 0xF5B041)
        case (.fish, 1): return Color(hex: 0x22D3EE)
        case (.fish, 2): return Color(hex: 0xF472B6)
        case (.fish, 3): return Color(hex: 0x0F172A)
        case (.heart, 1): return Color(hex: 0xFB7185)
        case (.heart, 2): return Color(hex: 0xFFE4E6)
        case (.star, 1): return Color(hex: 0xFBBF24)
        case (.star, 2): return Color(hex: 0xFEF3C7)
        case (.coffee, 1): return Color(hex: 0xC28B60)
        case (.coffee, 2): return Color(hex: 0xE5E7EB).opacity(0.8)
        default: return .clear
        }
    }

    var body: some View {
        let rows = grid.count
        let cols = grid[0].count
        let cell = size / CGFloat(max(rows, cols))

        VStack(spacing: 0) {
            ForEach(0..<rows, id: \.self) { r in
                HStack(spacing: 0) {
                    ForEach(0..<cols, id: \.self) { c in
                        let v = grid[r][c]
                        Rectangle()
                            .fill(color(for: v))
                            .frame(width: cell, height: cell)
                    }
                }
            }
        }
        .frame(width: size, height: size)
        .shadow(color: Color.black.opacity(0.35), radius: 2, y: 1)
    }
}

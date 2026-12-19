import SwiftUI

/// Organic pear-shaped blob silhouette inspired by the minimalist gray Home Screen buddy.
struct BlobShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.50, y: h * 0.05))
        path.addCurve(
            to: CGPoint(x: w * 0.88, y: h * 0.44),
            control1: CGPoint(x: w * 0.72, y: h * 0.04),
            control2: CGPoint(x: w * 0.85, y: h * 0.21)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.90, y: h * 0.78),
            control1: CGPoint(x: w * 0.94, y: h * 0.58),
            control2: CGPoint(x: w * 0.96, y: h * 0.70)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.50, y: h * 0.96),
            control1: CGPoint(x: w * 0.82, y: h * 0.91),
            control2: CGPoint(x: w * 0.68, y: h * 0.97)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.10, y: h * 0.78),
            control1: CGPoint(x: w * 0.30, y: h * 0.96),
            control2: CGPoint(x: w * 0.14, y: h * 0.90)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.16, y: h * 0.40),
            control1: CGPoint(x: w * 0.05, y: h * 0.64),
            control2: CGPoint(x: w * 0.08, y: h * 0.50)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.50, y: h * 0.05),
            control1: CGPoint(x: w * 0.23, y: h * 0.20),
            control2: CGPoint(x: w * 0.31, y: h * 0.06)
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
    var showRedDrop: Bool = true
    var size: CGFloat = 110
    var monochrome: Bool = false

    private var strokeWidth: CGFloat {
        max(1.8, size * 0.032)
    }

    private var faceShiftX: CGFloat {
        gazeOffset.width * size * 0.075
    }

    private var faceShiftY: CGFloat {
        gazeOffset.height * size * 0.05
    }

    var body: some View {
        ZStack {
            if !monochrome {
                Ellipse()
                    .fill(Color.black.opacity(0.32))
                    .frame(width: size * 0.76, height: size * 0.14)
                    .offset(y: size * 0.44)
                    .blur(radius: size * 0.04)
            }

            ZStack {
                if monochrome {
                    BlobShape()
                        .fill(Color.primary.opacity(0.28))
                        .overlay(
                            BlobShape()
                                .stroke(Color.primary, lineWidth: strokeWidth)
                        )
                } else {
                    BlobShape()
                        .fill(
                            RadialGradient(
                                colors: [palette.highlight, palette.fill, palette.shadow],
                                center: UnitPoint(x: 0.36, y: 0.26),
                                startRadius: size * 0.04,
                                endRadius: size * 0.65
                            )
                        )
                        .overlay(
                            // Soft top-left glass specular highlight clipped inside silhouette
                            Ellipse()
                                .fill(Color.white.opacity(0.18))
                                .frame(width: size * 0.24, height: size * 0.11)
                                .rotationEffect(.degrees(-22))
                                .offset(x: -size * 0.12, y: -size * 0.25)
                        )
                        .clipShape(BlobShape())
                        .overlay(
                            BlobShape()
                                .stroke(palette.outline, lineWidth: strokeWidth)
                        )
                }

                faceLayer
                    .offset(x: faceShiftX, y: faceShiftY)
            }
            .frame(width: size, height: size * 0.96)
            .rotationEffect(.degrees(isSleeping ? -5 : headTiltDegrees))
        }
        .frame(width: size * 1.12, height: size * 1.04)
    }

    private var faceLayer: some View {
        VStack(spacing: size * 0.06) {
            ZStack(alignment: .bottomTrailing) {
                HStack(spacing: size * 0.055) {
                    eyeView(isRight: false)
                    eyeView(isRight: true)
                }

                if showRedDrop && !monochrome && !isSleeping {
                    // Iconic tiny crimson drop beneath the right eye
                    Circle()
                        .fill(Color(hex: 0xE53935))
                        .frame(width: size * 0.068, height: size * 0.068)
                        .overlay(
                            Circle()
                                .fill(Color.white.opacity(0.45))
                                .frame(width: size * 0.022, height: size * 0.022)
                                .offset(x: -size * 0.012, y: -size * 0.012)
                        )
                        .offset(x: -size * 0.045, y: size * 0.055)
                }
            }
            .overlay(alignment: .bottom) {
                if mood == .happy && !isSleeping && !monochrome {
                    HStack(spacing: size * 0.34) {
                        Ellipse()
                            .fill(Color(hex: 0xF472B6).opacity(0.42))
                            .frame(width: size * 0.13, height: size * 0.065)
                        Ellipse()
                            .fill(Color(hex: 0xF472B6).opacity(0.42))
                            .frame(width: size * 0.13, height: size * 0.065)
                    }
                    .offset(y: size * 0.06)
                }
            }

            mouthView
        }
        .offset(y: -size * 0.02)
    }

    @ViewBuilder
    private func eyeView(isRight: Bool) -> some View {
        let eyeW = size * 0.175
        let eyeH = size * 0.225
        let lineCol = monochrome ? Color.primary : palette.outline

        if isSleeping || mood == .sleepy {
            ArcShape(startAngle: .degrees(18), endAngle: .degrees(162))
                .stroke(lineCol, style: StrokeStyle(lineWidth: strokeWidth * 0.95, lineCap: .round))
                .frame(width: eyeW * 0.9, height: eyeH * 0.45)
                .offset(y: -eyeH * 0.1)
        } else if mood == .happy {
            ArcShape(startAngle: .degrees(200), endAngle: .degrees(340))
                .stroke(lineCol, style: StrokeStyle(lineWidth: strokeWidth * 1.0, lineCap: .round))
                .frame(width: eyeW * 0.92, height: eyeH * 0.5)
                .offset(y: eyeH * 0.12)
        } else {
            let pupilSize = mood == .surprised ? eyeW * 0.42 : eyeW * 0.50
            let maxX = (eyeW - pupilSize) * 0.32
            let maxY = (eyeH - pupilSize) * 0.28
            let pupilOffsetX = gazeOffset.width * maxX
            let pupilOffsetY = gazeOffset.height * maxY

            ZStack {
                Ellipse()
                    .fill(monochrome ? Color.white : palette.eyeWhite)
                    .frame(width: eyeW, height: eyeH)
                    .overlay(
                        Ellipse()
                            .stroke(lineCol, lineWidth: strokeWidth * 0.78)
                    )

                Circle()
                    .fill(lineCol)
                    .frame(width: pupilSize, height: pupilSize)
                    .offset(x: pupilOffsetX, y: pupilOffsetY)

                if !monochrome {
                    Circle()
                        .fill(Color.white.opacity(0.9))
                        .frame(width: pupilSize * 0.28, height: pupilSize * 0.28)
                        .offset(
                            x: pupilOffsetX - pupilSize * 0.17,
                            y: pupilOffsetY - pupilSize * 0.17
                        )
                }
            }
            .frame(width: eyeW, height: eyeH)
            .offset(y: isRight ? 0 : size * 0.008)
        }
    }

    @ViewBuilder
    private var mouthView: some View {
        let lineCol = monochrome ? Color.primary : palette.outline

        if isSleeping || mood == .sleepy {
            Capsule()
                .fill(lineCol)
                .frame(width: size * 0.09, height: max(2, size * 0.028))
        } else if mood == .happy {
            ArcShape(startAngle: .degrees(18), endAngle: .degrees(162))
                .stroke(lineCol, style: StrokeStyle(lineWidth: strokeWidth * 0.95, lineCap: .round))
                .frame(width: size * 0.22, height: size * 0.11)
        } else if mood == .nom || mood == .surprised {
            Ellipse()
                .fill(monochrome ? lineCol : Color(hex: 0x1D1E26))
                .frame(width: size * 0.11, height: size * 0.11)
                .overlay(
                    Ellipse()
                        .stroke(lineCol, lineWidth: strokeWidth * 0.65)
                )
        } else {
            // Iconic calm deadpan tilted mouth
            Capsule()
                .fill(lineCol)
                .frame(width: size * 0.30, height: max(2.4, strokeWidth * 0.95))
                .rotationEffect(.degrees(mood == .curious ? -10 : -7))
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

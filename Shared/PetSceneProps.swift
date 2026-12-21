import SwiftUI

// MARK: - Hand-drawn Lightbulb (matching user's sketch)

private struct HandDrawnBulbGlassShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var p = Path()
        // Slightly asymmetric hand-drawn pear dome matching reference sketch (upright orientation)
        p.move(to: CGPoint(x: w * 0.37, y: h * 0.65))
        p.addCurve(
            to: CGPoint(x: w * 0.21, y: h * 0.38),
            control1: CGPoint(x: w * 0.33, y: h * 0.56),
            control2: CGPoint(x: w * 0.20, y: h * 0.48)
        )
        p.addCurve(
            to: CGPoint(x: w * 0.49, y: h * 0.14),
            control1: CGPoint(x: w * 0.22, y: h * 0.23),
            control2: CGPoint(x: w * 0.36, y: h * 0.14)
        )
        p.addCurve(
            to: CGPoint(x: w * 0.78, y: h * 0.38),
            control1: CGPoint(x: w * 0.64, y: h * 0.14),
            control2: CGPoint(x: w * 0.77, y: h * 0.25)
        )
        p.addCurve(
            to: CGPoint(x: w * 0.63, y: h * 0.65),
            control1: CGPoint(x: w * 0.79, y: h * 0.48),
            control2: CGPoint(x: w * 0.66, y: h * 0.55)
        )
        p.closeSubpath()
        return p
    }
}

private struct HandDrawnBulbFilamentShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var p = Path()
        // Left lead up into 3 hand-drawn vertical coil loops, then right lead back down
        p.move(to: CGPoint(x: w * 0.42, y: h * 0.65))
        p.addLine(to: CGPoint(x: w * 0.38, y: h * 0.36))
        p.addCurve(to: CGPoint(x: w * 0.45, y: h * 0.36), control1: CGPoint(x: w * 0.39, y: h * 0.32), control2: CGPoint(x: w * 0.44, y: h * 0.32))
        p.addCurve(to: CGPoint(x: w * 0.43, y: h * 0.44), control1: CGPoint(x: w * 0.46, y: h * 0.40), control2: CGPoint(x: w * 0.46, y: h * 0.44))
        p.addCurve(to: CGPoint(x: w * 0.42, y: h * 0.36), control1: CGPoint(x: w * 0.40, y: h * 0.44), control2: CGPoint(x: w * 0.40, y: h * 0.40))
        p.addCurve(to: CGPoint(x: w * 0.50, y: h * 0.36), control1: CGPoint(x: w * 0.44, y: h * 0.32), control2: CGPoint(x: w * 0.49, y: h * 0.32))
        p.addCurve(to: CGPoint(x: w * 0.48, y: h * 0.44), control1: CGPoint(x: w * 0.51, y: h * 0.40), control2: CGPoint(x: w * 0.51, y: h * 0.44))
        p.addCurve(to: CGPoint(x: w * 0.48, y: h * 0.36), control1: CGPoint(x: w * 0.46, y: h * 0.44), control2: CGPoint(x: w * 0.46, y: h * 0.40))
        p.addCurve(to: CGPoint(x: w * 0.56, y: h * 0.36), control1: CGPoint(x: w * 0.50, y: h * 0.32), control2: CGPoint(x: w * 0.55, y: h * 0.32))
        p.addCurve(to: CGPoint(x: w * 0.54, y: h * 0.44), control1: CGPoint(x: w * 0.57, y: h * 0.40), control2: CGPoint(x: w * 0.57, y: h * 0.44))
        p.addCurve(to: CGPoint(x: w * 0.59, y: h * 0.36), control1: CGPoint(x: w * 0.53, y: h * 0.44), control2: CGPoint(x: w * 0.58, y: h * 0.40))
        p.addLine(to: CGPoint(x: w * 0.55, y: h * 0.65))
        return p
    }
}

private struct HandDrawnBulbBaseShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var p = Path()
        // Wavy bumpy gray screw base + contact tip (upright orientation)
        p.move(to: CGPoint(x: w * 0.35, y: h * 0.65))
        p.addLine(to: CGPoint(x: w * 0.65, y: h * 0.65))
        p.addQuadCurve(to: CGPoint(x: w * 0.66, y: h * 0.72), control: CGPoint(x: w * 0.68, y: h * 0.68))
        p.addQuadCurve(to: CGPoint(x: w * 0.65, y: h * 0.79), control: CGPoint(x: w * 0.63, y: h * 0.75))
        p.addQuadCurve(to: CGPoint(x: w * 0.66, y: h * 0.86), control: CGPoint(x: w * 0.68, y: h * 0.82))
        p.addQuadCurve(to: CGPoint(x: w * 0.64, y: h * 0.90), control: CGPoint(x: w * 0.67, y: h * 0.89))
        p.addLine(to: CGPoint(x: w * 0.56, y: h * 0.96))
        p.addLine(to: CGPoint(x: w * 0.44, y: h * 0.96))
        p.addLine(to: CGPoint(x: w * 0.36, y: h * 0.90))
        p.addQuadCurve(to: CGPoint(x: w * 0.34, y: h * 0.84), control: CGPoint(x: w * 0.33, y: h * 0.88))
        p.addQuadCurve(to: CGPoint(x: w * 0.35, y: h * 0.77), control: CGPoint(x: w * 0.37, y: h * 0.80))
        p.addQuadCurve(to: CGPoint(x: w * 0.34, y: h * 0.70), control: CGPoint(x: w * 0.32, y: h * 0.73))
        p.addQuadCurve(to: CGPoint(x: w * 0.35, y: h * 0.65), control: CGPoint(x: w * 0.34, y: h * 0.67))
        p.closeSubpath()
        return p
    }
}

private struct HandDrawnBulbThreadsShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var p = Path()
        p.move(to: CGPoint(x: w * 0.36, y: h * 0.70))
        p.addLine(to: CGPoint(x: w * 0.64, y: h * 0.73))
        p.move(to: CGPoint(x: w * 0.35, y: h * 0.77))
        p.addLine(to: CGPoint(x: w * 0.65, y: h * 0.80))
        p.move(to: CGPoint(x: w * 0.36, y: h * 0.84))
        p.addLine(to: CGPoint(x: w * 0.64, y: h * 0.87))
        p.move(to: CGPoint(x: w * 0.37, y: h * 0.90))
        p.addLine(to: CGPoint(x: w * 0.63, y: h * 0.90))
        return p
    }
}

private struct HandDrawnBulbRaysView: View {
    let size: CGFloat
    let compact: Bool

    var body: some View {
        // 12 hand-drawn yellow dashes matching reference sketch (#FFFE54)
        let specs: [(Double, CGFloat, CGFloat)] = [
            (-90, 0.36, 0.14), (-64, 0.34, 0.11), (-42, 0.35, 0.15),
            (-18, 0.34, 0.11), (4, 0.35, 0.15), (26, 0.34, 0.11),
            (46, 0.35, 0.14), (134, 0.35, 0.14), (154, 0.34, 0.11),
            (176, 0.35, 0.15), (198, 0.34, 0.11), (222, 0.35, 0.15)
        ]
        Canvas { ctx, canvasSize in
            let center = CGPoint(x: canvasSize.width * 0.50, y: canvasSize.height * 0.38)
            for (deg, startFrac, lenFrac) in specs {
                let rad = deg * .pi / 180.0
                let r1 = size * startFrac
                let r2 = size * (startFrac + lenFrac)
                var ray = Path()
                ray.move(to: CGPoint(x: center.x + CGFloat(cos(rad)) * r1, y: center.y + CGFloat(sin(rad)) * r1))
                ray.addLine(to: CGPoint(x: center.x + CGFloat(cos(rad)) * r2, y: center.y + CGFloat(sin(rad)) * r2))
                ctx.stroke(
                    ray,
                    with: .color(Color(hex: 0xFFFE54)),
                    style: StrokeStyle(lineWidth: compact ? 1.8 : 2.9, lineCap: .round)
                )
            }
        }
        .frame(width: size, height: size)
    }
}

/// Hanging ceiling bulb recreated from the user's hand-drawn yellow/gray sketch.
struct LightbulbPropView: View {
    let isOn: Bool
    var pullProgress: CGFloat = 1.0 // 0 = retracted, 1 = lowered
    var swayDegrees: Double = 0
    var compact: Bool = false

    var body: some View {
        let cordLen: CGFloat = (compact ? 22 : 48) * max(0.05, pullProgress)
        let bulbBox: CGFloat = compact ? 52 : 84
        let outlineW: CGFloat = compact ? 2.0 : 3.2
        let filamentW: CGFloat = compact ? 1.1 : 1.7
        let haloSize: CGFloat = compact ? 104 : 196
        let ink = Color(hex: 0x060608)

        ZStack(alignment: .top) {
            if isOn {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color(hex: 0xFFFF55).opacity(compact ? 0.30 : 0.36),
                                Color(hex: 0xFFFE54).opacity(0.08),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 4,
                            endRadius: haloSize * 0.5
                        )
                    )
                    .frame(width: haloSize, height: haloSize)
                    .offset(y: cordLen + bulbBox * 0.56 - haloSize * 0.5)
            }

            VStack(spacing: 0) {
                Rectangle()
                    .fill(Color.white.opacity(isOn ? 0.52 : 0.24))
                    .frame(width: compact ? 1.6 : 2.2, height: cordLen)

                // Upright hand-drawn bulb flipped vertically so gray screw base meets the ceiling cord
                ZStack {
                    if isOn {
                        HandDrawnBulbRaysView(size: bulbBox, compact: compact)
                    }

                    HandDrawnBulbGlassShape()
                        .fill(isOn ? Color(hex: 0xFFFF55) : Color(hex: 0x3B4252).opacity(0.55))
                        .overlay(
                            HandDrawnBulbGlassShape()
                                .stroke(ink, style: StrokeStyle(lineWidth: outlineW, lineCap: .round, lineJoin: .round))
                        )

                    HandDrawnBulbFilamentShape()
                        .stroke(
                            isOn ? ink : ink.opacity(0.55),
                            style: StrokeStyle(lineWidth: filamentW, lineCap: .round, lineJoin: .round)
                        )

                    HandDrawnBulbBaseShape()
                        .fill(Color(hex: 0xB6B6B6))
                        .overlay(
                            HandDrawnBulbBaseShape()
                                .stroke(ink, style: StrokeStyle(lineWidth: outlineW, lineCap: .round, lineJoin: .round))
                        )

                    HandDrawnBulbThreadsShape()
                        .stroke(ink, style: StrokeStyle(lineWidth: compact ? 1.5 : 2.4, lineCap: .round))
                }
                .frame(width: bulbBox, height: bulbBox)
                .scaleEffect(y: -1)
                .offset(y: -bulbBox * 0.05)
            }
            .rotationEffect(.degrees(swayDegrees), anchor: .top)
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Cartoon Puddle, Rustic Twig Rod & Silver Fish (matching user's screenshots)

private struct PuddleSplatShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var p = Path()
        // Organic multi-lobed splat puddle matching reference screenshot
        p.move(to: CGPoint(x: w * 0.44, y: h * 0.24))
        // Top lobe
        p.addCurve(
            to: CGPoint(x: w * 0.72, y: h * 0.30),
            control1: CGPoint(x: w * 0.48, y: h * 0.10),
            control2: CGPoint(x: w * 0.70, y: h * 0.14)
        )
        // Upper-right notch
        p.addCurve(
            to: CGPoint(x: w * 0.80, y: h * 0.38),
            control1: CGPoint(x: w * 0.66, y: h * 0.35),
            control2: CGPoint(x: w * 0.74, y: h * 0.36)
        )
        // Wide right lobe
        p.addCurve(
            to: CGPoint(x: w * 0.96, y: h * 0.52),
            control1: CGPoint(x: w * 0.90, y: h * 0.39),
            control2: CGPoint(x: w * 0.98, y: h * 0.45)
        )
        p.addCurve(
            to: CGPoint(x: w * 0.74, y: h * 0.66),
            control1: CGPoint(x: w * 0.95, y: h * 0.62),
            control2: CGPoint(x: w * 0.82, y: h * 0.62)
        )
        // Lower-right inward curve
        p.addCurve(
            to: CGPoint(x: w * 0.76, y: h * 0.82),
            control1: CGPoint(x: w * 0.66, y: h * 0.71),
            control2: CGPoint(x: w * 0.78, y: h * 0.75)
        )
        // Bottom lobe
        p.addCurve(
            to: CGPoint(x: w * 0.36, y: h * 0.84),
            control1: CGPoint(x: w * 0.72, y: h * 0.94),
            control2: CGPoint(x: w * 0.38, y: h * 0.96)
        )
        // Lower-left notch
        p.addCurve(
            to: CGPoint(x: w * 0.28, y: h * 0.68),
            control1: CGPoint(x: w * 0.34, y: h * 0.76),
            control2: CGPoint(x: w * 0.34, y: h * 0.70)
        )
        // Long rounded left arm
        p.addCurve(
            to: CGPoint(x: w * 0.04, y: h * 0.60),
            control1: CGPoint(x: w * 0.16, y: h * 0.68),
            control2: CGPoint(x: w * 0.04, y: h * 0.66)
        )
        p.addCurve(
            to: CGPoint(x: w * 0.26, y: h * 0.48),
            control1: CGPoint(x: w * 0.04, y: h * 0.51),
            control2: CGPoint(x: w * 0.16, y: h * 0.49)
        )
        // Upper-left bump
        p.addCurve(
            to: CGPoint(x: w * 0.32, y: h * 0.35),
            control1: CGPoint(x: w * 0.20, y: h * 0.41),
            control2: CGPoint(x: w * 0.25, y: h * 0.35)
        )
        p.addCurve(
            to: CGPoint(x: w * 0.44, y: h * 0.24),
            control1: CGPoint(x: w * 0.40, y: h * 0.34),
            control2: CGPoint(x: w * 0.42, y: h * 0.28)
        )
        p.closeSubpath()
        return p
    }
}

private struct CartoonPuddleView: View {
    let width: CGFloat
    let height: CGFloat
    let rippleScale: CGFloat
    let hasBite: Bool

    var body: some View {
        ZStack {
            // Flat solid sky-blue puddle fill with crisp dark outline
            PuddleSplatShape()
                .fill(Color(hex: 0x38C6F4))
                .overlay(
                    PuddleSplatShape()
                        .stroke(Color(hex: 0x1A4B63), style: StrokeStyle(lineWidth: max(1.4, width * 0.022), lineJoin: .round))
                )

            // Subtle expanding ripple on line/bite
            Ellipse()
                .stroke(Color.white.opacity(hasBite ? 0.65 : 0.30), lineWidth: hasBite ? 1.5 : 0.9)
                .frame(width: width * 0.28 * rippleScale, height: height * 0.22 * rippleScale)
                .offset(x: width * 0.06, y: -height * 0.02)
        }
        .frame(width: width, height: height)
    }
}

private struct HangingSilverFishView: View {
    let size: CGFloat

    var body: some View {
        let ink = Color(hex: 0x1E293B)
        let w = size * 0.56
        let h = size

        Canvas { ctx, cSize in
            let cw = cSize.width
            let ch = cSize.height

            // Side pectoral & dorsal fins (dark slate)
            var leftFin = Path()
            leftFin.move(to: CGPoint(x: cw * 0.22, y: ch * 0.36))
            leftFin.addQuadCurve(to: CGPoint(x: cw * 0.08, y: ch * 0.44), control: CGPoint(x: cw * 0.10, y: ch * 0.36))
            leftFin.addQuadCurve(to: CGPoint(x: cw * 0.22, y: ch * 0.58), control: CGPoint(x: cw * 0.12, y: ch * 0.56))
            leftFin.closeSubpath()
            ctx.fill(leftFin, with: .color(Color(hex: 0x334155)))
            ctx.stroke(leftFin, with: .color(ink), lineWidth: max(0.8, size * 0.032))

            var rightFin = Path()
            rightFin.move(to: CGPoint(x: cw * 0.78, y: ch * 0.35))
            rightFin.addQuadCurve(to: CGPoint(x: cw * 0.92, y: ch * 0.46), control: CGPoint(x: cw * 0.92, y: ch * 0.36))
            rightFin.addQuadCurve(to: CGPoint(x: cw * 0.76, y: ch * 0.60), control: CGPoint(x: cw * 0.88, y: ch * 0.57))
            rightFin.closeSubpath()
            ctx.fill(rightFin, with: .color(Color(hex: 0x334155)))
            ctx.stroke(rightFin, with: .color(ink), lineWidth: max(0.8, size * 0.032))

            // Forked silver-gray tail fin at bottom
            var tail = Path()
            tail.move(to: CGPoint(x: cw * 0.50, y: ch * 0.76))
            tail.addQuadCurve(to: CGPoint(x: cw * 0.20, y: ch * 0.97), control: CGPoint(x: cw * 0.28, y: ch * 0.84))
            tail.addQuadCurve(to: CGPoint(x: cw * 0.50, y: ch * 0.87), control: CGPoint(x: cw * 0.36, y: ch * 0.92))
            tail.addQuadCurve(to: CGPoint(x: cw * 0.80, y: ch * 0.97), control: CGPoint(x: cw * 0.64, y: ch * 0.92))
            tail.addQuadCurve(to: CGPoint(x: cw * 0.50, y: ch * 0.76), control: CGPoint(x: cw * 0.72, y: ch * 0.84))
            tail.closeSubpath()
            ctx.fill(tail, with: .color(Color(hex: 0x94A3B8)))
            ctx.stroke(tail, with: .color(ink), lineWidth: max(0.8, size * 0.032))

            // Main vertical fish body (mouth up at top)
            var body = Path()
            body.move(to: CGPoint(x: cw * 0.50, y: ch * 0.04))
            body.addCurve(
                to: CGPoint(x: cw * 0.84, y: ch * 0.38),
                control1: CGPoint(x: cw * 0.68, y: ch * 0.06),
                control2: CGPoint(x: cw * 0.86, y: ch * 0.22)
            )
            body.addCurve(
                to: CGPoint(x: cw * 0.50, y: ch * 0.79),
                control1: CGPoint(x: cw * 0.82, y: ch * 0.58),
                control2: CGPoint(x: cw * 0.60, y: ch * 0.68)
            )
            body.addCurve(
                to: CGPoint(x: cw * 0.16, y: ch * 0.38),
                control1: CGPoint(x: cw * 0.40, y: ch * 0.68),
                control2: CGPoint(x: cw * 0.18, y: ch * 0.58)
            )
            body.addCurve(
                to: CGPoint(x: cw * 0.50, y: ch * 0.04),
                control1: CGPoint(x: cw * 0.14, y: ch * 0.22),
                control2: CGPoint(x: cw * 0.32, y: ch * 0.06)
            )
            body.closeSubpath()
            ctx.fill(
                body,
                with: .linearGradient(
                    Gradient(colors: [Color(hex: 0xD3DAE0), Color(hex: 0xA4ABB3), Color(hex: 0x6E7F91)]),
                    startPoint: CGPoint(x: cw * 0.20, y: ch * 0.40),
                    endPoint: CGPoint(x: cw * 0.86, y: ch * 0.40)
                )
            )
            ctx.stroke(body, with: .color(ink), lineWidth: max(0.9, size * 0.036))

            // Speckled dorsal markings on right back side
            for (sx, sy, sr) in [(0.68, 0.36, 0.036), (0.72, 0.44, 0.030), (0.64, 0.48, 0.028), (0.67, 0.56, 0.026)] {
                let r = cw * sr
                ctx.fill(Path(ellipseIn: CGRect(x: cw * sx - r, y: ch * sy - r, width: r * 2, height: r * 2)), with: .color(Color(hex: 0x334155).opacity(0.65)))
            }

            // Gill curve
            var gill = Path()
            gill.move(to: CGPoint(x: cw * 0.32, y: ch * 0.24))
            gill.addQuadCurve(to: CGPoint(x: cw * 0.72, y: ch * 0.24), control: CGPoint(x: cw * 0.52, y: ch * 0.32))
            ctx.stroke(gill, with: .color(ink.opacity(0.75)), lineWidth: max(0.8, size * 0.028))

            // Tiny center pectoral fin
            var midFin = Path()
            midFin.addEllipse(in: CGRect(x: cw * 0.42, y: ch * 0.38, width: cw * 0.16, height: ch * 0.20))
            ctx.fill(midFin, with: .color(Color(hex: 0x475569)))
            ctx.stroke(midFin, with: .color(ink), lineWidth: max(0.7, size * 0.024))

            // Round cartoon eye with white ring, dark pupil & glint
            let eyeR = cw * 0.115
            let eyeC = CGPoint(x: cw * 0.62, y: ch * 0.19)
            ctx.fill(Path(ellipseIn: CGRect(x: eyeC.x - eyeR, y: eyeC.y - eyeR, width: eyeR * 2, height: eyeR * 2)), with: .color(.white))
            ctx.stroke(Path(ellipseIn: CGRect(x: eyeC.x - eyeR, y: eyeC.y - eyeR, width: eyeR * 2, height: eyeR * 2)), with: .color(ink), lineWidth: max(0.7, size * 0.024))
            let pupR = eyeR * 0.56
            ctx.fill(Path(ellipseIn: CGRect(x: eyeC.x - pupR, y: eyeC.y - pupR, width: pupR * 2, height: pupR * 2)), with: .color(ink))
            let glR = eyeR * 0.24
            ctx.fill(Path(ellipseIn: CGRect(x: eyeC.x - pupR * 0.4 - glR, y: eyeC.y - pupR * 0.4 - glR, width: glR * 2, height: glR * 2)), with: .color(.white))
        }
        .frame(width: w, height: h)
    }
}

/// Continuous pose parameters driving the multi-step fishing choreography.
struct FishingScenePose: Equatable {
    var rodPickup: CGFloat = 1.0      // 0 = resting on ground, 1 = lifted & held
    var lineDrop: CGFloat = 1.0       // 0 = tucked near tip, 1 = cast into puddle
    var hasBite: Bool = false         // fish biting/dangling on line
    var reelProgress: CGFloat = 1.0   // 0 = at water surface, 1 = lifted above puddle
    var tossProgress: CGFloat = 0.0   // 0 = not tossing, 0..<1 = parabolic flight to bucket
    var fishInBucket: Bool = false    // caught fish tail poking out of bucket
    var bucketSplash: CGFloat = 0.0   // 0..<1 splash burst & bounce on landing
}

/// Flat cartoon gray bucket matching the user's uploaded drawing (with optional fish tail & landing splash).
private struct FishingBucketView: View {
    let size: CGFloat
    let hasFish: Bool
    let splash: CGFloat

    var body: some View {
        let isSplashing = splash > 0.01 && splash < 0.99
        let bounce = isSplashing ? sin(Double(splash) * .pi) : 0.0
        let sx = 1.0 + CGFloat(bounce) * 0.10
        let sy = 1.0 - CGFloat(bounce) * 0.08
        let strokeW = max(1.8, size * 0.068)
        let outline = Color(hex: 0x3C3C3C)

        ZStack {
            Canvas { ctx, cSize in
                let w = cSize.width
                let h = cSize.height
                let topY = h * 0.24
                let botY = h * 0.88
                let topRx = w * 0.42
                let topRy = h * 0.095
                let botRx = w * 0.30
                let botRy = h * 0.068
                let cx = w * 0.50

                // Outer tapered bucket body
                var bucket = Path()
                bucket.move(to: CGPoint(x: cx - topRx, y: topY))
                bucket.addLine(to: CGPoint(x: cx - botRx, y: botY))
                bucket.addQuadCurve(
                    to: CGPoint(x: cx + botRx, y: botY),
                    control: CGPoint(x: cx, y: botY + botRy * 1.45)
                )
                bucket.addLine(to: CGPoint(x: cx + topRx, y: topY))
                bucket.closeSubpath()
                ctx.fill(bucket, with: .color(Color(hex: 0xBEBEBE)))

                // Lighter upper front crescent directly under the rim/handle
                var highlight = Path()
                highlight.move(to: CGPoint(x: cx - topRx + strokeW * 0.3, y: topY + topRy * 0.15))
                highlight.addQuadCurve(
                    to: CGPoint(x: cx + topRx - strokeW * 0.3, y: topY + topRy * 0.15),
                    control: CGPoint(x: cx, y: topY + topRy * 1.85)
                )
                highlight.addQuadCurve(
                    to: CGPoint(x: cx - topRx + strokeW * 0.3, y: topY + topRy * 0.15),
                    control: CGPoint(x: cx, y: h * 0.58)
                )
                highlight.closeSubpath()
                ctx.fill(highlight, with: .color(Color(hex: 0xD6D6D6)))

                // Bucket body side & bottom outline
                ctx.stroke(
                    bucket,
                    with: .color(outline),
                    style: StrokeStyle(lineWidth: strokeW, lineCap: .round, lineJoin: .round)
                )

                // Top elliptical interior opening
                let rimRect = CGRect(x: cx - topRx, y: topY - topRy, width: topRx * 2, height: topRy * 2)
                let rimPath = Path(ellipseIn: rimRect)
                ctx.fill(rimPath, with: .color(Color(hex: 0xBDBDBD)))

                // Forked silver-gray fish tail peeking out of the bucket opening
                if hasFish {
                    var tail = Path()
                    tail.move(to: CGPoint(x: cx + w * 0.04, y: topY + topRy * 0.20))
                    tail.addQuadCurve(
                        to: CGPoint(x: cx + w * 0.14, y: topY - h * 0.22),
                        control: CGPoint(x: cx + w * 0.02, y: topY - h * 0.10)
                    )
                    tail.addQuadCurve(
                        to: CGPoint(x: cx + w * 0.22, y: topY - h * 0.10),
                        control: CGPoint(x: cx + w * 0.19, y: topY - h * 0.17)
                    )
                    tail.addQuadCurve(
                        to: CGPoint(x: cx + w * 0.34, y: topY - h * 0.17),
                        control: CGPoint(x: cx + w * 0.29, y: topY - h * 0.13)
                    )
                    tail.addQuadCurve(
                        to: CGPoint(x: cx + w * 0.17, y: topY + topRy * 0.45),
                        control: CGPoint(x: cx + w * 0.30, y: topY - h * 0.02)
                    )
                    tail.closeSubpath()
                    ctx.fill(tail, with: .color(Color(hex: 0x94A3B8)))
                    ctx.stroke(
                        tail,
                        with: .color(Color(hex: 0x1E293B)),
                        style: StrokeStyle(lineWidth: max(1.1, size * 0.036), lineJoin: .round)
                    )
                }

                // Thick top rim outline drawn over fish base so fish looks tucked inside
                ctx.stroke(rimPath, with: .color(outline), lineWidth: strokeW)

                // Wire bail handle curving downward across front of bucket
                var bail = Path()
                bail.move(to: CGPoint(x: cx - topRx + strokeW * 0.35, y: topY + h * 0.02))
                bail.addQuadCurve(
                    to: CGPoint(x: cx + topRx - strokeW * 0.35, y: topY + h * 0.02),
                    control: CGPoint(x: cx, y: h * 0.72)
                )
                ctx.stroke(
                    bail,
                    with: .color(outline),
                    style: StrokeStyle(lineWidth: max(1.4, size * 0.048), lineCap: .round)
                )

                // Thicker rounded center handle grip sleeve
                var grip = Path()
                grip.move(to: CGPoint(x: cx - w * 0.12, y: h * 0.505))
                grip.addQuadCurve(
                    to: CGPoint(x: cx + w * 0.12, y: h * 0.505),
                    control: CGPoint(x: cx, y: h * 0.545)
                )
                ctx.stroke(
                    grip,
                    with: .color(outline),
                    style: StrokeStyle(lineWidth: max(2.8, size * 0.105), lineCap: .round)
                )
            }
            .frame(width: size, height: size * 0.96)

            // Playful splash droplets bursting from the bucket rim on fish landing
            if isSplashing {
                let rise = CGFloat(sin(Double(splash) * .pi)) * size * 0.42
                let spread = splash * size * 0.38
                let alpha = Double(1.0 - splash * splash)
                let drop = max(3.0, size * 0.10)

                Circle()
                    .fill(Color(hex: 0x38C6F4).opacity(alpha))
                    .frame(width: drop, height: drop)
                    .offset(x: -spread * 0.8, y: -size * 0.24 - rise)
                Circle()
                    .fill(Color.white.opacity(alpha * 0.9))
                    .frame(width: drop * 0.82, height: drop * 0.82)
                    .offset(x: 0, y: -size * 0.30 - rise * 1.15)
                Circle()
                    .fill(Color(hex: 0x8DE1F3).opacity(alpha))
                    .frame(width: drop * 0.92, height: drop * 0.92)
                    .offset(x: spread * 0.85, y: -size * 0.22 - rise * 0.9)
            }
        }
        .scaleEffect(x: sx, y: sy, anchor: .bottom)
        .allowsHitTesting(false)
    }
}

/// Multi-lobed cartoon puddle + gray bucket + rustic wooden twig rod with knots & twine + hanging/flying silver fish.
struct FishingPropView: View {
    var bobberPhase: Double = 0
    var hasBite: Bool = false
    var pose: FishingScenePose = FishingScenePose()
    var compact: Bool = false

    var body: some View {
        let activeBite = hasBite || pose.hasBite
        let puddleW: CGFloat = compact ? 76 : 126
        let puddleH: CGFloat = compact ? 34 : 56
        let rippleScale = 0.65 + (sin(bobberPhase * 0.65) * 0.5 + 0.5) * 0.45
        let sway = sin(bobberPhase * 1.1) * (activeBite ? 8.0 : 3.0)
        let fishSize: CGFloat = compact ? 28 : 48
        let bucketSize: CGFloat = compact ? 28 : 48
        let bucketX: CGFloat = compact ? 74 : 118
        let bucketY: CGFloat = compact ? 28 : 46
        let rodPickup = max(0, min(1, pose.rodPickup))
        let lineDrop = max(0, min(1, pose.lineDrop))
        let toss = max(0, min(1, pose.tossProgress))
        let isTossing = toss > 0.001 && toss < 0.999

        ZStack {
            // Cartoon multi-lobed splat puddle
            CartoonPuddleView(
                width: puddleW,
                height: puddleH,
                rippleScale: rippleScale,
                hasBite: activeBite
            )
            .offset(x: compact ? 26 : 42, y: compact ? 38 : 66)

            // Cartoon gray bucket sitting visibly on the right bank of the puddle
            FishingBucketView(
                size: bucketSize,
                hasFish: pose.fishInBucket,
                splash: pose.bucketSplash
            )
            .offset(x: bucketX, y: bucketY)

            // Rustic wooden twig rod + knots + twine knot + animated fishing string
            Canvas { ctx, size in
                func mix(_ a: CGFloat, _ b: CGFloat, _ t: CGFloat) -> CGFloat {
                    a + (b - a) * t
                }
                func mixPt(_ a: CGPoint, _ b: CGPoint, _ t: CGFloat) -> CGPoint {
                    CGPoint(x: mix(a.x, b.x, t), y: mix(a.y, b.y, t))
                }
                func quadBezier(_ p0: CGPoint, _ p1: CGPoint, _ p2: CGPoint, _ t: CGFloat) -> CGPoint {
                    let u = 1.0 - t
                    return CGPoint(
                        x: u * u * p0.x + 2 * u * t * p1.x + t * t * p2.x,
                        y: u * u * p0.y + 2 * u * t * p1.y + t * t * p2.y
                    )
                }

                let restStart = CGPoint(x: size.width * 0.08, y: size.height * 0.84)
                let restCtrl = CGPoint(x: size.width * 0.38, y: size.height * 0.80)
                let restTip = CGPoint(x: size.width * 0.68, y: size.height * 0.78)

                let heldStart = CGPoint(x: size.width * 0.18, y: size.height * 0.62)
                let heldCtrl = CGPoint(x: size.width * 0.54, y: size.height * 0.18)
                let heldTip = CGPoint(x: size.width * 0.78, y: size.height * (activeBite ? 0.14 : 0.18))

                let start = mixPt(restStart, heldStart, rodPickup)
                let control = mixPt(restCtrl, heldCtrl, rodPickup)
                var tip = mixPt(restTip, heldTip, rodPickup)

                // Subtle whipping flick at start of fish toss toward the right-side bucket
                if isTossing && toss < 0.35 {
                    let flick = CGFloat(sin(Double(toss / 0.35) * .pi))
                    tip.x += flick * (compact ? 7 : 12)
                    tip.y -= flick * (compact ? 6 : 11)
                }

                var rod = Path()
                rod.move(to: start)
                rod.addQuadCurve(to: tip, control: control)

                // Dark outline behind stick
                ctx.stroke(
                    rod,
                    with: .color(Color(hex: 0x231408)),
                    style: StrokeStyle(lineWidth: compact ? 4.4 : 7.0, lineCap: .round)
                )
                // Warm dark brown wooden twig fill
                ctx.stroke(
                    rod,
                    with: .color(Color(hex: 0x5C3818)),
                    style: StrokeStyle(lineWidth: compact ? 2.8 : 4.6, lineCap: .round)
                )

                // 3 stubby twig knots anchored directly along the curve so they track pickup cleanly
                let knots: [(CGFloat, CGFloat, CGFloat)] = [
                    (0.28, -6, -7),
                    (0.56, 3, -7),
                    (0.80, -4, 6)
                ]
                let kScale: CGFloat = compact ? 0.65 : 1.0
                for (t, dx, dy) in knots {
                    var knot = Path()
                    let kp = quadBezier(start, control, tip, t)
                    knot.move(to: kp)
                    knot.addLine(to: CGPoint(x: kp.x + dx * kScale, y: kp.y + dy * kScale))
                    ctx.stroke(knot, with: .color(Color(hex: 0x231408)), style: StrokeStyle(lineWidth: compact ? 3.2 : 5.0, lineCap: .round))
                    ctx.stroke(knot, with: .color(Color(hex: 0x5C3818)), style: StrokeStyle(lineWidth: compact ? 1.8 : 3.0, lineCap: .round))
                }

                // Vertical beige fishing string from rod tip down to fish or puddle
                let shortY = tip.y + (compact ? 6 : 10)
                let waterY = size.height * 0.78
                let reeledY = mix(waterY, size.height * 0.56, pose.reelProgress)
                let targetY = (activeBite && !isTossing) ? reeledY : mix(shortY, waterY, lineDrop)
                let swayX = lineDrop * CGFloat(sin(bobberPhase * 0.9)) * (compact ? 1.5 : 3.0)
                let lineEnd = CGPoint(x: tip.x + swayX, y: targetY)

                var line = Path()
                line.move(to: tip)
                line.addLine(to: lineEnd)
                ctx.stroke(
                    line,
                    with: .color(Color(hex: 0xA19D94)),
                    style: StrokeStyle(lineWidth: compact ? 1.2 : 2.0, lineCap: .round)
                )

                // Wrapped beige twine knot at rod tip
                let kw: CGFloat = compact ? 5.5 : 9.0
                let kh: CGFloat = compact ? 6.5 : 10.5
                let kRect = CGRect(x: tip.x - kw / 2, y: tip.y - kh / 2, width: kw, height: kh)
                ctx.fill(Path(roundedRect: kRect, cornerRadius: 2), with: .color(Color(hex: 0xC2BDB2)))
                ctx.stroke(Path(roundedRect: kRect, cornerRadius: 2), with: .color(Color(hex: 0x231408)), lineWidth: compact ? 0.9 : 1.4)
            }
            .frame(width: compact ? 122 : 200, height: compact ? 110 : 185)
            .offset(x: compact ? -2 : -4, y: compact ? 2 : 6)

            // Flying fish arc from rod line rightwards over the puddle into the bucket
            if isTossing {
                let startX: CGFloat = compact ? 32 : 52
                let startY: CGFloat = compact ? 20 : 34
                let endX: CGFloat = bucketX
                let endY: CGFloat = compact ? 18 : 28
                let peakH: CGFloat = compact ? 42 : 76
                let fx = startX + (endX - startX) * toss
                let fy = startY + (endY - startY) * toss - CGFloat(sin(Double(toss) * .pi)) * peakH

                HangingSilverFishView(size: fishSize)
                    .rotationEffect(.degrees(Double(toss) * 280))
                    .offset(x: fx, y: fy)
            } else if activeBite {
                // Hanging silver-gray fish rising cleanly from puddle surface to above water
                let yLow: CGFloat = compact ? 36 : 62
                let yHigh: CGFloat = compact ? 20 : 34
                let fy = yLow + (yHigh - yLow) * pose.reelProgress

                HangingSilverFishView(size: fishSize)
                    .rotationEffect(.degrees(sway), anchor: .top)
                    .offset(
                        x: compact ? 32 : 52,
                        y: fy
                    )

                HStack(spacing: compact ? 10 : 18) {
                    Circle().fill(Color(hex: 0x8DE1F3)).frame(width: compact ? 3 : 5, height: compact ? 3 : 5)
                    Circle().fill(Color.white.opacity(0.9)).frame(width: compact ? 2.5 : 4, height: compact ? 2.5 : 4)
                    Circle().fill(Color(hex: 0x1FB0E5)).frame(width: compact ? 3 : 5, height: compact ? 3 : 5)
                }
                .offset(x: compact ? 32 : 52, y: compact ? 36 : 62)
            }
        }
        .allowsHitTesting(false)
    }
}

/// Floating z / Z / z glyphs when the pet is sleeping.
struct SleepZzzView: View {
    var phase: Double = 0
    var hungrySleep: Bool = false
    var compact: Bool = false

    var body: some View {
        let tint = hungrySleep ? Color(hex: 0xFBBF24) : Color(hex: 0xA78BFA)
        ZStack {
            ForEach(0..<3, id: \.self) { i in
                let offset = (phase * 0.45 + Double(i) * 0.33).truncatingRemainder(dividingBy: 1.0)
                let y = -CGFloat(offset) * (compact ? 30 : 56)
                let x = CGFloat(i) * (compact ? 7 : 12) + sin(offset * .pi * 2) * (compact ? 3 : 6)
                let fontSize: CGFloat = (compact ? 10 : 14) + CGFloat(i) * (compact ? 2 : 3.5)
                let alpha = sin(offset * .pi) * 0.85

                Text(i == 1 ? "Z" : "z")
                    .font(.system(size: fontSize, weight: .bold, design: .rounded))
                    .foregroundStyle(tint.opacity(alpha))
                    .offset(x: x, y: y)
            }
        }
        .allowsHitTesting(false)
    }
}

/// Mini thought bubble with a fish icon gently bobbing when hungry.
struct HungerCravingView: View {
    var phase: Double = 0
    var urgent: Bool = false
    var compact: Bool = false

    var body: some View {
        let bob = sin(phase * 2.4) * (compact ? 2.5 : 4.5)
        let bubbleSize: CGFloat = compact ? 28 : 42

        VStack(spacing: compact ? 2 : 3) {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(urgent ? 0.18 : 0.12))
                    .frame(width: bubbleSize, height: bubbleSize)
                    .overlay(
                        Circle()
                            .stroke(
                                urgent ? Color(hex: 0xFB7185).opacity(0.65) : Color(hex: 0xFBBF24).opacity(0.55),
                                lineWidth: urgent ? 1.4 : 1.0
                            )
                    )
                FeedFishIconView(size: compact ? 15 : 22)
            }
            Circle()
                .fill(Color.white.opacity(0.16))
                .frame(width: compact ? 5 : 7, height: compact ? 5 : 7)
                .offset(x: compact ? -6 : -10)
        }
        .offset(y: bob)
        .allowsHitTesting(false)
    }
}

/// Mini thought bubble with a gently pulsing low-battery icon when charge is below 20%.
struct LowBatteryPropView: View {
    var percent: Int? = nil
    var phase: Double = 0
    var compact: Bool = false

    var body: some View {
        let bob = sin(phase * 1.9 + 1.1) * (compact ? 2.0 : 3.5)
        let pulse = 0.72 + abs(sin(phase * 2.6)) * 0.28
        let bubbleSize: CGFloat = compact ? 28 : 44
        let accent = Color(hex: 0xFB7185)

        VStack(spacing: compact ? 2 : 3) {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.13))
                    .frame(width: bubbleSize, height: bubbleSize)
                    .overlay(
                        Circle()
                            .stroke(accent.opacity(0.68 * pulse), lineWidth: compact ? 1.1 : 1.4)
                    )
                VStack(spacing: 1) {
                    Image(systemName: "battery.25")
                        .font(.system(size: compact ? 12 : 16, weight: .semibold))
                        .foregroundStyle(accent.opacity(pulse))
                    if !compact, let percent {
                        Text("\(percent)%")
                            .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                            .monospacedDigit()
                            .foregroundStyle(Color.white.opacity(0.88))
                    }
                }
            }
            Circle()
                .fill(Color.white.opacity(0.16))
                .frame(width: compact ? 5 : 7, height: compact ? 5 : 7)
                .offset(x: compact ? -6 : -10)
        }
        .offset(y: bob)
        .allowsHitTesting(false)
    }
}

/// Floating colorful musical notes & rhythmic beat ring when music is playing.
struct MusicDancePropView: View {
    var phase: Double = 0
    var compact: Bool = false

    var body: some View {
        let beat = abs(sin(phase * 6.4))
        let ringBase: CGFloat = compact ? 92 : 168
        let colors: [Color] = [
            Color(hex: 0x3ABCF6),
            Color(hex: 0xC084FC),
            Color(hex: 0xFB7185),
            Color(hex: 0xFBBF24)
        ]
        let symbols = ["music.note", "music.quarternote.3", "music.note", "music.note"]
        let lanes: [CGFloat] = compact ? [-46, -24, 24, 46] : [-82, -46, 46, 82]

        ZStack {
            Circle()
                .stroke(
                    LinearGradient(
                        colors: [Color(hex: 0xC084FC).opacity(0.32), Color(hex: 0x3ABCF6).opacity(0.28)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: compact ? 1.5 : 2.2
                )
                .frame(width: ringBase, height: ringBase)
                .scaleEffect(0.88 + beat * 0.18)
                .opacity(0.55 - beat * 0.28)

            ForEach(0..<4, id: \.self) { i in
                let progress = (phase * 0.52 + Double(i) * 0.27).truncatingRemainder(dividingBy: 1.0)
                let y = -(CGFloat(progress) * (compact ? 42 : 78)) - (compact ? 12 : 24)
                let x = lanes[i] + CGFloat(sin(progress * .pi * 2 + Double(i))) * (compact ? 5 : 10)
                let alpha = sin(progress * .pi) * 0.92
                let noteSize: CGFloat = (compact ? 11 : 17) + CGFloat(i % 2) * (compact ? 2 : 3)

                Image(systemName: symbols[i])
                    .font(.system(size: noteSize, weight: .bold))
                    .foregroundStyle(colors[i].opacity(alpha))
                    .rotationEffect(.degrees(sin(progress * .pi * 2 + Double(i)) * 16))
                    .offset(x: x, y: y)
            }
        }
        .allowsHitTesting(false)
    }
}

/// Tiny soft translucent dust puffs trailing behind the blob while wandering.
struct WalkingDustView: View {
    var facingRight: Bool = true
    var compact: Bool = false

    var body: some View {
        let dir: CGFloat = facingRight ? -1 : 1
        let base: CGFloat = compact ? 5.0 : 8.5

        ZStack {
            Circle()
                .fill(Color.white.opacity(0.28))
                .frame(width: base, height: base)
                .offset(x: dir * (compact ? 18 : 28), y: compact ? 26 : 44)
            Circle()
                .fill(Color.white.opacity(0.20))
                .frame(width: base * 0.72, height: base * 0.72)
                .offset(x: dir * (compact ? 28 : 44), y: compact ? 22 : 38)
            Circle()
                .fill(Color.white.opacity(0.14))
                .frame(width: base * 0.48, height: base * 0.48)
                .offset(x: dir * (compact ? 35 : 56), y: compact ? 27 : 46)
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Graffiti Scene ("лох" raw fuzzy aerosol spray tag matching user's photo)

private struct GraffitiLetterLShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var p = Path()
        // Crooked peaked "л" sweeping up-right then steeply down-right
        p.move(to: CGPoint(x: w * 0.06, y: h * 0.58))
        p.addQuadCurve(to: CGPoint(x: w * 0.34, y: h * 0.16), control: CGPoint(x: w * 0.18, y: h * 0.32))
        p.addQuadCurve(to: CGPoint(x: w * 0.42, y: h * 0.70), control: CGPoint(x: w * 0.38, y: h * 0.45))
        return p
    }
}

private struct GraffitiLetterOShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var p = Path()
        // Rough slightly tilted wobbly oval
        p.move(to: CGPoint(x: w * 0.58, y: h * 0.25))
        p.addCurve(
            to: CGPoint(x: w * 0.70, y: h * 0.47),
            control1: CGPoint(x: w * 0.66, y: h * 0.25),
            control2: CGPoint(x: w * 0.71, y: h * 0.35)
        )
        p.addCurve(
            to: CGPoint(x: w * 0.57, y: h * 0.71),
            control1: CGPoint(x: w * 0.69, y: h * 0.61),
            control2: CGPoint(x: w * 0.64, y: h * 0.72)
        )
        p.addCurve(
            to: CGPoint(x: w * 0.47, y: h * 0.49),
            control1: CGPoint(x: w * 0.50, y: h * 0.70),
            control2: CGPoint(x: w * 0.46, y: h * 0.60)
        )
        p.addCurve(
            to: CGPoint(x: w * 0.58, y: h * 0.25),
            control1: CGPoint(x: w * 0.48, y: h * 0.36),
            control2: CGPoint(x: w * 0.52, y: h * 0.25)
        )
        p.closeSubpath()
        return p
    }
}

private struct GraffitiLetterHShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var p = Path()
        // Slightly lower-right crooked spray "х"
        p.move(to: CGPoint(x: w * 0.81, y: h * 0.36))
        p.addLine(to: CGPoint(x: w * 0.83, y: h * 0.86))
        p.move(to: CGPoint(x: w * 0.67, y: h * 0.79))
        p.addLine(to: CGPoint(x: w * 0.95, y: h * 0.52))
        return p
    }
}

private struct SpraySmileySmileShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var p = Path()
        // Curved smile arc
        p.move(to: CGPoint(x: w * 0.16, y: h * 0.56))
        p.addQuadCurve(to: CGPoint(x: w * 0.84, y: h * 0.56), control: CGPoint(x: w * 0.50, y: h * 0.98))
        // Tiny cheek corner dimples
        p.move(to: CGPoint(x: w * 0.12, y: h * 0.59))
        p.addQuadCurve(to: CGPoint(x: w * 0.21, y: h * 0.53), control: CGPoint(x: w * 0.17, y: h * 0.54))
        p.move(to: CGPoint(x: w * 0.88, y: h * 0.59))
        p.addQuadCurve(to: CGPoint(x: w * 0.79, y: h * 0.53), control: CGPoint(x: w * 0.83, y: h * 0.54))
        return p
    }
}

private struct TealSprayCloudView: View {
    let scale: CGFloat
    let color: Color

    var body: some View {
        // Triangular jet + 5-lobe puffy cloud pointing left from the nozzle
        Canvas { ctx, size in
            let w = size.width
            let h = size.height

            var cone = Path()
            cone.move(to: CGPoint(x: w * 0.96, y: h * 0.52))
            cone.addLine(to: CGPoint(x: w * 0.50, y: h * 0.30))
            cone.addLine(to: CGPoint(x: w * 0.50, y: h * 0.68))
            cone.closeSubpath()
            ctx.fill(cone, with: .color(color))

            let puffs: [(CGFloat, CGFloat, CGFloat)] = [
                (0.42, 0.30, 0.19),
                (0.24, 0.28, 0.21),
                (0.16, 0.50, 0.20),
                (0.32, 0.68, 0.21),
                (0.50, 0.64, 0.17),
                (0.34, 0.48, 0.20)
            ]
            for (cx, cy, rFrac) in puffs {
                let r = min(w, h) * rFrac
                let rect = CGRect(x: w * cx - r, y: h * cy - r, width: r * 2, height: r * 2)
                ctx.fill(Path(ellipseIn: rect), with: .color(color))
            }
        }
        .frame(width: 58 * scale, height: 42 * scale)
    }
}

/// Smiley-face teal-and-gray spray can with puffy cartoon teal spray cloud matching user's image.
struct SprayCanPropView: View {
    let isSpraying: Bool
    let sprayPhase: Double
    let compact: Bool

    var body: some View {
        let canW: CGFloat = compact ? 18 : 28
        let canH: CGFloat = compact ? 36 : 56
        let cloudScale: CGFloat = compact ? 0.58 : 0.94
        let pulse = 0.92 + sin(sprayPhase * 14.0) * 0.08
        let bodyGray = Color(hex: 0x737476)
        let domeGray = Color(hex: 0xB3B5BA)
        let nozzleGray = Color(hex: 0xB4B5BA)
        let darkTrim = Color(hex: 0x4B4D50)
        let teal = Color(hex: 0x2A86AE)
        let smileyYellow = Color(hex: 0xF5B23E)
        let ink = Color(hex: 0x1A1B1E)

        ZStack(alignment: .top) {
            if isSpraying {
                TealSprayCloudView(scale: cloudScale, color: teal)
                    .scaleEffect(pulse, anchor: .trailing)
                    .offset(x: compact ? -28 : -44, y: compact ? -14 : -22)
            }

            VStack(spacing: 0) {
                // Nozzle cap with tiny dark nozzle dot on left (spray side)
                ZStack {
                    RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                        .fill(nozzleGray)
                    Circle()
                        .fill(darkTrim)
                        .frame(width: canW * 0.14, height: canW * 0.14)
                        .offset(x: -canW * 0.09, y: -canW * 0.01)
                }
                .frame(width: canW * 0.30, height: compact ? 5 : 8)

                // Collar rim
                RoundedRectangle(cornerRadius: 1, style: .continuous)
                    .fill(domeGray)
                    .frame(width: canW * 0.52, height: compact ? 2.5 : 3.5)
                    .overlay(
                        Rectangle()
                            .fill(darkTrim.opacity(0.45))
                            .frame(height: 0.8)
                            .offset(y: compact ? 0.7 : 1.0)
                    )

                // Rounded silver-gray dome shoulder
                RoundedRectangle(cornerRadius: canW * 0.44, style: .continuous)
                    .fill(domeGray)
                    .frame(width: canW, height: compact ? 9 : 14)
                    .padding(.bottom, compact ? -5 : -8)
                    .zIndex(0)

                // Curved-bottom gray cylinder body + teal label band + white trim + smiley face
                ZStack {
                    UnevenRoundedRectangle(
                        topLeadingRadius: 0,
                        bottomLeadingRadius: canW * 0.34,
                        bottomTrailingRadius: canW * 0.34,
                        topTrailingRadius: 0
                    )
                    .fill(bodyGray)

                    // White top/bottom label trim + teal band
                    VStack(spacing: 0) {
                        Color.white.frame(height: compact ? 2.0 : 3.0)
                        teal.frame(height: canH * 0.44)
                        Color.white.frame(height: compact ? 2.0 : 3.0)
                    }
                    .offset(y: -canH * 0.02)

                    // Sunny yellow smiley face centered on teal band
                    ZStack {
                        Circle()
                            .fill(smileyYellow)
                        HStack(spacing: canW * 0.13) {
                            Capsule()
                                .fill(ink)
                                .frame(width: max(1.1, canW * 0.06), height: max(2.8, canW * 0.17))
                            Capsule()
                                .fill(ink)
                                .frame(width: max(1.1, canW * 0.06), height: max(2.8, canW * 0.17))
                        }
                        .offset(y: -canW * 0.12)
                        SpraySmileySmileShape()
                            .stroke(ink, style: StrokeStyle(lineWidth: max(0.8, canW * 0.045), lineCap: .round))
                    }
                    .frame(width: canW * 0.74, height: canW * 0.74)
                    .offset(y: -canH * 0.02)
                }
                .frame(width: canW, height: canH)
                .zIndex(1)
            }
        }
        .rotationEffect(.degrees(-14))
        .scaleEffect(x: -1, y: 1)
        .shadow(color: Color.black.opacity(0.45), radius: compact ? 3 : 6, y: 2)
        .allowsHitTesting(false)
    }
}

/// Raw fuzzy aerosol spray-paint "лох" matching the user's reference photo (rendered BEHIND the character).
struct GraffitiWallTagView: View {
    var progress: CGFloat = 1.0
    var sprayPhase: Double = 0
    var celebrating: Bool = false
    var compact: Bool = false

    var body: some View {
        let wordW: CGFloat = compact ? 104 : 186
        let wordH: CGFloat = compact ? 52 : 94
        let strokeW: CGFloat = compact ? 5.6 : 10.2

        let pL = min(1, max(0, progress / 0.34))
        let pO = min(1, max(0, (progress - 0.34) / 0.33))
        let pH = min(1, max(0, (progress - 0.67) / 0.33))

        let mistColor = Color(hex: 0xCBD5E1).opacity(0.32)
        let sprayColor = Color(hex: 0xDDE2EA).opacity(0.88)
        let coreColor = Color(hex: 0xF8FAFC).opacity(0.75)

        ZStack {
            // Pass 1: wide soft blurred overspray mist
            sprayPass(pL: pL, pO: pO, pH: pH, color: mistColor, width: strokeW * 2.0)
                .blur(radius: compact ? 3.2 : 6.0)

            // Pass 2: main slightly-fuzzy aerosol body
            sprayPass(pL: pL, pO: pO, pH: pH, color: sprayColor, width: strokeW)
                .blur(radius: compact ? 0.8 : 1.6)

            // Pass 3: narrower gritty core
            sprayPass(pL: pL, pO: pO, pH: pH, color: coreColor, width: strokeW * 0.48)
                .blur(radius: compact ? 0.3 : 0.6)

            // Soft paint-pooling blobs at stroke corners & ends (matches photo)
            ZStack {
                if pL > 0.50 {
                    poolDot(x: 0.34, y: 0.16, wordW: wordW, wordH: wordH, size: strokeW * 1.45)
                }
                if pL >= 0.95 {
                    poolDot(x: 0.42, y: 0.70, wordW: wordW, wordH: wordH, size: strokeW * 1.28)
                }
                if pH > 0.12 {
                    // Stray spray dot above "х" matching reference photo
                    poolDot(x: 0.79, y: 0.28, wordW: wordW, wordH: wordH, size: strokeW * 0.82)
                }
                if pH >= 0.92 {
                    poolDot(x: 0.67, y: 0.79, wordW: wordW, wordH: wordH, size: strokeW * 1.18)
                    poolDot(x: 0.95, y: 0.52, wordW: wordW, wordH: wordH, size: strokeW * 1.10)
                }
            }
            .blur(radius: compact ? 0.7 : 1.4)
        }
        .frame(width: wordW, height: wordH)
        .allowsHitTesting(false)
    }

    private func sprayPass(pL: CGFloat, pO: CGFloat, pH: CGFloat, color: Color, width: CGFloat) -> some View {
        let style = StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round)
        return ZStack {
            GraffitiLetterLShape()
                .trim(from: 0, to: pL)
                .stroke(color, style: style)
            GraffitiLetterOShape()
                .trim(from: 0, to: pO)
                .stroke(color, style: style)
            GraffitiLetterHShape()
                .trim(from: 0, to: pH)
                .stroke(color, style: style)
        }
    }

    private func poolDot(x: CGFloat, y: CGFloat, wordW: CGFloat, wordH: CGFloat, size: CGFloat) -> some View {
        Circle()
            .fill(Color(hex: 0xE2E8F0).opacity(0.76))
            .frame(width: size, height: size)
            .position(x: wordW * x, y: wordH * y)
    }
}

/// Hand-drawn wooden stool that the pet climbs onto to unscrew the lightbulb at bedtime.
struct StoolPropView: View {
    var compact: Bool = false

    var body: some View {
        let seatW: CGFloat = compact ? 52 : 96
        let seatH: CGFloat = compact ? 8 : 14
        let legH: CGFloat = compact ? 26 : 52
        let legW: CGFloat = compact ? 5.5 : 9.5

        ZStack(alignment: .top) {
            // Back legs (slightly darker for depth)
            HStack(spacing: seatW * 0.36) {
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(Color(hex: 0x5C3A1E))
                    .frame(width: legW * 0.85, height: legH * 0.88)
                    .rotationEffect(.degrees(6))
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(Color(hex: 0x5C3A1E))
                    .frame(width: legW * 0.85, height: legH * 0.88)
                    .rotationEffect(.degrees(-6))
            }
            .offset(y: seatH * 0.72)

            // Crossbar stretcher
            Capsule()
                .fill(Color(hex: 0x7F4F24))
                .frame(width: seatW * 0.72, height: compact ? 3.5 : 6)
                .offset(y: seatH + legH * 0.52)

            // Front legs
            HStack(spacing: seatW * 0.56) {
                RoundedRectangle(cornerRadius: 2.5, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: 0xB07D4F), Color(hex: 0x7F4F24)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: legW, height: legH)
                    .rotationEffect(.degrees(8))
                RoundedRectangle(cornerRadius: 2.5, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: 0xB07D4F), Color(hex: 0x7F4F24)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: legW, height: legH)
                    .rotationEffect(.degrees(-8))
            }
            .offset(y: seatH * 0.65)

            // Plank top seat
            RoundedRectangle(cornerRadius: compact ? 4 : 6, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0xD4A373), Color(hex: 0xB07D4F), Color(hex: 0x8B5A2B)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: seatW, height: seatH)
                .overlay(
                    Capsule()
                        .fill(Color.white.opacity(0.24))
                        .frame(width: seatW * 0.78, height: compact ? 1.5 : 2.5)
                        .offset(y: -seatH * 0.22)
                )
        }
        .shadow(color: Color.black.opacity(0.45), radius: compact ? 3 : 6, y: 2)
        .allowsHitTesting(false)
    }
}

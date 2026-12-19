import SwiftUI
import UIKit
import WidgetKit

private struct FloatingHeart: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var opacity: Double
    var scale: CGFloat
}

struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase

    @State private var pet: PetState = PetStore.load()
    @State private var liveGaze: CGSize = .zero
    @State private var liveTilt: Double = 0
    @State private var liveShift: CGSize = .zero
    @State private var touchPoint: CGPoint? = nil
    @State private var isDragging: Bool = false
    @State private var petRubDistance: CGFloat = 0
    @State private var lastDragPoint: CGPoint? = nil
    @State private var dragStartPoint: CGPoint? = nil
    @State private var dragStartTime: Date? = nil
    @State private var hearts: [FloatingHeart] = []
    @State private var bounceScale: CGFloat = 1.0
    @State private var toastText: String? = nil

    private let lightHaptic = UIImpactFeedbackGenerator(style: .light)
    private let softHaptic = UIImpactFeedbackGenerator(style: .soft)

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: 0x0E0F14), Color(hex: 0x171922), Color(hex: 0x111218)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 14) {
                headerBar
                    .padding(.horizontal, 18)
                    .padding(.top, 8)

                interactiveRoom
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.horizontal, 16)

                controlPanel
                    .padding(.horizontal, 16)
                    .padding(.bottom, 12)
            }

            if let toast = toastText {
                VStack {
                    Text(toast)
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Color(hex: 0x262831).opacity(0.95), in: Capsule())
                        .overlay(Capsule().stroke(Color.white.opacity(0.16), lineWidth: 1))
                        .padding(.top, 56)
                    Spacer()
                }
                .transition(.move(edge: .top).combined(with: .opacity))
                .allowsHitTesting(false)
            }
        }
        .onAppear {
            pet = PetStore.load()
            syncIdleGaze()
            lightHaptic.prepare()
            softHaptic.prepare()
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                pet = PetStore.load()
                if !isDragging { syncIdleGaze() }
            }
        }
    }

    private var headerBar: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("круглы круг")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.white)
                Text(pet.isSleeping ? "спит zzz" : "води пальцем или погладь")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.55))
            }
            Spacer()
            HStack(spacing: 6) {
                Circle()
                    .fill(PetStore.isAppGroupActive ? Color(hex: 0x4ADE80) : Color(hex: 0xFBBF24))
                    .frame(width: 7, height: 7)
                Text(PetStore.isAppGroupActive ? "Виджет OK" : "Локально")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.8))
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color.white.opacity(0.08), in: Capsule())
        }
    }

    private var interactiveRoom: some View {
        GeometryReader { geo in
            let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
            let blobSize = min(geo.size.width * 0.52, geo.size.height * 0.58, 210)

            ZStack {
                // Dark Liquid Glass preview room resembling the 2x4 Home Screen widget
                RoundedRectangle(cornerRadius: 32, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: 0x262831), Color(hex: 0x14151B)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RadialGradient(
                            colors: [Color.white.opacity(0.08), Color.clear],
                            center: .center,
                            startRadius: 10,
                            endRadius: max(geo.size.width, geo.size.height) * 0.55
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 32, style: .continuous)
                            .stroke(Color.white.opacity(0.14), lineWidth: 1)
                    )

                // Speech pill
                if !pet.bubbleText.isEmpty {
                    VStack {
                        HStack {
                            Spacer()
                            Text(pet.bubbleText)
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .foregroundStyle(Color.white.opacity(0.92))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 5)
                                .background(Color.white.opacity(0.11), in: Capsule())
                                .overlay(Capsule().stroke(Color.white.opacity(0.14), lineWidth: 0.8))
                                .padding(.trailing, 24)
                                .padding(.top, 22)
                        }
                        Spacer()
                    }
                    .allowsHitTesting(false)
                }

                // Floating hearts on petting
                ForEach(hearts) { h in
                    Text("♥")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(Color(hex: 0xFB7185))
                        .scaleEffect(h.scale)
                        .opacity(h.opacity)
                        .position(x: h.x, y: h.y)
                        .allowsHitTesting(false)
                }

                // The live 60/120fps tracking character
                BlobCharacterView(
                    palette: pet.palette,
                    mood: pet.mood,
                    gazeOffset: liveGaze,
                    headTiltDegrees: liveTilt,
                    isSleeping: pet.isSleeping,
                    showTear: pet.showTear,
                    size: blobSize
                )
                .scaleEffect(bounceScale)
                .offset(liveShift)
                .position(center)
                .allowsHitTesting(false)

                // Corner HUD mirroring the widget
                VStack {
                    Spacer()
                    HStack(alignment: .bottom) {
                        Text(String(format: "%02d", pet.taps))
                            .font(.system(size: 14, weight: .semibold, design: .monospaced))
                            .monospacedDigit()
                            .foregroundStyle(Color.white.opacity(0.68))
                            .padding(.leading, 22)
                            .padding(.bottom, 18)
                        Spacer()
                        Button {
                            triggerItemAction(in: geo.size)
                        } label: {
                            PixelItemView(item: pet.item, size: 30)
                                .padding(10)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .padding(.trailing, 12)
                        .padding(.bottom, 8)
                    }
                }

                // Subtle glowing indicator under active finger
                if let pt = touchPoint {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color.white.opacity(0.7), Color(hex: 0x3ABCF6).opacity(0.28), Color.clear],
                                center: .center,
                                startRadius: 2,
                                endRadius: 26
                            )
                        )
                        .frame(width: 52, height: 52)
                        .position(pt)
                        .allowsHitTesting(false)
                }
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let loc = value.location
                        touchPoint = loc
                        if !isDragging {
                            isDragging = true
                            dragStartPoint = loc
                            dragStartTime = Date()
                            lastDragPoint = loc
                        }

                        // Continuous 60/120fps gaze tracking across the whole room
                        let dx = (loc.x - center.x) / max(1, geo.size.width * 0.42)
                        let dy = (loc.y - center.y) / max(1, geo.size.height * 0.42)
                        let nx = max(-1, min(1, dx))
                        let ny = max(-1, min(1, dy))

                        withAnimation(.interactiveSpring(response: 0.14, dampingFraction: 0.78)) {
                            liveGaze = CGSize(width: nx, height: ny)
                            liveTilt = Double(nx * 8.5)
                            liveShift = CGSize(width: nx * 18, height: ny * 12)
                        }

                        // Rubbing over the blob triggers petting & floating hearts
                        let distFromCenter = hypot(loc.x - center.x, loc.y - center.y)
                        if let prev = lastDragPoint, distFromCenter < blobSize * 0.62 {
                            petRubDistance += hypot(loc.x - prev.x, loc.y - prev.y)
                            if petRubDistance > 52 {
                                petRubDistance = 0
                                pet = PetStore.petFromApp(moodBoost: 4)
                                softHaptic.impactOccurred()
                                spawnHeart(near: CGPoint(x: loc.x, y: loc.y - 24))
                                triggerBounce()
                                WidgetCenter.shared.reloadAllTimelines()
                            }
                        }
                        lastDragPoint = loc
                    }
                    .onEnded { value in
                        let endPt = value.location
                        let drift = hypot(
                            endPt.x - (dragStartPoint?.x ?? endPt.x),
                            endPt.y - (dragStartPoint?.y ?? endPt.y)
                        )
                        let elapsed = Date().timeIntervalSince(dragStartTime ?? Date())

                        if drift < 18 && elapsed < 0.28 {
                            let dx = endPt.x - center.x
                            let dy = endPt.y - center.y
                            if hypot(dx, dy) < blobSize * 0.55 {
                                pet = PetStore.poke()
                                lightHaptic.impactOccurred()
                                triggerBounce()
                            } else {
                                let zone = zoneFromDelta(dx: dx, dy: dy)
                                pet = PetStore.look(at: zone)
                                softHaptic.impactOccurred()
                                triggerBounce(scale: 0.96)
                            }
                            WidgetCenter.shared.reloadAllTimelines()
                        }

                        isDragging = false
                        touchPoint = nil
                        lastDragPoint = nil
                        dragStartPoint = nil
                        dragStartTime = nil
                        petRubDistance = 0
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.72)) {
                            syncIdleGaze()
                        }
                    }
            )
        }
    }

    private var controlPanel: some View {
        VStack(spacing: 12) {
            // Compact stats bar
            HStack(spacing: 8) {
                statChip(title: "Тапы", value: "\(pet.taps)")
                statChip(title: "Настроение", value: "\(pet.moodScore)%")
                statChip(title: "Сытость", value: "\(pet.satiety)%")
            }

            // Main actions
            HStack(spacing: 8) {
                actionButton(title: "Покормить", icon: "fish.fill") {
                    triggerItemAction(in: CGSize(width: 280, height: 280))
                }
                actionButton(
                    title: pet.isSleeping ? "Подъём" : "Сон",
                    icon: pet.isSleeping ? "sun.max.fill" : "moon.fill"
                ) {
                    pet = PetStore.toggleSleep()
                    softHaptic.impactOccurred()
                    syncIdleGaze()
                    WidgetCenter.shared.reloadAllTimelines()
                }
                actionButton(title: "Виджет", icon: "arrow.clockwise") {
                    PetStore.save(pet)
                    WidgetCenter.shared.reloadAllTimelines()
                    lightHaptic.impactOccurred()
                    showToast("Виджет обновлён")
                }
            }

            // Palette + Red Drop toggle
            HStack(spacing: 10) {
                HStack(spacing: 8) {
                    ForEach(BlobPalette.allCases) { p in
                        Button {
                            pet = PetStore.setPalette(p)
                            softHaptic.impactOccurred()
                            WidgetCenter.shared.reloadAllTimelines()
                        } label: {
                            Circle()
                                .fill(p.fill)
                                .frame(width: 26, height: 26)
                                .overlay(
                                    Circle()
                                        .stroke(
                                            pet.palette == p ? Color.white : Color.white.opacity(0.22),
                                            lineWidth: pet.palette == p ? 2.5 : 1
                                        )
                                )
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(p.displayName)
                    }
                }

                Spacer()

                Button {
                    pet = PetStore.toggleTear()
                    softHaptic.impactOccurred()
                    WidgetCenter.shared.reloadAllTimelines()
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "drop.fill")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(pet.showTear ? Color(hex: 0x3ABCF6) : Color.white.opacity(0.28))
                        Text("Слеза")
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                            .foregroundStyle(Color.white.opacity(pet.showTear ? 0.95 : 0.55))
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.white.opacity(0.08), in: Capsule())
                }
                .buttonStyle(.plain)
            }

            // Corner pixel item picker
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(CornerItem.allCases) { item in
                        Button {
                            pet = PetStore.setItem(item)
                            softHaptic.impactOccurred()
                            syncIdleGaze()
                            WidgetCenter.shared.reloadAllTimelines()
                        } label: {
                            HStack(spacing: 6) {
                                PixelItemView(item: item, size: 15)
                                Text(item.displayName)
                                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                                    .foregroundStyle(Color.white.opacity(pet.item == item ? 0.98 : 0.65))
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 7)
                            .background(
                                pet.item == item ? Color.white.opacity(0.16) : Color.white.opacity(0.06),
                                in: Capsule()
                            )
                            .overlay(
                                Capsule().stroke(
                                    pet.item == item ? Color.white.opacity(0.35) : Color.white.opacity(0.08),
                                    lineWidth: 1
                                )
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            if !PetStore.isAppGroupActive {
                Text("Free Apple ID может скрыть App Group: виджет всё равно работает по тапам внутри него.")
                    .font(.system(size: 11, weight: .regular, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.48))
                    .multilineTextAlignment(.center)
                    .padding(.top, 2)
            }
        }
        .padding(14)
        .background(Color(hex: 0x1A1C24).opacity(0.88), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
    }

    private func statChip(title: String, value: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 15, weight: .bold, design: .monospaced))
                .monospacedDigit()
                .foregroundStyle(Color.white)
            Text(title)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundStyle(Color.white.opacity(0.55))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func actionButton(title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .semibold))
                Text(title)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .lineLimit(1)
            }
            .foregroundStyle(Color.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(Color.white.opacity(0.11), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color.white.opacity(0.12), lineWidth: 0.8)
            )
        }
        .buttonStyle(.plain)
    }

    private func triggerItemAction(in size: CGSize) {
        pet = PetStore.useItem()
        lightHaptic.impactOccurred()
        syncIdleGaze()
        triggerBounce(scale: 1.07)
        spawnHeart(near: CGPoint(x: size.width * 0.5, y: size.height * 0.35))
        WidgetCenter.shared.reloadAllTimelines()
    }

    private func syncIdleGaze() {
        liveGaze = pet.gaze.offset
        liveTilt = pet.gaze.headTiltDegrees
        liveShift = CGSize(width: pet.gaze.offset.width * 10, height: pet.gaze.offset.height * 5)
    }

    private func triggerBounce(scale: CGFloat = 1.06) {
        withAnimation(.spring(response: 0.16, dampingFraction: 0.5)) {
            bounceScale = scale
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.14) {
            withAnimation(.spring(response: 0.28, dampingFraction: 0.65)) {
                bounceScale = 1.0
            }
        }
    }

    private func spawnHeart(near point: CGPoint) {
        let heart = FloatingHeart(x: point.x, y: point.y, opacity: 1.0, scale: 0.65)
        hearts.append(heart)
        let id = heart.id
        withAnimation(.easeOut(duration: 0.9)) {
            if let idx = hearts.firstIndex(where: { $0.id == id }) {
                hearts[idx].y -= 68
                hearts[idx].opacity = 0.0
                hearts[idx].scale = 1.25
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.95) {
            hearts.removeAll { $0.id == id }
        }
    }

    private func showToast(_ text: String) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.78)) {
            toastText = text
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
            withAnimation(.easeOut(duration: 0.25)) {
                if toastText == text { toastText = nil }
            }
        }
    }

    private func zoneFromDelta(dx: CGFloat, dy: CGFloat) -> GazeZone {
        let col: Int = dx < -48 ? -1 : (dx > 48 ? 1 : 0)
        let row: Int = dy < -48 ? -1 : (dy > 48 ? 1 : 0)
        switch (row, col) {
        case (-1, -1): return .topLeft
        case (-1, 0): return .top
        case (-1, 1): return .topRight
        case (0, -1): return .left
        case (0, 1): return .right
        case (1, -1): return .bottomLeft
        case (1, 0): return .bottom
        case (1, 1): return .bottomRight
        default: return .center
        }
    }
}

import SwiftUI
import UIKit
import WidgetKit
#if canImport(AVFoundation) && os(iOS)
import AVFoundation
#endif
#if canImport(AppIntents) && os(iOS)
import AppIntents
#endif

private struct FloatingHeart: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var opacity: Double
    var scale: CGFloat
}

private struct LiveSceneFrame {
    var activity: PetActivity
    var mood: PetMood
    var gaze: CGSize
    var tilt: Double
    var shift: CGSize
    var roomLightOn: Bool
    var bulbPull: CGFloat
    var bulbSway: Double
    var fishingHasBite: Bool
    var fishingPose: FishingScenePose = FishingScenePose()
    var showFishingProp: Bool
    var showLightbulbProp: Bool
    var showGraffitiProp: Bool = false
    var graffitiProgress: CGFloat = 0
    var graffitiSpraying: Bool = false
    var graffitiCelebrating: Bool = false
    var showStoolProp: Bool = false
    var stoolOpacity: Double = 1.0
    var bedtimeWord: String? = nil
    var overridePalette: ResolvedPalette? = nil
    var showSleepZzz: Bool
    var showHungerCraving: Bool
    var showLowBatteryProp: Bool = false
    var showMusicProp: Bool = false
    var squashX: CGFloat
    var squashY: CGFloat
    var isBlinking: Bool
    var isSleeping: Bool
}

private struct SmoothedRoomState {
    var mood: PetMood
    var gaze: CGSize
    var tilt: Double
    var shift: CGSize
    var squashX: CGFloat
    var squashY: CGFloat
    var isBlinking: Bool
    var isSleeping: Bool
    var sleepBlackAlpha: Double
    var darknessAlpha: Double
    var bulbGlowAlpha: Double
    var bulbPull: CGFloat
    var bulbSway: Double
    var lastBulbOn: Bool
    var fishingAlpha: Double
    var lastFishingHasBite: Bool
    var lastFishingPose: FishingScenePose
    var graffitiWallAlpha: Double
    var lastGraffitiProgress: CGFloat
    var lastGraffitiCelebrating: Bool
    var sprayCanAlpha: Double
    var stoolAlpha: Double
    var dustAlpha: Double
    var lastDustFacingRight: Bool
    var zzzAlpha: Double
    var hungerAlpha: Double
    var lowBatteryAlpha: Double
    var musicAlpha: Double
    var bedtimeWordAlpha: Double
    var lastBedtimeWord: String
}

/// Frame-rate independent exponential smoother held outside SwiftUI invalidation paths.
private final class RoomMotionSmoother {
    private var lastDate: Date?
    private var state: SmoothedRoomState?

    func advance(
        to target: LiveSceneFrame,
        realNow: Date,
        isDragging: Bool,
        isSleepBlackRoom: Bool
    ) -> SmoothedRoomState {
        let targetSleepBlack: Double = isSleepBlackRoom ? 1.0 : 0.0
        let targetDarkness: Double = target.roomLightOn ? 0.0 : (isSleepBlackRoom ? 0.35 : 0.72)
        let targetBulbGlow: Double = (target.showLightbulbProp && target.roomLightOn) ? 1.0 : 0.0
        let targetBulbPull: CGFloat = target.showLightbulbProp ? target.bulbPull : 0.0
        let targetFishing: Double = target.showFishingProp ? 1.0 : 0.0
        let targetGraffitiWall: Double = target.showGraffitiProp ? 1.0 : 0.0
        let targetSprayCan: Double = (target.showGraffitiProp && target.graffitiSpraying) ? 1.0 : 0.0
        let targetStool: Double = target.showStoolProp ? target.stoolOpacity : 0.0
        let targetDust: Double = (target.activity == .wandering && !target.isSleeping) ? 1.0 : 0.0
        let targetZzz: Double = target.showSleepZzz ? 1.0 : 0.0
        let targetHunger: Double = target.showHungerCraving ? 1.0 : 0.0
        let targetLowBattery: Double = target.showLowBatteryProp ? 1.0 : 0.0
        let targetMusic: Double = target.showMusicProp ? 1.0 : 0.0
        let targetWord: Double = target.bedtimeWord != nil ? 1.0 : 0.0

        guard let prevDate = lastDate, var curr = state else {
            let initial = SmoothedRoomState(
                mood: target.mood,
                gaze: target.gaze,
                tilt: target.tilt,
                shift: target.shift,
                squashX: target.squashX,
                squashY: target.squashY,
                isBlinking: target.isBlinking,
                isSleeping: target.isSleeping,
                sleepBlackAlpha: targetSleepBlack,
                darknessAlpha: targetDarkness,
                bulbGlowAlpha: targetBulbGlow,
                bulbPull: targetBulbPull,
                bulbSway: target.bulbSway,
                lastBulbOn: target.roomLightOn,
                fishingAlpha: targetFishing,
                lastFishingHasBite: target.fishingHasBite,
                lastFishingPose: target.fishingPose,
                graffitiWallAlpha: targetGraffitiWall,
                lastGraffitiProgress: target.graffitiProgress,
                lastGraffitiCelebrating: target.graffitiCelebrating,
                sprayCanAlpha: targetSprayCan,
                stoolAlpha: targetStool,
                dustAlpha: targetDust,
                lastDustFacingRight: target.gaze.width >= 0,
                zzzAlpha: targetZzz,
                hungerAlpha: targetHunger,
                lowBatteryAlpha: targetLowBattery,
                musicAlpha: targetMusic,
                bedtimeWordAlpha: targetWord,
                lastBedtimeWord: target.bedtimeWord ?? ""
            )
            lastDate = realNow
            state = initial
            return initial
        }

        let rawDt = realNow.timeIntervalSince(prevDate)
        if rawDt <= 0.0001 {
            curr.mood = target.mood
            curr.isBlinking = target.isBlinking
            curr.isSleeping = target.isSleeping
            state = curr
            return curr
        }

        let dt = min(0.05, rawDt)
        lastDate = realNow

        func lerp(_ a: Double, _ b: Double, speed: Double) -> Double {
            let alpha = 1.0 - exp(-dt * speed)
            return a + (b - a) * alpha
        }

        func lerpCG(_ a: CGFloat, _ b: CGFloat, speed: Double) -> CGFloat {
            let alpha = CGFloat(1.0 - exp(-dt * speed))
            return a + (b - a) * alpha
        }

        let shiftSpeed = isDragging ? 18.0 : 7.5
        let tiltSpeed = isDragging ? 18.0 : 8.5
        let gazeSpeed = isDragging ? 20.0 : 10.0

        curr.mood = target.mood
        curr.isBlinking = target.isBlinking
        curr.isSleeping = target.isSleeping
        curr.shift = CGSize(
            width: lerpCG(curr.shift.width, target.shift.width, speed: shiftSpeed),
            height: lerpCG(curr.shift.height, target.shift.height, speed: shiftSpeed)
        )
        curr.tilt = lerp(curr.tilt, target.tilt, speed: tiltSpeed)
        curr.gaze = CGSize(
            width: lerpCG(curr.gaze.width, target.gaze.width, speed: gazeSpeed),
            height: lerpCG(curr.gaze.height, target.gaze.height, speed: gazeSpeed)
        )
        curr.squashX = lerpCG(curr.squashX, target.squashX, speed: 11.0)
        curr.squashY = lerpCG(curr.squashY, target.squashY, speed: 11.0)

        curr.sleepBlackAlpha = lerp(curr.sleepBlackAlpha, targetSleepBlack, speed: 4.5)
        curr.darknessAlpha = lerp(curr.darknessAlpha, targetDarkness, speed: 5.5)
        curr.bulbGlowAlpha = lerp(curr.bulbGlowAlpha, targetBulbGlow, speed: 6.0)

        curr.bulbPull = lerpCG(curr.bulbPull, targetBulbPull, speed: 6.5)
        curr.bulbSway = lerp(curr.bulbSway, target.bulbSway, speed: 9.0)
        if target.showLightbulbProp {
            curr.lastBulbOn = target.roomLightOn
        }

        curr.fishingAlpha = lerp(curr.fishingAlpha, targetFishing, speed: 5.0)
        if target.showFishingProp {
            curr.lastFishingHasBite = target.fishingHasBite
            curr.lastFishingPose = target.fishingPose
        }

        curr.graffitiWallAlpha = lerp(curr.graffitiWallAlpha, targetGraffitiWall, speed: 4.5)
        if target.showGraffitiProp {
            curr.lastGraffitiProgress = target.graffitiProgress
            curr.lastGraffitiCelebrating = target.graffitiCelebrating
        }

        curr.sprayCanAlpha = lerp(curr.sprayCanAlpha, targetSprayCan, speed: 8.0)
        curr.stoolAlpha = lerp(curr.stoolAlpha, targetStool, speed: 6.5)

        curr.dustAlpha = lerp(curr.dustAlpha, targetDust, speed: 6.0)
        if target.activity == .wandering && !target.isSleeping {
            curr.lastDustFacingRight = target.gaze.width >= 0
        }

        curr.zzzAlpha = lerp(curr.zzzAlpha, targetZzz, speed: 4.5)
        curr.hungerAlpha = lerp(curr.hungerAlpha, targetHunger, speed: 5.5)
        curr.lowBatteryAlpha = lerp(curr.lowBatteryAlpha, targetLowBattery, speed: 5.5)
        curr.musicAlpha = lerp(curr.musicAlpha, targetMusic, speed: 5.5)

        curr.bedtimeWordAlpha = lerp(curr.bedtimeWordAlpha, targetWord, speed: 6.5)
        if let word = target.bedtimeWord {
            curr.lastBedtimeWord = word
        }

        state = curr
        return curr
    }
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

    // Autonomous scenario loop state (never persisted on every frame)
    @State private var sceneActivity: PetActivity = .idle
    @State private var sceneStartDate: Date = Date()
    @State private var sceneDuration: TimeInterval = 11.0
    @State private var userOverrideUntil: Date = .distantPast
    @State private var lastWidgetReloadAt: Date = .distantPast
    @State private var currentSnapshotDate: Date = PetStore.now
    @State private var lastKnownLowBattery: Bool = false
    @State private var lastKnownMusicPlaying: Bool = false
    @State private var islandActive: Bool = PetIslandManager.isActive
    @State private var isTogglingIsland: Bool = false
    @State private var motionSmoother = RoomMotionSmoother()

    private let sceneScheduler = Timer.publish(every: 0.5, on: .main, in: .common).autoconnect()
    private let lightHaptic = UIImpactFeedbackGenerator(style: .light)
    private let softHaptic = UIImpactFeedbackGenerator(style: .soft)

    private var currentSnap: PetSnapshot {
        pet.evaluated(at: currentSnapshotDate)
    }

    var body: some View {
        let snap = currentSnap

        ZStack {
            LinearGradient(
                colors: [Color(hex: 0x0E0F14), Color(hex: 0x171922), Color(hex: 0x111218)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 12) {
                headerBar(snap: snap)
                    .padding(.horizontal, 18)
                    .padding(.top, 8)

                interactiveRoom(snap: snap)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.horizontal, 16)

                controlPanel(snap: snap)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 10)
            }

            if let toast = toastText {
                VStack {
                    Text(toast)
                        .font(PetFont.bubble)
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
            currentSnapshotDate = PetStore.now
            #if canImport(UIKit)
            UIDevice.current.isBatteryMonitoringEnabled = true
            syncBatteryFromDevice(reloadIfThresholdCrossed: false)
            #endif
            #if canImport(AVFoundation) && os(iOS)
            try? AVAudioSession.sharedInstance().setCategory(.ambient, options: .mixWithOthers)
            syncMusicFromDevice(reloadIfChanged: false)
            #endif
            lastKnownLowBattery = currentSnap.isLowBattery
            lastKnownMusicPlaying = currentSnap.isMusicPlaying
            islandActive = PetIslandManager.isActive
            PetIslandManager.updateIfActive(from: pet)
            #if canImport(AppIntents) && os(iOS)
            syncFocusFilterFromSystem()
            #endif
            syncIdleGaze()
            pickNextAutonomousScene(initial: true)
            lightHaptic.prepare()
            softHaptic.prepare()
        }
        .onReceive(NotificationCenter.default.publisher(for: .petStateDidChange)) { _ in
            let loaded = PetStore.load()
            if loaded != pet {
                pet = loaded
            }
            currentSnapshotDate = PetStore.now
            islandActive = PetIslandManager.isActive
        }
        #if canImport(UIKit)
        .onReceive(NotificationCenter.default.publisher(for: UIDevice.batteryLevelDidChangeNotification)) { _ in
            syncBatteryFromDevice(reloadIfThresholdCrossed: true)
        }
        .onReceive(NotificationCenter.default.publisher(for: UIDevice.batteryStateDidChangeNotification)) { _ in
            syncBatteryFromDevice(reloadIfThresholdCrossed: true)
        }
        #endif
        #if canImport(AVFoundation) && os(iOS)
        .onReceive(NotificationCenter.default.publisher(for: AVAudioSession.silenceSecondaryAudioHintNotification)) { _ in
            syncMusicFromDevice(reloadIfChanged: true)
        }
        #endif
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                pet = PetStore.load()
                currentSnapshotDate = PetStore.now
                islandActive = PetIslandManager.isActive
                #if canImport(UIKit)
                syncBatteryFromDevice(reloadIfThresholdCrossed: true)
                #endif
                #if canImport(AVFoundation) && os(iOS)
                syncMusicFromDevice(reloadIfChanged: true)
                #endif
                #if canImport(AppIntents) && os(iOS)
                syncFocusFilterFromSystem()
                #endif
                if !isDragging { syncIdleGaze() }
            }
        }
        .onReceive(sceneScheduler) { realNow in
            currentSnapshotDate = PetStore.now
            #if canImport(AVFoundation) && os(iOS)
            syncMusicFromDevice(reloadIfChanged: true)
            #endif
            if let forced = pet.debugForcedActivity {
                if sceneActivity != forced {
                    sceneActivity = forced
                    sceneStartDate = realNow
                    sceneDuration = duration(for: forced)
                }
                return
            }
            if !isDragging && realNow >= userOverrideUntil && !currentSnap.isSleeping {
                if realNow.timeIntervalSince(sceneStartDate) >= sceneDuration {
                    pickNextAutonomousScene(initial: false)
                }
            }
        }
    }

    // MARK: - Header

    private func headerBar(snap: PetSnapshot) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("круглы круг")
                    .font(PetFont.appTitle)
                    .foregroundStyle(Color.white)
                Text(subtitleText(snap: snap))
                    .font(PetFont.appSubtitle)
                    .foregroundStyle(
                        (snap.isMusicPlaying && !snap.isSleeping)
                            ? Color(hex: 0xC084FC).opacity(0.95)
                            : ((snap.isLowBattery && !snap.isSleeping)
                                ? Color(hex: 0xFB7185).opacity(0.92)
                                : (snap.hungerStage.needsFood
                                    ? Color(hex: 0xFBBF24).opacity(0.92)
                                    : Color.white.opacity(0.55)))
                    )
                    .lineLimit(1)
            }
            Spacer()
            Button {
                guard !isTogglingIsland else { return }
                isTogglingIsland = true
                Task { @MainActor in
                    defer { isTogglingIsland = false }
                    let res = await PetIslandManager.toggleAsync(from: pet)
                    islandActive = res.active
                    lightHaptic.impactOccurred()
                    WidgetCenter.shared.reloadAllTimelines()
                    showToast(res.message)
                }
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: islandActive ? "capsule.fill" : "capsule")
                        .font(.system(size: 10.5, weight: .semibold))
                    Text("Остров")
                        .font(PetFont.statLabel)
                }
                .foregroundStyle(islandActive ? Color(hex: 0x091018) : Color.white.opacity(0.84))
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(
                    islandActive ? Color(hex: 0xC084FC) : Color.white.opacity(0.08),
                    in: Capsule()
                )
            }
            .buttonStyle(.plain)
        }
    }

    private func subtitleText(snap: PetSnapshot) -> String {
        if isDragging { return "следит за пальцем" }
        if snap.isSleeping && snap.sleepReason == .focus { return "режим сна · можно разбудить" }
        if snap.isSleeping && snap.sleepReason == .hungry { return "спит от голода · покорми" }
        if snap.isSleeping { return "спит zzz" }
        if snap.focusMode == .sleep { return "режим сна · не спит" }
        if pet.focusMode != .sleep, let wakeStarted = pet.focusWakeStartedAt {
            let wakeElapsed = currentSnapshotDate.timeIntervalSince(wakeStarted)
            if wakeElapsed >= 0 && wakeElapsed < 2.35 { return "просыпается · зевает" }
            if wakeElapsed >= 2.35 && wakeElapsed < 4.60 { return "закручивает лампочку" }
            if wakeElapsed >= 4.60 && wakeElapsed < 6.40 { return "включил свет!" }
        }
        if snap.isMusicPlaying { return "танцует под музыку ♪" }
        if snap.isLowBattery { return "грустит · заряд \(snap.batteryPercent ?? 15)%" }
        if snap.hungerStage == .starving { return "очень голоден · дай покушать" }
        if snap.hungerStage == .hungry { return "хочет кушать" }
        if let forced = pet.debugForcedActivity { return forced.displayLabel }
        if Date() < userOverrideUntil { return "води пальцем или погладь" }
        return sceneActivity.displayLabel
    }

    // MARK: - Interactive Living Room

    private func interactiveRoom(snap: PetSnapshot) -> some View {
        GeometryReader { geo in
            let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
            let blobSize = min(geo.size.width * 0.50, geo.size.height * 0.55, 198)

            TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: scenePhase != .active)) { timeline in
                let realNow = timeline.date
                let rawFrame = evaluateFrame(snap: snap, realNow: realNow, roomSize: geo.size)
                let timePhase = realNow.timeIntervalSinceReferenceDate
                let bodyPalette = rawFrame.overridePalette ?? ResolvedPalette.resolve(base: pet.palette, focusMode: pet.focusMode)
                let rawSleepBlack = (snap.focusMode == .sleep || rawFrame.overridePalette?.isFlat == true) && !rawFrame.roomLightOn
                let s = motionSmoother.advance(
                    to: rawFrame,
                    realNow: realNow,
                    isDragging: isDragging,
                    isSleepBlackRoom: rawSleepBlack
                )

                ZStack {
                    // Base Dark Liquid Glass room with smooth crossfade into pitch-black Sleep Focus room
                    RoundedRectangle(cornerRadius: 32, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color(hex: 0x262831), Color(hex: 0x14151B)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 32, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [Color(hex: 0x05050A), Color.black],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .opacity(s.sleepBlackAlpha)
                        )
                        .overlay(
                            RadialGradient(
                                colors: [Color.white.opacity(0.08), Color.clear],
                                center: .center,
                                startRadius: 10,
                                endRadius: max(geo.size.width, geo.size.height) * 0.62
                            )
                            .opacity(1.0 - s.sleepBlackAlpha)
                            .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
                        )
                        .overlay(
                            RadialGradient(
                                colors: [Color(hex: 0xFDE68A).opacity(0.24), Color.clear],
                                center: UnitPoint(x: 0.5, y: 0.18),
                                startRadius: 10,
                                endRadius: max(geo.size.width, geo.size.height) * 0.62
                            )
                            .opacity(s.bulbGlowAlpha)
                            .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 32, style: .continuous)
                                .stroke(Color.white.opacity(0.14), lineWidth: 1)
                        )

                    // Smooth darkness overlay when the lightbulb is unscrewed
                    RoundedRectangle(cornerRadius: 32, style: .continuous)
                        .fill(Color.black.opacity(s.darknessAlpha))
                        .allowsHitTesting(false)

                    // Ceiling lightbulb scene prop (smoothly pulls down & retracts)
                    if s.bulbPull > 0.01 {
                        VStack {
                            LightbulbPropView(
                                isOn: s.lastBulbOn,
                                pullProgress: s.bulbPull,
                                swayDegrees: s.bulbSway,
                                compact: false
                            )
                            Spacer()
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
                        .allowsHitTesting(false)
                    }

                    // Fishing puddle + bucket + rod scene prop
                    if s.fishingAlpha > 0.01 {
                        FishingPropView(
                            bobberPhase: timePhase * 3.1,
                            hasBite: s.lastFishingHasBite,
                            pose: s.lastFishingPose,
                            compact: false
                        )
                        .scaleEffect(0.88 + 0.12 * s.fishingAlpha)
                        .opacity(s.fishingAlpha)
                        .position(x: center.x + 8, y: center.y + 8)
                        .allowsHitTesting(false)
                    }

                    // Graffiti wall tag ("лох") on the upper wall BEHIND the character
                    if s.graffitiWallAlpha > 0.01 {
                        GraffitiWallTagView(
                            progress: s.lastGraffitiProgress,
                            sprayPhase: timePhase,
                            celebrating: s.lastGraffitiCelebrating,
                            compact: false
                        )
                        .opacity(s.graffitiWallAlpha)
                        .position(x: center.x, y: max(68, geo.size.height * 0.23))
                        .allowsHitTesting(false)
                    }

                    // Wooden stool BEHIND the character for Sleep Focus bedtime/wake-up animation
                    if s.stoolAlpha > 0.01 {
                        StoolPropView(compact: false)
                            .scaleEffect(0.92 + 0.08 * s.stoolAlpha, anchor: .bottom)
                            .opacity(s.stoolAlpha)
                            .position(x: center.x, y: center.y + blobSize * 0.42)
                            .allowsHitTesting(false)
                    }

                    // Walking dust trail behind blob when wandering
                    if s.dustAlpha > 0.01 {
                        WalkingDustView(facingRight: s.lastDustFacingRight, compact: false)
                            .opacity(s.dustAlpha)
                            .position(
                                x: center.x + s.shift.width,
                                y: center.y + s.shift.height
                            )
                            .allowsHitTesting(false)
                    }

                    // Rhythmic beat ring & floating musical notes while dancing to music
                    if s.musicAlpha > 0.01 {
                        MusicDancePropView(phase: timePhase, compact: false)
                            .scaleEffect(0.85 + 0.15 * s.musicAlpha)
                            .opacity(s.musicAlpha)
                            .position(
                                x: center.x + s.shift.width,
                                y: center.y + s.shift.height
                            )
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

                    // Main live character
                    BlobCharacterView(
                        palette: pet.palette,
                        mood: s.mood,
                        gazeOffset: s.gaze,
                        headTiltDegrees: s.tilt,
                        isSleeping: s.isSleeping,
                        showTear: pet.showTear,
                        size: blobSize,
                        skin: pet.skin,
                        isBlinking: s.isBlinking,
                        inDarkness: s.darknessAlpha > 0.35 && !bodyPalette.isFlat,
                        resolvedPalette: bodyPalette
                    )
                    .scaleEffect(x: bounceScale * s.squashX, y: bounceScale * s.squashY)
                    .offset(s.shift)
                    .position(center)
                    .allowsHitTesting(false)

                    // Spray can IN FRONT of character while spraying "лох"
                    if s.sprayCanAlpha > 0.01 {
                        SprayCanPropView(
                            isSpraying: true,
                            sprayPhase: timePhase,
                            compact: false
                        )
                        .scaleEffect(0.78 + 0.22 * s.sprayCanAlpha)
                        .opacity(s.sprayCanAlpha)
                        .position(
                            x: center.x + s.shift.width + blobSize * 0.34,
                            y: center.y + s.shift.height - blobSize * 0.22 + CGFloat(sin(timePhase * 12.0) * 6.0)
                        )
                        .allowsHitTesting(false)
                    }

                    // Brief "спок" pill strictly during Sleep Focus bedtime animation
                    if s.bedtimeWordAlpha > 0.01 && !s.lastBedtimeWord.isEmpty {
                        Text(s.lastBedtimeWord)
                            .font(PetFont.bubble)
                            .foregroundStyle(Color.white.opacity(0.95))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 6)
                            .background(Color.white.opacity(0.14), in: Capsule())
                            .overlay(Capsule().stroke(Color.white.opacity(0.22), lineWidth: 0.9))
                            .scaleEffect(0.88 + 0.12 * s.bedtimeWordAlpha)
                            .opacity(s.bedtimeWordAlpha)
                            .position(
                                x: center.x + s.shift.width + blobSize * 0.42,
                                y: center.y + s.shift.height - blobSize * 0.46
                            )
                            .allowsHitTesting(false)
                    }

                    // Sleeping Zzz glyphs
                    if s.zzzAlpha > 0.01 {
                        SleepZzzView(
                            phase: timePhase,
                            hungrySleep: snap.sleepReason == .hungry,
                            compact: false
                        )
                        .scaleEffect(0.86 + 0.14 * s.zzzAlpha)
                        .opacity(s.zzzAlpha)
                        .position(
                            x: center.x + s.shift.width + blobSize * 0.36,
                            y: center.y + s.shift.height - blobSize * 0.32
                        )
                        .allowsHitTesting(false)
                    }

                    // Hungry thought bubble with pixel fish
                    if s.hungerAlpha > 0.01 {
                        HungerCravingView(
                            phase: timePhase,
                            urgent: snap.hungerStage == .starving,
                            compact: false
                        )
                        .scaleEffect(0.86 + 0.14 * s.hungerAlpha)
                        .opacity(s.hungerAlpha)
                        .position(
                            x: center.x + s.shift.width - blobSize * 0.44,
                            y: center.y + s.shift.height - blobSize * 0.38
                        )
                        .allowsHitTesting(false)
                    }

                    // Low-battery thought bubble (< 20%, not charging)
                    if s.lowBatteryAlpha > 0.01 {
                        LowBatteryPropView(
                            percent: snap.batteryPercent,
                            phase: timePhase,
                            compact: false
                        )
                        .scaleEffect(0.86 + 0.14 * s.lowBatteryAlpha)
                        .opacity(s.lowBatteryAlpha)
                        .position(
                            x: center.x + s.shift.width + blobSize * 0.44,
                            y: center.y + s.shift.height - blobSize * 0.38
                        )
                        .allowsHitTesting(false)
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
                            interruptAutonomousScene()

                            if !isDragging {
                                isDragging = true
                                dragStartPoint = loc
                                dragStartTime = Date()
                                lastDragPoint = loc
                            }

                            let dx = (loc.x - center.x) / max(1, geo.size.width * 0.42)
                            let dy = (loc.y - center.y) / max(1, geo.size.height * 0.42)
                            let nx = max(-1, min(1, dx))
                            let ny = max(-1, min(1, dy))

                            withAnimation(.interactiveSpring(response: 0.14, dampingFraction: 0.78)) {
                                liveGaze = CGSize(width: nx, height: ny)
                                liveTilt = Double(nx * 8.5)
                                liveShift = CGSize(width: nx * 18, height: ny * 12)
                            }

                            let distFromCenter = hypot(loc.x - center.x, loc.y - center.y)
                            if let prev = lastDragPoint, distFromCenter < blobSize * 0.62 {
                                petRubDistance += hypot(loc.x - prev.x, loc.y - prev.y)
                                if petRubDistance > 52 {
                                    petRubDistance = 0
                                    pet = PetStore.petFromApp(moodBoost: 4)
                                    currentSnapshotDate = PetStore.now
                                    softHaptic.impactOccurred()
                                    spawnHeart(near: CGPoint(x: loc.x, y: loc.y - 24))
                                    triggerBounce()
                                    reloadWidgetsDebounced(minInterval: 3.0)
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
                                currentSnapshotDate = PetStore.now
                            }
                            WidgetCenter.shared.reloadAllTimelines()
                            lastWidgetReloadAt = Date()

                            isDragging = false
                            touchPoint = nil
                            lastDragPoint = nil
                            dragStartPoint = nil
                            dragStartTime = nil
                            petRubDistance = 0
                            interruptAutonomousScene()
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.72)) {
                                syncIdleGaze()
                            }
                        }
                )
            }
        }
    }

    // MARK: - Live Frame Evaluation (Pure, zero UserDefaults writes)

    private func evaluateFrame(snap: PetSnapshot, realNow: Date, roomSize: CGSize) -> LiveSceneFrame {
        let absT = realNow.timeIntervalSinceReferenceDate
        let breath = CGFloat(sin(absT * 2.1) * 0.018)
        let blinkCycle = absT.truncatingRemainder(dividingBy: 3.9)
        let autoBlink = blinkCycle > 3.74 && blinkCycle < 3.88

        // Sleep Focus bedtime sequence: climb onto stool -> unscrew lightbulb -> flat midnight-blue + "спок" -> sleep
        if pet.focusMode == .sleep && !pet.focusSleepDismissed && !isDragging {
            let simNow = realNow.addingTimeInterval(PetStore.debugTimeOffset)
            let bedElapsed = pet.focusSleepStartedAt.map { max(0, simNow.timeIntervalSince($0)) } ?? 99.0
            let flatSleepPalette = ResolvedPalette.resolve(base: pet.palette, focusMode: .sleep)
            let normalPalette = ResolvedPalette.from(pet.palette)

            if bedElapsed < 1.4 {
                let p = bedElapsed / 1.4
                let hopArc = sin(p * .pi) * 26.0
                return LiveSceneFrame(
                    activity: .lightbulb,
                    mood: .focused,
                    gaze: CGSize(width: 0, height: -0.92),
                    tilt: sin(p * .pi * 2) * 5.0,
                    shift: CGSize(width: 0, height: CGFloat(24 - p * 60 - hopArc)),
                    roomLightOn: true,
                    bulbPull: CGFloat(min(1.0, p * 1.2)),
                    bulbSway: sin(bedElapsed * 3.0) * 4.0,
                    fishingHasBite: false,
                    showFishingProp: false,
                    showLightbulbProp: true,
                    showStoolProp: true,
                    stoolOpacity: 1.0,
                    bedtimeWord: nil,
                    overridePalette: normalPalette,
                    showSleepZzz: false,
                    showHungerCraving: false,
                    squashX: 1.0 - breath,
                    squashY: 1.0 + breath,
                    isBlinking: false,
                    isSleeping: false
                )
            } else if bedElapsed < 3.0 {
                let twist = bedElapsed - 1.4
                let lightOn = bedElapsed < 2.35
                return LiveSceneFrame(
                    activity: .lightbulb,
                    mood: lightOn ? .focused : .surprised,
                    gaze: CGSize(width: 0, height: -0.95),
                    tilt: sin(twist * 16.0) * 10.0,
                    shift: CGSize(width: 0, height: -36 + CGFloat(sin(twist * 12.0) * 3.5)),
                    roomLightOn: lightOn,
                    bulbPull: 1.0,
                    bulbSway: sin(twist * 16.0) * 13.0,
                    fishingHasBite: false,
                    showFishingProp: false,
                    showLightbulbProp: true,
                    showStoolProp: true,
                    stoolOpacity: 1.0,
                    bedtimeWord: nil,
                    overridePalette: lightOn ? normalPalette : flatSleepPalette,
                    showSleepZzz: false,
                    showHungerCraving: false,
                    squashX: 1.0 - breath,
                    squashY: 1.0 + breath,
                    isBlinking: false,
                    isSleeping: false
                )
            } else if bedElapsed < 4.6 {
                let p = (bedElapsed - 3.0) / 1.6
                let hopArc = sin(p * .pi) * 20.0
                return LiveSceneFrame(
                    activity: .sleeping,
                    mood: .sleepy,
                    gaze: GazeZone.center.offset,
                    tilt: -4.0 * p,
                    shift: CGSize(width: 0, height: CGFloat(-36 + p * 46 - hopArc)),
                    roomLightOn: false,
                    bulbPull: CGFloat(max(0.0, 1.0 - p)),
                    bulbSway: 0,
                    fishingHasBite: false,
                    showFishingProp: false,
                    showLightbulbProp: p < 0.8,
                    showStoolProp: p < 0.9,
                    stoolOpacity: max(0.0, 1.0 - p * 1.15),
                    bedtimeWord: "спок",
                    overridePalette: flatSleepPalette,
                    showSleepZzz: false,
                    showHungerCraving: false,
                    squashX: 1.0 - breath,
                    squashY: 1.0 + breath,
                    isBlinking: false,
                    isSleeping: false
                )
            } else {
                let slowBreath = CGFloat(sin(absT * 1.15) * 0.022)
                return LiveSceneFrame(
                    activity: .sleeping,
                    mood: .sleepy,
                    gaze: GazeZone.bottom.offset,
                    tilt: -5.0,
                    shift: CGSize(width: 0, height: 10),
                    roomLightOn: false,
                    bulbPull: 0,
                    bulbSway: 0,
                    fishingHasBite: false,
                    showFishingProp: false,
                    showLightbulbProp: false,
                    showStoolProp: false,
                    stoolOpacity: 0,
                    bedtimeWord: bedElapsed < 6.0 ? "спок" : nil,
                    overridePalette: flatSleepPalette,
                    showSleepZzz: true,
                    showHungerCraving: false,
                    squashX: 1.0 + slowBreath,
                    squashY: 1.0 - slowBreath,
                    isBlinking: false,
                    isSleeping: true
                )
            }
        }

        // Reverse Sleep Focus wake-up sequence: open eyes -> yawn -> climb stool -> screw in lightbulb -> light on
        if pet.focusMode != .sleep && !isDragging,
           let wakeStarted = pet.focusWakeStartedAt {
            let simNow = realNow.addingTimeInterval(PetStore.debugTimeOffset)
            let wakeElapsed = simNow.timeIntervalSince(wakeStarted)
            if wakeElapsed >= 0 && wakeElapsed < 6.4 {
                let flatSleepPalette = ResolvedPalette.resolve(base: pet.palette, focusMode: .sleep)
                let targetPalette = ResolvedPalette.resolve(base: pet.palette, focusMode: pet.focusMode)

                if wakeElapsed < 0.85 {
                    let p = wakeElapsed / 0.85
                    let blinkNow = wakeElapsed < 0.22 || (wakeElapsed > 0.45 && wakeElapsed < 0.58)
                    return LiveSceneFrame(
                        activity: .idle,
                        mood: .curious,
                        gaze: GazeZone.center.offset,
                        tilt: -4.0 * (1.0 - p),
                        shift: CGSize(width: 0, height: 10 - CGFloat(p * 4.0)),
                        roomLightOn: false,
                        bulbPull: 0,
                        bulbSway: 0,
                        fishingHasBite: false,
                        showFishingProp: false,
                        showLightbulbProp: false,
                        showStoolProp: false,
                        stoolOpacity: 0,
                        bedtimeWord: nil,
                        overridePalette: flatSleepPalette,
                        showSleepZzz: false,
                        showHungerCraving: false,
                        squashX: 1.0 - breath,
                        squashY: 1.0 + breath,
                        isBlinking: blinkNow,
                        isSleeping: false
                    )
                } else if wakeElapsed < 2.35 {
                    let p = (wakeElapsed - 0.85) / 1.5
                    let yawnCurve = sin(p * .pi)
                    let showPrepProps = p > 0.65
                    let prepOpacity = showPrepProps ? (p - 0.65) / 0.35 : 0.0
                    return LiveSceneFrame(
                        activity: .idle,
                        mood: .yawning,
                        gaze: CGSize(width: 0, height: -0.25 * yawnCurve),
                        tilt: -5.0 * yawnCurve,
                        shift: CGSize(width: 0, height: 6 - CGFloat(yawnCurve * 6.0)),
                        roomLightOn: false,
                        bulbPull: CGFloat(prepOpacity * 0.4),
                        bulbSway: sin(wakeElapsed * 2.4) * 2.0,
                        fishingHasBite: false,
                        showFishingProp: false,
                        showLightbulbProp: showPrepProps,
                        showStoolProp: showPrepProps,
                        stoolOpacity: prepOpacity,
                        bedtimeWord: nil,
                        overridePalette: flatSleepPalette,
                        showSleepZzz: false,
                        showHungerCraving: false,
                        squashX: 1.0 - CGFloat(yawnCurve * 0.07),
                        squashY: 1.0 + CGFloat(yawnCurve * 0.10),
                        isBlinking: false,
                        isSleeping: false
                    )
                } else if wakeElapsed < 3.75 {
                    let p = (wakeElapsed - 2.35) / 1.4
                    let hopArc = sin(p * .pi) * 26.0
                    return LiveSceneFrame(
                        activity: .lightbulb,
                        mood: .focused,
                        gaze: CGSize(width: 0, height: -0.92),
                        tilt: sin(p * .pi * 2) * 5.0,
                        shift: CGSize(width: 0, height: CGFloat(6 - p * 42 - hopArc)),
                        roomLightOn: false,
                        bulbPull: CGFloat(min(1.0, 0.4 + p * 0.6)),
                        bulbSway: sin(wakeElapsed * 3.0) * 4.0,
                        fishingHasBite: false,
                        showFishingProp: false,
                        showLightbulbProp: true,
                        showStoolProp: true,
                        stoolOpacity: 1.0,
                        bedtimeWord: nil,
                        overridePalette: flatSleepPalette,
                        showSleepZzz: false,
                        showHungerCraving: false,
                        squashX: 1.0 - breath,
                        squashY: 1.0 + breath,
                        isBlinking: false,
                        isSleeping: false
                    )
                } else if wakeElapsed < 5.25 {
                    let twist = wakeElapsed - 3.75
                    let lightOn = wakeElapsed >= 4.60
                    return LiveSceneFrame(
                        activity: .lightbulb,
                        mood: lightOn ? .happy : .focused,
                        gaze: CGSize(width: 0, height: -0.95),
                        tilt: sin(twist * 16.0) * 10.0,
                        shift: CGSize(width: 0, height: -36 + CGFloat(sin(twist * 12.0) * 3.5)),
                        roomLightOn: lightOn,
                        bulbPull: 1.0,
                        bulbSway: sin(twist * 16.0) * 13.0,
                        fishingHasBite: false,
                        showFishingProp: false,
                        showLightbulbProp: true,
                        showStoolProp: true,
                        stoolOpacity: 1.0,
                        bedtimeWord: nil,
                        overridePalette: lightOn ? targetPalette : flatSleepPalette,
                        showSleepZzz: false,
                        showHungerCraving: false,
                        squashX: 1.0 - breath,
                        squashY: 1.0 + breath,
                        isBlinking: false,
                        isSleeping: false
                    )
                } else {
                    let p = (wakeElapsed - 5.25) / 1.15
                    let hopArc = sin(p * .pi) * 22.0
                    return LiveSceneFrame(
                        activity: .lightbulb,
                        mood: .happy,
                        gaze: .zero,
                        tilt: sin(p * .pi) * 6.0,
                        shift: CGSize(width: 0, height: CGFloat(-36 + p * 36 - hopArc)),
                        roomLightOn: true,
                        bulbPull: CGFloat(max(0.0, 1.0 - p)),
                        bulbSway: 0,
                        fishingHasBite: false,
                        showFishingProp: false,
                        showLightbulbProp: p < 0.85,
                        showStoolProp: p < 0.85,
                        stoolOpacity: max(0.0, 1.0 - p * 1.2),
                        bedtimeWord: nil,
                        overridePalette: targetPalette,
                        showSleepZzz: false,
                        showHungerCraving: false,
                        squashX: 1.0 - breath,
                        squashY: 1.0 + breath,
                        isBlinking: false,
                        isSleeping: false
                    )
                }
            }
        }

        // Active user interaction or short post-touch hold always wins immediately
        if isDragging || realNow < userOverrideUntil {
            return LiveSceneFrame(
                activity: snap.isSleeping ? .sleeping : .idle,
                mood: isDragging ? (snap.isSleeping ? .curious : pet.mood) : snap.mood,
                gaze: liveGaze,
                tilt: liveTilt,
                shift: liveShift,
                roomLightOn: true,
                bulbPull: 0,
                bulbSway: 0,
                fishingHasBite: false,
                showFishingProp: false,
                showLightbulbProp: false,
                showSleepZzz: snap.isSleeping && !isDragging,
                showHungerCraving: snap.hungerStage.needsFood && !snap.isSleeping,
                squashX: 1.0 - breath,
                squashY: 1.0 + breath,
                isBlinking: autoBlink && !isDragging,
                isSleeping: snap.isSleeping && !isDragging
            )
        }

        if snap.isSleeping {
            let slowBreath = CGFloat(sin(absT * 1.15) * 0.028)
            return LiveSceneFrame(
                activity: .sleeping,
                mood: .sleepy,
                gaze: GazeZone.bottom.offset,
                tilt: -5.0,
                shift: CGSize(width: 0, height: 6),
                roomLightOn: true,
                bulbPull: 0,
                bulbSway: 0,
                fishingHasBite: false,
                showFishingProp: false,
                showLightbulbProp: false,
                showSleepZzz: true,
                showHungerCraving: snap.sleepReason == .hungry,
                squashX: 1.0 + slowBreath,
                squashY: 1.0 - slowBreath,
                isBlinking: false,
                isSleeping: true
            )
        }

        if snap.activity == .eating {
            let chew = CGFloat(abs(sin(absT * 10.5)) * 0.06)
            return LiveSceneFrame(
                activity: .eating,
                mood: .nom,
                gaze: .zero,
                tilt: sin(absT * 8.0) * 4.0,
                shift: CGSize(width: 0, height: -chew * 40),
                roomLightOn: true,
                bulbPull: 0,
                bulbSway: 0,
                fishingHasBite: false,
                showFishingProp: false,
                showLightbulbProp: false,
                showSleepZzz: false,
                showHungerCraving: false,
                squashX: 1.0 + chew,
                squashY: 1.0 - chew * 0.8,
                isBlinking: false,
                isSleeping: false
            )
        }

        if snap.isMusicPlaying && !snap.isSleeping && pet.debugForcedActivity == nil {
            let beatPhase = absT * 6.4
            let bounce = CGFloat(abs(sin(beatPhase)))
            let sway = sin(beatPhase * 0.5)
            let maxX = min(roomSize.width * 0.14, 42)
            return LiveSceneFrame(
                activity: .dancing,
                mood: .happy,
                gaze: CGSize(width: CGFloat(sway) * 0.65, height: -0.22 - bounce * 0.25),
                tilt: sway * 14.0 + sin(beatPhase) * 4.0,
                shift: CGSize(width: CGFloat(sway) * maxX, height: 12 - bounce * 24),
                roomLightOn: true,
                bulbPull: 0,
                bulbSway: 0,
                fishingHasBite: false,
                showFishingProp: false,
                showLightbulbProp: false,
                showSleepZzz: false,
                showHungerCraving: snap.hungerStage.needsFood,
                showMusicProp: true,
                squashX: 1.0 + (1.0 - bounce) * 0.08 - bounce * 0.05,
                squashY: 1.0 - (1.0 - bounce) * 0.07 + bounce * 0.08,
                isBlinking: false,
                isSleeping: false
            )
        }

        if snap.isLowBattery && !snap.isSleeping && pet.debugForcedActivity == nil {
            let sadBreath = CGFloat(sin(absT * 1.15) * 0.015)
            return LiveSceneFrame(
                activity: .lowBattery,
                mood: .sad,
                gaze: CGSize(width: -0.25, height: 0.72),
                tilt: -7.0,
                shift: CGSize(width: 0, height: 14),
                roomLightOn: true,
                bulbPull: 0,
                bulbSway: 0,
                fishingHasBite: false,
                showFishingProp: false,
                showLightbulbProp: false,
                showSleepZzz: false,
                showHungerCraving: snap.hungerStage.needsFood,
                showLowBatteryProp: true,
                squashX: 1.0 + sadBreath,
                squashY: 1.0 - sadBreath,
                isBlinking: autoBlink,
                isSleeping: false
            )
        }

        let activeMode: PetActivity
        if let forced = pet.debugForcedActivity {
            activeMode = forced
        } else if snap.hungerStage == .starving {
            activeMode = .beggingFood
        } else {
            activeMode = sceneActivity
        }

        let elapsed = max(0, realNow.timeIntervalSince(sceneStartDate))

        switch activeMode {
        case .lightbulb:
            let loopT = elapsed.truncatingRemainder(dividingBy: 11.0)
            let pull: CGFloat
            let roomLightOn: Bool
            let sway: Double
            let hopY: CGFloat
            let gaze: CGSize
            let mood: PetMood

            if loopT < 2.2 {
                let p = loopT / 2.2
                pull = CGFloat(p)
                roomLightOn = true
                sway = sin(loopT * 3.0) * 5.0
                hopY = -CGFloat(max(0, sin(p * .pi)) * 22)
                gaze = CGSize(width: 0, height: -0.9)
                mood = .focused
            } else if loopT < 3.3 {
                pull = 1.0
                roomLightOn = loopT < 2.9
                sway = sin((loopT - 2.2) * 18.0) * 13.0
                hopY = -18 + CGFloat(sin((loopT - 2.2) * 14.0) * 5.0)
                gaze = CGSize(width: 0, height: -0.95)
                mood = roomLightOn ? .focused : .surprised
            } else if loopT < 7.4 {
                pull = 1.0
                roomLightOn = false
                sway = sin((loopT - 3.3) * 1.6) * 4.0
                hopY = 4
                let lookX = sin((loopT - 3.3) * 1.9) * 0.9
                gaze = CGSize(width: lookX, height: -0.1)
                mood = .curious
            } else if loopT < 9.0 {
                pull = 1.0
                roomLightOn = loopT > 8.25
                sway = sin((loopT - 7.4) * 16.0) * 11.0
                hopY = -18 + CGFloat(sin((loopT - 7.4) * 12.0) * 5.0)
                gaze = CGSize(width: 0, height: -0.9)
                mood = roomLightOn ? .happy : .focused
            } else {
                let p = (loopT - 9.0) / 2.0
                pull = CGFloat(max(0.0, 1.0 - p))
                roomLightOn = true
                sway = sin(loopT * 2.4) * 3.0
                hopY = 0
                gaze = .zero
                mood = .happy
            }

            return LiveSceneFrame(
                activity: .lightbulb,
                mood: mood,
                gaze: gaze,
                tilt: sin(loopT * 1.4) * 5.0,
                shift: CGSize(width: 0, height: hopY),
                roomLightOn: roomLightOn,
                bulbPull: pull,
                bulbSway: sway,
                fishingHasBite: false,
                showFishingProp: false,
                showLightbulbProp: pull > 0.02,
                showSleepZzz: false,
                showHungerCraving: snap.hungerStage.needsFood,
                squashX: 1.0 - breath,
                squashY: 1.0 + breath,
                isBlinking: autoBlink && roomLightOn,
                isSleeping: false
            )

        case .fishing:
            func smoothstep(_ t: Double) -> CGFloat {
                let c = max(0.0, min(1.0, t))
                return CGFloat(c * c * (3.0 - 2.0 * c))
            }

            let loopT = elapsed.truncatingRemainder(dividingBy: 16.0)
            let fishX = -min(roomSize.width * 0.14, 46)
            var showProp = true
            var xOffset: CGFloat = fishX
            var yOffset: CGFloat = 6
            var gaze: CGSize = .zero
            var mood: PetMood = .focused
            var tilt: Double = 0
            var pose = FishingScenePose()
            var hasBite = false

            if loopT < 2.2 {
                // Walk up to the resting rod
                let e = smoothstep(loopT / 2.2)
                xOffset = 16 * (1 - e) + fishX * e
                yOffset = -CGFloat(abs(sin(Double(e) * .pi * 4)) * 9) + 6 * e
                mood = .curious
                gaze = CGSize(width: -0.75, height: 0.55)
                tilt = -6.0 * (1 - Double(e))
                pose = FishingScenePose(rodPickup: 0, lineDrop: 0, hasBite: false, reelProgress: 0, tossProgress: 0, fishInBucket: false, bucketSplash: 0)
            } else if loopT < 3.6 {
                // Dip to grab & lift the rod, then cast line into puddle
                let p = (loopT - 2.2) / 1.4
                let pickup = smoothstep(p)
                let drop = smoothstep((loopT - 2.8) / 0.8)
                xOffset = fishX
                yOffset = 6 + CGFloat(sin(p * .pi) * 8)
                mood = .focused
                gaze = CGSize(width: -0.5 + pickup * 1.35, height: 0.55)
                tilt = -4.0 + Double(pickup) * 8.5
                pose = FishingScenePose(rodPickup: pickup, lineDrop: drop, hasBite: false, reelProgress: 0, tossProgress: 0, fishInBucket: false, bucketSplash: 0)
            } else if loopT < 6.6 {
                // Wait patiently with line in the puddle
                xOffset = fishX
                yOffset = 6 + CGFloat(sin(absT * 1.8) * 3)
                mood = .focused
                gaze = CGSize(width: 0.85, height: 0.65)
                tilt = 4.5
                pose = FishingScenePose(rodPickup: 1, lineDrop: 1, hasBite: false, reelProgress: 0, tossProgress: 0, fishInBucket: false, bucketSplash: 0)
            } else if loopT < 8.8 {
                // Bite! Reel fish up cleanly above the puddle
                let reel = smoothstep((loopT - 6.6) / 0.95)
                hasBite = true
                xOffset = fishX
                yOffset = 6 - CGFloat(abs(sin(absT * 9.0)) * 10)
                mood = .happy
                gaze = CGSize(width: 0.9, height: 0.25)
                tilt = 9.0
                pose = FishingScenePose(rodPickup: 1, lineDrop: 1, hasBite: true, reelProgress: reel, tossProgress: 0, fishInBucket: false, bucketSplash: 0)
            } else if loopT < 10.6 {
                // Toss fish in a parabolic arc into the bucket with splash
                let tossRaw = (loopT - 8.8) / 1.35
                let inFlight = tossRaw < 1.0
                let toss = CGFloat(min(1.0, max(0.0, tossRaw)))
                let splash = inFlight ? 0 : CGFloat(min(1.0, (loopT - 10.15) / 0.45))
                xOffset = fishX
                yOffset = 6 - CGFloat(sin(min(1.0, tossRaw) * .pi) * 12)
                mood = .happy
                gaze = CGSize(width: 0.75 + toss * 0.25, height: -0.55 * CGFloat(sin(Double(toss) * .pi)) + (inFlight ? 0 : 0.35))
                tilt = 6.0 + Double(toss) * 5.0
                pose = FishingScenePose(rodPickup: 1, lineDrop: 1, hasBite: false, reelProgress: 1, tossProgress: inFlight ? toss : 1.0, fishInBucket: !inFlight, bucketSplash: splash)
            } else if loopT < 12.2 {
                // Happy celebration looking at the caught fish in the right-side bucket
                let ct = loopT - 10.6
                let hop = CGFloat(abs(sin(ct * 8.0)) * 14 * min(1, ct / 0.25) * min(1, max(0, (1.6 - ct) / 0.25)))
                xOffset = fishX
                yOffset = 6 - hop
                mood = .happy
                gaze = CGSize(width: 0.92, height: 0.42)
                tilt = 8.0
                pose = FishingScenePose(rodPickup: 1, lineDrop: 1, hasBite: false, reelProgress: 0, tossProgress: 0, fishInBucket: true, bucketSplash: 0)
            } else if loopT < 14.0 {
                // Set the rod gently back down on the ground
                let p = (loopT - 12.2) / 1.8
                let lower = 1.0 - smoothstep(p)
                xOffset = fishX
                yOffset = 6
                mood = .chill
                gaze = CGSize(width: 0.4 * lower, height: 0.35 * lower)
                tilt = 3.0 * Double(lower)
                pose = FishingScenePose(rodPickup: lower, lineDrop: max(0, (lower - 0.3) / 0.7), hasBite: false, reelProgress: 0, tossProgress: 0, fishInBucket: true, bucketSplash: 0)
            } else {
                // Smooth walk back to center while props dissolve
                let e = smoothstep((loopT - 14.0) / 2.0)
                showProp = false
                xOffset = fishX * (1 - e)
                yOffset = 6 * (1 - e)
                mood = .chill
                gaze = .zero
                tilt = 0
                pose = FishingScenePose(rodPickup: 0, lineDrop: 0, hasBite: false, reelProgress: 0, tossProgress: 0, fishInBucket: true, bucketSplash: 0)
            }

            return LiveSceneFrame(
                activity: .fishing,
                mood: mood,
                gaze: gaze,
                tilt: tilt,
                shift: CGSize(width: xOffset, height: yOffset),
                roomLightOn: true,
                bulbPull: 0,
                bulbSway: 0,
                fishingHasBite: hasBite,
                fishingPose: pose,
                showFishingProp: showProp,
                showLightbulbProp: false,
                showSleepZzz: false,
                showHungerCraving: snap.hungerStage.needsFood,
                squashX: 1.0 - breath + (hasBite ? 0.03 : 0),
                squashY: 1.0 + breath - (hasBite ? 0.03 : 0),
                isBlinking: autoBlink && !hasBite,
                isSleeping: false
            )

        case .graffiti:
            let loopT = elapsed.truncatingRemainder(dividingBy: 12.5)
            let maxX = min(roomSize.width * 0.16, 48)
            let showWall = loopT <= 12.1
            let progress: CGFloat
            let isSpraying: Bool
            let celebrating: Bool
            let xOffset: CGFloat
            let yOffset: CGFloat
            let gaze: CGSize
            let mood: PetMood
            let tilt: Double
            let squashX: CGFloat
            let squashY: CGFloat

            if loopT < 1.4 {
                // Settle at left start & shake the spray can in anticipation
                progress = 0
                isSpraying = false
                celebrating = false
                xOffset = -maxX
                yOffset = 26 - CGFloat(abs(sin(loopT * 10.0)) * 4.0)
                gaze = CGSize(width: 0.25, height: -0.65)
                mood = .curious
                tilt = sin(loopT * 20.0) * 6.0
                squashX = 1.0 - breath
                squashY = 1.0 + breath
            } else if loopT < 6.8 {
                // Spray "лох" left -> center -> right
                let p = CGFloat((loopT - 1.4) / 5.4)
                progress = p
                isSpraying = true
                celebrating = false
                xOffset = -maxX + p * (maxX * 2.0)
                yOffset = 34 + CGFloat(sin(loopT * 9.0) * 3.5)
                gaze = CGSize(width: (p - 0.5) * 0.7, height: -0.78)
                mood = .focused
                tilt = Double((p - 0.5) * 10.0)
                squashX = 1.0 - breath
                squashY = 1.0 + breath
            } else if loopT < 7.5 {
                // Smooth step back to center after finishing the tag
                let p = CGFloat((loopT - 6.8) / 0.7)
                let e = p * p * (3.0 - 2.0 * p)
                progress = 1.0
                isSpraying = false
                celebrating = true
                xOffset = maxX * (1.0 - e)
                yOffset = 34
                gaze = CGSize(width: 0.35 * (1.0 - e), height: -0.78 * (1.0 - e))
                mood = .happy
                tilt = Double(5.0 * (1.0 - e))
                squashX = 1.0 - breath
                squashY = 1.0 + breath
            } else if loopT < 10.9 {
                // Celebration jumps with smooth start/end amplitude envelope
                let ct = loopT - 7.5
                let env = min(1.0, ct / 0.35) * min(1.0, max(0.0, (3.4 - ct) / 0.35))
                let jump = CGFloat(abs(sin(ct * 9.2)) * env)
                progress = 1.0
                isSpraying = false
                celebrating = true
                xOffset = CGFloat(sin(ct * 3.0) * env) * 12
                yOffset = 34 - jump * 34
                gaze = .zero
                mood = .happy
                tilt = sin(ct * 9.2) * 8.0 * env
                squashX = 1.0 + CGFloat(env) * ((1.0 - jump) * 0.05 - jump * 0.03)
                squashY = 1.0 - CGFloat(env) * ((1.0 - jump) * 0.04 - jump * 0.04)
            } else {
                // Admire "лох" and gently ease back toward center before next scene
                let p = CGFloat((loopT - 10.9) / 1.6)
                let e = p * p * (3.0 - 2.0 * p)
                progress = 1.0
                isSpraying = false
                celebrating = true
                xOffset = 0
                yOffset = 34 - e * 24
                gaze = CGSize(width: 0, height: -0.5 * (1.0 - e))
                mood = showWall ? .happy : .chill
                tilt = 0
                squashX = 1.0 - breath
                squashY = 1.0 + breath
            }

            return LiveSceneFrame(
                activity: .graffiti,
                mood: mood,
                gaze: gaze,
                tilt: tilt,
                shift: CGSize(width: xOffset, height: yOffset),
                roomLightOn: true,
                bulbPull: 0,
                bulbSway: 0,
                fishingHasBite: false,
                showFishingProp: false,
                showLightbulbProp: false,
                showGraffitiProp: showWall,
                graffitiProgress: progress,
                graffitiSpraying: isSpraying,
                graffitiCelebrating: celebrating,
                showSleepZzz: false,
                showHungerCraving: snap.hungerStage.needsFood,
                squashX: squashX,
                squashY: squashY,
                isBlinking: autoBlink && !celebrating,
                isSleeping: false
            )

        case .wandering:
            let edge = min(1.0, elapsed / 0.9) * min(1.0, max(0.0, (10.5 - elapsed) / 0.9))
            let maxX = min(roomSize.width * 0.22, 68)
            let x = CGFloat(sin(elapsed * 0.72) * edge) * maxX
            let dx = cos(elapsed * 0.72) * edge
            let y = (-CGFloat(abs(sin(elapsed * 3.6)) * 9) + CGFloat(sin(elapsed * 0.45) * 8)) * CGFloat(edge)
            return LiveSceneFrame(
                activity: .wandering,
                mood: .chill,
                gaze: CGSize(width: dx * 0.85, height: 0.05),
                tilt: dx * 7.5,
                shift: CGSize(width: x, height: y),
                roomLightOn: true,
                bulbPull: 0,
                bulbSway: 0,
                fishingHasBite: false,
                showFishingProp: false,
                showLightbulbProp: false,
                showSleepZzz: false,
                showHungerCraving: snap.hungerStage.needsFood,
                squashX: 1.0 - breath + CGFloat(abs(sin(elapsed * 3.6)) * 0.03 * edge),
                squashY: 1.0 + breath - CGFloat(abs(sin(elapsed * 3.6)) * 0.02 * edge),
                isBlinking: autoBlink,
                isSleeping: false
            )

        case .beggingFood:
            let shiver = CGFloat(sin(absT * 5.0) * 3.0)
            return LiveSceneFrame(
                activity: .beggingFood,
                mood: .hungry,
                gaze: CGSize(width: sin(absT * 1.1) * 0.3, height: 0.12),
                tilt: sin(absT * 2.2) * 5.0,
                shift: CGSize(width: shiver, height: abs(sin(absT * 3.0)) * -5),
                roomLightOn: true,
                bulbPull: 0,
                bulbSway: 0,
                fishingHasBite: false,
                showFishingProp: false,
                showLightbulbProp: false,
                showSleepZzz: false,
                showHungerCraving: true,
                squashX: 1.0 - breath,
                squashY: 1.0 + breath,
                isBlinking: autoBlink,
                isSleeping: false
            )

        default:
            let lookX = CGFloat(sin(absT * 0.65) * 0.45)
            return LiveSceneFrame(
                activity: .idle,
                mood: snap.hungerStage.needsFood ? .hungry : snap.mood,
                gaze: CGSize(width: lookX, height: CGFloat(sin(absT * 0.4) * 0.18)),
                tilt: Double(lookX * 5.0),
                shift: CGSize(width: 0, height: CGFloat(sin(absT * 1.4) * 3.5)),
                roomLightOn: true,
                bulbPull: 0,
                bulbSway: 0,
                fishingHasBite: false,
                showFishingProp: false,
                showLightbulbProp: false,
                showSleepZzz: false,
                showHungerCraving: snap.hungerStage.needsFood,
                squashX: 1.0 - breath,
                squashY: 1.0 + breath,
                isBlinking: autoBlink,
                isSleeping: false
            )
        }
    }

    // MARK: - Control Panel

    private func controlPanel(snap: PetSnapshot) -> some View {
        VStack(spacing: 10) {
            // Visual needs strip (no tap counter)
            HStack(spacing: 8) {
                needBarChip(
                    title: "Сытость",
                    value: snap.satiety,
                    color: satietyColor(snap.satiety),
                    showPercent: false
                )
                needBarChip(
                    title: "Настроение",
                    value: snap.moodScore,
                    color: Color(hex: 0x3ABCF6)
                )
            }

            // Main actions
            HStack(spacing: 8) {
                actionButton(
                    title: "Покормить",
                    highlighted: snap.hungerStage.needsFood
                ) {
                    interruptAutonomousScene()
                    pet = PetStore.feed()
                    currentSnapshotDate = PetStore.now
                    PetIslandManager.updateIfActive(from: pet)
                    lightHaptic.impactOccurred()
                    syncIdleGaze()
                    triggerBounce(scale: 1.08)
                    spawnHeart(near: CGPoint(x: 170, y: 120))
                    WidgetCenter.shared.reloadAllTimelines()
                    lastWidgetReloadAt = Date()
                    showToast("Ням-ням! Покормил")
                }

                actionButton(
                    title: snap.isSleeping ? "Подъём" : "Сон",
                    icon: snap.isSleeping ? "sun.max.fill" : "moon.fill"
                ) {
                    interruptAutonomousScene()
                    pet = PetStore.toggleSleep()
                    currentSnapshotDate = PetStore.now
                    PetIslandManager.updateIfActive(from: pet)
                    softHaptic.impactOccurred()
                    syncIdleGaze()
                    WidgetCenter.shared.reloadAllTimelines()
                    lastWidgetReloadAt = Date()
                }
            }

            // Palette + Tear toggle
            HStack(spacing: 10) {
                HStack(spacing: 8) {
                    ForEach(BlobPalette.allCases) { p in
                        Button {
                            pet = PetStore.setPalette(p)
                            currentSnapshotDate = PetStore.now
                            PetIslandManager.updateIfActive(from: pet)
                            softHaptic.impactOccurred()
                            WidgetCenter.shared.reloadAllTimelines()
                        } label: {
                            Circle()
                                .fill(p.fill)
                                .frame(width: 24, height: 24)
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
                    currentSnapshotDate = PetStore.now
                    PetIslandManager.updateIfActive(from: pet)
                    softHaptic.impactOccurred()
                    WidgetCenter.shared.reloadAllTimelines()
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "drop.fill")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(pet.showTear ? Color(hex: 0x3ABCF6) : Color.white.opacity(0.28))
                        Text("Слеза")
                            .font(PetFont.button)
                            .foregroundStyle(Color.white.opacity(pet.showTear ? 0.95 : 0.55))
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.white.opacity(0.08), in: Capsule())
                }
                .buttonStyle(.plain)
            }

            // Skin selector pills (including custom artwork slot)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 7) {
                    ForEach(CharacterSkin.allCases) { skin in
                        skinChip(skin)
                    }
                }
            }

            // Focus Mode selector (links with iOS Focus Filters / Shortcuts)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 7) {
                    ForEach(PetFocusMode.allCases) { mode in
                        focusModeChip(mode)
                    }
                }
            }

            if !PetStore.isAppGroupActive {
                Text("Free Apple ID может скрыть App Group: виджет всё равно работает по тапам внутри него.")
                    .font(.system(size: 10.5, weight: .regular, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.45))
                    .multilineTextAlignment(.center)
            }
        }
        .padding(13)
        .background(Color(hex: 0x1A1C24).opacity(0.88), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
    }

    private func skinChip(_ skin: CharacterSkin) -> some View {
        let isSelected = pet.skin == skin
        let bg = isSelected ? Color(hex: 0x3ABCF6).opacity(0.26) : Color.white.opacity(0.06)
        let border = isSelected ? Color(hex: 0x3ABCF6).opacity(0.75) : Color.white.opacity(0.08)
        let fg = Color.white.opacity(isSelected ? 0.98 : 0.62)

        return Button {
            pet = PetStore.setSkin(skin)
            currentSnapshotDate = PetStore.now
            PetIslandManager.updateIfActive(from: pet)
            softHaptic.impactOccurred()
            WidgetCenter.shared.reloadAllTimelines()
        } label: {
            Text(skin.displayName)
                .font(PetFont.button)
                .foregroundStyle(fg)
                .padding(.horizontal, 11)
                .padding(.vertical, 6)
                .background(bg, in: Capsule())
                .overlay(Capsule().stroke(border, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private func focusModeChip(_ mode: PetFocusMode) -> some View {
        let isSelected = pet.focusMode == mode
        let accent = mode == .sleep ? Color(hex: 0x6366F1) : Color(hex: 0x3ABCF6)
        let bg = isSelected ? accent.opacity(0.28) : Color.white.opacity(0.06)
        let border = isSelected ? accent.opacity(0.78) : Color.white.opacity(0.08)
        let fg = Color.white.opacity(isSelected ? 0.98 : 0.65)

        return Button {
            interruptAutonomousScene()
            pet = PetStore.applyFocusMode(mode)
            currentSnapshotDate = PetStore.now
            PetIslandManager.updateIfActive(from: pet)
            softHaptic.impactOccurred()
            syncIdleGaze()
            WidgetCenter.shared.reloadAllTimelines()
            lastWidgetReloadAt = Date()
            if mode == .sleep {
                showToast("Режим сна: нажми чтобы разбудить")
            }
        } label: {
            HStack(spacing: 5) {
                Image(systemName: mode.systemImage)
                    .font(.system(size: 11, weight: .semibold))
                Text(mode.displayName)
                    .font(PetFont.button)
            }
            .foregroundStyle(fg)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(bg, in: Capsule())
            .overlay(Capsule().stroke(border, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private func needBarChip(title: String, value: Int, color: Color, showPercent: Bool = true) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                    .font(PetFont.statLabel)
                    .foregroundStyle(Color.white.opacity(0.6))
                Spacer(minLength: 4)
                if showPercent {
                    Text("\(value)%")
                        .font(PetFont.statValue)
                        .monospacedDigit()
                        .foregroundStyle(Color.white)
                }
            }
            GeometryReader { barGeo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.10))
                    Capsule()
                        .fill(color)
                        .frame(width: max(4, barGeo.size.width * CGFloat(value) / 100.0))
                }
            }
            .frame(height: 5)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func actionButton(
        title: String,
        icon: String? = nil,
        highlighted: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 5) {
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: 12, weight: .semibold))
                }
                Text(title)
                    .font(PetFont.button)
                    .lineLimit(1)
            }
            .foregroundStyle(highlighted ? Color(hex: 0x091018) : Color.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(
                highlighted ? Color(hex: 0xFBBF24) : Color.white.opacity(0.11),
                in: RoundedRectangle(cornerRadius: 14, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(
                        highlighted ? Color(hex: 0xFEF08A).opacity(0.7) : Color.white.opacity(0.12),
                        lineWidth: 0.9
                    )
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Helpers

    private func satietyColor(_ satiety: Int) -> Color {
        if satiety > 40 { return Color(hex: 0x4ADE80) }
        if satiety > 15 { return Color(hex: 0xFBBF24) }
        return Color(hex: 0xFB7185)
    }

    private func interruptAutonomousScene() {
        userOverrideUntil = Date().addingTimeInterval(5.5)
    }

    private func pickNextAutonomousScene(initial: Bool) {
        let pool = PetActivity.autonomousPool
        let candidates = pool.filter { $0 != sceneActivity }
        if initial {
            sceneActivity = .graffiti
            sceneDuration = 12.5
        } else if let next = candidates.randomElement() {
            sceneActivity = next
            sceneDuration = duration(for: next)
        }
        sceneStartDate = Date()
    }

    private func duration(for activity: PetActivity) -> TimeInterval {
        switch activity {
        case .graffiti: return 12.5
        case .lightbulb: return 11.0
        case .fishing: return 16.0
        case .wandering: return 10.5
        default: return Double.random(in: 8.5...12.0)
        }
    }

    private func reloadWidgetsDebounced(minInterval: TimeInterval) {
        let now = Date()
        guard now.timeIntervalSince(lastWidgetReloadAt) >= minInterval else { return }
        lastWidgetReloadAt = now
        WidgetCenter.shared.reloadAllTimelines()
    }

    #if canImport(UIKit)
    private func syncBatteryFromDevice(reloadIfThresholdCrossed: Bool) {
        let reading = PetBatteryMonitor.currentReading(
            fallbackPercent: pet.lastKnownBatteryPercent,
            fallbackCharging: pet.lastKnownCharging
        )
        pet = PetStore.updateBattery(percent: reading.percent, isCharging: reading.isCharging)
        currentSnapshotDate = PetStore.now
        let isLow = PetBatteryMonitor.isLowBattery(percent: reading.percent, isCharging: reading.isCharging)
        if reloadIfThresholdCrossed && isLow != lastKnownLowBattery {
            PetIslandManager.updateIfActive(from: pet)
            WidgetCenter.shared.reloadAllTimelines()
            lastWidgetReloadAt = Date()
        }
        lastKnownLowBattery = isLow
    }
    #endif

    #if canImport(AVFoundation) && os(iOS)
    private func syncMusicFromDevice(reloadIfChanged: Bool) {
        let playing = PetMusicMonitor.isPlaying()
        if playing != lastKnownMusicPlaying {
            pet = PetStore.updateMusicPlaying(playing)
            currentSnapshotDate = PetStore.now
            PetIslandManager.updateIfActive(from: pet)
            if reloadIfChanged {
                WidgetCenter.shared.reloadAllTimelines()
                lastWidgetReloadAt = Date()
            }
            lastKnownMusicPlaying = playing
        }
    }
    #endif

    #if canImport(AppIntents) && os(iOS)
    private func syncFocusFilterFromSystem() {
        Task { @MainActor in
            guard let filter = try? await KruglyFocusFilter.current else { return }
            let systemMode = filter.mode.petFocusMode
            let defaults = UserDefaults.standard
            let key = KruglyFocusFilter.lastSyncedKey
            let previousRaw = defaults.string(forKey: key)

            if previousRaw == nil {
                defaults.set(systemMode.rawValue, forKey: key)
                guard systemMode != .normal else { return }
            } else if previousRaw == systemMode.rawValue {
                return
            } else {
                defaults.set(systemMode.rawValue, forKey: key)
            }

            let updated = PetStore.applyFocusMode(systemMode)
            pet = updated
            currentSnapshotDate = PetStore.now
            PetIslandManager.updateIfActive(from: updated)
            WidgetCenter.shared.reloadAllTimelines()
        }
    }
    #endif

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

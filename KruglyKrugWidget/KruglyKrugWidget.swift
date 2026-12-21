import SwiftUI
import WidgetKit
#if canImport(ActivityKit) && os(iOS)
import ActivityKit
import AppIntents
#endif

struct PetEntry: TimelineEntry {
    let date: Date
    let state: PetState
}

struct PetTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> PetEntry {
        PetEntry(date: Date(), state: PetState())
    }

    func getSnapshot(in context: Context, completion: @escaping (PetEntry) -> Void) {
        completion(PetEntry(date: PetStore.now, state: PetStore.load()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PetEntry>) -> Void) {
        let now = PetStore.now
        let state = PetStore.load()
        var dates: [Date] = [now]

        // 4-stage Sleep Focus bedtime mini-comic: on stool lit -> unscrewed dark -> "спок" -> deep sleep
        if let sleepStart = state.focusSleepStartedAt {
            for delta in [3.6, 7.6, 11.6] {
                let d = sleepStart.addingTimeInterval(delta)
                if d > now { dates.append(d) }
            }
        }

        // 4-stage reverse Sleep Focus wake-up mini-comic: yawn -> climb stool & screw in -> light on -> normal
        if let wakeStart = state.focusWakeStartedAt {
            for delta in [3.6, 7.6, 11.6] {
                let d = wakeStart.addingTimeInterval(delta)
                if d > now { dates.append(d) }
            }
        }

        // Pre-bake 60 autonomous steps spaced every 60 seconds (1 hour of roaming per reload)
        for i in 1...60 {
            dates.append(now.addingTimeInterval(Double(i) * PetState.activitySlotSeconds))
        }

        // Exact hunger & hungry-sleep milestone transitions
        dates.append(contentsOf: state.nextHungerMilestones(after: now))

        // Sort & deduplicate timestamps within 1.5s so 4s comic frames stay distinct
        dates.sort()
        var uniqueDates: [Date] = []
        for d in dates {
            if let last = uniqueDates.last, d.timeIntervalSince(last) < 1.5 {
                continue
            }
            uniqueDates.append(d)
        }

        let entries = uniqueDates.map { PetEntry(date: $0, state: state) }
        let reloadDate = now.addingTimeInterval(60 * PetState.activitySlotSeconds)
        completion(Timeline(entries: entries, policy: .after(reloadDate)))
    }
}

@main
struct KruglyKrugWidgetBundle: WidgetBundle {
    var body: some Widget {
        KruglyKrugWidget()
        #if canImport(ActivityKit) && os(iOS)
        KruglyKrugLiveActivity()
        #endif
    }
}

#if canImport(ActivityKit) && os(iOS)
struct KruglyKrugLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: KruglyIslandAttributes.self) { context in
            DynamicIslandExpandedContentView(payload: context.state)
                .activityBackgroundTint(Color(hex: 0x14151B))
                .activitySystemActionForegroundColor(Color.white)
        } dynamicIsland: { context in
            let p = context.state
            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    DynamicIslandPetFaceView(payload: p, size: 42)
                        .padding(.leading, 4)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("\(p.satiety)%")
                        .font(PetFont.statValue)
                        .monospacedDigit()
                        .foregroundStyle(p.needsFood ? Color(hex: 0xFBBF24) : Color.white.opacity(0.85))
                        .padding(.trailing, 6)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    HStack(spacing: 8) {
                        Button(intent: FeedPetIntent()) {
                            Text("Покормить")
                                .font(PetFont.button)
                                .foregroundStyle(p.needsFood ? Color(hex: 0x091018) : Color.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 6)
                                .background(p.needsFood ? Color(hex: 0xFBBF24) : Color.white.opacity(0.14), in: Capsule())
                        }
                        .buttonStyle(.plain)

                        Button(intent: PokePetIntent()) {
                            Text(p.isSleeping ? "Разбудить" : "Потыкать")
                                .font(PetFont.button)
                                .foregroundStyle(Color.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 6)
                                .background(Color.white.opacity(0.14), in: Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 4)
                }
            } compactLeading: {
                DynamicIslandPetFaceView(payload: p, size: 21)
                    .padding(.leading, 2)
            } compactTrailing: {
                EmptyView()
            } minimal: {
                DynamicIslandPetFaceView(payload: p, size: 21)
            }
        }
    }
}
#endif

struct KruglyKrugWidget: Widget {
    static let kind: String = "KruglyKrugWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: Self.kind, provider: PetTimelineProvider()) { entry in
            KruglyKrugWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("круглы круг")
        .description("Твой живой челик — гуляет, рыбачит, крутит лампу и рисует граффити")
        .supportedFamilies([
            .systemMedium,
            .systemSmall,
            .accessoryRectangular,
            .accessoryCircular,
            .accessoryInline
        ])
        .contentMarginsDisabled()
    }
}

struct KruglyKrugWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: PetEntry

    private var snap: PetSnapshot {
        entry.state.evaluated(at: entry.date)
    }

    var body: some View {
        switch family {
        case .systemSmall:
            smallWidget(snap: snap)
                .containerBackground(for: .widget) {
                    glassBackground(snap: snap)
                }
        case .accessoryRectangular:
            accessoryRectangularWidget(snap: snap)
                .containerBackground(for: .widget) {
                    Color.clear
                }
        case .accessoryCircular:
            accessoryCircularWidget(snap: snap)
                .containerBackground(for: .widget) {
                    Color.clear
                }
        case .accessoryInline:
            accessoryInlineWidget(snap: snap)
                .containerBackground(for: .widget) {
                    Color.clear
                }
        default:
            mediumWidget(snap: snap)
                .containerBackground(for: .widget) {
                    glassBackground(snap: snap)
                }
        }
    }

    private func glassBackground(snap: PetSnapshot) -> some View {
        let isSleepNight = (snap.focusMode == .sleep && snap.focusBedtimeStage != .onStoolLit)
            || snap.focusWakeStage == .yawn
            || snap.focusWakeStage == .onStoolScrewing
        return ZStack {
            LinearGradient(
                colors: isSleepNight
                    ? [Color(hex: 0x05050A), Color.black]
                    : [Color(hex: 0x262831), Color(hex: 0x14151B)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            if !isSleepNight {
                RadialGradient(
                    colors: [
                        snap.activity == .lightbulb && snap.roomLightOn
                            ? Color(hex: 0xFFFF55).opacity(0.24)
                            : Color.white.opacity(0.09),
                        Color.clear
                    ],
                    center: UnitPoint(x: 0.5, y: snap.activity == .lightbulb ? 0.16 : 0.42),
                    startRadius: 8,
                    endRadius: 150
                )
            }
            if !snap.roomLightOn && !isSleepNight {
                Color.black.opacity(0.70)
            }
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.18), Color.white.opacity(0.03)],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 1
                )
        }
    }

    // MARK: - 2x4 Medium Widget (Clean corners, full-width roaming)

    private func mediumWidget(snap: PetSnapshot) -> some View {
        let state = snap.state
        let gazeGrid: [[GazeZone]] = [
            [.topLeft, .top, .topRight],
            [.left, .center, .right],
            [.bottomLeft, .bottom, .bottomRight]
        ]
        let isGraffiti = snap.activity == .graffiti
        let onStool = snap.focusBedtimeStage == .onStoolLit
            || snap.focusBedtimeStage == .unscrewedDark
            || snap.focusWakeStage == .onStoolScrewing
            || snap.focusWakeStage == .lightTurnedOn
        let isFocusTransition = snap.focusBedtimeActive || snap.focusWakeActive
        let charOffsetX = isGraffiti
            ? (snap.graffitiCelebrating ? 0 : -12)
            : (isFocusTransition ? 0 : (snap.wanderOffsetX * 88 + snap.gaze.offset.width * 10))
        let charOffsetY: CGFloat = {
            if onStool { return -12 }
            if snap.focusBedtimeStage == .saidSpok || snap.focusWakeStage == .yawn { return 8 }
            if isGraffiti { return snap.graffitiCelebrating ? 8 : 26 }
            return snap.wanderOffsetY * 18 + snap.gaze.offset.height * 4 + 4
        }()
        let headTilt: Double = {
            if snap.activity == .dancing { return snap.facingRight ? 11.0 : -11.0 }
            if snap.mood == .sad { return -7.0 }
            if snap.isWalking { return snap.facingRight ? 7.5 : -7.5 }
            return snap.graffitiCelebrating ? 8.0 : snap.gaze.headTiltDegrees
        }()
        let charInDarkness = !snap.roomLightOn && !snap.resolvedPalette.isFlat

        return ZStack {
            // Invisible 3x3 gaze tap grid covering the whole 2x4 tile
            VStack(spacing: 0) {
                ForEach(0..<3, id: \.self) { row in
                    HStack(spacing: 0) {
                        ForEach(0..<3, id: \.self) { col in
                            Button(intent: LookAtZoneIntent(zone: gazeGrid[row][col])) {
                                Color.clear
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }

            // Scene props behind the character (non-interactive)
            if snap.activity == .lightbulb || onStool {
                VStack {
                    LightbulbPropView(
                        isOn: onStool ? (snap.focusBedtimeStage == .onStoolLit || snap.focusWakeStage == .lightTurnedOn) : snap.roomLightOn,
                        pullProgress: 1.0,
                        swayDegrees: snap.roomLightOn ? 4 : -6,
                        compact: true
                    )
                    Spacer()
                }
                .allowsHitTesting(false)
                .transition(.opacity.combined(with: .scale(scale: 0.92)))
            }

            if onStool {
                StoolPropView(compact: true)
                    .offset(x: 0, y: 28)
                    .allowsHitTesting(false)
                    .transition(.opacity.combined(with: .scale(scale: 0.92)))
            }

            if snap.activity == .fishing {
                FishingPropView(
                    bobberPhase: snap.fishingHasBite ? 1.8 : 0.4,
                    hasBite: snap.fishingHasBite,
                    compact: true
                )
                .offset(x: 16, y: 12)
                .allowsHitTesting(false)
                .transition(.opacity.combined(with: .scale(scale: 0.92)))
            }

            if isGraffiti {
                GraffitiWallTagView(
                    progress: snap.graffitiCelebrating ? 1.0 : 0.78,
                    sprayPhase: snap.graffitiCelebrating ? 1.2 : 0.5,
                    celebrating: snap.graffitiCelebrating,
                    compact: true
                )
                .offset(x: 0, y: -44)
                .allowsHitTesting(false)
                .transition(.opacity.combined(with: .scale(scale: 0.92)))
            }

            if snap.isWalking && !snap.isSleeping {
                WalkingDustView(facingRight: snap.facingRight, compact: true)
                    .offset(x: charOffsetX, y: charOffsetY)
                    .allowsHitTesting(false)
                    .transition(.opacity.combined(with: .scale(scale: 0.92)))
            }

            if snap.activity == .dancing && !snap.isSleeping && !isFocusTransition {
                MusicDancePropView(phase: 0.6, compact: true)
                    .offset(x: charOffsetX, y: charOffsetY)
                    .allowsHitTesting(false)
                    .transition(.opacity.combined(with: .scale(scale: 0.92)))
            }

            // Main character actively roaming across the widget
            Button(intent: PokePetIntent()) {
                BlobCharacterView(
                    palette: state.palette,
                    mood: snap.mood,
                    gazeOffset: snap.gaze.offset,
                    headTiltDegrees: headTilt,
                    isSleeping: snap.isSleeping,
                    showTear: state.showTear,
                    size: isGraffiti ? 82 : (isFocusTransition ? 88 : 102),
                    skin: state.skin,
                    inDarkness: charInDarkness,
                    resolvedPalette: snap.resolvedPalette
                )
            }
            .buttonStyle(.plain)
            .offset(x: charOffsetX, y: charOffsetY)
            .animation(.spring(response: 0.45, dampingFraction: 0.72), value: snap)

            // Spray can IN FRONT of character so it's always clearly visible
            if isGraffiti && !snap.graffitiCelebrating {
                SprayCanPropView(isSpraying: true, sprayPhase: 0.6, compact: true)
                    .offset(x: charOffsetX + 34, y: charOffsetY - 22)
                    .allowsHitTesting(false)
                    .transition(.opacity.combined(with: .scale(scale: 0.92)))
            }

            // Brief "спок" pill strictly during stage 3 (.saidSpok) of Sleep Focus bedtime comic
            if snap.focusBedtimeStage == .saidSpok {
                Text("спок")
                    .font(PetFont.widgetBubble)
                    .foregroundStyle(Color.white.opacity(0.92))
                    .padding(.horizontal, 9)
                    .padding(.vertical, 3)
                    .background(Color.white.opacity(0.14), in: Capsule())
                    .overlay(Capsule().stroke(Color.white.opacity(0.2), lineWidth: 0.7))
                    .offset(x: 56, y: -22)
                    .allowsHitTesting(false)
                    .transition(.opacity.combined(with: .scale(scale: 0.92)))
            }

            if snap.isSleeping {
                SleepZzzView(phase: 0.45, hungrySleep: snap.sleepReason == .hungry, compact: true)
                    .offset(x: charOffsetX + 42, y: charOffsetY - 30)
                    .allowsHitTesting(false)
                    .transition(.opacity.combined(with: .scale(scale: 0.92)))
            } else {
                if snap.hungerStage.needsFood && !isFocusTransition {
                    HungerCravingView(phase: 0.5, urgent: snap.hungerStage == .starving, compact: true)
                        .offset(x: charOffsetX - 48, y: charOffsetY - 26)
                        .allowsHitTesting(false)
                        .transition(.opacity.combined(with: .scale(scale: 0.92)))
                }
                if snap.isLowBattery && !isFocusTransition {
                    LowBatteryPropView(percent: snap.batteryPercent, phase: 0.5, compact: true)
                        .offset(x: charOffsetX + 46, y: charOffsetY - 26)
                        .allowsHitTesting(false)
                        .transition(.opacity.combined(with: .scale(scale: 0.92)))
                }
            }

            // Minimal HUD: subtle sleep/wake button top-right; clean empty bottom corners when full
            VStack {
                HStack {
                    Spacer()
                    Button(intent: ToggleSleepIntent()) {
                        Image(systemName: snap.isSleeping ? "sun.max.fill" : "moon.fill")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(Color.white.opacity(0.45))
                            .frame(width: 30, height: 30)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 6)
                    .padding(.trailing, 8)
                }

                Spacer()

                if snap.hungerStage.needsFood {
                    HStack(alignment: .bottom) {
                        Spacer()

                        Button(intent: FeedPetIntent()) {
                            ZStack {
                                Circle()
                                    .fill(Color(hex: 0xFBBF24).opacity(0.24))
                                    .frame(width: 34, height: 34)
                                    .overlay(Circle().stroke(Color(hex: 0xFBBF24).opacity(0.6), lineWidth: 1))
                                FeedFishIconView(size: 20)
                            }
                            .frame(width: 36, height: 36)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .padding(.trailing, 10)
                        .padding(.bottom, 6)
                    }
                }
            }
        }
        .animation(.easeInOut(duration: 0.35), value: snap)
    }

    // MARK: - 2x2 Small Widget (Clean corners, active roaming)

    private func smallWidget(snap: PetSnapshot) -> some View {
        let state = snap.state
        let corners: [[GazeZone]] = [
            [.topLeft, .topRight],
            [.bottomLeft, .bottomRight]
        ]
        let isGraffiti = snap.activity == .graffiti
        let onStool = snap.focusBedtimeStage == .onStoolLit
            || snap.focusBedtimeStage == .unscrewedDark
            || snap.focusWakeStage == .onStoolScrewing
            || snap.focusWakeStage == .lightTurnedOn
        let isFocusTransition = snap.focusBedtimeActive || snap.focusWakeActive
        let charOffsetX = (isGraffiti || isFocusTransition) ? 0 : (snap.wanderOffsetX * 26 + snap.gaze.offset.width * 6)
        let charOffsetY: CGFloat = {
            if onStool { return -8 }
            if snap.focusBedtimeStage == .saidSpok || snap.focusWakeStage == .yawn { return 8 }
            if isGraffiti { return snap.graffitiCelebrating ? 10 : 26 }
            return snap.wanderOffsetY * 12 + snap.gaze.offset.height * 4
        }()
        let headTilt: Double = {
            if snap.activity == .dancing { return snap.facingRight ? 11.0 : -11.0 }
            if snap.mood == .sad { return -7.0 }
            if snap.isWalking { return snap.facingRight ? 6.5 : -6.5 }
            return snap.graffitiCelebrating ? 7.0 : snap.gaze.headTiltDegrees
        }()
        let charInDarkness = !snap.roomLightOn && !snap.resolvedPalette.isFlat

        return ZStack {
            VStack(spacing: 0) {
                ForEach(0..<2, id: \.self) { row in
                    HStack(spacing: 0) {
                        ForEach(0..<2, id: \.self) { col in
                            Button(intent: LookAtZoneIntent(zone: corners[row][col])) {
                                Color.clear
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }

            if snap.activity == .lightbulb || onStool {
                VStack {
                    LightbulbPropView(
                        isOn: onStool ? (snap.focusBedtimeStage == .onStoolLit || snap.focusWakeStage == .lightTurnedOn) : snap.roomLightOn,
                        pullProgress: 0.72,
                        compact: true
                    )
                    Spacer()
                }
                .allowsHitTesting(false)
                .transition(.opacity.combined(with: .scale(scale: 0.92)))
            }

            if onStool {
                StoolPropView(compact: true)
                    .scaleEffect(0.86)
                    .offset(x: 0, y: 26)
                    .allowsHitTesting(false)
                    .transition(.opacity.combined(with: .scale(scale: 0.92)))
            }

            if snap.activity == .fishing {
                FishingPropView(
                    bobberPhase: snap.fishingHasBite ? 1.8 : 0.4,
                    hasBite: snap.fishingHasBite,
                    compact: true
                )
                .scaleEffect(0.72)
                .offset(x: 4, y: 18)
                .allowsHitTesting(false)
                .transition(.opacity.combined(with: .scale(scale: 0.92)))
            }

            if isGraffiti {
                GraffitiWallTagView(
                    progress: snap.graffitiCelebrating ? 1.0 : 0.78,
                    sprayPhase: snap.graffitiCelebrating ? 1.2 : 0.5,
                    celebrating: snap.graffitiCelebrating,
                    compact: true
                )
                .scaleEffect(0.86)
                .offset(x: 0, y: -42)
                .allowsHitTesting(false)
                .transition(.opacity.combined(with: .scale(scale: 0.92)))
            }

            if snap.isWalking && !snap.isSleeping {
                WalkingDustView(facingRight: snap.facingRight, compact: true)
                    .scaleEffect(0.85)
                    .offset(x: charOffsetX, y: charOffsetY)
                    .allowsHitTesting(false)
                    .transition(.opacity.combined(with: .scale(scale: 0.92)))
            }

            if snap.activity == .dancing && !snap.isSleeping && !isFocusTransition {
                MusicDancePropView(phase: 0.6, compact: true)
                    .scaleEffect(0.86)
                    .offset(x: charOffsetX, y: charOffsetY)
                    .allowsHitTesting(false)
                    .transition(.opacity.combined(with: .scale(scale: 0.92)))
            }

            Button(intent: PokePetIntent()) {
                BlobCharacterView(
                    palette: state.palette,
                    mood: snap.mood,
                    gazeOffset: snap.gaze.offset,
                    headTiltDegrees: headTilt,
                    isSleeping: snap.isSleeping,
                    showTear: state.showTear,
                    size: isGraffiti ? 72 : (isFocusTransition ? 74 : 86),
                    skin: state.skin,
                    inDarkness: charInDarkness,
                    resolvedPalette: snap.resolvedPalette
                )
            }
            .buttonStyle(.plain)
            .offset(x: charOffsetX, y: charOffsetY)
            .animation(.spring(response: 0.45, dampingFraction: 0.72), value: snap)

            if isGraffiti && !snap.graffitiCelebrating {
                SprayCanPropView(isSpraying: true, sprayPhase: 0.6, compact: true)
                    .scaleEffect(0.86)
                    .offset(x: charOffsetX + 26, y: charOffsetY - 18)
                    .allowsHitTesting(false)
                    .transition(.opacity.combined(with: .scale(scale: 0.92)))
            }

            if snap.focusBedtimeStage == .saidSpok {
                Text("спок")
                    .font(PetFont.widgetBubble)
                    .foregroundStyle(Color.white.opacity(0.92))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Color.white.opacity(0.14), in: Capsule())
                    .offset(x: 34, y: -26)
                    .allowsHitTesting(false)
                    .transition(.opacity.combined(with: .scale(scale: 0.92)))
            }

            if snap.isSleeping {
                SleepZzzView(phase: 0.45, hungrySleep: snap.sleepReason == .hungry, compact: true)
                    .offset(x: charOffsetX + 30, y: charOffsetY - 28)
                    .allowsHitTesting(false)
                    .transition(.opacity.combined(with: .scale(scale: 0.92)))
            } else if snap.isLowBattery && !isFocusTransition {
                LowBatteryPropView(percent: snap.batteryPercent, phase: 0.5, compact: true)
                    .offset(x: charOffsetX + 30, y: charOffsetY - 26)
                    .allowsHitTesting(false)
                    .transition(.opacity.combined(with: .scale(scale: 0.92)))
            }

            if snap.hungerStage.needsFood {
                VStack {
                    Spacer()
                    HStack(alignment: .bottom) {
                        Spacer()

                        Button(intent: FeedPetIntent()) {
                            FeedFishIconView(size: 18)
                                .frame(width: 32, height: 32)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .padding(.trailing, 6)
                        .padding(.bottom, 4)
                    }
                }
            }
        }
        .animation(.easeInOut(duration: 0.35), value: snap)
    }

    // MARK: - Lock Screen Widgets

    private func accessoryRectangularWidget(snap: PetSnapshot) -> some View {
        let state = snap.state
        let statusStats = snap.hungerStage.statusLabel
        let activityLine: String
        switch snap.focusBedtimeStage {
        case .onStoolLit, .unscrewedDark:
            activityLine = "крутит лампу"
        case .saidSpok:
            activityLine = "спок"
        case .none:
            switch snap.focusWakeStage {
            case .yawn:
                activityLine = "зевает"
            case .onStoolScrewing:
                activityLine = "крутит лампу"
            case .lightTurnedOn:
                activityLine = "включил свет!"
            case .none:
                if snap.isSleeping && snap.sleepReason == .focus {
                    activityLine = "режим сна"
                } else if snap.isSleeping && snap.sleepReason == .hungry {
                    activityLine = "спит от голода"
                } else if snap.isLowBattery {
                    activityLine = "заряд \(snap.batteryPercent ?? 15)% · грустит"
                } else {
                    activityLine = snap.activity.displayLabel
                }
            }
        }

        return HStack(spacing: 8) {
            BlobCharacterView(
                palette: state.palette,
                mood: snap.mood,
                gazeOffset: snap.gaze.offset,
                headTiltDegrees: snap.isWalking ? (snap.facingRight ? 6 : -6) : snap.gaze.headTiltDegrees,
                isSleeping: snap.isSleeping,
                showTear: false,
                size: 46,
                monochrome: true,
                skin: state.skin
            )
            VStack(alignment: .leading, spacing: 2) {
                Text("круглы круг")
                    .font(PetFont.lockTitle)
                    .lineLimit(1)
                Text(statusStats)
                    .font(PetFont.lockMono)
                    .monospacedDigit()
                    .opacity(0.88)
                    .lineLimit(1)
                Text(activityLine)
                    .font(PetFont.lockCaption)
                    .opacity(0.72)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 4)
    }

    private func accessoryCircularWidget(snap: PetSnapshot) -> some View {
        let state = snap.state
        let progress = max(0.04, CGFloat(snap.satiety) / 100.0)

        return ZStack {
            Circle()
                .stroke(Color.primary.opacity(0.22), lineWidth: 3)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(Color.primary.opacity(0.9), style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .rotationEffect(.degrees(-90))
            BlobCharacterView(
                palette: state.palette,
                mood: snap.mood,
                gazeOffset: snap.gaze.offset,
                headTiltDegrees: snap.gaze.headTiltDegrees,
                isSleeping: snap.isSleeping,
                showTear: false,
                size: 36,
                monochrome: true,
                skin: state.skin
            )
        }
        .padding(3)
    }

    private func accessoryInlineWidget(snap: PetSnapshot) -> some View {
        let label: String
        switch snap.focusWakeStage {
        case .yawn:
            label = "зевает"
        case .onStoolScrewing:
            label = "крутит лампу"
        case .lightTurnedOn:
            label = "включил свет!"
        case .none:
            if snap.isMusicPlaying && !snap.isSleeping {
                label = "танцует ♪"
            } else if snap.isLowBattery && !snap.isSleeping {
                label = "мало заряда"
            } else {
                label = snap.hungerStage.needsFood ? snap.hungerStage.statusLabel : snap.activity.displayLabel
            }
        }
        return Text("круглы круг · \(label)")
            .font(PetFont.inlineLock)
    }
}

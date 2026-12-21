import SwiftUI
#if canImport(ActivityKit) && os(iOS)
import ActivityKit
#endif
#if canImport(AppIntents) && os(iOS)
import AppIntents
#endif

/// Minimal Codable snapshot pushed into the Dynamic Island / Live Activity.
struct PetIslandPayload: Codable, Hashable {
    let palette: BlobPalette
    let skin: CharacterSkin
    let focusMode: PetFocusMode
    let mood: PetMood
    let gaze: GazeZone
    let isSleeping: Bool
    let showTear: Bool
    let isMusicPlaying: Bool
    let satiety: Int
    let needsFood: Bool

    var resolvedPalette: ResolvedPalette {
        ResolvedPalette.resolve(base: palette, focusMode: focusMode)
    }

    static func from(_ snap: PetSnapshot) -> PetIslandPayload {
        PetIslandPayload(
            palette: snap.state.palette,
            skin: snap.state.skin,
            focusMode: snap.focusMode,
            mood: snap.mood,
            gaze: snap.gaze,
            isSleeping: snap.isSleeping,
            showTear: snap.state.showTear,
            isMusicPlaying: snap.isMusicPlaying,
            satiety: snap.satiety,
            needsFood: snap.hungerStage.needsFood
        )
    }
}

// MARK: - Shared Dynamic Island Views (iOS ActivityKit + macOS Emulator)

/// Tiny expressive character face used in Dynamic Island minimal, compact, and expanded slots.
struct DynamicIslandPetFaceView: View {
    let payload: PetIslandPayload
    var size: CGFloat = 21
    var tiltOverride: Double? = nil

    var body: some View {
        let defaultTilt: Double = {
            if payload.isMusicPlaying && !payload.isSleeping { return 10.0 }
            if payload.mood == .sad { return -7.0 }
            return payload.gaze.headTiltDegrees
        }()

        BlobCharacterView(
            palette: payload.palette,
            mood: payload.mood,
            gazeOffset: payload.gaze.offset,
            headTiltDegrees: tiltOverride ?? defaultTilt,
            isSleeping: payload.isSleeping,
            showTear: payload.showTear && size >= 20,
            size: size,
            skin: payload.skin,
            inDarkness: false,
            resolvedPalette: payload.resolvedPalette
        )
    }
}

/// Expanded Dynamic Island / Lock Screen Live Activity view: pet, satiety %, and Feed / Poke buttons.
struct DynamicIslandExpandedContentView: View {
    let payload: PetIslandPayload

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 12) {
                DynamicIslandPetFaceView(payload: payload, size: 44)

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.white.opacity(0.14))
                        Capsule()
                            .fill(payload.needsFood ? Color(hex: 0xFBBF24) : Color(hex: 0x4ADE80))
                            .frame(width: max(4, geo.size.width * CGFloat(payload.satiety) / 100.0))
                    }
                }
                .frame(height: 5)

                Text("\(payload.satiety)%")
                    .font(PetFont.statValue)
                    .monospacedDigit()
                    .foregroundStyle(payload.needsFood ? Color(hex: 0xFBBF24) : Color.white.opacity(0.88))
            }

            HStack(spacing: 8) {
                Button(intent: FeedPetIntent()) {
                    Text("Покормить")
                        .font(PetFont.button)
                        .foregroundStyle(payload.needsFood ? Color(hex: 0x091018) : Color.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                        .background(
                            payload.needsFood ? Color(hex: 0xFBBF24) : Color.white.opacity(0.14),
                            in: Capsule()
                        )
                }
                .buttonStyle(.plain)

                Button(intent: PokePetIntent()) {
                    Text(payload.isSleeping ? "Разбудить" : "Потыкать")
                        .font(PetFont.button)
                        .foregroundStyle(Color.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                        .background(Color.white.opacity(0.14), in: Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
    }
}

// MARK: - ActivityKit Attributes (iOS only)

#if canImport(ActivityKit) && os(iOS)
struct KruglyIslandAttributes: ActivityAttributes {
    typealias ContentState = PetIslandPayload
}
#endif

// MARK: - Cross-Platform Live Activity Manager

enum PetIslandManager {
    #if canImport(ActivityKit) && os(iOS)
    private static var activeActivities: [Activity<KruglyIslandAttributes>] {
        Activity<KruglyIslandAttributes>.activities.filter { $0.activityState == .active }
    }

    private static var removableActivities: [Activity<KruglyIslandAttributes>] {
        Activity<KruglyIslandAttributes>.activities.filter {
            $0.activityState == .active || $0.activityState == .stale
        }
    }

    static var isActive: Bool {
        !activeActivities.isEmpty
    }

    @discardableResult
    static func startOrUpdate(from state: PetState, at date: Date = PetStore.now) -> Bool {
        let payload = PetIslandPayload.from(state.evaluated(at: date))
        let content = ActivityContent(state: payload, staleDate: date.addingTimeInterval(8 * 3600))
        let existing = activeActivities
        if !existing.isEmpty {
            Task {
                for activity in existing {
                    await activity.update(content)
                }
            }
            return true
        }
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return false }
        do {
            _ = try Activity<KruglyIslandAttributes>.request(
                attributes: KruglyIslandAttributes(),
                content: content,
                pushType: nil
            )
            return true
        } catch {
            return false
        }
    }

    static func updateIfActive(from state: PetState, at date: Date = PetStore.now) {
        let existing = activeActivities
        guard !existing.isEmpty else { return }
        let payload = PetIslandPayload.from(state.evaluated(at: date))
        let content = ActivityContent(state: payload, staleDate: date.addingTimeInterval(8 * 3600))
        Task {
            for activity in existing {
                await activity.update(content)
            }
        }
    }

    static func stopAll() {
        let existing = removableActivities
        guard !existing.isEmpty else { return }
        let emptyContent: ActivityContent<PetIslandPayload>? = nil
        Task {
            for activity in existing {
                await activity.end(emptyContent, dismissalPolicy: .immediate)
            }
        }
    }

    static func toggleAsync(from state: PetState, at date: Date = PetStore.now) async -> (active: Bool, message: String) {
        let emptyContent: ActivityContent<PetIslandPayload>? = nil
        if !activeActivities.isEmpty {
            for activity in removableActivities {
                await activity.end(emptyContent, dismissalPolicy: .immediate)
            }
            return (false, "Убран с острова")
        }

        // Clear any leftover stale activities before requesting a fresh one.
        for activity in removableActivities {
            await activity.end(emptyContent, dismissalPolicy: .immediate)
        }

        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            return (false, "Включи Live Activities в Настройках")
        }

        let payload = PetIslandPayload.from(state.evaluated(at: date))
        let content = ActivityContent(state: payload, staleDate: date.addingTimeInterval(8 * 3600))
        do {
            _ = try Activity<KruglyIslandAttributes>.request(
                attributes: KruglyIslandAttributes(),
                content: content,
                pushType: nil
            )
            return (true, "На Dynamic Island")
        } catch {
            return (false, "Остров: \(error.localizedDescription)")
        }
    }
    #else
    /// Enabled by default in the macOS emulator so the live Dynamic Island preview is immediately visible.
    static var isActive: Bool = true

    @discardableResult
    static func startOrUpdate(from state: PetState, at date: Date = PetStore.now) -> Bool {
        isActive = true
        return true
    }

    static func updateIfActive(from state: PetState, at date: Date = PetStore.now) {}

    static func stopAll() {
        isActive = false
    }

    static func toggleAsync(from state: PetState, at date: Date = PetStore.now) async -> (active: Bool, message: String) {
        isActive.toggle()
        return (isActive, isActive ? "На Dynamic Island" : "Убран с острова")
    }
    #endif
}

import Foundation
import SwiftUI
#if canImport(UIKit)
import UIKit
#endif
#if canImport(AVFoundation) && os(iOS)
import AVFoundation
#endif

extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}

enum GazeZone: String, Codable, CaseIterable, Hashable {
    case center
    case topLeft
    case top
    case topRight
    case left
    case right
    case bottomLeft
    case bottom
    case bottomRight

    var offset: CGSize {
        switch self {
        case .center: return .zero
        case .topLeft: return CGSize(width: -0.9, height: -0.8)
        case .top: return CGSize(width: 0.0, height: -0.95)
        case .topRight: return CGSize(width: 0.9, height: -0.8)
        case .left: return CGSize(width: -1.0, height: 0.0)
        case .right: return CGSize(width: 1.0, height: 0.0)
        case .bottomLeft: return CGSize(width: -0.85, height: 0.8)
        case .bottom: return CGSize(width: 0.0, height: 0.95)
        case .bottomRight: return CGSize(width: 0.85, height: 0.8)
        }
    }

    var headTiltDegrees: Double {
        switch self {
        case .topLeft, .left, .bottomLeft: return -6.5
        case .topRight, .right, .bottomRight: return 6.5
        case .top, .center, .bottom: return 0.0
        }
    }
}

enum PetMood: String, Codable, CaseIterable, Hashable {
    case chill
    case curious
    case happy
    case nom
    case sleepy
    case surprised
    case hungry
    case focused
    case sad
    case yawning
}

enum CharacterSkin: String, Codable, CaseIterable, Hashable, Identifiable {
    case classicBlob
    case chubbyMochi
    case ghostWisp
    case customSlot

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .classicBlob: return "Пятно"
        case .chubbyMochi: return "Моти"
        case .ghostWisp: return "Облачко"
        case .customSlot: return "Своя"
        }
    }

    var assetName: String? {
        switch self {
        case .customSlot: return "CustomPetSkin"
        default: return nil
        }
    }

    var next: CharacterSkin {
        let all = Self.allCases
        guard let idx = all.firstIndex(of: self) else { return .classicBlob }
        return all[(idx + 1) % all.count]
    }
}

enum HungerStage: String, Codable, Equatable {
    case full
    case hungry
    case starving
    case hungrySleep

    var needsFood: Bool {
        self != .full
    }

    var statusLabel: String {
        switch self {
        case .full: return "сытый"
        case .hungry: return "хочет есть"
        case .starving: return "очень голоден"
        case .hungrySleep: return "спит от голода"
        }
    }
}

enum PetFocusMode: String, Codable, CaseIterable, Hashable, Identifiable {
    case normal
    case sleep
    case work
    case dnd

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .normal: return "Обычный"
        case .sleep: return "Сон"
        case .work: return "Работа"
        case .dnd: return "Не беспокоить"
        }
    }

    var systemImage: String {
        switch self {
        case .normal: return "sparkles"
        case .sleep: return "moon.zzz.fill"
        case .work: return "briefcase.fill"
        case .dnd: return "moon.fill"
        }
    }
}

struct ResolvedPalette: Equatable {
    let fill: Color
    let highlight: Color
    let shadow: Color
    let outline: Color
    let tearColor: Color
    let rimColor: Color?
    let isFlat: Bool

    static func from(_ palette: BlobPalette) -> ResolvedPalette {
        ResolvedPalette(
            fill: palette.fill,
            highlight: palette.highlight,
            shadow: palette.shadow,
            outline: palette.outline,
            tearColor: palette.tearColor,
            rimColor: nil,
            isFlat: palette == .nightBlue
        )
    }

    static func resolve(base: BlobPalette, focusMode: PetFocusMode) -> ResolvedPalette {
        switch focusMode {
        case .normal:
            return from(base)
        case .sleep:
            // Pure flat solid midnight blue sampled directly from user's Sleep Focus screenshot (no fade/gradient)
            let flatBody = Color(hex: 0x040147)
            return ResolvedPalette(
                fill: flatBody,
                highlight: flatBody,
                shadow: flatBody,
                outline: Color(hex: 0x000000),
                tearColor: base.tearColor,
                rimColor: nil,
                isFlat: true
            )
        case .work:
            return ResolvedPalette(
                fill: Color(hex: 0x64748B),
                highlight: Color(hex: 0x7E8FA6),
                shadow: Color(hex: 0x475569),
                outline: Color(hex: 0x07080C),
                tearColor: base.tearColor,
                rimColor: nil,
                isFlat: false
            )
        case .dnd:
            return ResolvedPalette(
                fill: Color(hex: 0x3B2F63),
                highlight: Color(hex: 0x524382),
                shadow: Color(hex: 0x251C42),
                outline: Color(hex: 0x07080C),
                tearColor: base.tearColor,
                rimColor: nil,
                isFlat: false
            )
        }
    }
}

enum SleepReason: String, Codable, Equatable {
    case none
    case manual
    case hungry
    case focus
}

enum PetActivity: String, Codable, CaseIterable, Hashable, Identifiable {
    case idle
    case wandering
    case fishing
    case lightbulb
    case graffiti
    case beggingFood
    case eating
    case sleeping
    case lowBattery
    case dancing

    var id: String { rawValue }

    var displayLabel: String {
        switch self {
        case .idle: return "отдыхает"
        case .wandering: return "гуляет"
        case .fishing: return "ловит рыбу"
        case .lightbulb: return "крутит лампу"
        case .graffiti: return "рисует граффити"
        case .beggingFood: return "хочет кушать"
        case .eating: return "кушает ням"
        case .sleeping: return "спит zzz"
        case .lowBattery: return "мало заряда"
        case .dancing: return "танцует под музыку"
        }
    }

    static var autonomousPool: [PetActivity] {
        [.wandering, .wandering, .fishing, .lightbulb, .graffiti]
    }

    static var selectableDebugCases: [PetActivity] {
        [.graffiti, .fishing, .lightbulb, .wandering]
    }
}

enum BlobPalette: String, Codable, CaseIterable, Hashable, Identifiable {
    case iceBlue
    case nightBlue
    case classicGray
    case lilac
    case mint
    case peach

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .iceBlue: return "Пятно"
        case .nightBlue: return "Синий"
        case .classicGray: return "Серый"
        case .lilac: return "Сирень"
        case .mint: return "Мята"
        case .peach: return "Персик"
        }
    }

    var fill: Color {
        switch self {
        case .iceBlue: return Color(hex: 0xB8D5ED)
        case .nightBlue: return Color(hex: 0x040147)
        case .classicGray: return Color(hex: 0x9CA2AD)
        case .lilac: return Color(hex: 0xC4B5E6)
        case .mint: return Color(hex: 0xA7DEC9)
        case .peach: return Color(hex: 0xF2C4B3)
        }
    }

    var highlight: Color {
        switch self {
        case .iceBlue: return Color(hex: 0xC6DFF3)
        case .nightBlue: return Color(hex: 0x040147)
        case .classicGray: return Color(hex: 0xB2B8C2)
        case .lilac: return Color(hex: 0xD7CDF0)
        case .mint: return Color(hex: 0xBEE9D8)
        case .peach: return Color(hex: 0xF8D7CA)
        }
    }

    var shadow: Color {
        switch self {
        case .iceBlue: return Color(hex: 0x9FC1DD)
        case .nightBlue: return Color(hex: 0x040147)
        case .classicGray: return Color(hex: 0x7E8490)
        case .lilac: return Color(hex: 0xA394C9)
        case .mint: return Color(hex: 0x82BCA7)
        case .peach: return Color(hex: 0xD6A28F)
        }
    }

    var outline: Color {
        self == .nightBlue ? Color(hex: 0x000000) : Color(hex: 0x07080C)
    }

    var tearColor: Color {
        Color(hex: 0x37BEF6)
    }

    var next: BlobPalette {
        let all = Self.allCases
        guard let idx = all.firstIndex(of: self) else { return .iceBlue }
        return all[(idx + 1) % all.count]
    }
}

enum FocusBedtimeStage: Equatable {
    case none
    case onStoolLit
    case unscrewedDark
    case saidSpok
}

enum FocusWakeStage: Equatable {
    case none
    case yawn
    case onStoolScrewing
    case lightTurnedOn
}

enum PetBatteryMonitor {
    static let lowBatteryThreshold: Int = 20

    /// Always `nil` on iOS; used by the macOS emulator to simulate battery levels.
    static var debugBatteryPercent: Int? = nil
    static var debugIsCharging: Bool = false

    static func currentReading(
        fallbackPercent: Int? = nil,
        fallbackCharging: Bool = false
    ) -> (percent: Int?, isCharging: Bool) {
        if let simulated = debugBatteryPercent {
            return (max(0, min(100, simulated)), debugIsCharging)
        }
        #if canImport(UIKit)
        let device = UIDevice.current
        if !device.isBatteryMonitoringEnabled {
            device.isBatteryMonitoringEnabled = true
        }
        let level = device.batteryLevel
        if level >= 0 {
            let pct = max(0, min(100, Int((level * 100.0).rounded())))
            let charging = device.batteryState == .charging || device.batteryState == .full
            return (pct, charging)
        }
        #endif
        return (fallbackPercent, fallbackCharging)
    }

    static func isLowBattery(percent: Int?, isCharging: Bool) -> Bool {
        guard let percent, !isCharging else { return false }
        return percent < lowBatteryThreshold
    }
}

enum PetMusicMonitor {
    /// Always `nil` on iOS; used by the macOS emulator to simulate playing music.
    static var debugMusicPlaying: Bool? = nil

    static func isPlaying(fallback: Bool = false) -> Bool {
        if let simulated = debugMusicPlaying {
            return simulated
        }
        #if canImport(AVFoundation) && os(iOS)
        let session = AVAudioSession.sharedInstance()
        return session.isOtherAudioPlaying || session.secondaryAudioShouldBeSilencedHint
        #else
        return fallback
        #endif
    }
}

struct PetSnapshot: Equatable {
    let state: PetState
    let date: Date
    let satiety: Int
    let moodScore: Int
    let hungerStage: HungerStage
    let focusMode: PetFocusMode
    let resolvedPalette: ResolvedPalette
    let isSleeping: Bool
    let sleepReason: SleepReason
    let focusBedtimeStage: FocusBedtimeStage
    let focusWakeStage: FocusWakeStage
    let batteryPercent: Int?
    let isCharging: Bool
    let isLowBattery: Bool
    let isMusicPlaying: Bool
    let activity: PetActivity
    let mood: PetMood
    let gaze: GazeZone
    let roomLightOn: Bool
    let fishingHasBite: Bool
    let graffitiCelebrating: Bool
    let wanderOffsetX: CGFloat
    let wanderOffsetY: CGFloat
    let facingRight: Bool
    let isWalking: Bool

    var focusBedtimeActive: Bool {
        focusBedtimeStage != .none
    }

    var focusWakeActive: Bool {
        focusWakeStage != .none
    }
}

struct PetState: Codable, Equatable {
    static let hungerRatePerHour: Double = 12.5 // 100% -> 40% in 4.8h, 100% -> 0% in 8.0h
    static let hungryThreshold: Int = 40
    static let hungrySleepHoursAtZero: Double = 4.0 // 8h + 4h = 12h total without food
    static let activitySlotSeconds: TimeInterval = 60.0 // 1-minute autonomous steps on widgets

    var taps: Int
    var moodScore: Int
    var satiety: Int
    var gaze: GazeZone
    var mood: PetMood
    var isSleeping: Bool
    var sleepReason: SleepReason
    var palette: BlobPalette
    var focusMode: PetFocusMode
    var focusSleepDismissed: Bool
    var focusSleepStartedAt: Date?
    var focusWakeStartedAt: Date?
    var skin: CharacterSkin
    var showTear: Bool
    var lastInteraction: Date
    var lastStateUpdate: Date
    var lastFedAt: Date
    var zeroSatietySince: Date?
    var scheduleSeed: UInt64
    var debugForcedActivity: PetActivity?
    var lastKnownBatteryPercent: Int?
    var lastKnownCharging: Bool
    var lastKnownMusicPlaying: Bool

    init(
        taps: Int = 0,
        moodScore: Int = 82,
        satiety: Int = 100,
        gaze: GazeZone = .center,
        mood: PetMood = .chill,
        isSleeping: Bool = false,
        sleepReason: SleepReason = .none,
        palette: BlobPalette = .iceBlue,
        focusMode: PetFocusMode = .normal,
        focusSleepDismissed: Bool = false,
        focusSleepStartedAt: Date? = nil,
        focusWakeStartedAt: Date? = nil,
        skin: CharacterSkin = .classicBlob,
        showTear: Bool = true,
        lastInteraction: Date = PetStore.now,
        lastStateUpdate: Date? = nil,
        lastFedAt: Date? = nil,
        zeroSatietySince: Date? = nil,
        scheduleSeed: UInt64 = 0x5A17_BEEF,
        debugForcedActivity: PetActivity? = nil,
        lastKnownBatteryPercent: Int? = nil,
        lastKnownCharging: Bool = false,
        lastKnownMusicPlaying: Bool = false
    ) {
        let anchor = lastStateUpdate ?? lastInteraction
        self.taps = taps
        self.moodScore = moodScore
        self.satiety = satiety
        self.gaze = gaze
        self.mood = mood
        self.isSleeping = isSleeping
        self.sleepReason = sleepReason
        self.palette = palette
        self.focusMode = focusMode
        self.focusSleepDismissed = focusSleepDismissed
        self.focusSleepStartedAt = focusSleepStartedAt
        self.focusWakeStartedAt = focusWakeStartedAt
        self.skin = skin
        self.showTear = showTear
        self.lastInteraction = lastInteraction
        self.lastStateUpdate = anchor
        self.lastFedAt = lastFedAt ?? anchor.addingTimeInterval(-60)
        self.zeroSatietySince = zeroSatietySince
        self.scheduleSeed = scheduleSeed
        self.debugForcedActivity = debugForcedActivity
        self.lastKnownBatteryPercent = lastKnownBatteryPercent
        self.lastKnownCharging = lastKnownCharging
        self.lastKnownMusicPlaying = lastKnownMusicPlaying
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let fallbackNow = Date()
        taps = try c.decodeIfPresent(Int.self, forKey: .taps) ?? 0
        moodScore = try c.decodeIfPresent(Int.self, forKey: .moodScore) ?? 82
        satiety = try c.decodeIfPresent(Int.self, forKey: .satiety) ?? 100
        gaze = try c.decodeIfPresent(GazeZone.self, forKey: .gaze) ?? .center
        mood = try c.decodeIfPresent(PetMood.self, forKey: .mood) ?? .chill
        isSleeping = try c.decodeIfPresent(Bool.self, forKey: .isSleeping) ?? false
        sleepReason = try c.decodeIfPresent(SleepReason.self, forKey: .sleepReason) ?? (isSleeping ? .manual : .none)
        palette = try c.decodeIfPresent(BlobPalette.self, forKey: .palette) ?? .iceBlue
        focusMode = try c.decodeIfPresent(PetFocusMode.self, forKey: .focusMode) ?? .normal
        focusSleepDismissed = try c.decodeIfPresent(Bool.self, forKey: .focusSleepDismissed) ?? false
        focusSleepStartedAt = try c.decodeIfPresent(Date.self, forKey: .focusSleepStartedAt)
        focusWakeStartedAt = try c.decodeIfPresent(Date.self, forKey: .focusWakeStartedAt)
        skin = try c.decodeIfPresent(CharacterSkin.self, forKey: .skin) ?? .classicBlob
        showTear = try c.decodeIfPresent(Bool.self, forKey: .showTear) ?? true
        lastInteraction = try c.decodeIfPresent(Date.self, forKey: .lastInteraction) ?? fallbackNow
        lastStateUpdate = try c.decodeIfPresent(Date.self, forKey: .lastStateUpdate) ?? lastInteraction
        lastFedAt = try c.decodeIfPresent(Date.self, forKey: .lastFedAt) ?? lastStateUpdate.addingTimeInterval(-60)
        zeroSatietySince = try c.decodeIfPresent(Date.self, forKey: .zeroSatietySince)
        scheduleSeed = try c.decodeIfPresent(UInt64.self, forKey: .scheduleSeed) ?? 0x5A17_BEEF
        debugForcedActivity = try c.decodeIfPresent(PetActivity.self, forKey: .debugForcedActivity)
        lastKnownBatteryPercent = try c.decodeIfPresent(Int.self, forKey: .lastKnownBatteryPercent)
        lastKnownCharging = try c.decodeIfPresent(Bool.self, forKey: .lastKnownCharging) ?? false
        lastKnownMusicPlaying = try c.decodeIfPresent(Bool.self, forKey: .lastKnownMusicPlaying) ?? false
    }

    func hoursSpentAtZero(at date: Date) -> Double {
        let elapsedHours = max(0, date.timeIntervalSince(lastStateUpdate) / 3600.0)
        if satiety <= 0 {
            let zeroAnchor = zeroSatietySince ?? lastStateUpdate
            return max(0, date.timeIntervalSince(zeroAnchor) / 3600.0)
        }
        let rawSatiety = Double(satiety) - elapsedHours * Self.hungerRatePerHour
        if rawSatiety >= 0 { return 0 }
        return -rawSatiety / Self.hungerRatePerHour
    }

    func evaluated(at date: Date) -> PetSnapshot {
        let elapsedHours = max(0, date.timeIntervalSince(lastStateUpdate) / 3600.0)
        let rawSatiety = Double(satiety) - elapsedHours * Self.hungerRatePerHour
        let currentSatiety = satiety <= 0 ? 0 : max(0, min(100, Int(rawSatiety.rounded())))
        let hoursAtZero = hoursSpentAtZero(at: date)

        let hungerStage: HungerStage
        if hoursAtZero >= Self.hungrySleepHoursAtZero {
            hungerStage = .hungrySleep
        } else if currentSatiety == 0 {
            hungerStage = .starving
        } else if currentSatiety <= Self.hungryThreshold {
            hungerStage = .hungry
        } else {
            hungerStage = .full
        }

        // Gentle mood decay only when hungry (never drops below 15, pet never dies)
        let moodPenalty: Int
        if currentSatiety <= Self.hungryThreshold {
            let hungryHours: Double
            if satiety <= Self.hungryThreshold {
                hungryHours = elapsedHours
            } else {
                let hoursUntilHungry = Double(satiety - Self.hungryThreshold) / Self.hungerRatePerHour
                hungryHours = max(0, elapsedHours - hoursUntilHungry)
            }
            moodPenalty = Int(min(60.0, (hungryHours * 3.5).rounded()))
        } else {
            moodPenalty = 0
        }
        let currentMoodScore = max(15, min(100, moodScore - moodPenalty))

        let sinceInteraction = date.timeIntervalSince(lastInteraction)
        let sinceFed = date.timeIntervalSince(lastFedAt)
        let recentlyInteracted = sinceInteraction >= 0 && sinceInteraction < 12

        var resolvedPalette = ResolvedPalette.resolve(base: palette, focusMode: focusMode)

        let battery = PetBatteryMonitor.currentReading(
            fallbackPercent: lastKnownBatteryPercent,
            fallbackCharging: lastKnownCharging
        )
        let isLowBattery = PetBatteryMonitor.isLowBattery(
            percent: battery.percent,
            isCharging: battery.isCharging
        )
        let isMusicPlaying = PetMusicMonitor.isPlaying(fallback: lastKnownMusicPlaying)

        // Determine sleep state & reason (4-stage mini-comic for Sleep Focus widgets)
        var resolvedSleeping = false
        var resolvedSleepReason: SleepReason = .none
        var drowsyAfterPoke = false
        var focusBedtimeStage: FocusBedtimeStage = .none
        var focusWakeStage: FocusWakeStage = .none

        if isSleeping && sleepReason == .manual {
            resolvedSleeping = true
            resolvedSleepReason = .manual
        } else if focusMode == .sleep && !focusSleepDismissed {
            if let started = focusSleepStartedAt {
                let bedElapsed = date.timeIntervalSince(started)
                if bedElapsed >= 0 && bedElapsed < 3.5 {
                    resolvedSleepReason = .focus
                    focusBedtimeStage = .onStoolLit
                    resolvedPalette = ResolvedPalette.from(palette)
                } else if bedElapsed >= 3.5 && bedElapsed < 7.5 {
                    resolvedSleepReason = .focus
                    focusBedtimeStage = .unscrewedDark
                } else if bedElapsed >= 7.5 && bedElapsed < 11.5 {
                    resolvedSleepReason = .focus
                    focusBedtimeStage = .saidSpok
                } else {
                    resolvedSleeping = true
                    resolvedSleepReason = .focus
                }
            } else {
                resolvedSleeping = true
                resolvedSleepReason = .focus
            }
        } else if hungerStage == .hungrySleep {
            if !isSleeping && sinceInteraction >= 0 && sinceInteraction < 25 {
                resolvedSleeping = false
                resolvedSleepReason = .hungry
                drowsyAfterPoke = true
            } else {
                resolvedSleeping = true
                resolvedSleepReason = .hungry
            }
        }

        if !resolvedSleeping && focusBedtimeStage == .none && focusMode != .sleep,
           let wakeStart = focusWakeStartedAt {
            let wakeElapsed = date.timeIntervalSince(wakeStart)
            if wakeElapsed >= 0 && wakeElapsed < 3.5 {
                focusWakeStage = .yawn
                resolvedPalette = ResolvedPalette.resolve(base: palette, focusMode: .sleep)
            } else if wakeElapsed >= 3.5 && wakeElapsed < 7.5 {
                focusWakeStage = .onStoolScrewing
                resolvedPalette = ResolvedPalette.resolve(base: palette, focusMode: .sleep)
            } else if wakeElapsed >= 7.5 && wakeElapsed < 11.5 {
                focusWakeStage = .lightTurnedOn
            }
        }

        // Slot-based deterministic pseudo-random schedule (active roaming & scenes)
        let slotIndex = Int64(floor(date.timeIntervalSinceReferenceDate / Self.activitySlotSeconds))
        let h = Self.splitMix64(scheduleSeed ^ (UInt64(bitPattern: slotIndex) &* 0x9E37_79B9_7F4A_7C15))
        let pickedAutonomous = Self.rawAutonomousActivity(seed: scheduleSeed, slot: slotIndex)

        let waypointsX: [CGFloat] = [-0.90, -0.42, 0.15, 0.72, 0.88, 0.35, -0.22, -0.76]
        let waypointsY: [CGFloat] = [0.25, -0.35, 0.15, -0.30, 0.25, -0.25, 0.20, -0.20]
        let wpCount = Int64(waypointsX.count)
        let seedShift = Int64(scheduleSeed & 7)
        let currWpIdx = Int(((slotIndex + seedShift) % wpCount + wpCount) % wpCount)
        let prevWpIdx = Int(((slotIndex - 1 + seedShift) % wpCount + wpCount) % wpCount)

        var activity: PetActivity
        var resolvedMood: PetMood = mood
        var resolvedGaze: GazeZone = gaze
        var roomLightOn = true
        var fishingHasBite = false
        var graffitiCelebrating = false
        var wanderOffsetX: CGFloat = 0
        var wanderOffsetY: CGFloat = 0
        var facingRight = true
        var isWalking = false

        if focusBedtimeStage == .onStoolLit {
            activity = .lightbulb
            roomLightOn = true
            resolvedMood = .focused
            resolvedGaze = .top
        } else if focusBedtimeStage == .unscrewedDark {
            activity = .lightbulb
            roomLightOn = false
            resolvedMood = .surprised
            resolvedGaze = .top
        } else if focusBedtimeStage == .saidSpok {
            activity = .sleeping
            roomLightOn = false
            resolvedMood = .sleepy
            resolvedGaze = .center
        } else if focusWakeStage == .yawn {
            activity = .idle
            roomLightOn = false
            resolvedMood = .yawning
            resolvedGaze = .center
        } else if focusWakeStage == .onStoolScrewing {
            activity = .lightbulb
            roomLightOn = false
            resolvedMood = .focused
            resolvedGaze = .top
        } else if focusWakeStage == .lightTurnedOn {
            activity = .lightbulb
            roomLightOn = true
            resolvedMood = .happy
            resolvedGaze = .top
        } else if resolvedSleeping {
            activity = .sleeping
            resolvedMood = .sleepy
            resolvedGaze = .bottom
        } else if drowsyAfterPoke {
            activity = .beggingFood
            resolvedMood = .sleepy
            resolvedGaze = .center
        } else if sinceFed >= 0 && sinceFed < 12 {
            activity = .eating
            resolvedMood = .nom
            resolvedGaze = .center
        } else if let forced = debugForcedActivity {
            activity = forced
            switch forced {
            case .lightbulb:
                roomLightOn = (h & 1) == 0
                wanderOffsetX = 0
                wanderOffsetY = -0.65
                resolvedMood = roomLightOn ? .focused : .surprised
                resolvedGaze = roomLightOn ? .top : .center
            case .fishing:
                fishingHasBite = (h % 2) == 0
                wanderOffsetX = -0.35
                wanderOffsetY = 0.15
                facingRight = true
                resolvedMood = fishingHasBite ? .happy : .focused
                resolvedGaze = .bottomRight
            case .graffiti:
                graffitiCelebrating = (h & 1) == 1
                if graffitiCelebrating {
                    wanderOffsetX = 0.0
                    wanderOffsetY = -0.55
                    resolvedMood = .happy
                    resolvedGaze = .center
                } else {
                    wanderOffsetX = -0.15
                    wanderOffsetY = 0.05
                    resolvedMood = .focused
                    resolvedGaze = .topRight
                }
            case .wandering:
                wanderOffsetX = waypointsX[currWpIdx]
                wanderOffsetY = waypointsY[currWpIdx]
                facingRight = wanderOffsetX >= waypointsX[prevWpIdx]
                isWalking = true
                resolvedMood = (h % 3 == 0) ? .curious : .chill
                resolvedGaze = facingRight ? .right : .left
            case .beggingFood:
                resolvedMood = .hungry
                resolvedGaze = .center
                wanderOffsetX = (h & 1 == 0) ? -0.25 : 0.25
                wanderOffsetY = 0.1
                facingRight = wanderOffsetX >= 0
                isWalking = true
            case .eating:
                resolvedMood = .nom
                resolvedGaze = .center
            case .sleeping:
                resolvedSleeping = true
                resolvedMood = .sleepy
                resolvedGaze = .bottom
            case .lowBattery:
                resolvedMood = .sad
                resolvedGaze = .bottom
                wanderOffsetX = 0
                wanderOffsetY = 0.25
            case .dancing:
                resolvedMood = .happy
                let beatDir = (h & 1) == 0
                facingRight = beatDir
                resolvedGaze = beatDir ? .topRight : .topLeft
                wanderOffsetX = beatDir ? 0.16 : -0.16
                wanderOffsetY = -0.30
            case .idle:
                resolvedMood = .chill
                resolvedGaze = .center
            }
        } else if isMusicPlaying {
            activity = .dancing
            resolvedMood = .happy
            let beatDir = (h & 1) == 0
            facingRight = beatDir
            resolvedGaze = beatDir ? .topRight : .topLeft
            wanderOffsetX = beatDir ? 0.16 : -0.16
            wanderOffsetY = -0.30
        } else if isLowBattery {
            activity = .lowBattery
            resolvedMood = .sad
            resolvedGaze = .bottom
            wanderOffsetX = 0
            wanderOffsetY = 0.25
        } else if hungerStage == .starving {
            activity = .beggingFood
            resolvedMood = .hungry
            resolvedGaze = .center
            wanderOffsetX = (h & 1 == 0) ? -0.25 : 0.25
            wanderOffsetY = 0.1
            facingRight = wanderOffsetX >= 0
            isWalking = true
        } else if hungerStage == .hungry && (h % 10) < 5 {
            activity = .beggingFood
            resolvedMood = .hungry
            resolvedGaze = (h % 3 == 0) ? .bottomRight : .center
            wanderOffsetX = (h & 1 == 0) ? -0.25 : 0.25
            wanderOffsetY = 0.1
            facingRight = wanderOffsetX >= 0
            isWalking = true
        } else if recentlyInteracted {
            activity = .idle
        } else {
            var chosen = pickedAutonomous
            if hungerStage == .hungry && chosen != .wandering && chosen != .fishing {
                chosen = (h & 1) == 0 ? .wandering : .fishing
            }
            activity = chosen
            switch activity {
            case .lightbulb:
                roomLightOn = (h & 1) == 0
                wanderOffsetX = 0
                wanderOffsetY = -0.65
                resolvedMood = roomLightOn ? .focused : .surprised
                resolvedGaze = roomLightOn ? .top : .center
            case .fishing:
                fishingHasBite = (h % 2) == 0
                wanderOffsetX = -0.35
                wanderOffsetY = 0.15
                facingRight = true
                resolvedMood = fishingHasBite ? .happy : .focused
                resolvedGaze = .bottomRight
            case .graffiti:
                graffitiCelebrating = (h & 1) == 1
                if graffitiCelebrating {
                    wanderOffsetX = 0.0
                    wanderOffsetY = -0.55
                    resolvedMood = .happy
                    resolvedGaze = .center
                } else {
                    wanderOffsetX = -0.15
                    wanderOffsetY = 0.05
                    resolvedMood = .focused
                    resolvedGaze = .topRight
                }
            case .wandering:
                wanderOffsetX = waypointsX[currWpIdx]
                wanderOffsetY = waypointsY[currWpIdx]
                facingRight = wanderOffsetX >= waypointsX[prevWpIdx]
                isWalking = true
                resolvedMood = (h % 3 == 0) ? .curious : .chill
                resolvedGaze = facingRight ? .right : .left
            default:
                resolvedMood = .chill
                resolvedGaze = .center
            }
        }

        // Visual-only communication: text speech bubbles are disabled everywhere.
        return PetSnapshot(
            state: self,
            date: date,
            satiety: currentSatiety,
            moodScore: currentMoodScore,
            hungerStage: hungerStage,
            focusMode: focusMode,
            resolvedPalette: resolvedPalette,
            isSleeping: resolvedSleeping,
            sleepReason: resolvedSleepReason,
            focusBedtimeStage: focusBedtimeStage,
            focusWakeStage: focusWakeStage,
            batteryPercent: battery.percent,
            isCharging: battery.isCharging,
            isLowBattery: isLowBattery,
            isMusicPlaying: isMusicPlaying,
            activity: activity,
            mood: resolvedMood,
            gaze: resolvedGaze,
            roomLightOn: roomLightOn,
            fishingHasBite: fishingHasBite,
            graffitiCelebrating: graffitiCelebrating,
            wanderOffsetX: wanderOffsetX,
            wanderOffsetY: wanderOffsetY,
            facingRight: facingRight,
            isWalking: isWalking
        )
    }

    func nextHungerMilestones(after date: Date) -> [Date] {
        var result: [Date] = []
        if satiety > Self.hungryThreshold {
            let hrs = Double(satiety - Self.hungryThreshold) / Self.hungerRatePerHour
            let d = lastStateUpdate.addingTimeInterval(hrs * 3600.0 + 5)
            if d > date { result.append(d) }
        }
        if satiety > 0 {
            let hrs = Double(satiety) / Self.hungerRatePerHour
            let d = lastStateUpdate.addingTimeInterval(hrs * 3600.0 + 5)
            if d > date { result.append(d) }
            let sleepDate = lastStateUpdate.addingTimeInterval((hrs + Self.hungrySleepHoursAtZero) * 3600.0 + 5)
            if sleepDate > date { result.append(sleepDate) }
        } else {
            let zeroAnchor = zeroSatietySince ?? lastStateUpdate
            let sleepDate = zeroAnchor.addingTimeInterval(Self.hungrySleepHoursAtZero * 3600.0 + 5)
            if sleepDate > date { result.append(sleepDate) }
        }
        return result
    }

    private static func rawAutonomousActivity(seed: UInt64, slot: Int64) -> PetActivity {
        let h = splitMix64(seed ^ (UInt64(bitPattern: slot) &* 0xD1B5_4A32_D192_ED03))
        let pool = PetActivity.autonomousPool
        return pool[Int(h % UInt64(pool.count))]
    }

    private static func splitMix64(_ x: UInt64) -> UInt64 {
        var z = x &+ 0x9E37_79B9_7F4A_7C15
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}

enum PetStore {
    private static let stateKey = "krugly_krug_pet_state_v3"
    private static let fallbackGroup = "group.com.looklikecarti.kruglykrug"

    /// Always 0 on iOS; used by the macOS emulator for time-travel testing of hunger & sleep.
    static var debugTimeOffset: TimeInterval = 0

    static var now: Date {
        Date().addingTimeInterval(debugTimeOffset)
    }

    static let activeAppGroup: String? = {
        var candidates: [String] = []
        if let bid = Bundle.main.bundleIdentifier, !bid.isEmpty {
            let base = bid.hasSuffix(".widget")
                ? String(bid.dropLast(".widget".count))
                : bid
            candidates.append("group.\(base)")
        }
        if !candidates.contains(fallbackGroup) {
            candidates.append(fallbackGroup)
        }
        for groupID in candidates {
            if FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: groupID) != nil {
                return groupID
            }
        }
        return nil
    }()

    static var isAppGroupActive: Bool {
        activeAppGroup != nil
    }

    private static var defaults: UserDefaults {
        if let groupID = activeAppGroup, let shared = UserDefaults(suiteName: groupID) {
            return shared
        }
        return .standard
    }

    static func load() -> PetState {
        guard let data = defaults.data(forKey: stateKey),
              let decoded = try? JSONDecoder().decode(PetState.self, from: data) else {
            return PetState()
        }
        return decoded
    }

    static func save(_ state: PetState) {
        guard let data = try? JSONEncoder().encode(state) else { return }
        defaults.set(data, forKey: stateKey)
        DispatchQueue.main.async {
            NotificationCenter.default.post(name: .petStateDidChange, object: nil)
        }
    }

    private static func clampScore(_ value: Int) -> Int {
        max(0, min(100, value))
    }

    /// Bakes accumulated hunger & mood decay up to `date` before applying a user mutation.
    private static func materialize(_ raw: PetState, at date: Date) -> PetState {
        var state = raw
        let hoursAtZero = state.hoursSpentAtZero(at: date)
        let snap = state.evaluated(at: date)
        state.satiety = snap.satiety
        state.moodScore = snap.moodScore
        state.lastStateUpdate = date
        if snap.satiety == 0 {
            if state.zeroSatietySince == nil {
                state.zeroSatietySince = date.addingTimeInterval(-hoursAtZero * 3600.0)
            }
        } else {
            state.zeroSatietySince = nil
        }
        return state
    }

    @discardableResult
    static func feed(amount: Int = 38) -> PetState {
        let t = now
        var state = materialize(load(), at: t)
        state.isSleeping = false
        state.sleepReason = .none
        if state.focusMode == .sleep {
            state.focusSleepDismissed = true
            state.focusSleepStartedAt = nil
        }
        state.focusWakeStartedAt = nil
        state.satiety = clampScore(state.satiety + amount)
        if state.satiety > 0 {
            state.zeroSatietySince = nil
        }
        state.moodScore = clampScore(state.moodScore + 10)
        state.mood = .nom
        state.gaze = .center
        state.taps += 1
        state.lastFedAt = t
        state.lastInteraction = t
        save(state)
        return state
    }

    @discardableResult
    static func look(at zone: GazeZone) -> PetState {
        let t = now
        var state = materialize(load(), at: t)
        let snap = state.evaluated(at: t)
        if snap.hungerStage == .hungrySleep {
            state.isSleeping = false
            state.sleepReason = .hungry
            state.mood = .sleepy
        } else {
            state.isSleeping = false
            state.sleepReason = .none
            if state.focusMode == .sleep {
                state.focusSleepDismissed = true
                state.focusSleepStartedAt = nil
            }
            state.mood = zone == .center ? .curious : .chill
        }
        state.focusWakeStartedAt = nil
        state.gaze = zone
        state.taps += 1
        state.moodScore = clampScore(state.moodScore + 2)
        state.lastInteraction = t
        save(state)
        return state
    }

    @discardableResult
    static func poke() -> PetState {
        let t = now
        var state = materialize(load(), at: t)
        let snap = state.evaluated(at: t)
        state.taps += 1
        state.lastInteraction = t
        if snap.hungerStage == .hungrySleep {
            // Wakes groggily without refilling satiety; falls back asleep after 25s
            state.isSleeping = false
            state.sleepReason = .hungry
            state.mood = .sleepy
            state.gaze = .center
        } else if snap.isSleeping || snap.focusBedtimeActive {
            state.isSleeping = false
            state.sleepReason = .none
            if state.focusMode == .sleep {
                // User can wake the pet while keeping the Sleep Focus flat midnight-blue color
                state.focusSleepDismissed = true
                state.focusSleepStartedAt = nil
            }
            state.mood = .surprised
            state.gaze = .center
        } else {
            state.moodScore = clampScore(state.moodScore + 6)
            state.gaze = .center
            let nextMoods: [PetMood] = [.happy, .curious, .surprised]
            state.mood = nextMoods[state.taps % nextMoods.count]
        }
        state.focusWakeStartedAt = nil
        save(state)
        return state
    }

    @discardableResult
    static func toggleSleep() -> PetState {
        let t = now
        var state = materialize(load(), at: t)
        let snap = state.evaluated(at: t)
        state.lastInteraction = t
        if snap.isSleeping || snap.focusBedtimeActive {
            state.isSleeping = false
            state.sleepReason = (snap.hungerStage == .hungrySleep) ? .hungry : .none
            if state.focusMode == .sleep {
                state.focusSleepDismissed = true
                state.focusSleepStartedAt = nil
            }
            state.mood = snap.hungerStage == .hungrySleep ? .sleepy : .curious
            state.gaze = .center
        } else {
            state.isSleeping = true
            if state.focusMode == .sleep {
                state.sleepReason = .focus
                state.focusSleepDismissed = false
                state.focusSleepStartedAt = t
            } else {
                state.sleepReason = .manual
            }
            state.mood = .sleepy
            state.gaze = .bottom
        }
        state.focusWakeStartedAt = nil
        save(state)
        return state
    }

    @discardableResult
    static func applyFocusMode(_ mode: PetFocusMode) -> PetState {
        let t = now
        var state = materialize(load(), at: t)
        let wasSleepFocus = state.focusMode == .sleep
        state.focusMode = mode
        if mode == .sleep {
            state.isSleeping = true
            state.sleepReason = .focus
            state.focusSleepDismissed = false
            state.focusSleepStartedAt = t
            state.focusWakeStartedAt = nil
            state.debugForcedActivity = nil
            state.mood = .focused
            state.gaze = .top
        } else if wasSleepFocus {
            state.isSleeping = false
            state.sleepReason = .none
            state.focusSleepDismissed = false
            state.focusSleepStartedAt = nil
            state.focusWakeStartedAt = t
            state.debugForcedActivity = nil
            state.mood = .yawning
            state.gaze = .center
        } else if state.sleepReason == .focus || state.focusSleepStartedAt != nil {
            state.isSleeping = false
            state.sleepReason = .none
            state.focusSleepDismissed = false
            state.focusSleepStartedAt = nil
            state.focusWakeStartedAt = nil
            state.mood = .curious
            state.gaze = .center
        } else {
            state.focusSleepDismissed = false
            state.focusSleepStartedAt = nil
            state.focusWakeStartedAt = nil
        }
        state.lastInteraction = t
        save(state)
        return state
    }

    @discardableResult
    static func cyclePalette() -> PetState {
        let t = now
        var state = materialize(load(), at: t)
        state.palette = state.palette.next
        state.lastInteraction = t
        save(state)
        return state
    }

    @discardableResult
    static func setPalette(_ palette: BlobPalette) -> PetState {
        let t = now
        var state = materialize(load(), at: t)
        state.palette = palette
        state.lastInteraction = t
        save(state)
        return state
    }

    @discardableResult
    static func setSkin(_ skin: CharacterSkin) -> PetState {
        let t = now
        var state = materialize(load(), at: t)
        state.skin = skin
        state.lastInteraction = t
        save(state)
        return state
    }

    @discardableResult
    static func setForcedActivity(_ activity: PetActivity?) -> PetState {
        var state = load()
        state.debugForcedActivity = activity
        if activity != nil {
            state.isSleeping = false
            state.sleepReason = .none
            state.focusWakeStartedAt = nil
            if state.focusMode == .sleep {
                state.focusSleepDismissed = true
                state.focusSleepStartedAt = nil
            }
        }
        save(state)
        return state
    }

    @discardableResult
    static func toggleTear() -> PetState {
        let t = now
        var state = materialize(load(), at: t)
        state.showTear.toggle()
        state.lastInteraction = t
        save(state)
        return state
    }

    @discardableResult
    static func updateBattery(percent: Int?, isCharging: Bool) -> PetState {
        var state = load()
        let clamped = percent.map { max(0, min(100, $0)) }
        if state.lastKnownBatteryPercent == clamped && state.lastKnownCharging == isCharging {
            return state
        }
        state.lastKnownBatteryPercent = clamped
        state.lastKnownCharging = isCharging
        save(state)
        return state
    }

    @discardableResult
    static func updateMusicPlaying(_ isPlaying: Bool) -> PetState {
        var state = load()
        if state.lastKnownMusicPlaying == isPlaying {
            return state
        }
        state.lastKnownMusicPlaying = isPlaying
        save(state)
        return state
    }

    @discardableResult
    static func petFromApp(moodBoost: Int = 4) -> PetState {
        let t = now
        var state = materialize(load(), at: t)
        let snap = state.evaluated(at: t)
        if snap.hungerStage == .hungrySleep {
            state.isSleeping = false
            state.sleepReason = .hungry
            state.mood = .sleepy
        } else {
            state.isSleeping = false
            state.sleepReason = .none
            if state.focusMode == .sleep {
                state.focusSleepDismissed = true
                state.focusSleepStartedAt = nil
            }
            state.mood = .happy
        }
        state.focusWakeStartedAt = nil
        state.moodScore = clampScore(state.moodScore + moodBoost)
        state.taps += 1
        state.lastInteraction = t
        save(state)
        return state
    }
}

extension Notification.Name {
    static let petStateDidChange = Notification.Name("kruglyPetStateDidChange")
}

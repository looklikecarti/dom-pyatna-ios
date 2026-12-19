import Foundation
import SwiftUI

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

    var bubbleLabel: String {
        switch self {
        case .center: return "мм?"
        case .topLeft: return "↖"
        case .top: return "↑"
        case .topRight: return "↗"
        case .left: return "←"
        case .right: return "→"
        case .bottomLeft: return "↙"
        case .bottom: return "↓"
        case .bottomRight: return "↘"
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
}

enum CornerItem: String, Codable, CaseIterable, Hashable, Identifiable {
    case boot
    case fish
    case heart
    case star
    case coffee

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .boot: return "Сапог"
        case .fish: return "Рыбка"
        case .heart: return "Сердце"
        case .star: return "Звезда"
        case .coffee: return "Кофе"
        }
    }

    var bubbleText: String {
        switch self {
        case .boot: return "топ-топ"
        case .fish: return "ням!"
        case .heart: return "мурр"
        case .star: return "вау!"
        case .coffee: return "бодро!"
        }
    }

    var targetMood: PetMood {
        switch self {
        case .boot: return .curious
        case .fish: return .nom
        case .heart: return .happy
        case .star: return .surprised
        case .coffee: return .happy
        }
    }

    var satietyDelta: Int {
        switch self {
        case .fish: return 22
        case .coffee: return 12
        case .boot, .heart, .star: return 5
        }
    }

    var moodDelta: Int {
        switch self {
        case .heart: return 14
        case .star: return 12
        case .fish: return 10
        case .coffee: return 8
        case .boot: return 6
        }
    }

    var next: CornerItem {
        let all = Self.allCases
        guard let idx = all.firstIndex(of: self) else { return .boot }
        return all[(idx + 1) % all.count]
    }
}

enum BlobPalette: String, Codable, CaseIterable, Hashable, Identifiable {
    case classicGray
    case graphite
    case lilac
    case mint
    case cloud

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .classicGray: return "Серый"
        case .graphite: return "Графит"
        case .lilac: return "Сирень"
        case .mint: return "Мята"
        case .cloud: return "Облако"
        }
    }

    var fill: Color {
        switch self {
        case .classicGray: return Color(hex: 0x8E929B)
        case .graphite: return Color(hex: 0x5C616B)
        case .lilac: return Color(hex: 0xA295C8)
        case .mint: return Color(hex: 0x7EB5A6)
        case .cloud: return Color(hex: 0xD2D6DF)
        }
    }

    var highlight: Color {
        switch self {
        case .classicGray: return Color(hex: 0xA9ADB6)
        case .graphite: return Color(hex: 0x747A86)
        case .lilac: return Color(hex: 0xBDB3DB)
        case .mint: return Color(hex: 0x9FCCC0)
        case .cloud: return Color(hex: 0xE6E9F0)
        }
    }

    var shadow: Color {
        switch self {
        case .classicGray: return Color(hex: 0x6F737B)
        case .graphite: return Color(hex: 0x43474F)
        case .lilac: return Color(hex: 0x7F73A3)
        case .mint: return Color(hex: 0x5D8F82)
        case .cloud: return Color(hex: 0xAEB3BE)
        }
    }

    var outline: Color {
        Color(hex: 0x111216)
    }

    var eyeWhite: Color {
        Color(hex: 0xF7F8FA)
    }

    var next: BlobPalette {
        let all = Self.allCases
        guard let idx = all.firstIndex(of: self) else { return .classicGray }
        return all[(idx + 1) % all.count]
    }
}

struct PetState: Codable, Equatable {
    var taps: Int
    var moodScore: Int
    var satiety: Int
    var gaze: GazeZone
    var mood: PetMood
    var isSleeping: Bool
    var item: CornerItem
    var palette: BlobPalette
    var showRedDrop: Bool
    var bubbleText: String
    var lastInteraction: Date

    init(
        taps: Int = 0,
        moodScore: Int = 82,
        satiety: Int = 78,
        gaze: GazeZone = .center,
        mood: PetMood = .chill,
        isSleeping: Bool = false,
        item: CornerItem = .boot,
        palette: BlobPalette = .classicGray,
        showRedDrop: Bool = true,
        bubbleText: String = "",
        lastInteraction: Date = Date()
    ) {
        self.taps = taps
        self.moodScore = moodScore
        self.satiety = satiety
        self.gaze = gaze
        self.mood = mood
        self.isSleeping = isSleeping
        self.item = item
        self.palette = palette
        self.showRedDrop = showRedDrop
        self.bubbleText = bubbleText
        self.lastInteraction = lastInteraction
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        taps = try c.decodeIfPresent(Int.self, forKey: .taps) ?? 0
        moodScore = try c.decodeIfPresent(Int.self, forKey: .moodScore) ?? 82
        satiety = try c.decodeIfPresent(Int.self, forKey: .satiety) ?? 78
        gaze = try c.decodeIfPresent(GazeZone.self, forKey: .gaze) ?? .center
        mood = try c.decodeIfPresent(PetMood.self, forKey: .mood) ?? .chill
        isSleeping = try c.decodeIfPresent(Bool.self, forKey: .isSleeping) ?? false
        item = try c.decodeIfPresent(CornerItem.self, forKey: .item) ?? .boot
        palette = try c.decodeIfPresent(BlobPalette.self, forKey: .palette) ?? .classicGray
        showRedDrop = try c.decodeIfPresent(Bool.self, forKey: .showRedDrop) ?? true
        bubbleText = try c.decodeIfPresent(String.self, forKey: .bubbleText) ?? ""
        lastInteraction = try c.decodeIfPresent(Date.self, forKey: .lastInteraction) ?? Date()
    }
}

enum PetStore {
    private static let stateKey = "krugly_krug_pet_state_v1"
    private static let fallbackGroup = "group.com.looklikecarti.kruglykrug"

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
    }

    private static func clampScore(_ value: Int) -> Int {
        max(0, min(100, value))
    }

    @discardableResult
    static func look(at zone: GazeZone) -> PetState {
        var state = load()
        state.isSleeping = false
        state.gaze = zone
        state.taps += 1
        state.moodScore = clampScore(state.moodScore + 2)
        state.mood = zone == .center ? .curious : .chill
        state.bubbleText = zone.bubbleLabel
        state.lastInteraction = Date()
        save(state)
        return state
    }

    @discardableResult
    static func poke() -> PetState {
        var state = load()
        state.taps += 1
        state.lastInteraction = Date()
        if state.isSleeping {
            state.isSleeping = false
            state.mood = .surprised
            state.gaze = .center
            state.bubbleText = "а?!"
        } else {
            state.moodScore = clampScore(state.moodScore + 6)
            state.gaze = .center
            let nextMoods: [PetMood] = [.happy, .curious, .surprised]
            state.mood = nextMoods[state.taps % nextMoods.count]
            let phrases = ["хех", "ой!", "мм?", "мурр", "тут я"]
            state.bubbleText = phrases[state.taps % phrases.count]
        }
        save(state)
        return state
    }

    @discardableResult
    static func useItem() -> PetState {
        var state = load()
        state.isSleeping = false
        state.taps += 1
        state.gaze = .bottomRight
        state.mood = state.item.targetMood
        state.satiety = clampScore(state.satiety + state.item.satietyDelta)
        state.moodScore = clampScore(state.moodScore + state.item.moodDelta)
        state.bubbleText = state.item.bubbleText
        state.lastInteraction = Date()
        save(state)
        return state
    }

    @discardableResult
    static func toggleSleep() -> PetState {
        var state = load()
        state.isSleeping.toggle()
        state.lastInteraction = Date()
        if state.isSleeping {
            state.mood = .sleepy
            state.gaze = .bottom
            state.bubbleText = "zzz"
        } else {
            state.mood = .curious
            state.gaze = .center
            state.bubbleText = "ура"
        }
        save(state)
        return state
    }

    @discardableResult
    static func cyclePalette() -> PetState {
        var state = load()
        state.palette = state.palette.next
        state.lastInteraction = Date()
        save(state)
        return state
    }

    @discardableResult
    static func setPalette(_ palette: BlobPalette) -> PetState {
        var state = load()
        state.palette = palette
        state.lastInteraction = Date()
        save(state)
        return state
    }

    @discardableResult
    static func cycleItem() -> PetState {
        var state = load()
        state.item = state.item.next
        state.gaze = .bottomRight
        state.mood = .curious
        state.bubbleText = state.item.displayName.lowercased()
        state.lastInteraction = Date()
        save(state)
        return state
    }

    @discardableResult
    static func setItem(_ item: CornerItem) -> PetState {
        var state = load()
        state.item = item
        state.gaze = .bottomRight
        state.mood = .curious
        state.bubbleText = item.displayName.lowercased()
        state.lastInteraction = Date()
        save(state)
        return state
    }

    @discardableResult
    static func toggleRedDrop() -> PetState {
        var state = load()
        state.showRedDrop.toggle()
        state.lastInteraction = Date()
        save(state)
        return state
    }

    @discardableResult
    static func petFromApp(moodBoost: Int = 4) -> PetState {
        var state = load()
        state.isSleeping = false
        state.mood = .happy
        state.moodScore = clampScore(state.moodScore + moodBoost)
        state.taps += 1
        state.bubbleText = "мурр"
        state.lastInteraction = Date()
        save(state)
        return state
    }
}

import AppIntents
import WidgetKit

enum PetFocusAppEnum: String, AppEnum {
    case normal
    case sleep
    case work
    case dnd

    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Режим фокусирования"

    static var caseDisplayRepresentations: [PetFocusAppEnum: DisplayRepresentation] = [
        .normal: "Обычный",
        .sleep: "Сон",
        .work: "Работа",
        .dnd: "Не беспокоить"
    ]

    var displayName: String {
        petFocusMode.displayName
    }

    var petFocusMode: PetFocusMode {
        switch self {
        case .normal: return .normal
        case .sleep: return .sleep
        case .work: return .work
        case .dnd: return .dnd
        }
    }
}

/// Native iOS Focus Filter (Настройки → Фокусирование → Сон → Фильтры фокусирования → круглы круг).
struct KruglyFocusFilter: SetFocusFilterIntent {
    static var title: LocalizedStringResource = "Режим круглы круг"
    static var description: IntentDescription? = IntentDescription(
        "Меняет цвет и режим сна челика при включении Фокусирования iOS"
    )

    @Parameter(title: "Режим", default: .normal)
    var mode: PetFocusAppEnum

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: LocalizedStringResource(stringLiteral: "Режим: \(mode.displayName)"))
    }

    init() {
        self.mode = .normal
    }

    func perform() async throws -> some IntentResult {
        let updated = PetStore.applyFocusMode(mode.petFocusMode)
        PetIslandManager.updateIfActive(from: updated)
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

/// Shortcut/Automation intent for switching Focus mode from Apple Команды.
struct SetFocusModeIntent: AppIntent {
    static var title: LocalizedStringResource = "Включить режим челика"
    static var openAppWhenRun: Bool = false

    @Parameter(title: "Режим", default: .sleep)
    var mode: PetFocusAppEnum

    init() {
        self.mode = .sleep
    }

    init(mode: PetFocusAppEnum) {
        self.mode = mode
    }

    func perform() async throws -> some IntentResult {
        let updated = PetStore.applyFocusMode(mode.petFocusMode)
        PetIslandManager.updateIfActive(from: updated)
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

struct LookAtZoneIntent: AppIntent {
    static var title: LocalizedStringResource = "Посмотреть в зону"
    static var openAppWhenRun: Bool = false

    @Parameter(title: "Zone")
    var zone: String

    init() {
        self.zone = GazeZone.center.rawValue
    }

    init(zone: GazeZone) {
        self.zone = zone.rawValue
    }

    func perform() async throws -> some IntentResult {
        let target = GazeZone(rawValue: zone) ?? .center
        let updated = PetStore.look(at: target)
        PetIslandManager.updateIfActive(from: updated)
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

struct PokePetIntent: AppIntent {
    static var title: LocalizedStringResource = "Потыкать челика"
    static var openAppWhenRun: Bool = false

    init() {}

    func perform() async throws -> some IntentResult {
        let updated = PetStore.poke()
        PetIslandManager.updateIfActive(from: updated)
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

struct ToggleSleepIntent: AppIntent {
    static var title: LocalizedStringResource = "Сон"
    static var openAppWhenRun: Bool = false

    init() {}

    func perform() async throws -> some IntentResult {
        let updated = PetStore.toggleSleep()
        PetIslandManager.updateIfActive(from: updated)
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

struct FeedPetIntent: AppIntent {
    static var title: LocalizedStringResource = "Покормить"
    static var openAppWhenRun: Bool = false

    init() {}

    func perform() async throws -> some IntentResult {
        let updated = PetStore.feed()
        PetIslandManager.updateIfActive(from: updated)
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

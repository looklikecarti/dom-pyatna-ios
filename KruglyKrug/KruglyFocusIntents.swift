#if canImport(AppIntents) && os(iOS)
import AppIntents
import Foundation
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

/// Native iOS Focus Filter registered once on the main app target
/// (Настройки → Фокусирование → Сон → Фильтры фокусирования → круглы круг).
struct KruglyFocusFilter: SetFocusFilterIntent {
    static let lastSyncedKey = "krugly_last_system_focus_v1"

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
        let resolved = mode.petFocusMode
        UserDefaults.standard.set(resolved.rawValue, forKey: Self.lastSyncedKey)
        let updated = PetStore.applyFocusMode(resolved)
        PetIslandManager.updateIfActive(from: updated)
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

/// Shortcut/Automation intent for switching Focus mode from Apple Команды.
struct SetFocusModeIntent: AppIntent {
    static var title: LocalizedStringResource = "Включить режим челика"
    static var description: IntentDescription? = IntentDescription(
        "Переключает режим челика (Обычный, Сон, Работа, Не беспокоить)"
    )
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

/// Exposes Focus mode switching in Apple Команды / Автоматизация and Siri.
struct KruglyShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: SetFocusModeIntent(),
            phrases: [
                "Включи режим в \(.applicationName)",
                "Поменяй режим \(.applicationName)"
            ],
            shortTitle: "Режим челика",
            systemImageName: "moon.stars.fill"
        )
    }
}
#endif

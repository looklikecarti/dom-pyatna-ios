import AppIntents
import WidgetKit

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
        PetStore.look(at: target)
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

struct PokePetIntent: AppIntent {
    static var title: LocalizedStringResource = "Потыкать челика"
    static var openAppWhenRun: Bool = false

    init() {}

    func perform() async throws -> some IntentResult {
        PetStore.poke()
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

struct InteractItemIntent: AppIntent {
    static var title: LocalizedStringResource = "Предмет в углу"
    static var openAppWhenRun: Bool = false

    init() {}

    func perform() async throws -> some IntentResult {
        PetStore.useItem()
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

struct ToggleSleepIntent: AppIntent {
    static var title: LocalizedStringResource = "Сон"
    static var openAppWhenRun: Bool = false

    init() {}

    func perform() async throws -> some IntentResult {
        PetStore.toggleSleep()
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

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

import SwiftUI

/// Unified typography tokens: rounded for friendly identity/prose, monospace for live numbers & Lock Screen stats.
enum PetFont {
    static let appTitle = Font.system(size: 22, weight: .bold, design: .rounded)
    static let appSubtitle = Font.system(size: 12, weight: .medium, design: .rounded)
    static let sectionLabel = Font.system(size: 10, weight: .semibold, design: .monospaced)
    static let bubble = Font.system(size: 12, weight: .semibold, design: .rounded)
    static let widgetBubble = Font.system(size: 11, weight: .semibold, design: .rounded)
    static let button = Font.system(size: 12, weight: .semibold, design: .rounded)
    static let statValue = Font.system(size: 14, weight: .bold, design: .monospaced)
    static let statLabel = Font.system(size: 10.5, weight: .medium, design: .rounded)
    static let widgetCounter = Font.system(size: 11, weight: .semibold, design: .monospaced)
    static let lockTitle = Font.system(size: 12.5, weight: .bold, design: .rounded)
    static let lockMono = Font.system(size: 10.5, weight: .semibold, design: .monospaced)
    static let lockCaption = Font.system(size: 10, weight: .medium, design: .rounded)
    static let inlineLock = Font.system(size: 12, weight: .semibold, design: .rounded)
}

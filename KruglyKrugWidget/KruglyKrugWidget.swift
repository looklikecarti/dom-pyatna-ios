import SwiftUI
import WidgetKit

struct PetEntry: TimelineEntry {
    let date: Date
    let state: PetState
}

struct PetTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> PetEntry {
        PetEntry(date: Date(), state: PetState())
    }

    func getSnapshot(in context: Context, completion: @escaping (PetEntry) -> Void) {
        completion(PetEntry(date: Date(), state: PetStore.load()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PetEntry>) -> Void) {
        let now = Date()
        let entry = PetEntry(date: now, state: PetStore.load())
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: now) ?? now.addingTimeInterval(1800)
        completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
    }
}

@main
struct KruglyKrugWidgetBundle: WidgetBundle {
    var body: some Widget {
        KruglyKrugWidget()
    }
}

struct KruglyKrugWidget: Widget {
    static let kind: String = "KruglyKrugWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: Self.kind, provider: PetTimelineProvider()) { entry in
            KruglyKrugWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("круглы круг")
        .description("Твой живой челик на рабочем столе")
        .supportedFamilies([.systemMedium, .systemSmall, .accessoryRectangular])
        .contentMarginsDisabled()
    }
}

struct KruglyKrugWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: PetEntry

    var body: some View {
        switch family {
        case .systemSmall:
            smallWidget
                .containerBackground(for: .widget) {
                    glassBackground
                }
        case .accessoryRectangular:
            accessoryWidget
                .containerBackground(for: .widget) {
                    Color.clear
                }
        default:
            mediumWidget
                .containerBackground(for: .widget) {
                    glassBackground
                }
        }
    }

    private var glassBackground: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: 0x262831), Color(hex: 0x14151B)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            RadialGradient(
                colors: [Color.white.opacity(0.09), Color.clear],
                center: UnitPoint(x: 0.5, y: 0.42),
                startRadius: 8,
                endRadius: 150
            )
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

    private var shouldShowBubble: Bool {
        !entry.state.bubbleText.isEmpty &&
            entry.date.timeIntervalSince(entry.state.lastInteraction) < 120
    }

    private var mediumWidget: some View {
        let state = entry.state
        let gazeGrid: [[GazeZone]] = [
            [.topLeft, .top, .topRight],
            [.left, .center, .right],
            [.bottomLeft, .bottom, .bottomRight]
        ]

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

            // Main character centered with smooth spring lean toward tapped zone
            Button(intent: PokePetIntent()) {
                BlobCharacterView(
                    palette: state.palette,
                    mood: state.mood,
                    gazeOffset: state.gaze.offset,
                    headTiltDegrees: state.gaze.headTiltDegrees,
                    isSleeping: state.isSleeping,
                    showRedDrop: state.showRedDrop,
                    size: 112
                )
            }
            .buttonStyle(.plain)
            .offset(
                x: state.gaze.offset.width * 18,
                y: state.gaze.offset.height * 6 + 4
            )
            .animation(.spring(response: 0.35, dampingFraction: 0.72), value: state)

            // Speech pill near character on recent reaction
            if shouldShowBubble {
                VStack {
                    HStack {
                        Spacer()
                        Text(state.bubbleText)
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                            .foregroundStyle(Color.white.opacity(0.9))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color.white.opacity(0.11), in: Capsule())
                            .overlay(Capsule().stroke(Color.white.opacity(0.14), lineWidth: 0.7))
                        Spacer()
                    }
                    .padding(.leading, 118)
                    .padding(.top, 14)
                    Spacer()
                }
                .allowsHitTesting(false)
            }

            // Corner HUD: subtle sleep toggle (top-right), counter (bottom-left), pixel item (bottom-right)
            VStack {
                HStack {
                    Spacer()
                    Button(intent: ToggleSleepIntent()) {
                        Image(systemName: state.isSleeping ? "sun.max.fill" : "moon.fill")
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

                HStack(alignment: .bottom) {
                    // Bottom-left miniature tabular counter + mood dot
                    HStack(spacing: 4) {
                        Circle()
                            .fill(moodDotColor(state))
                            .frame(width: 5, height: 5)
                        Text(String(format: "%02d", state.taps))
                            .font(.system(size: 11, weight: .semibold, design: .monospaced))
                            .monospacedDigit()
                            .contentTransition(.numericText())
                            .foregroundStyle(Color.white.opacity(0.72))
                    }
                    .padding(.leading, 14)
                    .padding(.bottom, 12)
                    .allowsHitTesting(false)

                    Spacer()

                    // Bottom-right interactive pixel item (starts on iconic orange L-boot)
                    Button(intent: InteractItemIntent()) {
                        PixelItemView(item: state.item, size: 22)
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

    private var smallWidget: some View {
        let state = entry.state
        let corners: [[GazeZone]] = [
            [.topLeft, .topRight],
            [.bottomLeft, .bottomRight]
        ]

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

            Button(intent: PokePetIntent()) {
                BlobCharacterView(
                    palette: state.palette,
                    mood: state.mood,
                    gazeOffset: state.gaze.offset,
                    headTiltDegrees: state.gaze.headTiltDegrees,
                    isSleeping: state.isSleeping,
                    showRedDrop: state.showRedDrop,
                    size: 92
                )
            }
            .buttonStyle(.plain)
            .offset(
                x: state.gaze.offset.width * 10,
                y: state.gaze.offset.height * 6
            )
            .animation(.spring(response: 0.35, dampingFraction: 0.72), value: state)

            VStack {
                Spacer()
                HStack(alignment: .bottom) {
                    Text(String(format: "%02d", state.taps))
                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        .monospacedDigit()
                        .foregroundStyle(Color.white.opacity(0.7))
                        .padding(.leading, 12)
                        .padding(.bottom, 10)
                        .allowsHitTesting(false)

                    Spacer()

                    Button(intent: InteractItemIntent()) {
                        PixelItemView(item: state.item, size: 18)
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

    private var accessoryWidget: some View {
        let state = entry.state
        return HStack(spacing: 8) {
            BlobCharacterView(
                palette: state.palette,
                mood: state.mood,
                gazeOffset: state.gaze.offset,
                headTiltDegrees: state.gaze.headTiltDegrees,
                isSleeping: state.isSleeping,
                showRedDrop: false,
                size: 46,
                monochrome: true
            )
            VStack(alignment: .leading, spacing: 2) {
                Text("круглы круг")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .lineLimit(1)
                Text("\(state.taps) тап · \(state.moodScore)%")
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .monospacedDigit()
                    .opacity(0.85)
                Text(state.isSleeping ? "спит zzz" : state.item.displayName.lowercased())
                    .font(.system(size: 10, weight: .regular))
                    .opacity(0.7)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 4)
    }

    private func moodDotColor(_ state: PetState) -> Color {
        if state.isSleeping { return Color(hex: 0xA78BFA) }
        if state.moodScore >= 70 { return Color(hex: 0x4ADE80) }
        if state.moodScore >= 40 { return Color(hex: 0xFBBF24) }
        return Color(hex: 0xFB7185)
    }
}

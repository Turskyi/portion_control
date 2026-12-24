import SwiftUI
import WidgetKit
import AppKit

// MARK: - Data Keys
struct WidgetDataKeys {
    static let portionControl = "text_portion_control"
    static let weight = "text_weight"
    static let consumed = "text_consumed"
    static let recommendation = "pc_text_recommendation"
    static let lastUpdated = "pc_text_last_updated"
    static let locale = "pc_text_locale"
    static let midpointImagePath = "pc_midpoint_image"
    static let lineChartImagePath = "pc_line_chart_image"
    static let legacyImagePath = "pc_image"
}

// MARK: - Localization
private struct LocalizedStrings {
    let weightLabel: String
    let consumedLabel: String
    let limitLabel: String
    let enterWeightHint: String
    let enterFoodWeightHint: String
    let defaultMessages: [String]

    init(locale: String?) {
        switch locale {
        case "uk":
            weightLabel = "Вага:"
            consumedLabel = "Спожито:"
            limitLabel = "Ліміт:"
            enterWeightHint = "👉 Введіть вагу перед першим прийомом їжі."
            enterFoodWeightHint = "👉 Введіть вагу їжі."
            defaultMessages = [
                "🍽️ Ой! Немає даних про прийом їжі.",
                "🤷 Схоже, цього разу нам не вдалося зареєструвати вашу порцію.",
                "🥗 Немає рекомендацій? Довіряйте своїй інтуїції сьогодні!",
                "📊 Дані взяли перерву - спробуйте ще раз незабаром!",
            ]
        case "fr":
            weightLabel = "Poids:"
            consumedLabel = "Consommé:"
            limitLabel = "Limite:"
            enterWeightHint = "👉 Entrez votre poids avant votre premier repas."
            enterFoodWeightHint = "👉 Entrez le poids du repas."
            defaultMessages = [
                "🍽️ Oups! Aucune donnée de repas disponible.",
                "🤷 Il semble que nous n'ayons pas pu enregistrer votre portion cette fois.",
                "🥗 Pas de recommandation? Faites confiance à votre intuition aujourd'hui!",
                "📊 Les données prennent une pause - réessayer bientôt!",
            ]
        default:  // "en" and fallback
            weightLabel = "Weight:"
            consumedLabel = "Consumed:"
            limitLabel = "Limit:"
            enterWeightHint = "👉 Enter weight before your first meal."
            enterFoodWeightHint = "👉 Enter food weight."
            defaultMessages = [
                "🍽️ Oops! No meal data available.",
                "🤷 Looks like we couldn’t log your portion this time.",
                "🥗 No recommendation? Trust your instincts today!",
                "📊 Data’s taking a break - try again soon!",
            ]
        }
    }
}

// MARK: - Timeline Provider
struct Provider: TimelineProvider {
    private func userDefaults() -> UserDefaults? {
        let suites = [
            "group.portioncontrol.macos",
            "group.dmytrowidget",
            "26QZ8BPZFL.group.portioncontrol.macos"
        ]
        for suite in suites {
            if let defaults = UserDefaults(suiteName: suite),
               defaults.string(forKey: WidgetDataKeys.weight) != nil {
                return defaults
            }
        }
        return UserDefaults(suiteName: "group.portioncontrol.macos") ?? UserDefaults.standard
    }

    func placeholder(in context: Context) -> PortionControlMacEntry {
        PortionControlMacEntry(
            date: Date(),
            weight: "70.5",
            consumed: "350",
            portionControl: "500",
            recommendation: "Looking good!",
            lastUpdated: "Just now",
            midpointChartImage: nil,
            lineChartImage: nil,
            locale: "en"
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (PortionControlMacEntry) -> Void) {
        let entry = readData()
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
        let entry = readData()
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 15, to: Date())!
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }

    private func readData() -> PortionControlMacEntry {
        let defaults = userDefaults()
        let weight = defaults?.string(forKey: WidgetDataKeys.weight)
        let consumed = defaults?.string(forKey: WidgetDataKeys.consumed)
        let portionControl = defaults?.string(forKey: WidgetDataKeys.portionControl)
        let recommendation = defaults?.string(forKey: WidgetDataKeys.recommendation)
        let lastUpdated = defaults?.string(forKey: WidgetDataKeys.lastUpdated)
        let locale = defaults?.string(forKey: WidgetDataKeys.locale)

        print("[PortionControlWidgetsMac] readData -> weight=\(weight ?? "nil"), consumed=\(consumed ?? "nil"), limit=\(portionControl ?? "nil")")

        var midpointChartImage: NSImage?
        var lineChartImage: NSImage?

        if let data = defaults?.data(forKey: WidgetDataKeys.midpointImagePath),
           let image = NSImage(data: data) {
            midpointChartImage = image
        } else if let path = defaults?.string(forKey: WidgetDataKeys.midpointImagePath),
                  let image = NSImage(contentsOfFile: path) {
            midpointChartImage = image
        }

        if let data = defaults?.data(forKey: WidgetDataKeys.lineChartImagePath),
           let image = NSImage(data: data) {
            lineChartImage = image
        } else if let path = defaults?.string(forKey: WidgetDataKeys.lineChartImagePath),
                  let image = NSImage(contentsOfFile: path) {
            lineChartImage = image
        }

        if midpointChartImage == nil && lineChartImage == nil,
           let legacyData = defaults?.data(forKey: WidgetDataKeys.legacyImagePath),
           let legacyImage = NSImage(data: legacyData) {
            midpointChartImage = legacyImage
        } else if midpointChartImage == nil && lineChartImage == nil,
                  let legacyPath = defaults?.string(forKey: WidgetDataKeys.legacyImagePath),
                  let legacyImage = NSImage(contentsOfFile: legacyPath) {
            midpointChartImage = legacyImage
        }

        return PortionControlMacEntry(
            date: Date(),
            weight: weight,
            consumed: consumed,
            portionControl: portionControl,
            recommendation: recommendation,
            lastUpdated: lastUpdated,
            midpointChartImage: midpointChartImage,
            lineChartImage: lineChartImage,
            locale: locale
        )
    }
}

// MARK: - Timeline Entry
struct PortionControlMacEntry: TimelineEntry {
    let date: Date
    let weight: String?
    let consumed: String?
    let portionControl: String?
    let recommendation: String?
    let lastUpdated: String?
    let midpointChartImage: NSImage?
    let lineChartImage: NSImage?
    let locale: String?
}

// MARK: - Main Widget View Switcher
struct PortionControlWidgetsMacEntryView: View {
    @Environment(\.widgetFamily) var family
    var entry: Provider.Entry

    var body: some View {
        Group {
            switch family {
            case .systemMedium:
                MediumWidgetView(entry: entry)
            case .systemLarge, .systemExtraLarge:
                LargeWidgetView(entry: entry)
            default:
                SquareWidgetView(entry: entry)
            }
        }
        .containerBackground(for: .widget) {
            RadialGradient(
                gradient: Gradient(colors: [
                    Color(red: 1.0, green: 0.94, blue: 0.96),  // #FFF0F5
                    Color(red: 0.83, green: 0.48, blue: 0.61),  // #D47A9B
                ]),
                center: .center,
                startRadius: 5,
                endRadius: 500
            )
        }
    }
}

// MARK: - Tall Widget View (systemLarge) - Strictly Sequential VStack with 16pt corner indents
struct LargeWidgetView: View {
    var entry: Provider.Entry

    var body: some View {
        let strings = LocalizedStrings(locale: entry.locale)
        let weightValue = Double(entry.weight ?? "0.0") ?? 0.0
        let consumedValue = Double(entry.consumed ?? "0.0") ?? 0.0

        var hintMessage: String? {
            if weightValue == 0.0 {
                return strings.enterWeightHint
            }
            if weightValue != 0.0 && consumedValue == 0.0 {
                return strings.enterFoodWeightHint
            }
            return nil
        }

        let recommendationText: String = {
            if let hint = hintMessage {
                return hint
            } else if let rec = entry.recommendation, !rec.isEmpty {
                return rec
            } else {
                return strings.defaultMessages.randomElement() ?? ""
            }
        }()

        VStack(alignment: .leading, spacing: 4) {
            // Top Card
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    if weightValue != 0.0, let weight = entry.weight {
                        Text("\(strings.weightLabel) \(weight) kg")
                            .font(.system(size: 15, weight: .bold))
                    } else {
                        Text("PortionControl")
                            .font(.system(size: 15, weight: .bold))
                    }

                    if consumedValue != 0.0, let consumed = entry.consumed {
                        Text("\(strings.consumedLabel) \(consumed) g")
                            .font(.system(size: 13))
                    }

                    if weightValue != 0.0, let portionControl = entry.portionControl,
                       !portionControl.isEmpty {
                        Text("\(strings.limitLabel) \(portionControl) g")
                            .font(.system(size: 13))
                    }
                }
                .padding(6)
                .background(.thinMaterial.opacity(0.85))
                .cornerRadius(8)

                Spacer()
            }

            Spacer(minLength: 2)

            // Midpoint Diagram
            if let midpointImg = entry.midpointChartImage {
                Image(nsImage: midpointImg)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity)
                    .clipped()
            }

            Spacer(minLength: 2)

            // Line Chart Diagram
            if let lineChartImg = entry.lineChartImage {
                Image(nsImage: lineChartImg)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity)
                    .clipped()
            }

            Spacer(minLength: 2)

            // Bottom Card
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(recommendationText)
                        .font(.system(size: 12, weight: .bold))
                        .multilineTextAlignment(.leading)

                    if let lastUpdated = entry.lastUpdated, !lastUpdated.isEmpty {
                        Text(lastUpdated)
                            .font(.system(size: 10))
                    }
                }
                .padding(6)
                .background(.thinMaterial.opacity(0.85))
                .cornerRadius(8)

                Spacer()
            }
        }
        .padding(16) // Generous 16pt indent from all outer rounded corners
    }
}

// MARK: - Wide Widget View (systemMedium) - Side-by-side HStack (Zero overlap!)
struct MediumWidgetView: View {
    var entry: Provider.Entry

    var body: some View {
        let strings = LocalizedStrings(locale: entry.locale)
        let weightValue = Double(entry.weight ?? "0.0") ?? 0.0
        let consumedValue = Double(entry.consumed ?? "0.0") ?? 0.0

        var hintMessage: String? {
            if weightValue == 0.0 {
                return strings.enterWeightHint
            }
            if weightValue != 0.0 && consumedValue == 0.0 {
                return strings.enterFoodWeightHint
            }
            return nil
        }

        let recommendationText: String = {
            if let hint = hintMessage {
                return hint
            } else if let rec = entry.recommendation, !rec.isEmpty {
                return rec
            } else {
                return strings.defaultMessages.randomElement() ?? ""
            }
        }()

        HStack(spacing: 8) {
            // Left Column: Text Cards (width 140 pt)
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 2) {
                    if weightValue != 0.0, let weight = entry.weight {
                        Text("\(strings.weightLabel) \(weight) kg")
                            .font(.system(size: 13, weight: .bold))
                    } else {
                        Text("PortionControl")
                            .font(.system(size: 13, weight: .bold))
                    }

                    if consumedValue != 0.0, let consumed = entry.consumed {
                        Text("\(strings.consumedLabel) \(consumed) g")
                            .font(.system(size: 11))
                    }

                    if weightValue != 0.0, let portionControl = entry.portionControl,
                       !portionControl.isEmpty {
                        Text("\(strings.limitLabel) \(portionControl) g")
                            .font(.system(size: 11))
                    }
                }
                .padding(6)
                .background(.thinMaterial.opacity(0.85))
                .cornerRadius(8)

                Spacer(minLength: 0)

                VStack(alignment: .leading, spacing: 2) {
                    Text(recommendationText)
                        .font(.system(size: 11, weight: .bold))
                        .multilineTextAlignment(.leading)

                    if let lastUpdated = entry.lastUpdated, !lastUpdated.isEmpty {
                        Text(lastUpdated)
                            .font(.system(size: 9))
                    }
                }
                .padding(6)
                .background(.thinMaterial.opacity(0.85))
                .cornerRadius(8)
            }
            .frame(width: 140)

            // Right Column: Dual Diagrams (zero overlap)
            VStack(spacing: 4) {
                if let midpointImg = entry.midpointChartImage {
                    Image(nsImage: midpointImg)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity)
                        .clipped()
                }

                if let lineChartImg = entry.lineChartImage {
                    Image(nsImage: lineChartImg)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity)
                        .clipped()
                }
            }
            .frame(maxWidth: .infinity)
        }
        .padding(12)
    }
}

// MARK: - Square Widget View (systemSmall / default) - Strictly Sequential VStack (Zero gap, zero overlap)
struct SquareWidgetView: View {
    var entry: Provider.Entry

    var body: some View {
        let strings = LocalizedStrings(locale: entry.locale)
        let weightValue = Double(entry.weight ?? "0.0") ?? 0.0
        let consumedValue = Double(entry.consumed ?? "0.0") ?? 0.0

        var hintMessage: String? {
            if weightValue == 0.0 {
                return strings.enterWeightHint
            }
            if weightValue != 0.0 && consumedValue == 0.0 {
                return strings.enterFoodWeightHint
            }
            return nil
        }

        let recommendationText: String = {
            if let hint = hintMessage {
                return hint
            } else if let rec = entry.recommendation, !rec.isEmpty {
                return rec
            } else {
                return strings.defaultMessages.randomElement() ?? ""
            }
        }()

        VStack(alignment: .leading, spacing: 2) {
            // Top Card
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 1) {
                    if weightValue != 0.0, let weight = entry.weight {
                        Text("\(strings.weightLabel) \(weight) kg")
                            .font(.system(size: 11, weight: .bold))
                    } else {
                        Text("PortionControl")
                            .font(.system(size: 11, weight: .bold))
                    }

                    if consumedValue != 0.0, let consumed = entry.consumed {
                        Text("\(strings.consumedLabel) \(consumed) g")
                            .font(.system(size: 10))
                    }
                }
                .padding(4)
                .background(.thinMaterial.opacity(0.85))
                .cornerRadius(6)

                Spacer()
            }

            // Midpoint Diagram
            if let midpointImg = entry.midpointChartImage {
                Image(nsImage: midpointImg)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity, maxHeight: 42)
                    .clipped()
            }

            // Line Chart Diagram (directly below Midpoint Diagram - zero huge gap!)
            if let lineChartImg = entry.lineChartImage {
                Image(nsImage: lineChartImg)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity, maxHeight: 42)
                    .clipped()
            }

            Spacer(minLength: 0)

            // Bottom Card
            HStack {
                VStack(alignment: .leading, spacing: 1) {
                    Text(recommendationText)
                        .font(.system(size: 9, weight: .bold))
                        .lineLimit(1)
                        .multilineTextAlignment(.leading)
                }
                .padding(4)
                .background(.thinMaterial.opacity(0.85))
                .cornerRadius(6)

                Spacer()
            }
        }
        .padding(10)
    }
}

// MARK: - Widget Configuration
struct PortionControlWidgetsMac: Widget {
    let kind: String = "PortionControlWidgetsMac"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            PortionControlWidgetsMacEntryView(entry: entry)
        }
        .configurationDisplayName("PortionControl")
        .description("Keep track of your portions from your macOS desktop.")
        .contentMarginsDisabled()
    }
}

// MARK: - Preview
#Preview(as: .systemMedium) {
    PortionControlWidgetsMac()
} timeline: {
    PortionControlMacEntry(
        date: .now,
        weight: "70.5",
        consumed: "350",
        portionControl: "500",
        recommendation: "Looking good!",
        lastUpdated: "Just now",
        midpointChartImage: nil,
        lineChartImage: nil,
        locale: "en"
    )
}

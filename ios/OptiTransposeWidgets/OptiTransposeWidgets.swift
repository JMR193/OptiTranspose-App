import WidgetKit
import SwiftUI

// MARK: - Widget Snapshot Data Model
struct OptiWidgetData: Codable {
    let streakDays: Int
    let isDailyComplete: Bool
    let dailyDrillsCompleted: Int
    let dailyDrillsTarget: Int
    let level: Int
    let levelTitle: String
    let xp: Int
    let nextLevelXp: Int
    let levelProgress: Double
    let dailyRxSphere: String
    let dailyRxCylinder: String
    let dailyRxAxis: String
    let transposedRxSphere: String
    let transposedRxCylinder: String
    let transposedRxAxis: String
    let clinicalPearlTitle: String
    let clinicalPearlText: String
    let lastUpdated: String
    
    static let preview = OptiWidgetData(
        streakDays: 7,
        isDailyComplete: false,
        dailyDrillsCompleted: 3,
        dailyDrillsTarget: 5,
        level: 4,
        levelTitle: "Corneal Topographer",
        xp: 3450,
        nextLevelXp: 5000,
        levelProgress: 0.69,
        dailyRxSphere: "+3.25",
        dailyRxCylinder: "-1.75",
        dailyRxAxis: "085°",
        transposedRxSphere: "+1.50",
        transposedRxCylinder: "+1.75",
        transposedRxAxis: "175°",
        clinicalPearlTitle: "Prentice's Decentration Rule",
        clinicalPearlText: "Δ = c × F. Decentering plus lens shifts base toward decentration.",
        lastUpdated: "2026-09-27T12:00:00"
    )
}

// MARK: - Timeline Provider
struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: Date(), data: .preview)
    }

    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> ()) {
        let entry = SimpleEntry(date: Date(), data: loadData())
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> ()) {
        let data = loadData()
        let currentDate = Date()
        let entry = SimpleEntry(date: currentDate, data: data)
        // Refresh every 30 minutes or at midnight for streak updates
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: currentDate)!
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }
    
    private func loadData() -> OptiWidgetData {
        let sharedDefaults = UserDefaults(suiteName: "group.com.optitranspose.app")
        if let jsonString = sharedDefaults?.string(forKey: "widget_snapshot_data"),
           let jsonData = jsonString.data(using: .utf8),
           let decoded = try? JSONDecoder().decode(OptiWidgetData.self, from: jsonData) {
            return decoded
        }
        return .preview
    }
}

struct SimpleEntry: TimelineEntry {
    let date: Date
    let data: OptiWidgetData
}

// MARK: - Widget Views

// 1. Small Widget (2x2) - Focused on Streak, Goal & Level
struct SmallStreakWidgetView: View {
    let entry: SimpleEntry
    
    var body: some View {
        ZStack {
            ContainerRelativeShape()
                .fill(
                    LinearGradient(
                        colors: entry.data.isDailyComplete
                            ? [Color(hex: "0D2818"), Color(hex: "04150C")]
                            : [Color(hex: "1F142B"), Color(hex: "100918")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    ZStack {
                        Circle()
                            .fill(Color(hex: "FF6B35").opacity(0.2))
                            .frame(width: 32, height: 32)
                        Text("🔥")
                            .font(.system(size: 16))
                    }
                    
                    Spacer()
                    
                    Text("Lvl \(entry.data.level)")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundColor(Color(hex: "FFD166"))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color(hex: "FFD166").opacity(0.18))
                        .cornerRadius(8)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(entry.data.streakDays) Days")
                        .font(.system(size: 24, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                    Text("Learning Streak")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.white.opacity(0.7))
                }
                
                Spacer()
                
                // Daily progress pill
                HStack(spacing: 6) {
                    if entry.data.isDailyComplete {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(Color(hex: "06D6A0"))
                            .font(.system(size: 12))
                        Text("Goal Secured")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(Color(hex: "06D6A0"))
                    } else {
                        Image(systemName: "clock.arrow.circlepath")
                            .foregroundColor(Color(hex: "FF6B35"))
                            .font(.system(size: 12))
                        Text("\(entry.data.dailyDrillsCompleted)/\(entry.data.dailyDrillsTarget) Drills")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(Color(hex: "FF6B35"))
                    }
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.white.opacity(0.06))
                .cornerRadius(10)
            }
            .padding(14)
        }
        .widgetURL(URL(string: "optitranspose://daily"))
    }
}

// 2. Medium Widget (4x2) - Streak + Daily Prescription to Transpose
struct MediumDrillWidgetView: View {
    let entry: SimpleEntry
    
    var body: some View {
        ZStack {
            ContainerRelativeShape()
                .fill(
                    LinearGradient(
                        colors: [Color(hex: "141A29"), Color(hex: "0B0E17")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            HStack(spacing: 14) {
                // Left Side: Streak & Level
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Text("🔥")
                            .font(.system(size: 16))
                        Text("\(entry.data.streakDays) Days")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    }
                    
                    Text(entry.data.levelTitle)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(Color(hex: "FFD166"))
                        .lineLimit(1)
                    
                    Spacer()
                    
                    // Circular or linear drill progress
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(entry.data.isDailyComplete ? "Target Complete" : "Daily Goal")
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(.white.opacity(0.6))
                            Spacer()
                            Text("\(entry.data.dailyDrillsCompleted)/\(entry.data.dailyDrillsTarget)")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(entry.data.isDailyComplete ? Color(hex: "06D6A0") : Color(hex: "FF6B35"))
                        }
                        
                        ProgressView(value: Double(entry.data.dailyDrillsCompleted), total: Double(entry.data.dailyDrillsTarget))
                            .tint(entry.data.isDailyComplete ? Color(hex: "06D6A0") : Color(hex: "FF6B35"))
                    }
                    
                    Link(destination: URL(string: "optitranspose://daily")!) {
                        HStack(spacing: 4) {
                            Text(entry.data.isDailyComplete ? "Practice +" : "Start Drill")
                                .font(.system(size: 11, weight: .bold))
                            Image(systemName: "arrow.right")
                                .font(.system(size: 9, weight: .bold))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color(hex: "4361EE"))
                        .cornerRadius(10)
                    }
                }
                .frame(width: 125)
                
                Divider()
                    .background(Color.white.opacity(0.12))
                
                // Right Side: Today's Clinical Transposition Prescription
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("DAILY TRANSPOSITION")
                            .font(.system(size: 9, weight: .heavy))
                            .foregroundColor(Color(hex: "4CC9F0"))
                            .tracking(0.5)
                        Spacer()
                        Text("OD")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(.white.opacity(0.4))
                    }
                    
                    // Prescription Card
                    HStack(spacing: 4) {
                        Text(entry.data.dailyRxSphere)
                            .font(.system(size: 15, weight: .bold, design: .monospaced))
                            .foregroundColor(.white)
                        Text("/")
                            .foregroundColor(.white.opacity(0.4))
                        Text(entry.data.dailyRxCylinder)
                            .font(.system(size: 15, weight: .bold, design: .monospaced))
                            .foregroundColor(Color(hex: "FF6B35"))
                        Text("×")
                            .foregroundColor(.white.opacity(0.4))
                        Text(entry.data.dailyRxAxis)
                            .font(.system(size: 15, weight: .bold, design: .monospaced))
                            .foregroundColor(Color(hex: "FFD166"))
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(Color.white.opacity(0.06))
                    .cornerRadius(10)
                    
                    Spacer()
                    
                    Link(destination: URL(string: "optitranspose://calculator")!) {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.triangle.2.circlepath")
                                .font(.system(size: 10))
                            Text("Solve in Cross")
                                .font(.system(size: 10, weight: .semibold))
                        }
                        .foregroundColor(Color(hex: "4CC9F0"))
                    }
                }
            }
            .padding(14)
        }
    }
}

// 3. Large Widget (4x4) - Full Clinical Hub & Rapid Tools Launcher
struct LargeClinicalWidgetView: View {
    let entry: SimpleEntry
    
    var body: some View {
        ZStack {
            ContainerRelativeShape()
                .fill(Color(hex: "0D111A"))
            
            VStack(spacing: 12) {
                // Top Header: Streak & Level Status
                HStack {
                    HStack(spacing: 6) {
                        Text("🔥")
                            .font(.system(size: 20))
                        VStack(alignment: .leading, spacing: 1) {
                            Text("\(entry.data.streakDays) Day Streak")
                                .font(.system(size: 16, weight: .heavy, design: .rounded))
                                .foregroundColor(.white)
                            Text(entry.data.isDailyComplete ? "Daily Target Completed ✓" : "Goal Pending · 2 Drills Left")
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(entry.data.isDailyComplete ? Color(hex: "06D6A0") : Color(hex: "FF6B35"))
                        }
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("Level \(entry.data.level)")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(Color(hex: "FFD166"))
                        Text("\(entry.data.xp) XP")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(.white.opacity(0.5))
                    }
                }
                .padding(.horizontal, 4)
                
                // Prescription Transposition Box
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("OPTICAL CASE OF THE DAY")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(Color(hex: "4CC9F0"))
                        Spacer()
                        Text("Transposition")
                            .font(.system(size: 9, weight: .medium))
                            .foregroundColor(.white.opacity(0.5))
                    }
                    
                    HStack {
                        Text(entry.data.dailyRxSphere)
                            .fontWeight(.bold)
                        Text(entry.data.dailyRxCylinder)
                            .foregroundColor(Color(hex: "FF6B35"))
                            .fontWeight(.bold)
                        Text("× \(entry.data.dailyRxAxis)")
                            .foregroundColor(Color(hex: "FFD166"))
                            .fontWeight(.bold)
                        Spacer()
                        Image(systemName: "arrow.right.circle.fill")
                            .foregroundColor(Color(hex: "4361EE"))
                    }
                    .font(.system(size: 15, design: .monospaced))
                    .padding(10)
                    .background(Color.white.opacity(0.06))
                    .cornerRadius(12)
                }
                
                // High-Yield Clinical Pearl
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 4) {
                        Text("💡")
                            .font(.system(size: 12))
                        Text(entry.data.clinicalPearlTitle)
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.white)
                    }
                    Text(entry.data.clinicalPearlText)
                        .font(.system(size: 10))
                        .foregroundColor(.white.opacity(0.7))
                        .lineLimit(2)
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(hex: "4361EE").opacity(0.12))
                .cornerRadius(12)
                
                Spacer()
                
                // Quick Clinical Tools Dock (4 App Shortcuts)
                HStack(spacing: 8) {
                    ToolButton(title: "Transpose", icon: "arrow.left.arrow.right", url: "optitranspose://calculator")
                    ToolButton(title: "Prentice", icon: "triangle.fill", url: "optitranspose://tools/prentice")
                    ToolButton(title: "ANSI Check", icon: "checkmark.seal.fill", url: "optitranspose://tools/ansi")
                    ToolButton(title: "Acuity/Add", icon: "eye.fill", url: "optitranspose://tools/visual-acuity")
                }
            }
            .padding(16)
        }
    }
}

struct ToolButton: View {
    let title: String
    let icon: String
    let url: String
    
    var body: some View {
        Link(destination: URL(string: url)!) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(Color(hex: "4CC9F0"))
                Text(title)
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundColor(.white.opacity(0.8))
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(Color.white.opacity(0.07))
            .cornerRadius(10)
        }
    }
}

// 4. iOS Lock Screen Accessory Widgets
struct AccessoryCircularView: View {
    let entry: SimpleEntry
    
    var body: some View {
        Gauge(value: Double(entry.data.dailyDrillsCompleted), in: 0...Double(entry.data.dailyDrillsTarget)) {
            Text("Streak")
        } currentValueLabel: {
            Text("🔥\(entry.data.streakDays)")
                .font(.system(size: 13, weight: .heavy, design: .rounded))
        }
        .gaugeStyle(.accessoryCircular)
    }
}

struct AccessoryRectangularView: View {
    let entry: SimpleEntry
    
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text("🔥 \(entry.data.streakDays) Days Streak")
                    .font(.system(size: 12, weight: .bold))
                Spacer()
                Text("L\(entry.data.level)")
                    .font(.system(size: 10, weight: .heavy))
            }
            
            Text("Rx: \(entry.data.dailyRxSphere) \(entry.data.dailyRxCylinder) × \(entry.data.dailyRxAxis)")
                .font(.system(size: 11, weight: .semibold, design: .monospaced))
            
            Text(entry.data.isDailyComplete ? "✓ Daily Goal Secured" : "Goal: \(entry.data.dailyDrillsCompleted)/\(entry.data.dailyDrillsTarget) drills")
                .font(.system(size: 10))
                .foregroundColor(.secondary)
        }
    }
}

struct AccessoryInlineView: View {
    let entry: SimpleEntry
    
    var body: some View {
        Text("🔥 \(entry.data.streakDays)d Streak · \(entry.data.isDailyComplete ? "Goal Done ✓" : "\(entry.data.dailyDrillsCompleted)/5 Drills")")
    }
}

// MARK: - Widget Configuration
@main
struct OptiTransposeWidget: Widget {
    let kind: String = "OptiTransposeWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            OptiWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("OptiTranspose Streak & Tools")
        .description("Track your clinical learning streak, solve daily transposition challenges, and launch optics tools instantly.")
        .supportedFamilies([
            .systemSmall,
            .systemMedium,
            .systemLarge,
            .accessoryCircular,
            .accessoryRectangular,
            .accessoryInline
        ])
    }
}

struct OptiWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    let entry: SimpleEntry

    var body: some View {
        switch family {
        case .systemSmall:
            SmallStreakWidgetView(entry: entry)
        case .systemMedium:
            MediumDrillWidgetView(entry: entry)
        case .systemLarge:
            LargeClinicalWidgetView(entry: entry)
        case .accessoryCircular:
            AccessoryCircularView(entry: entry)
        case .accessoryRectangular:
            AccessoryRectangularView(entry: entry)
        case .accessoryInline:
            AccessoryInlineView(entry: entry)
        default:
            MediumDrillWidgetView(entry: entry)
        }
    }
}

// Helper Color hex parser
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

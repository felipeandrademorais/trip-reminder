import WidgetKit
import SwiftUI

// MARK: - Data Logic (Duplicated/Shared for Widget)
// In a real app, this should be in a shared framework or file target.
struct WidgetData {
    let days: String
    let destination: String
    let gifData: Data?
    let isConfigured: Bool
}

struct TripEntry: TimelineEntry {
    let date: Date
    let data: WidgetData
}

struct Provider: TimelineProvider {
    // IMPORTANT: Use the same App Group Suite Name as in DataManager.swift
    let userDefaults = UserDefaults(suiteName: "group.com.trip.reminder") ?? .standard
    
    func placeholder(in context: Context) -> TripEntry {
        TripEntry(date: Date(), data: WidgetData(days: "5", destination: "Paris", gifData: nil, isConfigured: true))
    }

    func getSnapshot(in context: Context, completion: @escaping (TripEntry) -> ()) {
        let entry = TripEntry(date: Date(), data: loadData())
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<TripEntry>) -> ()) {
        let currentDate = Date()
        
        // Load current data from cache (no network requests)
        // The app is responsible for updating the cache when needed
        let data = loadData()
        let entry = TripEntry(date: currentDate, data: data)
        
        // Update timeline every hour to show updated countdown
        // GIF updates are handled by the app, not the widget
        let nextUpdateDate = Calendar.current.date(byAdding: .hour, value: 1, to: currentDate)!
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdateDate))
        completion(timeline)
    }
    
    private func loadData() -> WidgetData {
        let destination = userDefaults.string(forKey: "tripDestination") ?? "Destino"
        let tripDateTimestamp = userDefaults.double(forKey: "tripDate")
        let gifURLString = userDefaults.string(forKey: "tripGifURL")
        
        let isConfigured = tripDateTimestamp > 0
        
        // Calculate days
        var daysString = "0"
        if isConfigured {
            let tripDate = Date(timeIntervalSince1970: tripDateTimestamp)
            let calendar = Calendar.current
            let startOfToday = calendar.startOfDay(for: Date())
            let startOfTrip = calendar.startOfDay(for: tripDate)
            if let days = calendar.dateComponents([.day], from: startOfToday, to: startOfTrip).day {
                daysString = "\(max(days, 0))"
            }
        }
        
        // Load GIF from cache only (no network requests)
        // The app is responsible for downloading and caching the GIF
        var imageData: Data? = nil
        
        if let containerURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.com.trip.reminder") {
            let fileURL = containerURL.appendingPathComponent("cached_trip_gif.gif")
            imageData = try? Data(contentsOf: fileURL)
        }
        
        // If cache doesn't exist, imageData will be nil and widget will show default color
        
        return WidgetData(days: daysString, destination: destination, gifData: imageData, isConfigured: isConfigured)
    }
}

struct TripWidgetEntryView : View {
    var entry: Provider.Entry
    @Environment(\.widgetFamily) var family
    
    var body: some View {
        if #available(iOSApplicationExtension 16.0, *) {
            switch family {
            case .accessoryInline:
                accessoryInlineContent
            case .accessoryCircular:
                accessoryCircularContent
            case .accessoryRectangular:
                accessoryRectangularContent
            default:
                systemContent
            }
        } else {
            systemContent
        }
    }
    
    @ViewBuilder
    private var systemContent: some View {
        if entry.data.isConfigured {
            VStack(spacing: family == .systemLarge ? 8 : 2) {
                Text("days_remaining_label")
                    .font(family == .systemLarge ? .title3 : .caption)
                    .bold()
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.6), radius: 2, x: 0, y: 1)
                
                Text(entry.data.days)
                    .font(.system(size: family == .systemLarge ? 80 : 40, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.6), radius: 2, x: 0, y: 1)
                
                Text("days_for_label")
                    .font(family == .systemLarge ? .body : .caption2)
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.6), radius: 2, x: 0, y: 1)
                
                Text(entry.data.destination)
                    .font(family == .systemLarge ? .title : .caption)
                    .bold()
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .shadow(color: .black.opacity(0.6), radius: 2, x: 0, y: 1)
            }
        } else {
            Text("configure_widget_message")
                .font(.caption)
                .bold()
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding()
                .shadow(color: .black.opacity(0.6), radius: 2, x: 0, y: 1)
        }
    }
    
    @ViewBuilder
    private var accessoryInlineContent: some View {
        if entry.data.isConfigured {
            HStack(spacing: 4) {
                Image(systemName: "airplane")
                Text("\(entry.data.days) • \(entry.data.destination)")
            }
        } else {
            Text("configure_widget_message")
        }
    }
    
    @ViewBuilder
    private var accessoryCircularContent: some View {
        if entry.data.isConfigured {
            ZStack {
                Color.clear
                VStack(spacing: 1) {
                    Image(systemName: "airplane")
                        .font(.caption2)
                    Text(entry.data.days)
                        .font(.caption2)
                        .bold()
                }
            }
        } else {
            ZStack {
                Color.clear
                Image(systemName: "airplane")
                    .font(.caption2)
            }
        }
    }
    
    @ViewBuilder
    private var accessoryRectangularContent: some View {
        if entry.data.isConfigured {
            HStack(spacing: 4) {
                Image(systemName: "airplane")
                VStack(alignment: .leading, spacing: 2) {
                    Text(entry.data.destination)
                        .font(.caption2)
                    Text(entry.data.days)
                        .font(.headline)
                        .bold()
                }
            }
        } else {
            Text("configure_widget_message")
        }
    }
}

struct TripWidgetBackground: View {
    let data: WidgetData
    @Environment(\.widgetFamily) var family
    
    var body: some View {
        if #available(iOSApplicationExtension 16.0, *), family == .accessoryInline || family == .accessoryCircular || family == .accessoryRectangular {
            Color("BrandOrange")
        } else {
            GeometryReader { geo in
                if data.isConfigured, let data = data.gifData, let uiImage = UIImage(data: data) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: geo.size.width, height: geo.size.height)
                        .overlay(Color.black.opacity(0.4))
                        .clipped()
                } else {
                    Color("BrandOrange")
                }
            }
        }
    }
}

struct TripWidget: Widget {
    let kind: String = "TripWidget"

    var body: some WidgetConfiguration {
        if #available(iOSApplicationExtension 16.0, *) {
            return StaticConfiguration(kind: kind, provider: Provider()) { entry in
                if #available(iOSApplicationExtension 17.0, *) {
                    TripWidgetEntryView(entry: entry)
                        .containerBackground(for: .widget) {
                            TripWidgetBackground(data: entry.data)
                        }
                } else {
                    TripWidgetEntryView(entry: entry)
                        .padding()
                        .background(TripWidgetBackground(data: entry.data))
                }
            }
            .configurationDisplayName(LocalizedStringKey("widget_display_name"))
            .description(LocalizedStringKey("widget_description"))
            .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryInline, .accessoryCircular, .accessoryRectangular])
            .contentMarginsDisabled()
        } else {
            return StaticConfiguration(kind: kind, provider: Provider()) { entry in
                if #available(iOSApplicationExtension 17.0, *) {
                    TripWidgetEntryView(entry: entry)
                        .containerBackground(for: .widget) {
                            TripWidgetBackground(data: entry.data)
                        }
                } else {
                    TripWidgetEntryView(entry: entry)
                        .padding()
                        .background(TripWidgetBackground(data: entry.data))
                }
            }
            .configurationDisplayName(LocalizedStringKey("widget_display_name"))
            .description(LocalizedStringKey("widget_description"))
            .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
            .contentMarginsDisabled()
        }
    }
}

#Preview(as: .systemSmall) {
    TripWidget()
} timeline: {
    TripEntry(date: .now, data: WidgetData(days: "10", destination: "Paris", gifData: nil, isConfigured: true))
    TripEntry(date: .now, data: WidgetData(days: "0", destination: "", gifData: nil, isConfigured: false))
}

#Preview(as: .accessoryInline) {
    TripWidget()
} timeline: {
    TripEntry(date: .now, data: WidgetData(days: "10", destination: "Paris", gifData: nil, isConfigured: true))
    TripEntry(date: .now, data: WidgetData(days: "0", destination: "", gifData: nil, isConfigured: false))
}

#Preview(as: .accessoryCircular) {
    TripWidget()
} timeline: {
    TripEntry(date: .now, data: WidgetData(days: "10", destination: "Paris", gifData: nil, isConfigured: true))
    TripEntry(date: .now, data: WidgetData(days: "0", destination: "", gifData: nil, isConfigured: false))
}

#Preview(as: .accessoryRectangular) {
    TripWidget()
} timeline: {
    TripEntry(date: .now, data: WidgetData(days: "10", destination: "Paris", gifData: nil, isConfigured: true))
    TripEntry(date: .now, data: WidgetData(days: "0", destination: "", gifData: nil, isConfigured: false))
}

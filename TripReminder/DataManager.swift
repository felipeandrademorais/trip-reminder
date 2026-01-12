import Foundation
import Combine
import SwiftUI
import WidgetKit

class DataManager: ObservableObject {
    static let shared = DataManager()
    
    // IMPORTANT: You must enable App Groups in your Project Settings -> Signing & Capabilities
    // and add a group named "group.com.trip.reminder" (or similar) for the Widget to access this data.
    // Replace the suiteName below with your actual App Group ID.
    private let defaults = UserDefaults(suiteName: "group.com.trip.reminder") ?? .standard
    
    @Published var destination: String {
        didSet {
            defaults.set(destination, forKey: "tripDestination")
            WidgetCenter.shared.reloadAllTimelines()
        }
    }
    
    @Published var tripDate: Date {
        didSet {
            defaults.set(tripDate.timeIntervalSince1970, forKey: "tripDate")
            WidgetCenter.shared.reloadAllTimelines()
        }
    }
    
    @Published var cachedGifURL: String? {
        didSet {
            defaults.set(cachedGifURL, forKey: "tripGifURL")
            WidgetCenter.shared.reloadAllTimelines()
        }
    }
    
    @Published var lastGifFetchDate: Date? {
        didSet {
            defaults.set(lastGifFetchDate?.timeIntervalSince1970, forKey: "lastGifFetchDate")
        }
    }
    
    @Published var isAutoGifUpdateEnabled: Bool {
        didSet {
            defaults.set(isAutoGifUpdateEnabled, forKey: "isAutoGifUpdateEnabled")
        }
    }

    @Published var gifSearchTerm: String {
        didSet {
            defaults.set(gifSearchTerm, forKey: "gifSearchTerm")
        }
    }
    
    @Published var gifCandidates: [GifCandidate] = []
    
    var isConfigured: Bool {
        !destination.isEmpty
    }
    
    private init() {
        self.destination = defaults.string(forKey: "tripDestination") ?? ""
        let dateTimestamp = defaults.double(forKey: "tripDate")
        if dateTimestamp > 0 {
            self.tripDate = Date(timeIntervalSince1970: dateTimestamp)
        } else {
            self.tripDate = Date()
        }
        self.cachedGifURL = defaults.string(forKey: "tripGifURL")
        
        let lastFetchTimestamp = defaults.double(forKey: "lastGifFetchDate")
        if lastFetchTimestamp > 0 {
            self.lastGifFetchDate = Date(timeIntervalSince1970: lastFetchTimestamp)
        }
        
        self.isAutoGifUpdateEnabled = defaults.bool(forKey: "isAutoGifUpdateEnabled")
        self.gifSearchTerm = defaults.string(forKey: "gifSearchTerm") ?? ""
    }
    
    // MARK: - File Management
    
    private var appGroupContainerURL: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.com.trip.reminder")
    }
    
    private var cachedGifFileURL: URL? {
        appGroupContainerURL?.appendingPathComponent("cached_trip_gif.gif")
    }
    
    func saveGifData(_ data: Data) {
        guard let fileURL = cachedGifFileURL else { return }
        try? data.write(to: fileURL)
    }
    
    func loadGifData() -> Data? {
        guard let fileURL = cachedGifFileURL else { return nil }
        return try? Data(contentsOf: fileURL)
    }
    
    func checkForDailyGifUpdate() {
        guard !destination.isEmpty, isAutoGifUpdateEnabled else { return }
        
        if let lastDate = lastGifFetchDate, Calendar.current.isDateInToday(lastDate) {
            // Already updated today
            return
        }
        
        // Fetch new GIF using gifSearchTerm or destination
        let query = !gifSearchTerm.isEmpty ? gifSearchTerm : destination
        // Randomize the result to ensure rotation
        let randomOffset = Int.random(in: 0...50)
        fetchGifCandidates(query: query, offset: randomOffset, reset: true)
    }
    
    func fetchGifCandidates(query: String? = nil, offset: Int = 0, reset: Bool = false) {
        if reset {
            DispatchQueue.main.async {
                self.gifCandidates = []
            }
        }
        
        let searchQuery = query ?? destination
        guard !searchQuery.isEmpty else { return }
        
        GiphyService().fetchGifs(for: searchQuery, offset: offset, limit: 1) { [weak self] candidates in
            guard let self = self else { return }
            DispatchQueue.main.async {
                if let candidate = candidates.first {
                    self.selectGif(url: candidate.originalUrl)
                }
            }
        }
    }
    
    func selectGif(url urlString: String) {
        guard let url = URL(string: urlString) else { return }
        
        // Download data to save locally
        URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            DispatchQueue.main.async {
                if let data = data {
                    self?.saveGifData(data)
                    self?.cachedGifURL = urlString
                    self?.lastGifFetchDate = Date()
                    WidgetCenter.shared.reloadAllTimelines()
                }
            }
        }.resume()
    }
    
    func daysRemaining() -> String {
        let calendar = Calendar.current
        let startOfToday = calendar.startOfDay(for: Date())
        let startOfTrip = calendar.startOfDay(for: tripDate)

        let days = calendar.dateComponents([.day], from: startOfToday, to: startOfTrip).day ?? 0

        return "\(max(days, 0))"
    }
}

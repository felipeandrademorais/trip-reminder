import SwiftUI
import WebKit
import Combine

struct ContentView: View {
    @StateObject private var dataManager = DataManager.shared
    
    var body: some View {
        TabView {
            CountdownView()
                .tabItem {
                    Label("tab_countdown", systemImage: "timer")
                }
            
            NavigationView {
                SettingsView()
            }
            .tabItem {
                Label("tab_settings", systemImage: "gear")
            }
        }
    }
}

// MARK: - Views

struct CountdownView: View {
    @ObservedObject var dataManager = DataManager.shared
    
    var body: some View {
        ZStack {
            Color.black.edgesIgnoringSafeArea(.all)
            
            if dataManager.isConfigured {
                if let gifURL = dataManager.cachedGifURL, !gifURL.isEmpty, let url = URL(string: gifURL) {
                    GifWebView(url: url)
                        .edgesIgnoringSafeArea(.all)
                        .opacity(0.6) // Dim it a bit so text is readable
                } else {
                     // Configured but no GIF (maybe offline or fetch failed), show dark background
                     Color.gray.opacity(0.3).edgesIgnoringSafeArea(.all)
                }
                
                VStack {
                    Text("days_remaining_label")
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .shadow(color: .black, radius: 2, x: 0, y: 1)
                    
                    Text(dataManager.daysRemaining())
                        .font(.system(size: 100, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                        .shadow(color: .black, radius: 10, x: 0, y: 0)
                    
                    Text("days_label")
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .shadow(color: .black, radius: 2, x: 0, y: 1)
                    
                    if !dataManager.destination.isEmpty {
                        Text("to_destination \(dataManager.destination)")
                            .font(.headline)
                            .foregroundColor(.white.opacity(0.9))
                            .padding(.top, 10)
                            .shadow(color: .black, radius: 2, x: 0, y: 1)
                    }
                }
            } else {
                // Not Configured State
                VStack {
                    Image(systemName: "airplane.departure")
                        .font(.system(size: 60))
                        .foregroundColor(Color("BrandOrange"))
                        .padding(.bottom, 20)
                    
                    Text("configure_trip_hint")
                        .font(.title3)
                        .multilineTextAlignment(.center)
                        .foregroundColor(.gray)
                        .padding()
                }
            }
        }
        .onAppear {
            dataManager.checkForDailyGifUpdate()
        }
    }
}

struct SettingsView: View {
    @ObservedObject var dataManager = DataManager.shared
    
    // Draft states for editing
    @State private var draftDestination: String = ""
    @State private var draftDate: Date = Date()
    @State private var draftGifUrl: String?
    @State private var draftGifPreviewUrl: String?
    @State private var foundCandidates: [GifCandidate] = []
    
    // Advanced settings
    @State private var isAdvancedExpanded = false
    @State private var isAutoGifUpdateEnabled = false
    @State private var gifSearchTerm = ""
    
    @State private var isLoading = false
    @State private var isSearching = false
    @FocusState private var isInputFocused: Bool
    @State private var showGifSelection = false
    @State private var showToast = false
    
    // Debounce for city search
    @State private var searchTask: DispatchWorkItem?
    
    var body: some View {
        Form {
            Section(header: Text("trip_details_section")) {
                TextField("destination_city_placeholder", text: $draftDestination)
                    .focused($isInputFocused)
                
                DatePicker("trip_date_label", selection: $draftDate, displayedComponents: .date)
            }
            
            Section(footer: Text("tap_gif_hint")) {
                if let url = draftGifUrl ?? dataManager.cachedGifURL {
                    VStack(alignment: .leading) {
                        Text("selected_gif_label")
                            .font(.caption)
                            .foregroundColor(.gray)
                        
                        Button(action: {
                            showGifSelection = true
                        }) {
                            ZStack {
                                if let validUrl = URL(string: url) {
                                    GifWebView(url: validUrl)
                                        .frame(height: 200)
                                        .cornerRadius(10)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 10)
                                                .stroke(Color("BrandOrange").opacity(0.5), lineWidth: 1)
                                        )
                                } else {
                                    Rectangle()
                                        .fill(Color.gray.opacity(0.3))
                                        .frame(height: 200)
                                        .cornerRadius(10)
                                }
                                
                                Image(systemName: "magnifyingglass.circle.fill")
                                    .font(.largeTitle)
                                    .foregroundColor(.white)
                                    .shadow(radius: 4)
                                    .opacity(0.8)
                            }
                        }
                    }
                } else if isSearching {
                    HStack {
                        Spacer()
                        ProgressView("Buscando GIFs...")
                        Spacer()
                    }
                    .padding()
                } else {
                    Button(action: {
                        showGifSelection = true
                    }) {
                        HStack {
                            Spacer()
                            Image(systemName: "magnifyingglass")
                            Text("choose_gif_title")
                            Spacer()
                        }
                        .padding()
                        .background(Color("BrandOrange").opacity(0.1))
                        .cornerRadius(10)
                    }
                }
            }
            
            Section(header: Text("advanced_settings_section")) {
                DisclosureGroup(
                    isExpanded: $isAdvancedExpanded,
                    content: {
                        Toggle("auto_change_gif_label", isOn: $isAutoGifUpdateEnabled)
                        
                        if isAutoGifUpdateEnabled {
                            TextField("gif_search_term_placeholder", text: $gifSearchTerm)
                            Text("advanced_settings_description")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    },
                    label: {
                        Text("advanced_settings_section")
                    }
                )
            }

            Section {
                Button(action: {
                    saveChanges()
                }) {
                    if isLoading {
                        HStack {
                            Spacer()
                            ProgressView()
                            Spacer()
                        }
                    } else {
                        Text(saveButtonTitle)
                            .frame(maxWidth: .infinity)
                            .bold()
                    }
                }
                .disabled(draftDestination.isEmpty)
            }
        }
        .onAppear {
            draftDestination = dataManager.destination
            draftDate = dataManager.tripDate
            draftGifUrl = dataManager.cachedGifURL
            isAutoGifUpdateEnabled = dataManager.isAutoGifUpdateEnabled
            gifSearchTerm = dataManager.gifSearchTerm
        }
        .navigationTitle(LocalizedStringKey("settings_title"))
        .overlay(
            VStack {
                if showToast {
                    Text("changes_saved")
                        .padding()
                        .background(Color.black.opacity(0.8))
                        .foregroundColor(.white)
                        .cornerRadius(10)
                        .padding(.top, 20)
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
                Spacer()
            }
        )
        .animation(.easeInOut, value: showToast)
        .sheet(isPresented: $showGifSelection) {
            GifSelectionView(
                initialQuery: draftDestination,
                initialCandidates: foundCandidates,
                currentSelectedUrl: draftGifUrl
            ) { selectedCandidate in
                self.draftGifUrl = selectedCandidate.originalUrl
                self.draftGifPreviewUrl = selectedCandidate.previewUrl
            }
        }
    }
    
    private var saveButtonTitle: LocalizedStringKey {
        dataManager.destination.isEmpty ? "save_button" : "update_button"
    }
    
    private func performSearch(query: String) {
        // Cancel previous task
        searchTask?.cancel()
        
        guard !query.isEmpty else {
            self.foundCandidates = []
            return
        }
        
        isSearching = true
        
        // Debounce
        let task = DispatchWorkItem {
            GiphyService().fetchGifs(for: query, limit: 10) { candidates in
                DispatchQueue.main.async {
                    self.isSearching = false
                    self.foundCandidates = candidates
                    
                    // Automatically select the first one ONLY if we don't have a draft set yet.
                    // This prevents overwriting a user-selected GIF when the view loads or when editing typos.
                    if self.draftGifUrl == nil, let first = candidates.first {
                         self.draftGifUrl = first.originalUrl
                         self.draftGifPreviewUrl = first.previewUrl
                    }
                }
            }
        }
        
        searchTask = task
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8, execute: task)
    }
    
    private func saveChanges() {
        isLoading = true
        isInputFocused = false
        
        // 1. Save Text Data
        dataManager.destination = draftDestination
        dataManager.tripDate = draftDate
        
        // Save Advanced Settings
        dataManager.isAutoGifUpdateEnabled = isAutoGifUpdateEnabled
        dataManager.gifSearchTerm = gifSearchTerm
        
        // 2. Save GIF Data (if changed or new)
        if let newUrl = draftGifUrl, newUrl != dataManager.cachedGifURL {
            dataManager.selectGif(url: newUrl)
            
            // Wait a bit for the download/save to happen (UI feedback)
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                isLoading = false
                showToast = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    showToast = false
                }
            }
        } else {
            isLoading = false
            showToast = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                showToast = false
            }
        }
    }
}

// MARK: - Helpers

struct GifWebView: UIViewRepresentable {
    let url: URL
    
    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.isOpaque = false
        webView.backgroundColor = .clear
        webView.scrollView.isScrollEnabled = false
        webView.isUserInteractionEnabled = false
        return webView
    }
    
    func updateUIView(_ uiView: WKWebView, context: Context) {
        let html = """
        <html>
        <body style="margin:0;padding:0;background:transparent;overflow:hidden;display:flex;justify-content:center;align-items:center;height:100%;">
        <img src="\(url.absoluteString)" style="width:100%;height:100%;object-fit:cover;" />
        </body>
        </html>
        """
        uiView.loadHTMLString(html, baseURL: nil)
    }
}

#Preview {
    ContentView()
}

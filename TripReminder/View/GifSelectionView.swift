//
//  GifSelectionView.swift
//  TripReminder
//
//  Created by Felipe Morais on 23/01/26.
//

import SwiftUI
import WebKit
import Combine

struct GifSelectionView: View {
    @Environment(\.presentationMode) var presentationMode
    
    @State var searchQuery: String
    @State var candidates: [GifCandidate]
    let currentSelectedUrl: String?
    let onSelect: (GifCandidate) -> Void
    
    @State private var isLoading = false
    
    init(initialQuery: String, initialCandidates: [GifCandidate], currentSelectedUrl: String?, onSelect: @escaping (GifCandidate) -> Void) {
        _searchQuery = State(initialValue: initialQuery)
        _candidates = State(initialValue: initialCandidates)
        self.currentSelectedUrl = currentSelectedUrl
        self.onSelect = onSelect
    }
    
    let columns = [
        GridItem(.adaptive(minimum: 150))
    ]
    
    var body: some View {
        NavigationView {
            VStack {
                // Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)
                    TextField("search_other_gifs_placeholder", text: $searchQuery)
                        .onSubmit {
                            performSearch()
                        }
                        .submitLabel(.search)
                    
                    if !searchQuery.isEmpty {
                        Button(action: {
                            searchQuery = ""
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.gray)
                        }
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(10)
                .padding(.horizontal)
                
                if isLoading {
                    ProgressView()
                        .padding()
                }
                
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 10) {
                        ForEach(candidates, id: \.self) { candidate in
                            Button(action: {
                                onSelect(candidate)
                                presentationMode.wrappedValue.dismiss()
                            }) {
                                ZStack {
                                    GifWebView(url: URL(string: candidate.previewUrl)!)
                                        .frame(height: 120)
                                        .cornerRadius(8)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 8)
                                                .stroke(currentSelectedUrl == candidate.originalUrl ? Color("BrandOrange") : Color.clear, lineWidth: 3)
                                        )
                                    
                                    if currentSelectedUrl == candidate.originalUrl {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(Color("BrandOrange"))
                                            .background(Circle().fill(Color.white))
                                            .padding(4)
                                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                                    }
                                }
                            }
                        }
                    }
                    .padding()
                    
                    if !candidates.isEmpty {
                        Button(action: {
                            loadMore()
                        }) {
                            Text("load_more_button")
                                .font(.headline)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color("BrandOrange").opacity(0.1))
                                .cornerRadius(10)
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("choose_gif_title")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("close_button") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
            .onAppear {
                if candidates.isEmpty && !searchQuery.isEmpty {
                    performSearch()
                }
            }
        }
    }
    
    private func performSearch() {
        guard !searchQuery.isEmpty else { return }
        isLoading = true
        
        GiphyService().fetchGifs(for: searchQuery, limit: 20) { newCandidates in
            DispatchQueue.main.async {
                self.candidates = newCandidates
                self.isLoading = false
            }
        }
    }
    
    private func loadMore() {
        isLoading = true
        let offset = candidates.count
        
        GiphyService().fetchGifs(for: searchQuery, offset: offset, limit: 20) { newCandidates in
            DispatchQueue.main.async {
                self.candidates.append(contentsOf: newCandidates)
                self.isLoading = false
            }
        }
    }
}

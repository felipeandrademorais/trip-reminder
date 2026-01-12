import Foundation

struct GiphyResponse: Codable {
    let data: [GiphyImage]
}

struct GiphyImage: Codable {
    let images: GiphyImages
}

struct GiphyImages: Codable {
    let original: GiphyURL
    let fixed_height: GiphyURL
    let fixed_height_small: GiphyURL // Lighter for grid previews (100px)
}

struct GiphyURL: Codable {
    let url: String
}

struct GifCandidate: Identifiable, Hashable, Codable, Sendable {
    var id: String { originalUrl }
    let previewUrl: String
    let originalUrl: String
}

import Foundation

final class GiphyService: Sendable {
    // WARNING: Replace with your actual GIPHY API Key.
    // Get one at https://developers.giphy.com/dashboard/
    private var apiKey: String {
        guard let key = Bundle.main.object(forInfoDictionaryKey: "GiphyApiKey") as? String else {
            // Fallback for development/preview if xcconfig is not linked correctly, 
            // but in production this should crash or handle error.
            return ""
        }
        return key
    }
    
    func fetchGifs(for city: String, offset: Int = 0, limit: Int = 10, completion: @escaping @Sendable ([GifCandidate]) -> Void) {
        guard !city.isEmpty else {
            completion([])
            return
        }
        
        let query = city.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? city
        let lang: String
        if #available(iOS 16.0, *) {
            lang = Locale.current.language.languageCode?.identifier ?? "pt"
        } else {
            lang = Locale.current.languageCode ?? "pt"
        }
        let urlString = "https://api.giphy.com/v1/gifs/search?api_key=\(apiKey)&q=\(query)&limit=\(limit)&offset=\(offset)&rating=g&lang=\(lang)"
        
        guard let url = URL(string: urlString) else {
            completion([])
            return
        }
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            guard let data = data, error == nil else {
                print("Error fetching Giphy: \(error?.localizedDescription ?? "Unknown error")")
                completion([])
                return
            }
            
            do {
                let response = try JSONDecoder().decode(GiphyResponse.self, from: data)
                let candidates = response.data.map {
                    GifCandidate(previewUrl: $0.images.fixed_height_small.url, originalUrl: $0.images.original.url)
                }
                completion(candidates)
            } catch {
                print("Decoding error: \(error)")
                completion([])
            }
        }.resume()
    }

    func fetchGif(for city: String, completion: @escaping @Sendable (String?) -> Void) {
        fetchGifs(for: city, limit: 10) { candidates in
            completion(candidates.randomElement()?.originalUrl)
        }
    }
}

import Foundation

class APIService {
    static let shared = APIService()
    private let baseURL = "http://127.0.0.1:8000/api"

    private init() {}

    func fetchSites(latitude: Double? = nil, longitude: Double? = nil, radius: Double? = nil, completion: @escaping (Result<[Site], Error>) -> Void) {
        var urlComponents = URLComponents(string: "\(baseURL)/sites")!
        
        if let lat = latitude, let lon = longitude, let rad = radius {
            urlComponents.queryItems = [
                URLQueryItem(name: "lat", value: "\(lat)"),
                URLQueryItem(name: "lon", value: "\(lon)"),
                URLQueryItem(name: "radius", value: "\(rad)")
            ]
        }

        guard let url = urlComponents.url else {
            completion(.failure(URLError(.badURL)))
            return
        }

        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard let data = data else {
                completion(.failure(URLError(.cannotParseResponse)))
                return
            }

            do {
                let sites = try JSONDecoder().decode([Site].self, from: data)
                completion(.success(sites))
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }

    func recognizeImage(_ image: UIImage, completion: @escaping (Result<Site, Error>) -> Void) {
        let url = URL(string: "\(baseURL)/recognize")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        var data = Data()
        
        // Add image data
        if let imageData = image.jpegData(compressionQuality: 0.8) {
            data.append("--\(boundary)\r\n".data(using: .utf8)!)
            data.append("Content-Disposition: form-data; name=\"image\"; filename=\"image.jpg\"\r\n".data(using: .utf8)!)
            data.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
            data.append(imageData)
            data.append("\r\n".data(using: .utf8)!)
        }
        
        data.append("--\(boundary)--\r\n".data(using: .utf8)!)

        URLSession.shared.uploadTask(with: request, from: data) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard let data = data else {
                completion(.failure(URLError(.cannotParseResponse)))
                return
            }

            do {
                let site = try JSONDecoder().decode(Site.self, from: data)
                completion(.success(site))
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
} 
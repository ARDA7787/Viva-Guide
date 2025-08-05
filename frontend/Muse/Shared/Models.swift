import Foundation

struct Site: Codable, Identifiable {
    let id: Int
    let name: String
    let latitude: Double
    let longitude: Double
    let description: String
    let history: String
    let media: [Media]
}

struct Media: Codable, Identifiable {
    let id: Int
    let site_id: Int
    let type: String
    let url: String
    let caption: String
} 
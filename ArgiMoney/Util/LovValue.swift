import Foundation

struct LovValue: Identifiable, Hashable, Codable, Sendable {
    let id: UUID
    var name: String
    var imageName: String?
    var color: String?

    init(id: UUID = UUID(),
         name: String,
         imageName: String? = nil,
         color: String? = nil) {
        self.id = id
        self.name = name
        self.imageName = imageName
        self.color = color
    }
}

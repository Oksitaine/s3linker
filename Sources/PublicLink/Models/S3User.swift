import Foundation

struct S3User: Identifiable, Hashable {
    var id: UUID
    var name: String
    var accessKeyId: String
    var secretAccessKey: String

    init(id: UUID = UUID(), name: String, accessKeyId: String, secretAccessKey: String) {
        self.id = id
        self.name = name
        self.accessKeyId = accessKeyId
        self.secretAccessKey = secretAccessKey
    }
}

/// Lightweight reference stored in UserDefaults (no secrets)
struct S3UserReference: Identifiable, Codable, Hashable {
    var id: UUID
    var name: String
    var accessKeyId: String

    init(from user: S3User) {
        self.id = user.id
        self.name = user.name
        self.accessKeyId = user.accessKeyId
    }
}

struct UploadResult: Identifiable {
    let id = UUID()
    let fileName: String
    let publicURL: URL?
    let success: Bool
    let error: String?
}

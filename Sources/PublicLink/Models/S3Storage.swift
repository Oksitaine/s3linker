import Foundation

struct S3Storage: Identifiable, Codable, Hashable {
    var id: UUID
    var bucketName: String
    var region: String
    var endpoint: String

    init(id: UUID = UUID(), bucketName: String, region: String, endpoint: String) {
        self.id = id
        self.bucketName = bucketName
        self.region = region
        self.endpoint = endpoint
    }

    func publicURL(for objectKey: String) -> URL? {
        let urlString = "https://\(bucketName).s3.\(region).io.cloud.ovh.net/\(objectKey)"
        return URL(string: urlString)
    }

    static func defaultEndpoint(for region: String) -> String {
        "https://s3.\(region).io.cloud.ovh.net"
    }
}

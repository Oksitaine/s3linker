import Foundation
import SotoS3
import UniformTypeIdentifiers

actor S3UploadService {
    private var client: AWSClient?
    private var s3: S3?

    func configure(storage: S3Storage, user: S3User) {
        shutdown()
        client = AWSClient(
            credentialProvider: .static(
                accessKeyId: user.accessKeyId,
                secretAccessKey: user.secretAccessKey
            )
        )
        s3 = S3(
            client: client!,
            region: .init(rawValue: storage.region),
            endpoint: storage.endpoint
        )
    }

    func testConnection(bucketName: String) async throws {
        guard let s3 else { throw S3ServiceError.notConfigured }
        let request = S3.ListObjectsV2Request(bucket: bucketName, maxKeys: 1)
        _ = try await s3.listObjectsV2(request)
    }

    func uploadFile(
        at fileURL: URL,
        to bucketName: String,
        storage: S3Storage,
        onProgress: @Sendable @escaping (Double) -> Void
    ) async throws -> UploadResult {
        guard let s3 else { throw S3ServiceError.notConfigured }

        let fileName = fileURL.lastPathComponent
        let data: Data
        do {
            data = try Data(contentsOf: fileURL)
        } catch {
            return UploadResult(fileName: fileName, publicURL: nil, success: false, error: "Cannot read file: \(error.localizedDescription)")
        }

        let contentType = mimeType(for: fileURL)

        let request = S3.PutObjectRequest(
            acl: .publicRead,
            body: .init(bytes: data),
            bucket: bucketName,
            contentType: contentType,
            key: fileName
        )

        // Send progress updates
        await MainActor.run { onProgress(0.5) }

        do {
            _ = try await s3.putObject(request)
            await MainActor.run { onProgress(1.0) }

            let publicURL = storage.publicURL(for: fileName)
            return UploadResult(fileName: fileName, publicURL: publicURL, success: true, error: nil)
        } catch {
            return UploadResult(fileName: fileName, publicURL: nil, success: false, error: error.localizedDescription)
        }
    }

    func shutdown() {
        if let client {
            try? client.syncShutdown()
            self.client = nil
            self.s3 = nil
        }
    }

    private func mimeType(for url: URL) -> String {
        if let utType = UTType(filenameExtension: url.pathExtension) {
            return utType.preferredMIMEType ?? "application/octet-stream"
        }
        return "application/octet-stream"
    }

    deinit {
        if let client {
            try? client.syncShutdown()
        }
    }
}

enum S3ServiceError: LocalizedError {
    case notConfigured

    var errorDescription: String? {
        switch self {
        case .notConfigured:
            return "S3 service is not configured. Select a storage and user first."
        }
    }
}

import Foundation
import SotoS3
import UniformTypeIdentifiers

actor S3UploadService {
    private var client: AWSClient?
    private var s3: S3?

    /// 10 MB parts for multipart upload
    private let partSize = 10 * 1024 * 1024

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
        let contentType = mimeType(for: fileURL)

        // Get file size to decide upload strategy
        let fileSize: UInt64
        do {
            let attrs = try FileManager.default.attributesOfItem(atPath: fileURL.path)
            fileSize = attrs[.size] as? UInt64 ?? 0
        } catch {
            return UploadResult(fileName: fileName, publicURL: nil, success: false, error: "Cannot read file: \(error.localizedDescription)")
        }

        do {
            if fileSize <= UInt64(partSize) {
                // Small file: simple PutObject
                let data = try Data(contentsOf: fileURL)
                let request = S3.PutObjectRequest(
                    acl: .publicRead,
                    body: .init(bytes: data),
                    bucket: bucketName,
                    contentType: contentType,
                    key: fileName
                )
                await MainActor.run { onProgress(0.5) }
                _ = try await s3.putObject(request)
                await MainActor.run { onProgress(1.0) }
            } else {
                // Large file: multipart upload streamed from disk
                let request = S3.CreateMultipartUploadRequest(
                    acl: .publicRead,
                    bucket: bucketName,
                    contentType: contentType,
                    key: fileName
                )
                _ = try await s3.multipartUpload(
                    request,
                    partSize: partSize,
                    filename: fileURL.path,
                    concurrentUploads: 4,
                    progress: { @Sendable progress in
                        await MainActor.run { onProgress(progress) }
                    }
                )
            }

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

import Foundation
import SwiftUI

@Observable
@MainActor
final class AppStore {
    // MARK: - Storages
    var storages: [S3Storage] = []
    var selectedStorageId: UUID? {
        didSet { UserDefaults.standard.set(selectedStorageId?.uuidString, forKey: "selectedStorageId") }
    }
    var selectedStorage: S3Storage? {
        storages.first { $0.id == selectedStorageId }
    }

    // MARK: - Users
    var userReferences: [S3UserReference] = []
    var selectedUserId: UUID? {
        didSet { UserDefaults.standard.set(selectedUserId?.uuidString, forKey: "selectedUserId") }
    }
    var selectedUserReference: S3UserReference? {
        userReferences.first { $0.id == selectedUserId }
    }

    // MARK: - Upload state
    var selectedFiles: [URL] = []
    var uploadResults: [UploadResult] = []
    var isUploading = false
    var uploadProgress: [String: Double] = [:]

    // MARK: - Connection test
    var isTestingConnection = false
    var connectionTestResult: ConnectionTestResult?

    // MARK: - Sheet state
    var showAddStorage = false
    var showAddUser = false

    // MARK: - Service
    let uploadService = S3UploadService()

    init() {
        loadStorages()
        loadUsers()
        if let idString = UserDefaults.standard.string(forKey: "selectedStorageId") {
            selectedStorageId = UUID(uuidString: idString)
        }
        if let idString = UserDefaults.standard.string(forKey: "selectedUserId") {
            selectedUserId = UUID(uuidString: idString)
        }
    }

    // MARK: - Storage CRUD

    func addStorage(_ storage: S3Storage) {
        storages.append(storage)
        saveStorages()
        if selectedStorageId == nil {
            selectedStorageId = storage.id
        }
    }

    func deleteStorage(_ storage: S3Storage) {
        storages.removeAll { $0.id == storage.id }
        if selectedStorageId == storage.id {
            selectedStorageId = storages.first?.id
        }
        saveStorages()
    }

    // MARK: - User CRUD

    func addUser(_ user: S3User) {
        let ref = S3UserReference(from: user)
        userReferences.append(ref)
        saveUsers()
        try? KeychainService.save(secretKey: user.secretAccessKey, for: user.id)
        if selectedUserId == nil {
            selectedUserId = user.id
        }
    }

    func deleteUser(_ ref: S3UserReference) {
        userReferences.removeAll { $0.id == ref.id }
        if selectedUserId == ref.id {
            selectedUserId = userReferences.first?.id
        }
        saveUsers()
        KeychainService.delete(for: ref.id)
    }

    func resolveUser(_ ref: S3UserReference) -> S3User? {
        guard let secret = try? KeychainService.load(for: ref.id) else { return nil }
        return S3User(id: ref.id, name: ref.name, accessKeyId: ref.accessKeyId, secretAccessKey: secret)
    }

    // MARK: - Test Connection

    func testConnection() async {
        guard let storage = selectedStorage,
              let userRef = selectedUserReference,
              let user = resolveUser(userRef) else {
            connectionTestResult = .failure("Select a storage and user first.")
            return
        }

        isTestingConnection = true
        connectionTestResult = nil

        await uploadService.configure(storage: storage, user: user)

        do {
            try await uploadService.testConnection(bucketName: storage.bucketName)
            connectionTestResult = .success
        } catch {
            connectionTestResult = .failure(error.localizedDescription)
        }

        isTestingConnection = false
    }

    // MARK: - Upload

    func uploadFiles() async {
        guard let storage = selectedStorage,
              let userRef = selectedUserReference,
              let user = resolveUser(userRef) else { return }
        guard !selectedFiles.isEmpty else { return }

        isUploading = true
        uploadResults = []
        uploadProgress = [:]

        await uploadService.configure(storage: storage, user: user)

        for fileURL in selectedFiles {
            let fileName = fileURL.lastPathComponent
            uploadProgress[fileName] = 0.0

            let result = await { @Sendable [uploadService] in
                do {
                    return try await uploadService.uploadFile(
                        at: fileURL,
                        to: storage.bucketName,
                        storage: storage,
                        onProgress: { [weak self] progress in
                            Task { @MainActor in
                                self?.uploadProgress[fileName] = progress
                            }
                        }
                    )
                } catch {
                    return UploadResult(fileName: fileName, publicURL: nil, success: false, error: error.localizedDescription)
                }
            }()

            uploadResults.append(result)
        }

        isUploading = false
        selectedFiles = []
    }

    func clearResults() {
        uploadResults = []
    }

    // MARK: - Persistence

    private func saveStorages() {
        if let data = try? JSONEncoder().encode(storages) {
            UserDefaults.standard.set(data, forKey: "storages")
        }
    }

    private func loadStorages() {
        if let data = UserDefaults.standard.data(forKey: "storages"),
           let decoded = try? JSONDecoder().decode([S3Storage].self, from: data) {
            storages = decoded
        }
    }

    private func saveUsers() {
        if let data = try? JSONEncoder().encode(userReferences) {
            UserDefaults.standard.set(data, forKey: "userReferences")
        }
    }

    private func loadUsers() {
        if let data = UserDefaults.standard.data(forKey: "userReferences"),
           let decoded = try? JSONDecoder().decode([S3UserReference].self, from: data) {
            userReferences = decoded
        }
    }
}

enum ConnectionTestResult: Equatable {
    case success
    case failure(String)
}

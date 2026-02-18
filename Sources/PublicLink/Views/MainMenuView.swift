import SwiftUI

struct MainMenuView: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        @Bindable var store = store

        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack(spacing: 6) {
                Image(systemName: "link.circle.fill")
                    .foregroundStyle(.blue)
                Text("PublicLink")
                    .font(.headline)
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 10)

            Divider()

            // Storage & User section
            VStack(alignment: .leading, spacing: 8) {
                StoragePickerView()
                UserPickerView()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)

            // Test connection
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Button(action: {
                        Task { await store.testConnection() }
                    }) {
                        HStack(spacing: 4) {
                            if store.isTestingConnection {
                                ProgressView()
                                    .controlSize(.small)
                            } else {
                                Image(systemName: "bolt.horizontal.circle")
                            }
                            Text("Test Connection")
                        }
                        .font(.caption)
                    }
                    .buttonStyle(.borderless)
                    .disabled(store.selectedStorage == nil || store.selectedUserReference == nil || store.isTestingConnection)

                    Spacer()

                    if case .success = store.connectionTestResult {
                        HStack(spacing: 3) {
                            Image(systemName: "checkmark.circle.fill")
                            Text("Connected")
                        }
                        .foregroundStyle(.green)
                        .font(.caption)
                    }
                }

                if case .failure(let message) = store.connectionTestResult {
                    HStack(alignment: .top, spacing: 3) {
                        Image(systemName: "xmark.circle.fill")
                        Text(message)
                            .textSelection(.enabled)
                    }
                    .foregroundStyle(.red)
                    .font(.caption)
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 10)

            Divider()

            // Upload area
            UploadView()
                .padding(.horizontal, 16)
                .padding(.vertical, 10)

            // Results
            if !store.uploadResults.isEmpty {
                Divider()
                ResultView()
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
            }

            Divider()

            // Footer
            Button(action: { NSApplication.shared.terminate(nil) }) {
                HStack(spacing: 4) {
                    Image(systemName: "power")
                    Text("Quit")
                }
                .font(.caption)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.borderless)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
        .frame(width: 320)
        .sheet(isPresented: $store.showAddStorage) {
            AddStorageSheet()
                .environment(store)
        }
        .sheet(isPresented: $store.showAddUser) {
            AddUserSheet()
                .environment(store)
        }
    }
}

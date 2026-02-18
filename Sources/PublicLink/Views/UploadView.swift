import SwiftUI
import UniformTypeIdentifiers

struct UploadView: View {
    @Environment(AppStore.self) private var store
    @State private var isTargeted = false
    @State private var showFilePicker = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Drop zone - full width
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .strokeBorder(
                        style: StrokeStyle(lineWidth: 1.5, dash: [6])
                    )
                    .foregroundStyle(isTargeted ? .blue : .secondary.opacity(0.3))
                    .frame(maxWidth: .infinity)
                    .frame(height: 70)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(isTargeted ? Color.blue.opacity(0.08) : Color.primary.opacity(0.02))
                    )

                VStack(spacing: 3) {
                    Image(systemName: "arrow.down.doc")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                    Text("Drop files here")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            }
            .onDrop(of: [.fileURL], isTargeted: $isTargeted) { providers in
                handleDrop(providers)
                return true
            }

            // Choose files + Upload on same row
            HStack {
                Button(action: { showFilePicker = true }) {
                    HStack(spacing: 4) {
                        Image(systemName: "folder")
                        Text("Choose Files...")
                    }
                    .font(.caption)
                }
                .buttonStyle(.borderless)
                .fileImporter(
                    isPresented: $showFilePicker,
                    allowedContentTypes: [.item],
                    allowsMultipleSelection: true
                ) { result in
                    if case .success(let urls) = result {
                        store.selectedFiles.append(contentsOf: urls)
                    }
                }

                Spacer()

                Button(action: {
                    Task { await store.uploadFiles() }
                }) {
                    HStack(spacing: 4) {
                        if store.isUploading {
                            ProgressView()
                                .controlSize(.small)
                        } else {
                            Image(systemName: "arrow.up.circle.fill")
                        }
                        Text("Upload")
                    }
                    .font(.caption)
                }
                .buttonStyle(.borderless)
                .disabled(store.selectedFiles.isEmpty || store.isUploading || store.selectedStorage == nil || store.selectedUserReference == nil)
            }

            // Selected files list
            if !store.selectedFiles.isEmpty {
                VStack(alignment: .leading, spacing: 3) {
                    ForEach(store.selectedFiles, id: \.absoluteString) { url in
                        HStack(spacing: 6) {
                            Image(systemName: "doc")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                            Text(url.lastPathComponent)
                                .font(.caption)
                                .lineLimit(1)
                                .truncationMode(.middle)
                            Text(fileSize(for: url))
                                .font(.caption2)
                                .foregroundStyle(.tertiary)

                            Spacer()

                            if store.isUploading,
                               let progress = store.uploadProgress[url.lastPathComponent] {
                                ProgressView(value: progress)
                                    .frame(width: 50)
                            }

                            Button(action: {
                                store.selectedFiles.removeAll { $0 == url }
                            }) {
                                Image(systemName: "xmark")
                                    .font(.caption2)
                                    .foregroundStyle(.tertiary)
                            }
                            .buttonStyle(.borderless)
                            .disabled(store.isUploading)
                        }
                    }
                }
            }
        }
    }

    private func fileSize(for url: URL) -> String {
        guard let attrs = try? FileManager.default.attributesOfItem(atPath: url.path),
              let size = attrs[.size] as? Int64 else { return "" }
        let formatter = ByteCountFormatter()
        formatter.countStyle = .file
        return formatter.string(fromByteCount: size)
    }

    private func handleDrop(_ providers: [NSItemProvider]) {
        for provider in providers {
            provider.loadItem(forTypeIdentifier: "public.file-url", options: nil) { item, _ in
                if let data = item as? Data,
                   let url = URL(dataRepresentation: data, relativeTo: nil) {
                    Task { @MainActor in
                        store.selectedFiles.append(url)
                    }
                }
            }
        }
    }
}

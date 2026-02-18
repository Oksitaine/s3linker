import SwiftUI

struct ResultView: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Results")
                    .font(.caption)
                    .fontWeight(.semibold)
                Spacer()

                let successfulURLs = store.uploadResults.compactMap { $0.publicURL?.absoluteString }
                if successfulURLs.count > 1 {
                    Button(action: {
                        let allURLs = successfulURLs.joined(separator: "\n")
                        NSPasteboard.general.clearContents()
                        NSPasteboard.general.setString(allURLs, forType: .string)
                    }) {
                        HStack(spacing: 3) {
                            Image(systemName: "doc.on.doc.fill")
                            Text("Copy All")
                        }
                        .font(.caption2)
                    }
                    .buttonStyle(.borderless)
                }

                Button(action: { store.clearResults() }) {
                    Text("Clear")
                        .font(.caption2)
                }
                .buttonStyle(.borderless)
            }

            ForEach(store.uploadResults) { result in
                HStack(spacing: 6) {
                    Image(systemName: result.success ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .font(.caption)
                        .foregroundStyle(result.success ? .green : .red)

                    VStack(alignment: .leading, spacing: 1) {
                        Text(result.fileName)
                            .font(.caption)
                            .lineLimit(1)
                            .truncationMode(.middle)

                        if let url = result.publicURL {
                            Text(url.absoluteString)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                                .truncationMode(.middle)
                                .textSelection(.enabled)
                        }

                        if let error = result.error {
                            Text(error)
                                .font(.caption2)
                                .foregroundStyle(.red)
                                .lineLimit(2)
                        }
                    }

                    Spacer()

                    if let url = result.publicURL {
                        Button(action: {
                            NSPasteboard.general.clearContents()
                            NSPasteboard.general.setString(url.absoluteString, forType: .string)
                        }) {
                            Image(systemName: "doc.on.doc")
                                .font(.caption2)
                        }
                        .buttonStyle(.borderless)
                        .help("Copy URL")
                    }
                }
            }
        }
    }
}

import SwiftUI

struct AddStorageSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var bucketName = ""
    @State private var region = ""
    @State private var endpoint = ""

    var body: some View {
        VStack(spacing: 16) {
            Text("Add Storage")
                .font(.headline)

            Form {
                TextField("Bucket Name", text: $bucketName)

                TextField("Region", text: $region)
                    .onChange(of: region) { _, newValue in
                        if !newValue.isEmpty {
                            endpoint = S3Storage.defaultEndpoint(for: newValue)
                        }
                    }

                TextField("Endpoint", text: $endpoint)
            }

            HStack {
                Button("Cancel") { dismiss() }
                    .keyboardShortcut(.cancelAction)

                Button("Add") {
                    let storage = S3Storage(
                        bucketName: bucketName.trimmingCharacters(in: .whitespaces),
                        region: region,
                        endpoint: endpoint.trimmingCharacters(in: .whitespaces)
                    )
                    store.addStorage(storage)
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
                .disabled(
                    bucketName.trimmingCharacters(in: .whitespaces).isEmpty ||
                    region.trimmingCharacters(in: .whitespaces).isEmpty
                )
            }
        }
        .padding()
        .frame(width: 350)
    }
}

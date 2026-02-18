import SwiftUI

struct StoragePickerView: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        @Bindable var store = store

        HStack(spacing: 6) {
            Text("Storage")
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(width: 50, alignment: .leading)

            Picker("Storage", selection: $store.selectedStorageId) {
                Text("None").tag(nil as UUID?)
                ForEach(store.storages) { storage in
                    Text(storage.bucketName).tag(storage.id as UUID?)
                }
            }
            .labelsHidden()
            .frame(maxWidth: .infinity)

            Button(action: { store.showAddStorage = true }) {
                Image(systemName: "plus.circle")
                    .foregroundStyle(.blue)
            }
            .buttonStyle(.borderless)

            if store.selectedStorage != nil {
                Button(action: {
                    if let selected = store.selectedStorage {
                        store.deleteStorage(selected)
                    }
                }) {
                    Image(systemName: "minus.circle")
                        .foregroundStyle(.red.opacity(0.7))
                }
                .buttonStyle(.borderless)
            }
        }
    }
}

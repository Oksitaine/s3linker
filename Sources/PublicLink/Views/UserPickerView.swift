import SwiftUI

struct UserPickerView: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        @Bindable var store = store

        HStack(spacing: 6) {
            Text("User")
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(width: 50, alignment: .leading)

            Picker("User", selection: $store.selectedUserId) {
                Text("None").tag(nil as UUID?)
                ForEach(store.userReferences) { user in
                    Text(user.name).tag(user.id as UUID?)
                }
            }
            .labelsHidden()
            .frame(maxWidth: .infinity)

            Button(action: { store.showAddUser = true }) {
                Image(systemName: "plus.circle")
                    .foregroundStyle(.blue)
            }
            .buttonStyle(.borderless)

            if store.selectedUserReference != nil {
                Button(action: {
                    if let selected = store.selectedUserReference {
                        store.deleteUser(selected)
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

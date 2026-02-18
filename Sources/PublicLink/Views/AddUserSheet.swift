import SwiftUI

struct AddUserSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var accessKeyId = ""
    @State private var secretAccessKey = ""

    var body: some View {
        VStack(spacing: 16) {
            Text("Add User")
                .font(.headline)

            Form {
                TextField("Name", text: $name)
                TextField("Access Key ID", text: $accessKeyId)
                SecureField("Secret Access Key", text: $secretAccessKey)
            }

            HStack {
                Button("Cancel") { dismiss() }
                    .keyboardShortcut(.cancelAction)

                Button("Add") {
                    let user = S3User(
                        name: name.trimmingCharacters(in: .whitespaces),
                        accessKeyId: accessKeyId.trimmingCharacters(in: .whitespaces),
                        secretAccessKey: secretAccessKey.trimmingCharacters(in: .whitespaces)
                    )
                    store.addUser(user)
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
                .disabled(
                    name.trimmingCharacters(in: .whitespaces).isEmpty ||
                    accessKeyId.trimmingCharacters(in: .whitespaces).isEmpty ||
                    secretAccessKey.trimmingCharacters(in: .whitespaces).isEmpty
                )
            }
        }
        .padding()
        .frame(width: 350)
    }
}

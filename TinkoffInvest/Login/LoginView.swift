import SwiftUI

struct LoginView: View {
    @ObservedObject var authViewModel: LoginViewModel
    @State private var tokenInput: String = ""
    @State private var showKeychainError = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Tinkoff Invest")
                .font(.largeTitle)
                .fontWeight(.bold)

            Text("Введите токен для доступа к API")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            TextField("Токен", text: $tokenInput)
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)

            Button("Сохранить") {
                if !authViewModel.save(token: tokenInput) {
                    showKeychainError = true
                }
            }
            .buttonStyle(.borderedProminent)
            .disabled(tokenInput.isEmpty)

            Link("Как получить токен →",
                 destination: URL(string: "https://developer.tbank.ru/invest/intro/intro/token")!)
                .font(.footnote)
        }
        .padding()
        .alert("Ошибка", isPresented: $showKeychainError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Не удалось сохранить токен")
        }
    }
}

#Preview {
    LoginView(authViewModel: LoginViewModel(keychain: {
        let k = KeychainService(key: "preview_key")
        return k
    }()))
}

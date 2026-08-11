import SwiftUI

struct MainView: View {
    @ObservedObject private var viewModel: MainViewModel
    @ObservedObject private var authViewModel: LoginViewModel

    init(viewModel: MainViewModel, authViewModel: LoginViewModel) {
        self.viewModel = viewModel
        self.authViewModel = authViewModel
    }

    var body: some View {
        VStack(alignment: .leading) {
            Text("Размер коммиссий за операции:")
                .font(.title)
                .padding(.bottom)
            if !viewModel.commissionSummary.isEmpty {
                ForEach(viewModel.commissionSummary) { commissionSummary in
                    VStack(alignment: .leading) {
                        Text(commissionSummary.accountName)
                            .font(.body)
                            .fontWeight(.bold)
                            .padding(.bottom)
                        Text(commissionSummary.commissionSummary)
                            .font(.body)
                    }
                }
                .padding(.bottom)
            } else {
                Text(viewModel.errorMessage ?? "Загрузка...")
                    .padding(.bottom)
            }
            Button(action: viewModel.load) {
                Text("Обновить")
                    .fontWeight(.semibold)
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Выйти") {
                    authViewModel.logout()
                }
            }
        }
        .onAppear(perform: viewModel.load)
    }
}

#Preview {
    let keychain = KeychainService(key: "preview_key")
    keychain.save(token: "preview-token")
    return NavigationStack {
        MainView(
            viewModel: MainViewModel(dataProvider: DataProviderImpl(token: "preview-token")),
            authViewModel: LoginViewModel(keychain: keychain)
        )
    }
}

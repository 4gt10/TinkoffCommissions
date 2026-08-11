import SwiftUI

@main
struct TinkoffInvestApp: App {
    @StateObject var authViewModel = LoginViewModel()

    var body: some Scene {
        WindowGroup {
            if let token = authViewModel.token {
                NavigationStack {
                    MainView(
                        viewModel: MainViewModel(
                            dataProvider: DataProviderImpl(token: token)
                        ),
                        authViewModel: authViewModel
                    )
                }
            } else {
                LoginView(authViewModel: authViewModel)
            }
        }
    }
}

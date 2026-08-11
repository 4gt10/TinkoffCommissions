//
//  MainViewModel.swift
//  TinkoffInvest
//
//  Created by Артур Чернов on 19.02.2022.
//

import Combine
import Foundation

@MainActor
final class MainViewModel: ObservableObject {
    @Published private(set) var commissionSummary = [CommissionSummary]()
    @Published private(set) var errorMessage: String?

    private let dataProvider: DataProvider

    init(dataProvider: DataProvider) {
        self.dataProvider = dataProvider
    }

    func load() {
        Task {
            await fetchData()
        }
    }
}

private extension MainViewModel {
    func fetchData() async {
        errorMessage = nil
        do {
            let accounts = try await dataProvider.fetchAccounts()
            commissionSummary = try await withThrowingTaskGroup(of: CommissionSummary.self) { group in
                for account in accounts {
                    group.addTask {
                        let operations = try await self.dataProvider.fetchOperations(forAccountWithId: account.id)
                        return CommissionSummary(accountName: account.name, operations: operations)
                    }
                }
                return try await group.reduce(into: []) { $0.append($1) }
                    .filter { !$0.commissionSummary.isEmpty }
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

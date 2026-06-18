//
//  ModulesViewModel.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

enum ModulesViewState {
    case idle
    case loading
    case loaded([ValereModule])
    case error(String)
}

final class ModulesViewModel {
    var onStateChange: ((ModulesViewState) -> Void)?

    private let fetchModulesUseCase: FetchModulesUseCase
    private(set) var state: ModulesViewState = .idle {
        didSet {
            onStateChange?(state)
        }
    }

    init(fetchModulesUseCase: FetchModulesUseCase) {
        self.fetchModulesUseCase = fetchModulesUseCase
    }

    func loadModules() {
        state = .loading

        Task { [weak self] in
            guard let self else { return }

            do {
                let modules = try await fetchModulesUseCase.execute()
                state = .loaded(modules)
            } catch {
                state = .error(error.localizedDescription)
            }
        }
    }
}

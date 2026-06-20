//
//  LoginViewModel.swift
//  Valere
//
//  Created by Codex on 19/06/26.
//

import Foundation

@MainActor
final class LoginViewModel {
    var email = "" {
        didSet { onStateChange?() }
    }
    var password = "" {
        didSet { onStateChange?() }
    }
    private(set) var isLoading = false {
        didSet { onStateChange?() }
    }
    private(set) var errorMessage: String? {
        didSet { onStateChange?() }
    }

    var onStateChange: (() -> Void)?

    private let authService: AuthService
    private let profileService: ProfileService

    init() {
        self.authService = AuthService()
        self.profileService = ProfileService()
    }

    init(authService: AuthService, profileService: ProfileService) {
        self.authService = authService
        self.profileService = profileService
    }

    var isFormValid: Bool {
        email.trimmingCharacters(in: .whitespacesAndNewlines).isValidEmail && !password.isEmpty
    }

    func login() async -> Bool {
        guard validateForm() else { return false }

        isLoading = true
        errorMessage = nil

        do {
            let user = try await authService.signIn(email: email.trimmingCharacters(in: .whitespacesAndNewlines), password: password)
            _ = try await profileService.fetchCurrentProfile(userId: user.id)
            isLoading = false
            return true
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
            return false
        }
    }

    private func validateForm() -> Bool {
        if !email.trimmingCharacters(in: .whitespacesAndNewlines).isValidEmail {
            errorMessage = "Escribe un email valido."
            return false
        }

        if password.isEmpty {
            errorMessage = "Escribe tu password."
            return false
        }

        errorMessage = nil
        return true
    }
}

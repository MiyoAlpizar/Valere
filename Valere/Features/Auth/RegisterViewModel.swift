//
//  RegisterViewModel.swift
//  Valere
//
//  Created by Codex on 19/06/26.
//

import Foundation

@MainActor
final class RegisterViewModel {
    var name = "" {
        didSet { onStateChange?() }
    }
    var email = "" {
        didSet { onStateChange?() }
    }
    var password = "" {
        didSet { onStateChange?() }
    }
    var confirmPassword = "" {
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
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && email.isValidEmail
            && password.count >= 6
            && password == confirmPassword
    }

    func register() async -> Bool {
        guard validateForm() else { return false }

        isLoading = true
        errorMessage = nil

        do {
            let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
            let user = try await authService.signUp(
                email: email.trimmingCharacters(in: .whitespacesAndNewlines),
                password: password,
                displayName: trimmedName
            )
            _ = try await profileService.createProfileForNewUser(
                userId: user.id,
                email: user.email,
                displayName: trimmedName
            )
            isLoading = false
            return true
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
            return false
        }
    }

    private func validateForm() -> Bool {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)

        if trimmedName.isEmpty {
            errorMessage = "Escribe tu nombre."
            return false
        }

        if !trimmedEmail.isValidEmail {
            errorMessage = "Escribe un email valido."
            return false
        }

        if password.count < 6 {
            errorMessage = "Tu password debe tener al menos 6 caracteres."
            return false
        }

        if password != confirmPassword {
            errorMessage = "Los passwords no coinciden."
            return false
        }

        errorMessage = nil
        return true
    }
}

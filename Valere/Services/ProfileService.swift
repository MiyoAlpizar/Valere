//
//  ProfileService.swift
//  Valere
//
//  Created by Codex on 19/06/26.
//

import Foundation

enum ProfileServiceError: LocalizedError {
    case notFound
    case creationFailed
    case updateFailed

    var errorDescription: String? {
        switch self {
        case .notFound:
            return "No se encontro el perfil."
        case .creationFailed:
            return "No se pudo crear el perfil."
        case .updateFailed:
            return "No se pudo actualizar el perfil."
        }
    }
}

final class ProfileService {
    private let apiClient: APIClientProtocol

    convenience init(provider: SupabaseClientProvider = .shared, sessionService: SessionService = .shared) {
        do {
            let config = try provider.config()
            let apiClient = SupabaseAPIClient(
                configuration: config.networkConfiguration,
                tokenProvider: SessionTokenProvider(sessionService: sessionService)
            )
            self.init(apiClient: apiClient)
        } catch {
            self.init(apiClient: FailingProfileAPIClient(error: error))
        }
    }

    init(apiClient: APIClientProtocol) {
        self.apiClient = apiClient
    }

    func createProfileForNewUser(userId: UUID, email: String, displayName: String) async throws -> Profile {
        let trialStartedAt = Date()
        guard let trialEndsAt = Calendar.current.date(byAdding: .day, value: 7, to: trialStartedAt) else {
            throw ProfileServiceError.creationFailed
        }

        let body = ProfileInsertDTO(
            id: userId,
            email: email,
            displayName: displayName,
            currentXp: 0,
            currentLevel: 1,
            currentStreak: 0,
            accessStatus: AccessStatus.trial.rawValue,
            trialStartedAt: trialStartedAt,
            trialEndsAt: trialEndsAt
        )

        do {
            let dtos: [AuthProfileDTO] = try await apiClient.request(AuthEndpoint.createProfile(), body: body)
            guard let dto = dtos.first else { throw ProfileServiceError.creationFailed }
            return AuthProfileMapper.map(dto)
        } catch let error as ProfileServiceError {
            throw error
        } catch {
            throw ProfileServiceError.creationFailed
        }
    }

    func fetchCurrentProfile(userId: UUID) async throws -> Profile {
        do {
            let dtos: [AuthProfileDTO] = try await apiClient.request(AuthEndpoint.profile(userID: userId))
            guard let dto = dtos.first else { throw ProfileServiceError.notFound }
            return AuthProfileMapper.map(dto)
        } catch let error as ProfileServiceError {
            throw error
        } catch {
            throw ProfileServiceError.notFound
        }
    }

    func updateProfile(_ profile: Profile) async throws {
        let body = AuthProfileUpdateDTO(
            displayName: profile.displayName,
            avatarUrl: profile.avatarURL?.absoluteString,
            currentXp: profile.currentXP,
            currentLevel: profile.currentLevel,
            currentStreak: profile.currentStreak,
            accessStatus: profile.accessStatus.rawValue,
            trialStartedAt: profile.trialStartedAt,
            trialEndsAt: profile.trialEndsAt,
            appleOriginalTransactionId: profile.appleOriginalTransactionID,
            appleLatestTransactionId: profile.appleLatestTransactionID,
            appleProductId: profile.appleProductID,
            subscriptionSyncedAt: profile.subscriptionSyncedAt
        )

        do {
            let _: [AuthProfileDTO] = try await apiClient.request(AuthEndpoint.updateProfile(userID: profile.id), body: body)
        } catch {
            throw ProfileServiceError.updateFailed
        }
    }
}

private final class FailingProfileAPIClient: APIClientProtocol {
    private let error: Error

    init(error: Error) {
        self.error = error
    }

    func request<T: Decodable>(_ endpoint: Endpoint) async throws -> T {
        throw error
    }

    func request<T: Decodable, Body: Encodable>(_ endpoint: Endpoint, body: Body) async throws -> T {
        throw error
    }

    func requestNoResponse<Body: Encodable>(_ endpoint: Endpoint, body: Body) async throws {
        throw error
    }
}

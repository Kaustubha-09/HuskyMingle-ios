import Foundation

// MARK: - Auth request/response models

private struct LoginRequest: Encodable {
    let email: String
    let password: String
}

private struct LoginResponse: Decodable {
    let accessToken: String
    let refreshToken: String?
    let user: User?
}

private struct RegisterRequest: Encodable {
    let email: String
    let password: String
    let username: String
    let name: String
}

private struct RegisterResponse: Decodable {
    let userId: String?
    let id: String?
    let email: String?
    let message: String?

    var resolvedUserId: String {
        userId ?? id ?? ""
    }
}

private struct VerifyEmailRequest: Encodable {
    let userId: String
    let code: String
}

private struct VerifyEmailResponse: Decodable {
    let accessToken: String?
    let refreshToken: String?
    let success: Bool?
    let message: String?
}

private struct OnboardingRequest: Encodable {
    let interests: [String]
    let skills: [String]
    let languages: [String]
}

private struct GenericResponse: Decodable {
    let message: String?
    let success: Bool?
}

private struct CurrentUserResponse: Decodable {
    let id: String?
    let email: String?
    let username: String?
    let profile: UserProfile?

    func toUser() -> User? {
        guard let id = id, let email = email, let username = username else { return nil }
        return User(id: id, email: email, username: username, profile: profile)
    }
}

@MainActor
final class AuthService: ObservableObject {
    @Published var isLoggedIn = false
    @Published var currentUser: User?
    @Published var needsOnboarding = false
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let api = APIService.shared
    private let store = TokenStore.shared

    init() {
        // Wire the API's 401 callback to a guaranteed signout.
        // Any expired-session response now routes the user back to LoginView
        // instead of surfacing a confusing "HTTP 401" error.
        api.onUnauthorized = { [weak self] in
            self?.forceLogout()
        }
    }

    // MARK: - Login

    func login(email: String, password: String) async throws {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        let body = LoginRequest(email: email, password: password)
        let response: LoginResponse = try await api.post("/auth/login", body: body)

        store.accessToken = response.accessToken
        store.refreshToken = response.refreshToken

        if let user = response.user {
            currentUser = user
            store.userId = user.id
            needsOnboarding = !(user.profile?.hasOnboarded ?? false)
        } else {
            await loadCurrentUser()
        }

        isLoggedIn = true
    }

    // MARK: - Register

    func register(email: String, password: String, username: String, name: String) async throws -> (userId: String, email: String) {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        let body = RegisterRequest(email: email, password: password, username: username, name: name)
        let response: RegisterResponse = try await api.post("/auth/register", body: body)
        return (userId: response.resolvedUserId, email: email)
    }

    // MARK: - Verify Email

    func verifyEmail(userId: String, code: String) async throws {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        let body = VerifyEmailRequest(userId: userId, code: code)
        let response: VerifyEmailResponse = try await api.post("/auth/verify-email", body: body)

        if let token = response.accessToken {
            store.accessToken = token
            store.refreshToken = response.refreshToken
            store.userId = userId
        }
    }

    // MARK: - Onboarding

    func completeOnboarding(interests: [String], skills: [String], languages: [String]) async throws {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        let body = OnboardingRequest(interests: interests, skills: skills, languages: languages)
        let _: GenericResponse = try await api.patch("/users/onboarding", body: body)

        // Refresh from server so the local user matches what the backend now thinks
        // is true — avoids reconstructing identity from possibly-nil cached fields.
        await loadCurrentUser()
        needsOnboarding = !(currentUser?.profile?.hasOnboarded ?? false)
        isLoggedIn = true
    }

    /// Marks onboarding as locally complete without contacting the server.
    /// Lives here (not in the View) so that all auth state mutations stay in one place.
    func skipOnboarding() {
        needsOnboarding = false
        isLoggedIn = true
    }

    /// Called after email verification succeeds. Routes the user into onboarding.
    func beginOnboardingAfterVerification() {
        needsOnboarding = true
        isLoggedIn = true
    }

    // MARK: - Logout

    func logout() {
        store.clear()
        currentUser = nil
        isLoggedIn = false
        needsOnboarding = false
        errorMessage = nil
    }

    /// Called when the API encounters a 401. Same as `logout` but signals to the user.
    private func forceLogout() {
        logout()
        errorMessage = "Your session expired. Please sign in again."
    }

    // MARK: - Restore Session

    func restoreSession() async {
        guard store.hasToken else { return }

        isLoading = true
        defer { isLoading = false }

        await loadCurrentUser()

        if currentUser != nil {
            isLoggedIn = true
            needsOnboarding = !(currentUser?.profile?.hasOnboarded ?? false)
        } else {
            store.clear()
        }
    }

    // MARK: - Load Current User

    private func loadCurrentUser() async {
        do {
            let response: CurrentUserResponse = try await api.get("/users/me")
            currentUser = response.toUser()
            if let id = currentUser?.id {
                store.userId = id
            }
        } catch {
            if currentUser == nil {
                store.clear()
            }
        }
    }
}

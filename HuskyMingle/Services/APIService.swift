import Foundation

// MARK: - App Configuration
//
// Centralized runtime config. Debug builds talk to the local NestJS API;
// Release reads from a build setting or env var so the binary can ship
// against a real host without code changes.

enum AppConfig {
    static let baseURL: String = {
        #if DEBUG
        return "http://localhost:3001/api/v1"
        #else
        if let override = Bundle.main.object(forInfoDictionaryKey: "HMAPIBaseURL") as? String,
           !override.isEmpty {
            return override
        }
        return "https://api.huskymingle.app/v1"
        #endif
    }()
}

// MARK: - Errors

enum APIError: LocalizedError {
    case invalidURL
    case noData
    case unauthorized
    case httpError(Int, String)
    case decodingError(Error)
    case networkError(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL:                  return "Invalid URL"
        case .noData:                      return "No data received"
        case .unauthorized:                return "Your session expired. Please sign in again."
        case .httpError(let code, let m):  return "HTTP \(code): \(m)"
        case .decodingError(let err):      return "Decoding error: \(err.localizedDescription)"
        case .networkError(let err):       return err.localizedDescription
        }
    }
}

// MARK: - Service

final class APIService {
    static let shared = APIService()

    /// Set by AuthService at app launch. Invoked when any request returns 401
    /// so the auth layer can clear credentials and bounce to login.
    var onUnauthorized: (@MainActor () -> Void)?

    private let session: URLSession
    private let decoder: JSONDecoder

    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        session = URLSession(configuration: config)
        decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.dateDecodingStrategy = .iso8601
    }

    // MARK: - Request builder

    private func buildRequest(_ path: String, method: String, body: Data? = nil) throws -> URLRequest {
        guard let url = URL(string: "\(AppConfig.baseURL)\(path)") else {
            throw APIError.invalidURL
        }
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let token = TokenStore.shared.accessToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        request.httpBody = body
        return request
    }

    private func perform<T: Decodable>(_ request: URLRequest) async throws -> T {
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw APIError.networkError(error)
        }

        if let http = response as? HTTPURLResponse {
            if http.statusCode == 401 {
                if let onUnauthorized = onUnauthorized {
                    await onUnauthorized()
                }
                throw APIError.unauthorized
            }

            guard (200...299).contains(http.statusCode) else {
                let raw = String(data: data, encoding: .utf8) ?? "Unknown error"
                if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let msg = json["message"] as? String {
                    throw APIError.httpError(http.statusCode, msg)
                }
                throw APIError.httpError(http.statusCode, raw)
            }
        }

        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIError.decodingError(error)
        }
    }

    // MARK: - Verbs

    func get<T: Decodable>(_ path: String) async throws -> T {
        try await perform(try buildRequest(path, method: "GET"))
    }

    func post<T: Decodable, B: Encodable>(_ path: String, body: B) async throws -> T {
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        let data = try encoder.encode(body)
        return try await perform(try buildRequest(path, method: "POST", body: data))
    }

    func patch<T: Decodable, B: Encodable>(_ path: String, body: B) async throws -> T {
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        let data = try encoder.encode(body)
        return try await perform(try buildRequest(path, method: "PATCH", body: data))
    }

    func delete<T: Decodable>(_ path: String) async throws -> T {
        try await perform(try buildRequest(path, method: "DELETE"))
    }

    // MARK: - List helper
    //
    // The backend sometimes returns `{ items: [...] }`, sometimes `{ data: [...] }`,
    // sometimes a bare array. Every list view used to retry this by hand —
    // this helper centralizes the fallback in one place.

    /// Fetch a list endpoint that may return either a wrapper response
    /// (with `.resolved` returning the items) or a bare `[Item]` array.
    func getList<Wrapper: ListResponse>(_ wrapper: Wrapper.Type, path: String) async throws -> [Wrapper.Item] {
        do {
            let wrapped: Wrapper = try await get(path)
            return wrapped.resolved
        } catch APIError.decodingError {
            let direct: [Wrapper.Item] = try await get(path)
            return direct
        }
    }
}

// MARK: - ListResponse

/// Conformed by every paginated-or-bare list wrapper in this app
/// (PostsResponse, MatchesResponse, MessagesResponse, ...).
protocol ListResponse: Decodable {
    associatedtype Item: Decodable
    var resolved: [Item] { get }
}

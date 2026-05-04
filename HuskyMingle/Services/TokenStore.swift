import Foundation

class TokenStore {
    static let shared = TokenStore()

    private let accessTokenKey = "hm_access_token"
    private let refreshTokenKey = "hm_refresh_token"
    private let userIdKey = "hm_user_id"

    private init() {}

    var accessToken: String? {
        get { UserDefaults.standard.string(forKey: accessTokenKey) }
        set {
            if let value = newValue {
                UserDefaults.standard.set(value, forKey: accessTokenKey)
            } else {
                UserDefaults.standard.removeObject(forKey: accessTokenKey)
            }
        }
    }

    var refreshToken: String? {
        get { UserDefaults.standard.string(forKey: refreshTokenKey) }
        set {
            if let value = newValue {
                UserDefaults.standard.set(value, forKey: refreshTokenKey)
            } else {
                UserDefaults.standard.removeObject(forKey: refreshTokenKey)
            }
        }
    }

    var userId: String? {
        get { UserDefaults.standard.string(forKey: userIdKey) }
        set {
            if let value = newValue {
                UserDefaults.standard.set(value, forKey: userIdKey)
            } else {
                UserDefaults.standard.removeObject(forKey: userIdKey)
            }
        }
    }

    func clear() {
        accessToken = nil
        refreshToken = nil
        userId = nil
    }

    var hasToken: Bool {
        accessToken != nil
    }
}

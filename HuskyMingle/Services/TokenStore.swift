import Foundation

/// Auth credential store. Tokens and user id live in the Keychain;
/// a one-time migration pulls forward any previously-saved UserDefaults values.
final class TokenStore {
    static let shared = TokenStore()

    private enum Keys {
        static let accessToken  = "hm_access_token"
        static let refreshToken = "hm_refresh_token"
        static let userId       = "hm_user_id"
        static let didMigrate   = "hm_keychain_migration_v1"
    }

    private init() {
        migrateFromUserDefaultsIfNeeded()
    }

    var accessToken: String? {
        get { KeychainStore.get(Keys.accessToken) }
        set { KeychainStore.set(newValue, for: Keys.accessToken) }
    }

    var refreshToken: String? {
        get { KeychainStore.get(Keys.refreshToken) }
        set { KeychainStore.set(newValue, for: Keys.refreshToken) }
    }

    var userId: String? {
        get { KeychainStore.get(Keys.userId) }
        set { KeychainStore.set(newValue, for: Keys.userId) }
    }

    var hasToken: Bool { accessToken != nil }

    func clear() {
        KeychainStore.delete(Keys.accessToken)
        KeychainStore.delete(Keys.refreshToken)
        KeychainStore.delete(Keys.userId)
    }

    private func migrateFromUserDefaultsIfNeeded() {
        let defaults = UserDefaults.standard
        guard !defaults.bool(forKey: Keys.didMigrate) else { return }

        for key in [Keys.accessToken, Keys.refreshToken, Keys.userId] {
            if let legacy = defaults.string(forKey: key), !legacy.isEmpty {
                KeychainStore.set(legacy, for: key)
                defaults.removeObject(forKey: key)
            }
        }
        defaults.set(true, forKey: Keys.didMigrate)
    }
}

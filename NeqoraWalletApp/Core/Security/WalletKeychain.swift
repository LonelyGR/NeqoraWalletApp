import Foundation
import LocalAuthentication
import Security

enum WalletKeychain {
    private static var item: [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "info.neqora.wallet.local.v1",
            kSecAttrAccount as String: "primary"
        ]
    }

    static func exists() throws -> Bool {
        let context = LAContext()
        context.interactionNotAllowed = true
        var query = item
        query[kSecUseAuthenticationContext as String] = context
        let status = SecItemCopyMatching(query as CFDictionary, nil)
        switch status {
        case errSecSuccess, errSecInteractionNotAllowed: return true
        case errSecItemNotFound: return false
        default: throw LocalWalletError.storage(status)
        }
    }

    static func save(_ record: LocalWalletRecord) throws {
        var policyError: NSError?
        guard LAContext().canEvaluatePolicy(.deviceOwnerAuthentication, error: &policyError),
              let access = SecAccessControlCreateWithFlags(
                nil, kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly, .userPresence, nil
              ) else { throw LocalWalletError.protection }

        var query = item
        query[kSecAttrAccessControl as String] = access
        query[kSecValueData as String] = try JSONEncoder().encode(record)
        let status = SecItemAdd(query as CFDictionary, nil)
        if status == errSecDuplicateItem { throw LocalWalletError.existingWallet }
        guard status == errSecSuccess else { throw LocalWalletError.storage(status) }
    }

    static func readAddress(context: LAContext) throws -> String {
        var query = item
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        query[kSecUseAuthenticationContext as String] = context
        var result: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess, let data = result as? Data else {
            throw LocalWalletError.storage(status)
        }
        return try JSONDecoder().decode(LocalWalletRecord.self, from: data).address
    }
}

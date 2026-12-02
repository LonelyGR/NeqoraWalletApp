import Foundation
import WalletCore

struct LocalWalletRecord: Codable {
    let mnemonic: String
    let address: String
}

enum LocalWalletError: LocalizedError {
    case invalidPhrase, generation, existingWallet, protection, storage(OSStatus)

    var errorDescription: String? {
        switch self {
        case .invalidPhrase: "Enter a valid English 12- or 24-word recovery phrase."
        case .generation: "Wallet generation failed. Please try again."
        case .existingWallet: "A local wallet already exists. Unlock it to continue."
        case .protection: "Set a device passcode to protect the local wallet."
        case .storage: "The protected wallet storage could not be accessed."
        }
    }
}

enum LocalWallet {
    static func create() throws -> LocalWalletRecord {
        guard let wallet = HDWallet(strength: 128, passphrase: "") else {
            throw LocalWalletError.generation
        }
        return record(wallet)
    }

    static func importPhrase(_ input: String) throws -> LocalWalletRecord {
        let words = input.decomposedStringWithCompatibilityMapping
            .lowercased()
            .split(whereSeparator: \.isWhitespace)
        let phrase = words.joined(separator: " ")
        guard [12, 24].contains(words.count), Mnemonic.isValid(mnemonic: phrase),
              let wallet = HDWallet(mnemonic: phrase, passphrase: "") else {
            throw LocalWalletError.invalidPhrase
        }
        return record(wallet)
    }

    private static func record(_ wallet: HDWallet) -> LocalWalletRecord {
        LocalWalletRecord(mnemonic: wallet.mnemonic, address: wallet.getAddressForCoin(coin: .ethereum))
    }
}

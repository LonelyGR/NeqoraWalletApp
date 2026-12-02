import UniformTypeIdentifiers
import CoreImage
import CoreImage.CIFilterBuiltins
import LocalAuthentication
import SwiftUI

struct LocalWalletView: View {
    enum EntryIntent: Hashable {
        case create, importWallet
    }

    var initialIntent: EntryIntent? = nil
    @AppStorage("walletDisplayName") private var walletName = "Main Wallet"
    @State private var renaming = false
    @State private var nameDraft = ""
    @State private var handledInitialIntent = false
    @Environment(\.scenePhase) private var phase
    @State private var hasWallet: Bool?
    @State private var address: String?
    @State private var phrase = ""
    @State private var importing = false
    @State private var confirmingCreation = false
    @State private var error: String?
    @State private var context: LAContext?
    @State private var copied = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                Label("Local wallet · Offline test", systemImage: "shield")
                    .font(.headline)
                HStack {
                    Text(walletName).font(.title3.weight(.semibold))
                    Spacer()
                    Button {
                        nameDraft = walletName
                        renaming = true
                    } label: {
                        Image(systemName: "pencil")
                            .frame(minWidth: 44, minHeight: 44)
                    }
                    .accessibilityLabel("Rename wallet")
                }
                if let address {
                    addressPanel(address)
                } else if hasWallet == true {
                    Button("Unlock wallet", systemImage: "lock.open") {
                        Task { await unlock() }
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(context != nil)
                    Text("Use Face ID, Touch ID, or your device passcode.")
                        .foregroundStyle(WalletStyle.muted)
                } else if hasWallet == false {
                    Text("Create or import one local wallet. This build is for testing with throwaway phrases and addresses.")
                    Button("Create wallet", systemImage: "plus.circle") { confirmingCreation = true }
                        .buttonStyle(.borderedProminent)
                    Button("Import wallet", systemImage: "square.and.arrow.down") { importing = true }
                        .buttonStyle(.bordered)
                } else {
                    Button("Check wallet storage", action: loadStatus)
                }
                if let error {
                    Text(error).foregroundStyle(.red).accessibilityAddTraits(.updatesFrequently)
                }
            }
            .padding(24)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity)
        }
        .background(WalletStyle.background)
        .navigationTitle("Local wallet")
        .toolbar(.visible, for: .navigationBar)
        .onAppear {
            loadStatus()
            guard !handledInitialIntent, hasWallet == false else { return }
            handledInitialIntent = true
            switch initialIntent {
            case .create: confirmingCreation = true
            case .importWallet: importing = true
            case nil: break
            }
        }
        .alert("Name your wallet", isPresented: $renaming) {
            TextField("Wallet name", text: $nameDraft)
                .textInputAutocapitalization(.words)
                .onChange(of: nameDraft) { _, value in
                    if value.count > 40 { nameDraft = String(value.prefix(40)) }
                }
            Button("Cancel", role: .cancel) { nameDraft = "" }
            Button("Save") {
                walletName = nameDraft.trimmingCharacters(in: .whitespacesAndNewlines)
                nameDraft = ""
            }
            .disabled(nameDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        } message: {
            Text("Choose a name of up to 40 characters. Only the display name changes.")
        }
        .onDisappear(perform: lock)
        .onChange(of: phase) { _, newPhase in
            if newPhase == .background { lock() }
        }
        .overlay {
            if phase != .active { WalletStyle.background.ignoresSafeArea() }
        }
        .confirmationDialog("Create a test wallet?", isPresented: $confirmingCreation, titleVisibility: .visible) {
            Button("Create test wallet") { save { try LocalWallet.create() } }
        } message: {
            Text("There is no in-app recovery or backup export. Losing access to this device or its protected storage can make the wallet inaccessible. Do not send funds.")
        }
        .sheet(isPresented: $importing, onDismiss: { phrase = "" }) {
            NavigationStack {
                Form {
                    Section("English BIP39 phrase") {
                        SecureField("12 or 24 words", text: $phrase)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                        Text("Use a throwaway test phrase without a BIP39 passphrase. Import cannot replace an existing wallet.")
                            .font(.footnote)
                    }
                    Button("Import") {
                        if save({ try LocalWallet.importPhrase(phrase) }) { importing = false }
                    }
                    .disabled(phrase.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    if let error { Text(error).foregroundStyle(.red) }
                }
                .navigationTitle("Import wallet")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { importing = false }
                    }
                }
                .overlay {
                    if phase != .active { WalletStyle.background.ignoresSafeArea() }
                }
            }
        }
    }

    private func addressPanel(_ address: String) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("EVM address · BNB Testnet preview").font(.headline)
            Text(address).font(.footnote.monospaced()).textSelection(.enabled)
            if let image = qrImage(address) {
                Image(uiImage: image)
                    .interpolation(.none)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 210, height: 210)
                    .padding(16)
                    .background(.white)
                    .accessibilityLabel("QR code for the displayed address")
            }
            Button(copied ? "Address copied" : "Copy address", systemImage: "doc.on.doc") {
                UIPasteboard.general.setItems([[UTType.plainText.identifier: address]], options: [.localOnly: true])
                copied = true
            }
            Text("The QR contains only the public address. It does not encode a network. Do not send funds to this test build.")
                .font(.footnote).foregroundStyle(WalletStyle.muted)
            Button("Lock wallet", systemImage: "lock", action: lock)
        }
        .modifier(WalletPanel())
    }

    private func qrImage(_ address: String) -> UIImage? {
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(address.utf8)
        guard let output = filter.outputImage,
              let image = CIContext().createCGImage(output, from: output.extent) else { return nil }
        return UIImage(cgImage: image)
    }

    private func loadStatus() {
        do {
            hasWallet = try WalletKeychain.exists()
            error = nil
        } catch {
            hasWallet = nil
            self.error = error.localizedDescription
        }
    }

    @discardableResult
    private func save(_ makeRecord: () throws -> LocalWalletRecord) -> Bool {
        do {
            try WalletKeychain.save(makeRecord())
            hasWallet = true
            error = nil
            phrase = ""
            return true
        } catch {
            self.error = error.localizedDescription
            if case LocalWalletError.existingWallet = error { hasWallet = true }
            return false
        }
    }

    private func unlock() async {
        guard context == nil, phase == .active else { return }
        let attempt = LAContext()
        context = attempt
        error = nil
        defer {
            attempt.invalidate()
            if context === attempt { context = nil }
        }
        do {
            var policyError: NSError?
            guard attempt.canEvaluatePolicy(.deviceOwnerAuthentication, error: &policyError) else {
                throw LocalWalletError.protection
            }
            guard try await attempt.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: "Unlock your local wallet"),
                  context === attempt, phase != .background else { return }
            attempt.interactionNotAllowed = true
            address = try WalletKeychain.readAddress(context: attempt)
        } catch {
            guard context === attempt else { return }
            if let auth = error as? LAError, [.userCancel, .systemCancel, .appCancel].contains(auth.code) { return }
            self.error = error.localizedDescription
        }
    }

    private func lock() {
        context?.invalidate()
        context = nil
        address = nil
        phrase = ""
        importing = false
        confirmingCreation = false
        copied = false
        error = nil
    }
}

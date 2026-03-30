import Foundation
import RevenueCat
import FirebaseAuth
import FirebaseFirestore

/// Central plats för **inloggad användares** Firestore-profil och RevenueCat `CustomerInfo`.
/// Minskar dubbla `getUser` / `customerInfo()`-anrop mellan flikar och styr en lyssnare på `users/{uid}`.
@MainActor
final class AppSessionStore: ObservableObject {

    static let shared = AppSessionStore()

    @Published private(set) var dbUser: DBUser?
    @Published private(set) var revenueCatInfo: CustomerInfo?

    private var userListener: ListenerRegistration?
    private var startedUid: String?
    private var lastRevenueCatFetch: Date?
    /// Undvik att slå RevenueCat för ofta när många vyer anropar sync samtidigt.
    private let revenueCatMinInterval: TimeInterval = 45

    private init() {}

    /// Startar snapshot-listener om den inte redan kör för samma uid.
    func ensureStarted(uid: String) async {
        if startedUid == uid, userListener != nil { return }
        start(uid: uid)
    }

    func start(uid: String) {
        if startedUid == uid, userListener != nil { return }
        stopUserListenerOnly()
        startedUid = uid
        userListener = UserManager.shared.observeUser(userId: uid) { [weak self] (result: Swift.Result<DBUser, Error>) in
            Task { @MainActor in
                switch result {
                case .success(let user):
                    self?.dbUser = user
                case .failure:
                    break
                }
            }
        }
    }

    /// Anropas vid utloggning. Rensar cache och lyssnare.
    func stop() {
        userListener?.remove()
        userListener = nil
        startedUid = nil
        dbUser = nil
        revenueCatInfo = nil
        lastRevenueCatFetch = nil
    }

    private func stopUserListenerOnly() {
        userListener?.remove()
        userListener = nil
    }

    func updateRevenueCat(_ info: CustomerInfo?) {
        revenueCatInfo = info
        lastRevenueCatFetch = Date()
    }

    /// Hämtar `CustomerInfo` om cache saknas eller min-interval passerats. Sätt `minInterval` till `0` för att tvinga nätverk.
    func refreshRevenueCatIfNeeded(minInterval: TimeInterval? = nil) async {
        let minI = minInterval ?? revenueCatMinInterval
        if let last = lastRevenueCatFetch, Date().timeIntervalSince(last) < minI, revenueCatInfo != nil {
            return
        }
        guard Auth.auth().currentUser != nil else { return }
        do {
            let info = try await Purchases.shared.customerInfo()
            updateRevenueCat(info)
        } catch {
            AppLogger.iap.error("RevenueCat refresh failed: \(error.localizedDescription, privacy: .public)")
        }
    }
}

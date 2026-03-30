import Foundation
import RevenueCat

/// Appen använder **RevenueCat** som sanning för prenumeration. Fältet `DBUser.isPremium` i Firestore är valfritt/legacy och ska inte styras UI-logik.
enum SubscriptionEntitlement {
    static let platinumIdentifier = "Platinum"

    static func hasPlatinum(_ customerInfo: CustomerInfo?) -> Bool {
        customerInfo?.entitlements[platinumIdentifier]?.isActive == true
    }
}

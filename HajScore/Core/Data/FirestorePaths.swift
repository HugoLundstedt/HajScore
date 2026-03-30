import Foundation

/// Centraliserade Firestore-sökvägar. Databasen använder fortfarande stavningen `challanges` i äldre data — ändra inte nycklar utan migration.
enum FirestorePaths {
    static let usersCollection = "users"
    /// Underkollektion per användare (stavning följer befintlig data).
    static let completedChallenges = "completed_challanges"
    static let completedMilestones = "completed_milestones"
    static let friends = "friends"
}

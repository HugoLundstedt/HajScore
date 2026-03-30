//
//  UserModel.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-06-13.
//

import Foundation
import FirebaseFirestore
import FirebaseFirestoreSwift
import UserNotifications

struct DBUser: Codable, Hashable {
    let userid: String
    let born: Int?
    let name: String?
    /// Legacy/valfritt fält. Använd `SubscriptionEntitlement` + RevenueCat `CustomerInfo` i UI.
    let isPremium: Bool?
    let points: Int?
    let email: String?
    let profileImagePath: String?
    let profileImagePathUrl: String?
    let reports: Int?
    let lastWatchedAd: Timestamp?
    
    init(auth: AuthDataResultModel) {
        self.userid = auth.uid
        self.email = auth.email
        self.born = nil
        self.name = nil
        self.isPremium = false
        self.points = 0
        self.profileImagePath = nil
        self.profileImagePathUrl = nil
        self.reports = 0
        self.lastWatchedAd = nil
    }
    
    init(
        userid: String,
        born: Int? = nil,
        name: String? = nil,
        isPremium: Bool? = nil,
        points: Int? = 0,
        email: String? = nil,
        profileImagePath: String? = nil,
        profileImagePathUrl: String? = nil,
        reports: Int? = 0,
        lastWatchedAd: Timestamp? = nil
    ) {
        self.userid = userid
        self.born = born
        self.name = name
        self.isPremium = isPremium
        self.points = points
        self.email = email
        self.profileImagePath = profileImagePath
        self.profileImagePathUrl = profileImagePathUrl
        self.reports = reports
        self.lastWatchedAd = lastWatchedAd
    }
    
    enum CodingKeys: String, CodingKey {
        case userid
        case born
        case name
        case isPremium
        case points
        case email
        case profileImagePath = "profileimagepath"
        case profileImagePathUrl = "profileimagepathurl"
        case reports
        case lastWatchedAd = "lastwatchedad"
    }
}

final class UserManager {
    
    static let shared = UserManager()
    private init() { }
    
    private let db = Firestore.firestore()
    private var userCollection: CollectionReference { db.collection(FirestorePaths.usersCollection) }

    private enum Constants {
        static let secondsPerDay: Int64 = 86_400
        static let notificationHour = 20
        static let notificationMinute = 0
        static let notificationBadge = 1
    }

    private enum FirestoreKeys {
        static let born = "born"
        static let challangeCompleted = "challange_completed"
        static let challangeId = "challange_id"
        static let friendsSince = "friends_since"
        static let friendsUserId = "friends_user_id"
        static let milestoneCompleted = "milestone_completed"
        static let milestoneContribuation = "milestone_contribuation"
        static let milestoneId = "milestone_id"
        static let name = "name"
        static let points = "points"
        static let reports = "reports"
        static let reward = "reward"
        static let videoName = "video_name"
        static let videoPath = "video_path"
    }
    
    private let encoder: Firestore.Encoder = {
        let encoder = Firestore.Encoder()
        return encoder
    }()
    
    private let decoder: Firestore.Decoder = {
        let decoder = Firestore.Decoder()
        return decoder
    }()
    
    private func userCompletedChallanges(userId: String) -> CollectionReference {
        userDocument(userId: userId).collection(FirestorePaths.completedChallenges)
    }
    private func userCompletedMilestone(userId: String) -> CollectionReference {
        userDocument(userId: userId).collection(FirestorePaths.completedMilestones)
    }
    
    private func userCompletedChallangesDocument(userId: String, challangeID: String) -> DocumentReference {
        userCompletedChallanges(userId: userId).document(challangeID)
    }
    
    private func friendsCollection(userId: String) -> CollectionReference {
        userDocument(userId: userId).collection(FirestorePaths.friends)
    }
    
    private func friendsDocument(userId: String, friendId: String) -> DocumentReference {
        friendsCollection(userId: userId).document(friendId)
    }
    
    private func userCompletedMilestoneDocument(userId: String, milestoneID: String) -> DocumentReference {
        userCompletedMilestone(userId: userId).document(milestoneID)
    }
    
    private func userDocument(userId: String) -> DocumentReference {
        userCollection.document(userId)
    }

    func createNewUser(user: DBUser) async throws {
        try userDocument(userId: user.userid).setData(from: user, merge: false)
        
    }
    func getUser(userid: String) async throws -> DBUser {
        try await userDocument(userId: userid).getDocument(as: DBUser.self)
    }
    func addUserAge(userid: String, born: Int) async throws {
        let data: [String:Any] = [
            FirestoreKeys.born: born
        ]
        
        try await userDocument(userId: userid).updateData(data)
    }
    
    func addUserName(userid: String, name: String) async throws {
        let data: [String:Any] = [
            FirestoreKeys.name: name
        ]
        
        try await userDocument(userId: userid).updateData(data)
    }
    
    func addUserCompletedChallange(userid: String, challangeId: String, videoPath: String, videoName: String, milestoneContribuation: String) async throws {
        let data: [String: Any] = [
            FirestoreKeys.videoPath: videoPath,
            FirestoreKeys.videoName: videoName,
            FirestoreKeys.challangeId: challangeId,
            FirestoreKeys.challangeCompleted: true,
            FirestoreKeys.milestoneContribuation: milestoneContribuation,
        ]
        try await userCompletedChallangesDocument(userId: userid, challangeID: challangeId).setData(data)
    }

    /// Skriver slutförd utmaning och poäng i **en** batch (atomärt).
    func completeChallengeAndAwardPoints(
        userid: String,
        challangeId: String,
        videoPath: String,
        videoName: String,
        milestoneContribuation: String,
        points: Int
    ) async throws {
        let batch = db.batch()
        let challRef = userCompletedChallangesDocument(userId: userid, challangeID: challangeId)
        let challengeData: [String: Any] = [
            FirestoreKeys.videoPath: videoPath,
            FirestoreKeys.videoName: videoName,
            FirestoreKeys.challangeId: challangeId,
            FirestoreKeys.challangeCompleted: true,
            FirestoreKeys.milestoneContribuation: milestoneContribuation,
        ]
        batch.setData(challengeData, forDocument: challRef)
        let userRef = userDocument(userId: userid)
        batch.updateData([
            FirestoreKeys.points: FieldValue.increment(Int64(points)),
        ], forDocument: userRef)
        try await batch.commit()
    }
    
    func addUserCompletedMilestone(userid: String, milestoneID: String, milestoneReward: String) async throws {
        let data: [String: Any] = [
            FirestoreKeys.milestoneId: milestoneID,
            FirestoreKeys.milestoneCompleted: true,
            FirestoreKeys.reward: milestoneReward,
        ]
        try await userCompletedMilestoneDocument(userId: userid, milestoneID: milestoneID).setData(data)
    }
    
    func addFriend(userid: String, frienduserid: String) async throws {
        let data: [String: Any] = [
            FirestoreKeys.friendsUserId: frienduserid,
            FirestoreKeys.friendsSince: Timestamp(),
        ]
        try await friendsDocument(userId: userid, friendId: frienduserid).setData(data)
    }
    
    func getFriendsList(userid: String) async throws -> [Friends] {
        try await friendsCollection(userId: userid).getDocuments(as: Friends.self)
    }
    
    func removeFriend(userid: String, friendUserId: String) async throws {
        try await friendsDocument(userId: userid, friendId: friendUserId).delete()
    }
    
    func getUserCompletedMilestones(userId: String) async throws -> [CompletedMilestoneModel] {
        try await userCompletedMilestone(userId: userId).getDocuments(as: CompletedMilestoneModel.self)
    }
    
    func getAllUserCompletedChallanges(userid: String) async throws -> [CompletedChallangesModel] {
        try await userCompletedChallanges(userId: userid).getDocuments(as: CompletedChallangesModel.self)
    }
    
    func getUserVideoPath(userid: String, challangeID: String) async throws -> CompletedChallangesModel {
        try await userCompletedChallangesDocument(userId: userid, challangeID: challangeID).getDocument(as: CompletedChallangesModel.self)
    }
    
    func addUserpoints(userid: String, points: Int) async throws {
        let data: [String:Any] = [
            FirestoreKeys.points: FieldValue.increment(Int64(points)),
        ]
        try await userDocument(userId: userid).updateData(data)
    }
    
    func addUserReport(userid: String) async throws {
        let data: [String:Any] = [
            FirestoreKeys.reports: FieldValue.increment(Int64(1)),
        ]
        try await userDocument(userId: userid).updateData(data)
    }
    func removeUserPoints(userid: String, points: Int) async throws {
        let data: [String:Any] = [
            FirestoreKeys.points: FieldValue.increment(Int64(-points)),
        ]
        try await userDocument(userId: userid).updateData(data)
    }
    
    func fetchLeaderboardPage(age: Int?, limit: Int = 10, startAfter: DocumentSnapshot?) async throws -> LeaderboardPage {
        let base: Query
        if let age = age {
            base = userCollection
                .whereField(FirestoreKeys.born, isEqualTo: age)
                .order(by: FirestoreKeys.points, descending: true)
                .limit(to: limit)
        } else {
            base = userCollection
                .order(by: FirestoreKeys.points, descending: true)
                .limit(to: limit)
        }
        let query: Query
        if let startAfter = startAfter {
            query = base.start(afterDocument: startAfter)
        } else {
            query = base
        }
        let (users, last) = try await query.getDocumentsWithSnapshot(as: DBUser.self)
        let mayHaveMore = users.count == limit && last != nil
        return LeaderboardPage(users: users, lastDocument: last, mayHaveMore: mayHaveMore)
    }

    /// Prefix-sökning på `name` (Firestore range-query). Kräver index om projektet inte redan har det.
    func getUsersBySearch(name: String) async throws -> [DBUser] {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return [] }
        let end = trimmed + "\u{f8ff}"
        let query = userCollection
            .whereField(FirestoreKeys.name, isGreaterThanOrEqualTo: trimmed)
            .whereField(FirestoreKeys.name, isLessThan: end)
            .limit(to: 30)
        return try await query.getDocuments(as: DBUser.self)
    }
    
    func getUsersById(Id: String) async throws -> [DBUser] {
        let user = try await getUser(userid: Id)
        return [user]
    }

    func getUsersByIds(_ ids: [String]) async throws -> [DBUser] {
        let unique = Array(Set(ids.filter { !$0.isEmpty }))
        if unique.isEmpty { return [] }
        var result: [DBUser] = []
        for chunk in unique.chunked(into: 10) {
            let snapshot = try await userCollection.whereField(FieldPath.documentID(), in: chunk).getDocuments()
            for document in snapshot.documents {
                if let user = try? document.data(as: DBUser.self) {
                    result.append(user)
                }
            }
        }
        return result
    }

    func getUsersByIdForAuth(Id: String) async throws -> Int {
        let doc = try await userDocument(userId: Id).getDocument()
        return doc.exists ? 1 : 0
    }
    
    func getAmountFollowing(userid: String) async throws -> Int {
        let query = friendsCollection(userId: userid)
        return try await query.aggregateCount()
    }
    
    func getUserPosition(userid: String) async throws -> String {
        let user = try await getUser(userid: userid)
        let userpoints = user.points
        let totalPlayers = try await userCollection.aggregateCount()
        let query = userCollection
                        .order(by: FirestoreKeys.points)
                        .whereField(FirestoreKeys.points, isGreaterThan: userpoints ?? 0)
        let amountBetter = try await query.aggregateCount() + 1
        return "\(amountBetter) / \(totalPlayers)"
    }
    
    func getUserMilestoneCompletion(milestone: String, userid: String) async throws -> Int {
        let query = userCompletedChallanges(userId: userid).whereField(FirestoreKeys.milestoneContribuation, isEqualTo: milestone)
        return try await query.aggregateCount()
    }
    
    func removeVideoReference(userid: String, challangeID: String) async throws {
        try await userCompletedChallangesDocument(userId: userid, challangeID: challangeID).delete()
    }
    func updateUserProfileImagePath(userId: String, path: String, url: String) async throws {
        let data: [String:Any] = [
            DBUser.CodingKeys.profileImagePath.rawValue : path,
            DBUser.CodingKeys.profileImagePathUrl.rawValue : url,
        ]
        try await userDocument(userId: userId).updateData(data)
    }
    
    /// Tar bort användarens videor i Storage, profilbild, underkollektioner och användardokument.
    func deleteUserAccountData(userID: String) async throws {
        let user = try? await getUser(userid: userID)
        let challenges = try await getAllUserCompletedChallanges(userid: userID)
        for video in challenges {
            let pathParts = video.videoPath.components(separatedBy: "/").filter { !$0.isEmpty }
            guard let folder = pathParts.first else { continue }
            try? await StorageManager.shared.removeVideo(path: video.videoName, videoName: folder)
        }
        if let path = user?.profileImagePath {
            try? await StorageManager.shared.removeImage(userid: userID, path: path)
        }
        try await StorageManager.shared.deleteAllFilesUnderUserFolder(userId: userID)
        try await deleteAllDocuments(in: friendsCollection(userId: userID))
        try await deleteAllDocuments(in: userCompletedMilestone(userId: userID))
        try await deleteAllDocuments(in: userCompletedChallanges(userId: userID))
        try await userDocument(userId: userID).delete()
    }

    private func deleteAllDocuments(in collection: CollectionReference) async throws {
        while true {
            let snapshot = try await collection.limit(to: 500).getDocuments()
            if snapshot.documents.isEmpty { break }
            let batch = db.batch()
            for doc in snapshot.documents {
                batch.deleteDocument(doc.reference)
            }
            try await batch.commit()
        }
    }

    func observeUser(userId: String, onChange: @escaping (Swift.Result<DBUser, Error>) -> Void) -> ListenerRegistration {
        userDocument(userId: userId).addSnapshotListener { snapshot, error in
            if let error = error {
                onChange(.failure(error))
                return
            }
            guard let snapshot = snapshot, snapshot.exists else {
                onChange(.failure(NSError(domain: "HajScore", code: 404, userInfo: [NSLocalizedDescriptionKey: "User document missing"])))
                return
            }
            do {
                let user = try snapshot.data(as: DBUser.self)
                onChange(.success(user))
            } catch {
                onChange(.failure(error))
            }
        }
    }
    func updateLastWatchedAd(userid: String) async throws {
        let data: [String:Any] = [
            DBUser.CodingKeys.lastWatchedAd.rawValue : Timestamp()
        ]
        try await userDocument(userId: userid).updateData(data)
    }
    func canWatchVideo(userid: String) async throws -> Bool {
        let lastWatched = try await getUser(userid: userid).lastWatchedAd
        let now = Timestamp()
        if lastWatched == nil {
            return true
        } else if now.seconds - (lastWatched?.seconds ?? now.seconds) > Constants.secondsPerDay {
            return true
        } else {
            return false
        }
    }

    func scheduleNotification() {
        let content = UNMutableNotificationContent()
        content.title = "Fortsätt träna!"
        content.body = "Har du klarat några utmaningar idag?"
        content.sound = .default
        content.badge = NSNumber(value: Constants.notificationBadge)
        var dateCompnents = DateComponents()
        dateCompnents.hour = Constants.notificationHour
        dateCompnents.minute = Constants.notificationMinute
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateCompnents, repeats: true)
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
        Task {
            let pendingRequest = await UNUserNotificationCenter.current().pendingNotificationRequests()
            if pendingRequest.count == 0 {
                try await UNUserNotificationCenter.current().add(request)
            }
        }
    }
}

struct CompletedChallangesModel: Codable {
    let id: String
    let videoPath: String
    let videoName: String
    let challangeCompleted: Bool
    let milestoneContribuation: String
    
    enum CodingKeys: String, CodingKey {
        case id = "challange_id"
        case videoPath = "video_path"
        case videoName = "video_name"
        case challangeCompleted = "challange_completed"
        case milestoneContribuation = "milestone_contribuation"
    }
}

typealias CompletedChallengesModel = CompletedChallangesModel

struct CompletedMilestoneModel: Codable {
    let id: String
    let milestoneCompleted: Bool
    let reward: String
   
    enum CodingKeys: String, CodingKey {
        case id = "milestone_id"
        case milestoneCompleted = "milestone_completed"
        case reward = "reward"
    }
}

struct Friends: Codable {
    let friendUserId: String
    let friendsSince: Date
    
    enum CodingKeys: String, CodingKey {
        case friendsUserId = "friends_user_id"
        case friendsSince = "friends_since"
    }

    init(friendUserId: String, friendsSince: Date) {
        self.friendUserId = friendUserId
        self.friendsSince = friendsSince
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.friendUserId = try container.decode(String.self, forKey: .friendsUserId)
        self.friendsSince = try container.decode(Date.self, forKey: .friendsSince)
    }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(friendUserId, forKey: .friendsUserId)
        try container.encode(friendsSince, forKey: .friendsSince)
    }
}

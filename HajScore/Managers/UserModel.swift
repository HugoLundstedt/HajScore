//
//  UserModel.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-06-13.
//

import Foundation
import FirebaseFirestore
import FirebaseFirestoreSwift

struct DBUser: Codable, Hashable {
    let userid: String
    let born: Int?
    let name: String?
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
        case userid = "userid"
        case born = "born"
        case name = "name"
        case isPremium = "isPremium"
        case points = "points"
        case email = "email"
        case profileImagePath = "profileimagepath"
        case profileImagePathUrl = "profileimagepathurl"
        case reports = "reports"
        case lastWatchedAd = "lastwatchedad"
    }
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(self.userid, forKey: .userid)
        try container.encodeIfPresent(self.born, forKey: .born)
        try container.encodeIfPresent(self.name, forKey: .name)
        try container.encodeIfPresent(self.isPremium, forKey: .isPremium)
        try container.encodeIfPresent(self.points, forKey: .points)
        try container.encodeIfPresent(self.email, forKey: .email)
        try container.encodeIfPresent(self.profileImagePath, forKey: .profileImagePath)
        try container.encodeIfPresent(self.profileImagePathUrl, forKey: .profileImagePathUrl)
        try container.encodeIfPresent(self.reports, forKey: .reports)
        try container.encodeIfPresent(self.lastWatchedAd, forKey: .lastWatchedAd)
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.userid = try container.decode(String.self, forKey: .userid)
        self.born = try container.decodeIfPresent(Int.self, forKey: .born)
        self.name = try container.decodeIfPresent(String.self, forKey: .name)
        self.isPremium = try container.decodeIfPresent(Bool.self, forKey: .isPremium)
        self.points = try container.decodeIfPresent(Int.self, forKey: .points)
        self.email = try container.decodeIfPresent(String.self, forKey: .email)
        self.profileImagePath = try container.decodeIfPresent(String.self, forKey: .profileImagePath)
        self.profileImagePathUrl = try container.decodeIfPresent(String.self, forKey: .profileImagePathUrl)
        self.reports = try container.decodeIfPresent(Int.self, forKey: .reports)
        self.lastWatchedAd = try container.decodeIfPresent(Timestamp.self, forKey: .lastWatchedAd)
    }
}

final class UserManager {
    
    static let shared = UserManager()
    private init() { }
    
    private let userCollection: CollectionReference = Firestore.firestore().collection("users")
    
    private let encoder: Firestore.Encoder = {
        let encoder = Firestore.Encoder()
        return encoder
    }()
    
    private let decoder: Firestore.Decoder = {
        let decoder = Firestore.Decoder()
        return decoder
    }()
    
    private func userCompletedChallanges(userId: String) -> CollectionReference {
        userDocument(userId: userId).collection("completed_challanges")
    }
    private func userCompletedMilestone(userId: String) -> CollectionReference {
        userDocument(userId: userId).collection("completed_milestones")
    }
    
    private func userCompletedChallangesDocument(userId: String, challangeID: String) -> DocumentReference {
        userCompletedChallanges(userId: userId).document(challangeID)
    }
    
    private func friendsCollection(userId: String) -> CollectionReference {
        userDocument(userId: userId).collection("friends")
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
            DBUser.CodingKeys.born.rawValue : born
        ]
        
        try await userDocument(userId: userid).updateData(data)
    }
    
    func addUserName(userid: String, name: String) async throws {
        let data: [String:Any] = [
            DBUser.CodingKeys.name.rawValue : name
        ]
        
        try await userDocument(userId: userid).updateData(data)
    }
    
    func addUserCompletedChallange(userid: String, challangeId: String, videoPath: String, videoName: String, milestoneContribuation: String) async throws {
        let data: [String:Any] = [
            "video_path" : videoPath,
            "video_name" : videoName,
            "challange_id" : challangeId,
            "challange_completed" : true,
            "milestone_contribuation" : milestoneContribuation
        ]
        
        try? await userCompletedChallangesDocument(userId: userid, challangeID: challangeId).setData(data)
    }
    
    func addUserCompletedMilestone(userid: String, milestoneID: String, milestoneReward: String) async throws {
        let data: [String:Any] = [
            "milestone_id" : milestoneID,
            "milestone_completed" : true,
            "reward" : milestoneReward
        ]
        
        try? await userCompletedMilestoneDocument(userId: userid, milestoneID: milestoneID).setData(data)
    }
    
    func addFriend(userid: String, frienduserid: String) async throws {
        let data: [String:Any] = [
            "friends_user_id" : frienduserid,
            "friends_since" : Timestamp()
        ]
        
        try? await friendsDocument(userId: userid, friendId: frienduserid).setData(data)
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
            "points" : FieldValue.increment(Int64(points))
        ]
        try await userDocument(userId: userid).updateData(data)
    }
    
    func addUserReport(userid: String) async throws {
        let data: [String:Any] = [
            "reports" : FieldValue.increment(Int64(1))
        ]
        try await userDocument(userId: userid).updateData(data)
    }
    func removeUserPoints(userid: String, points: Int) async throws {
        let data: [String:Any] = [
            "points" : FieldValue.increment(Int64(-points))
        ]
        try await userDocument(userId: userid).updateData(data)
    }
    
    func getAllUsersSorted(age: Int) async throws -> [DBUser] {
        let query = userCollection
            .whereField("born", isEqualTo: age)
            .order(by: "points", descending: true)
            .limit(to: 10)
        
        return try await query.getDocuments(as: DBUser.self)
    }
    
    func getAllUsersSortedWithoutAge() async throws -> [DBUser] {
        let query = userCollection
            .order(by: "points", descending: true)
            .limit(to: 10)
        
        return try await query.getDocuments(as: DBUser.self)
    }
    
    func getUsersBySearch(name: String) async throws -> [DBUser] {
        let query = userCollection
            .whereField("name", isEqualTo: name)
            .limit(to: 30)
        
        return try await query.getDocuments(as: DBUser.self)
    }
    
    func getUsersById(Id: String) async throws -> [DBUser] {
        let query = userCollection
            .whereField("userid", isEqualTo: Id)
        return try await query.getDocuments(as: DBUser.self)
    }
    func getUsersByIdForAuth(Id: String) async throws -> Int {
        let query = userCollection
            .whereField("userid", isEqualTo: Id)
        return try await query.aggregateCount()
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
                        .order(by: "points")
                        .whereField("points", isGreaterThan: userpoints ?? 0)
        let amountBetter = try await query.aggregateCount() + 1
        return "\(amountBetter) / \(totalPlayers)"
    }
    
    func getUserMilestoneCompletion(milestone: String, userid: String) async throws -> Int {
        let query = userCompletedChallanges(userId: userid).whereField("milestone_contribuation", isEqualTo: milestone)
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
    
    func deleteUserFirestore(userID: String) async throws {
        try await userDocument(userId: userID).delete()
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
        } else if now.seconds - (lastWatched?.seconds ?? now.seconds) > 86400 {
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
        content.badge = 1
        var dateCompnents = DateComponents()
        dateCompnents.hour = 20
        dateCompnents.minute = 00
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
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(self.id, forKey: .id)
        try container.encode(self.videoPath, forKey: .videoPath)
        try container.encode(self.videoName, forKey: .videoName)
        try container.encode(self.challangeCompleted, forKey: .challangeCompleted)
        try container.encode(self.milestoneContribuation, forKey: .milestoneContribuation)
    }
    
    enum CodingKeys: String, CodingKey {
        case id = "challange_id"
        case videoPath = "video_path"
        case videoName = "video_name"
        case challangeCompleted = "challange_completed"
        case milestoneContribuation = "milestone_contribuation"
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.videoPath = try container.decode(String.self, forKey: .videoPath)
        self.videoName = try container.decode(String.self, forKey: .videoName)
        self.challangeCompleted = try container.decode(Bool.self, forKey: .challangeCompleted)
        self.milestoneContribuation = try container.decode(String.self, forKey: .milestoneContribuation)
    }
    
}

struct CompletedMilestoneModel: Codable {
    let id: String
    let milestoneCompleted: Bool
    let reward: String
   
    enum CodingKeys: String, CodingKey {
        case id = "milestone_id"
        case milestoneCompleted = "milestone_completed"
        case reward = "reward"
    }
        
        func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(self.id, forKey: .id)
            try container.encode(self.milestoneCompleted, forKey: .milestoneCompleted)
            try container.encode(self.reward, forKey: .reward)
        }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.milestoneCompleted = try container.decode(Bool.self, forKey: .milestoneCompleted)
        self.reward = try container.decode(String.self, forKey: .reward)
    }
}

struct Friends: Codable {
    let friendUserId: String
    let friendsSince: Timestamp
    
    enum CodingKeys: String, CodingKey {
        case friendsUserId = "friends_user_id"
        case friendsSince = "friends_since"
    }
        
        func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(self.friendUserId, forKey: .friendsUserId)
            try container.encode(self.friendsSince, forKey: .friendsSince)
        }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.friendUserId = try container.decode(String.self, forKey: .friendsUserId)
        self.friendsSince = try container.decode(Timestamp.self, forKey: .friendsSince)
    }
}

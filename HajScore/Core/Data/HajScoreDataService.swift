import Foundation
import FirebaseFirestore

/// Abstraktion över Firestore-anrop för enklare tester (mocka protokollet).
protocol HajScoreDataService: AnyObject {
    func createNewUser(user: DBUser) async throws
    func getUser(userid: String) async throws -> DBUser
    func addUserAge(userid: String, born: Int) async throws
    func addUserName(userid: String, name: String) async throws

    func addUserCompletedChallange(userid: String, challangeId: String, videoPath: String, videoName: String, milestoneContribuation: String) async throws
    func completeChallengeAndAwardPoints(userid: String, challangeId: String, videoPath: String, videoName: String, milestoneContribuation: String, points: Int) async throws

    func addUserCompletedMilestone(userid: String, milestoneID: String, milestoneReward: String) async throws
    func addFriend(userid: String, frienduserid: String) async throws
    func getFriendsList(userid: String) async throws -> [Friends]
    func removeFriend(userid: String, friendUserId: String) async throws
    func getUserCompletedMilestones(userId: String) async throws -> [CompletedMilestoneModel]
    func getAllUserCompletedChallanges(userid: String) async throws -> [CompletedChallangesModel]
    func getUserVideoPath(userid: String, challangeID: String) async throws -> CompletedChallangesModel
    func addUserpoints(userid: String, points: Int) async throws
    func addUserReport(userid: String) async throws
    func removeUserPoints(userid: String, points: Int) async throws

    func fetchLeaderboardPage(age: Int?, limit: Int, startAfter: DocumentSnapshot?) async throws -> LeaderboardPage

    func getUsersBySearch(name: String) async throws -> [DBUser]
    func getUsersById(Id: String) async throws -> [DBUser]
    func getUsersByIds(_ ids: [String]) async throws -> [DBUser]
    func getUsersByIdForAuth(Id: String) async throws -> Int
    func getAmountFollowing(userid: String) async throws -> Int
    func getUserPosition(userid: String) async throws -> String
    func getUserMilestoneCompletion(milestone: String, userid: String) async throws -> Int
    func removeVideoReference(userid: String, challangeID: String) async throws
    func updateUserProfileImagePath(userId: String, path: String, url: String) async throws
    func deleteUserAccountData(userID: String) async throws
    func updateLastWatchedAd(userid: String) async throws
    func canWatchVideo(userid: String) async throws -> Bool
    func scheduleNotification()

    func observeUser(userId: String, onChange: @escaping (Swift.Result<DBUser, Error>) -> Void) -> ListenerRegistration
}

struct LeaderboardPage {
    let users: [DBUser]
    let lastDocument: DocumentSnapshot?
    /// `true` om en full sida returnerades — nästa sida kan finnas.
    let mayHaveMore: Bool
}

extension UserManager: HajScoreDataService {}

/// För enhetstester: byt till mock som implementerar `HajScoreDataService`.
enum UserDataServiceProvider {
    static var shared: HajScoreDataService { UserManager.shared }
}

//
//  VideoPlayerForLeaderboardViewModel.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-07-20.
//

import Foundation


@MainActor
final class VideoPlayerforleaderBoardViewModel: ObservableObject {
    
    @Published var url: URL? = nil
    @Published var showError = false
    
    func getCurrentVideo(challangeID: String, userid: String) {
        Task {
            let challange = try await UserManager.shared.getUserVideoPath(userid: userid, challangeID: challangeID)
            let path = challange.videoPath
            
            self.url = try await StorageManager.shared.getUrlForVideo(path: path)
        }
    }
    func sendReport(frienduserId: String) {
        Task {
            do {
                try await UserManager.shared.addUserReport(userid: frienduserId)
            } catch {
                self.showError = true
            }
        }
    }
}

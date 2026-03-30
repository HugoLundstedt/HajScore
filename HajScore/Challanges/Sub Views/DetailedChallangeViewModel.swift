//
//  DetailedChallangeViewModel.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-07-20.
//

import Foundation
import SwiftUI
import PhotosUI
import RevenueCat
import FYVideoCompressor
import LightCompressor

@MainActor
final class DetailedChallangeViewModel: ObservableObject {
    
    @Published var showprogressView = false
   // @Published var url: URL? = nil
    @Published var showError = false
    @Published var showSuccess = false
    @Published var currentUser: CustomerInfo? = nil
    @Published var newURL: URL? = nil
    private var compression: Compression?
    
    
    func uploadVideo(item: PhotosPickerItem, challangeName: String, challangeID: String, milestoneContribuation: String, completedChallangePoints: Int) {
        Task {
            do {
                self.showprogressView = true
                
                   //  guard let data = try await item.loadTransferable(type: Data.self) else {
                     //   return
                    //}
                getURL(item: item) { result in
                    switch result {
                    case .success(let url):
                        
                        let videoCompressor = LightCompressor()
                        let destinationPath = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("compressed.mp4")
                        try? FileManager.default.removeItem(at: destinationPath)
                        print("Starting")
                        self.compression = videoCompressor.compressVideo(videos: [
                            .init(
                                source: url,
                                destination: destinationPath,
                                
                                configuration: .init(
                                    quality: VideoQuality.very_low,
                                    isMinBitrateCheckEnabled: false,
                                    videoBitrateInMbps: 1,
                                    disableAudio: true,
                                    keepOriginalResolution:
                                    false
                                    )
                                )
                            ],
                            progressQueue: .main,
                            progressHandler: { progress in
                            print("WORKING")
                            },
                                                                           
                            completion: {[weak self] result in
                                            guard let `self` = self else { return }
                                                                            
                                            switch result {
                                                                                
                                            case .onSuccess(_, let path):
                                                Task {
                                                    do {
                                                        print(path)
                                                        let authResult = try AuthenticationManager.shared.getAuthenticatedUser()
                                                            let (path, name) = try await StorageManager.shared.uploadVideo(url: path, challangeName: challangeName)
                                                            
                                                            try await UserManager.shared.addUserCompletedChallange(userid: authResult.uid, challangeId: challangeID, videoPath: path, videoName: name, milestoneContribuation: milestoneContribuation)
                                                            
                                                            self.addPoints(completedChallangePoints: completedChallangePoints)
                                                            self.showprogressView = false
                                                            self.showSuccess = true
                                                        } catch {
                                                            self.showError = true
                                                            self.showprogressView = false
                                                        }
                                                        
                                                    }
                                                                                
                                            case .onStart:
                                                print("Start")
                                                                                
                                            case .onFailure(_, let error):
                                                print(error.title)
                                                                                
                                            case .onCancelled:
                                                print("Cancel")
                                            }
                        })
                    case .failure(let failure):
                        print(failure.localizedDescription)
                        self.showError = true
                        self.showprogressView = false
                        break
                    }
                }
                print("DONE2")
                }
        }
    }
    func getURL(item: PhotosPickerItem, completionHandler: @escaping (_ result: Swift.Result<URL, Error>) -> Void) {
        // Step 1: Load as Data object.
        item.loadTransferable(type: Data.self) { result in
            switch result {
            case .success(let data):
                if let contentType = item.supportedContentTypes.first {
                    // Step 2: make the URL file name and a get a file extention.
                    let url = self.getDocumentsDirectory().appendingPathComponent("\(UUID().uuidString).\(contentType.preferredFilenameExtension ?? "")")
                    if let data = data {
                        do {
                            // Step 3: write to temp App file directory and return in completionHandler
                            try data.write(to: url)
                            completionHandler(.success(url))
                        } catch {
                            completionHandler(.failure(error))
                        }
                    }
                }
            case .failure(let failure):
                completionHandler(.failure(failure))
            }
        }
    }
    func getDocumentsDirectory() -> URL {
        let paths = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
        return paths[0]
    }
    func addPoints(completedChallangePoints: Int) {
        
        Task {
            let authResult = try AuthenticationManager.shared.getAuthenticatedUser()
            try await UserManager.shared.addUserpoints(userid: authResult.uid, points: completedChallangePoints)
        }
    }
   // func getURL(item: PhotosPickerItem) {
    //    Task {
      //      self.url = try await item.loadTransferable(type: URL.self)
    //    }
    //}
    func fetchUserInfo() {
        Task {
            self.currentUser = try? await Purchases.shared.customerInfo()
        }
    }
}

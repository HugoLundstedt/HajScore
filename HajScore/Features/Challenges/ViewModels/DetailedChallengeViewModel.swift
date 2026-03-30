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
import os

@MainActor
final class DetailedChallangeViewModel: ObservableObject {
    
    @Published var showprogressView = false
   // @Published var url: URL? = nil
    @Published var showError = false
    /// Text i alert när `showError` är true (sätts utifrån feltyp).
    @Published var uploadErrorMessage: String = UserError.failedUpload.description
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
                        AppLogger.storage.debug("Starting video compression")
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
                                AppLogger.storage.debug("Compression progress: \(progress, privacy: .public)")
                            },
                                                                           
                            completion: {[weak self] result in
                                            guard let `self` = self else { return }
                                                                            
                                            switch result {
                                                                                
                                            case .onSuccess(_, let path):
                                                Task {
                                                    do {
                                                        AppLogger.storage.debug("Compression success, output: \(path.absoluteString, privacy: .private)")
                                                        let authResult = try AuthenticationManager.shared.getAuthenticatedUser()
                                                            let (path, name) = try await StorageManager.shared.uploadVideo(url: path, challangeName: challangeName)
                                                            
                                                            try await UserManager.shared.completeChallengeAndAwardPoints(
                                                                userid: authResult.uid,
                                                                challangeId: challangeID,
                                                                videoPath: path,
                                                                videoName: name,
                                                                milestoneContribuation: milestoneContribuation,
                                                                points: completedChallangePoints
                                                            )
                                                            self.showprogressView = false
                                                            self.showSuccess = true
                                                        } catch {
                                                            AppLogger.storage.error("Upload/save failed: \(error.localizedDescription, privacy: .public)")
                                                            self.uploadErrorMessage = error.userFacingUploadMessage
                                                            self.showError = true
                                                            self.showprogressView = false
                                                        }
                                                        
                                                    }
                                                                                
                                            case .onStart:
                                                AppLogger.storage.debug("Compression started")
                                                                                
                                            case .onFailure(_, let error):
                                                AppLogger.storage.error("Compression failed: \(error.title, privacy: .public)")
                                                self.uploadErrorMessage = "Videon kunde inte komprimeras. Prova en kortare inspelning eller spela in igen."
                                                self.showError = true
                                                self.showprogressView = false
                                                                                
                                            case .onCancelled:
                                                AppLogger.storage.debug("Compression cancelled")
                                                self.showprogressView = false
                                            }
                        })
                    case .failure(let failure):
                        AppLogger.storage.error("Failed to load video: \(failure.localizedDescription, privacy: .public)")
                        self.uploadErrorMessage = failure.userFacingUploadMessage
                        self.showError = true
                        self.showprogressView = false
                        break
                    }
                }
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
   // func getURL(item: PhotosPickerItem) {
    //    Task {
      //      self.url = try await item.loadTransferable(type: URL.self)
    //    }
    //}
    func fetchUserInfo() {
        Task { await syncSubscriptionFromSession() }
    }

    func syncSubscriptionFromSession() async {
        await AppSessionStore.shared.refreshRevenueCatIfNeeded()
        self.currentUser = AppSessionStore.shared.revenueCatInfo
    }
}

typealias DetailedChallengeViewModel = DetailedChallangeViewModel

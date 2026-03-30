//
//  StorageManager.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-06-27.
//

import Foundation
import FirebaseStorage
import UIKit

final class StorageManager {
    
    static let shared = StorageManager()
    private init() {}
    
    private let storage = Storage.storage().reference()
    
    private func videoReference(videoName: String) -> StorageReference {
        storage.child(videoName)
    }
    private func userReference(userId: String) -> StorageReference {
        storage.child("users").child(userId)
    }
    
    func uploadVideo(url: URL, challangeName: String) async throws -> (path: String, name: String) {
        let meta = StorageMetadata()
        meta.contentType = "video/quicktime"
        
        let path = "\(UUID().uuidString).mov"
        
        let returnedMetaData = try await videoReference(videoName: challangeName).child(path).putFileAsync(from: url, metadata: meta)
        
        guard let returnedPath = returnedMetaData.path, let returnedName = returnedMetaData.name else {
            throw URLError(.badServerResponse)
        }
        
        return (returnedPath, returnedName)
    }
    
    func saveProfileImage(data: Data, userId: String) async throws -> (path: String, name: String) {
        let meta = StorageMetadata()
        meta.contentType = "image/jpeg"
        
        let path = "\(UUID().uuidString).jpeg"
        let returnedMetaData = try await userReference(userId: userId).child(path).putDataAsync(data, metadata: meta)
        
        guard let returnedPath = returnedMetaData.path, let returnedName = returnedMetaData.name else {
            throw URLError(.badServerResponse)
        }
        
        return (returnedPath, returnedName)
    }
    
    func getPathForVideo(path: String) -> StorageReference {
        Storage.storage().reference(withPath: path)
    }
    
    func getUrlForVideo(path: String) async throws -> URL {
        try await getPathForVideo(path: path).downloadURL()
    }
    
    func getData(path: String) async throws -> Data {
        try await storage.child(path).data(maxSize: 3 * 1024 * 1024)
    }

    func getImage(path: String) async throws -> UIImage {
        let data = try await getData(path: path)
        
        guard let image = UIImage(data: data) else {
            throw URLError(.badServerResponse)
        }
        
        return image
    }

    func removeImage(userid: String, path: String) async throws {
        try await storage.child(path).delete()
    }
    
    func removeVideo(path: String, videoName: String) async throws {
        try await videoReference(videoName: videoName).child(path).delete()
    }

    /// Tar bort alla filer under `users/{userId}` (rekursivt via list-prefixes).
    func deleteAllFilesUnderUserFolder(userId: String) async throws {
        try await deleteAllUnder(reference: userReference(userId: userId))
    }

    private func deleteAllUnder(reference: StorageReference) async throws {
        let list = try await reference.listAll()
        for item in list.items {
            try await item.delete()
        }
        for prefix in list.prefixes {
            try await deleteAllUnder(reference: prefix)
        }
    }
}

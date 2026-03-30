//
//  SoundManager.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-10-24.
//

import Foundation
import AVKit

final class SoundManager: ObservableObject {
    static let shared = SoundManager()
    var player: AVAudioPlayer?
    
    func playCompletedSound() {
        guard let url = Bundle.main.url(forResource: "check", withExtension: ".mp3") else { return }
        do {
            player = try AVAudioPlayer(contentsOf: url)
            player?.play()
        } catch {
            AppLogger.general.error("Failed to play sound: \(error.localizedDescription, privacy: .public)")
        }
    }
}

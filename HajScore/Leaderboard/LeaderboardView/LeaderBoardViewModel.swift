//
//  LeaderBoardViewModel.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-07-20.
//

import Foundation
import SwiftUI

@MainActor
final class LeaderboardViewModel: ObservableObject {
    
    @Published var currentLeaderboard: [DBUser] = []
    @Published var showError = false
    @Published var loading = false
    
    func getLeaderboardByAge(age: Int) {
        Task {
            do {
                self.loading = true
                self.currentLeaderboard = []
                let currentLeaderboard = try await UserManager.shared.getAllUsersSorted(age: age)
                self.currentLeaderboard.append(contentsOf: currentLeaderboard)
                self.loading = false
            } catch {
                self.showError = true
                self.loading = false
            }

        }
    }
    
    func getLeaderboard() {
        Task {
            do {
                self.loading = true
                self.currentLeaderboard = []
                let leaderboard = try await UserManager.shared.getAllUsersSortedWithoutAge()
                self.currentLeaderboard.append(contentsOf: leaderboard)
                self.loading = false
            } catch {
                self.showError = true
                self.loading = false
            }

        }
    }
    func getColors(index: Int) -> [Color] {
        if index == 0 {
            return [ Color(hex: 0xDBB400),
                     Color(hex: 0xEFAF00),
                     Color(hex: 0xF5D100),
                     Color(hex: 0xF5D100),
                     Color(hex: 0xD1AE15),
                     Color(hex: 0xDBB400)
            ]
        }
        if index == 1 {
            return [ Color(hex: 0x70706F),
                     Color(hex: 0x7D7D7A),
                     Color(hex: 0xB3B6B5),
                     Color(hex: 0x8E8D8D),
                     Color(hex: 0xB3B6B5),
                     Color(hex: 0xA1A2A3),
]
        }
        if index == 2 {
            return [ Color(hex: 0x804A00),
                     Color(hex: 0x9C7A3C),
                     Color(hex: 0xB08D57),
                     Color(hex: 0x895E1A),
                     Color(hex: 0x804A00),
                     Color(hex: 0xB08D57),
]
        }
        return [Color.white, Color.gray]
    }
    
}

extension Color {
    init(hex: UInt, alpha: Double = 1) {
        self.init( .sRGB,
                   red: Double((hex >> 16) & 0xff) / 255,
                   green: Double((hex >> 08) & 0xff) / 255,
                   blue: Double((hex >> 00) & 0xff) / 255,
                   opacity: alpha )
    }
}

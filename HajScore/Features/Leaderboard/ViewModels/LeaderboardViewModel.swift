//
//  LeaderBoardViewModel.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-07-20.
//

import Foundation
import SwiftUI
import FirebaseFirestore

@MainActor
final class LeaderboardViewModel: ObservableObject {
    
    @Published var currentLeaderboard: [DBUser] = []
    @Published var showError = false
    @Published var loadingInitial = false
    @Published var loadingMore = false
    @Published var hasMore = true

    private var lastSnapshot: DocumentSnapshot?
    private var currentAgeFilter: Int?
    private let pageSize = 10

    func resetAndLoadFirstPage(age: Int?) {
        lastSnapshot = nil
        currentAgeFilter = age
        hasMore = true
        currentLeaderboard = []
        Task { await loadNextPage(reset: true) }
    }

    func loadMoreIfNeeded() {
        guard hasMore, !loadingInitial, !loadingMore else { return }
        Task { await loadNextPage(reset: false) }
    }

    private func loadNextPage(reset: Bool) async {
        if reset {
            loadingInitial = true
        } else {
            loadingMore = true
        }
        defer {
            loadingInitial = false
            loadingMore = false
        }
        do {
            let startAfter = reset ? nil : lastSnapshot
            let page = try await UserManager.shared.fetchLeaderboardPage(age: currentAgeFilter, limit: pageSize, startAfter: startAfter)
            if reset {
                currentLeaderboard = page.users
            } else {
                currentLeaderboard.append(contentsOf: page.users)
            }
            lastSnapshot = page.lastDocument
            hasMore = page.mayHaveMore
        } catch {
            showError = true
        }
    }
    
    func getLeaderboardByAge(age: Int) {
        resetAndLoadFirstPage(age: age)
    }
    
    func getLeaderboard() {
        resetAndLoadFirstPage(age: nil)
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

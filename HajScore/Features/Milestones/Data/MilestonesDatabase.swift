//
//  MilestonesDatabase.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-07-03.
//

import Foundation

struct Milestone: Identifiable, Equatable {
    let id: String
    let name: String
    let challangesNeeded: [Challanges]
    let reward: String
    let requirePlatinum: Bool
}

class MilestonesDatabase {
    
    static let milestones: [Milestone] = [
        Milestone(id: "1", name: "Dubbelfotad", challangesNeeded: ChallangesDatabase.challanges.filter({ challange in
            challange.milestoneContribuation == "Dubbelfotad"
        }), reward: "5stars", requirePlatinum: false),
        Milestone(id: "2", name: "Brons lirare", challangesNeeded: ChallangesDatabase.challanges.filter({ challange in
            challange.milestoneContribuation == "Brons lirare"
        }), reward: "Bronze", requirePlatinum: false),
        Milestone(id: "3", name: "Silver lirare", challangesNeeded: ChallangesDatabase.challanges.filter({ challange in
            challange.milestoneContribuation == "Silver lirare"
        }), reward: "Silver", requirePlatinum: false),
        Milestone(id: "4", name: "Guld lirare", challangesNeeded: ChallangesDatabase.challanges.filter({ challange in
            challange.milestoneContribuation == "Guld lirare"
        }), reward: "Gold", requirePlatinum: false),
        Milestone(id: "5", name: "Världsmästare", challangesNeeded: ChallangesDatabase.challanges.filter({ challange in
            challange.milestoneContribuation == "Världsmästare"
        }), reward: "world-cup", requirePlatinum: false),
        Milestone(id: "14", name: "Klassiker", challangesNeeded: ChallangesDatabase.challanges.filter({ challange in
            challange.milestoneContribuation == "Klassiker"
        }), reward: "Sweden", requirePlatinum: true),
        Milestone(id: "15", name: "Platinum lirare", challangesNeeded: ChallangesDatabase.challanges.filter({ challange in
            challange.milestoneContribuation == "Platinum lirare"
        }), reward: "Platinum", requirePlatinum: true),
        Milestone(id: "8", name: "Svensk resa", challangesNeeded: ChallangesDatabase.challanges.filter({ challange in
            challange.milestoneContribuation == "Svensk resa"
        }), reward: "bird", requirePlatinum: false),
        Milestone(id: "9", name: "Lång resa", challangesNeeded: ChallangesDatabase.challanges.filter({ challange in challange.milestoneContribuation == "Lång resa"
        }), reward: "globe", requirePlatinum: false),
        Milestone(id: "10", name: "OG", challangesNeeded: ChallangesDatabase.challanges.filter({ challange in
            challange.milestoneContribuation == "OG"
        }), reward: "ruby", requirePlatinum: false),
        Milestone(id: "11", name: "Målvaktsmästaren", challangesNeeded: ChallangesDatabase.challanges.filter({ challange in
            challange.milestoneContribuation == "Målvaktsmästaren"
        }), reward: "Goalkeeper", requirePlatinum: false)
    ]
    
}

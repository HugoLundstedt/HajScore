//
//  MilestonesView.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-07-03.
//

import SwiftUI

struct MilestonesView: View {
    
    @StateObject var viewModel = MilestonesViewModel()
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color("Color").edgesIgnoringSafeArea(.all)
                VStack {
                    Text("Milstolpar")
                        .foregroundColor(.white)
                        .customFont(.largeTitle)
                    Text("Klara utamaningar som hjälper dig att uppnå dina milstolpar och låsa upp belöningar!")
                        .customFont(.body)
                        .foregroundColor(.white)
                        .padding(.horizontal)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            if SubscriptionEntitlement.hasPlatinum(viewModel.currentUser) {
                                ForEach(MilestonesDatabase.milestones) { milestone in
                                    MilestoneCellView2(title: milestone.name, numberOfChallangesRequired: milestone.challangesNeeded.count, challangesRequired: milestone.challangesNeeded, reward: milestone.reward, milestoneId: milestone.id)
                                }
                                .padding()
                                .padding(.bottom, 50)
                            } else {
                                ForEach(MilestonesDatabase.milestones) { milestone in
                                    if milestone.requirePlatinum == true {
                                        MilestoneCellView(title: milestone.name)
                                    } else {
                                        MilestoneCellView2(title: milestone.name, numberOfChallangesRequired: milestone.challangesNeeded.count, challangesRequired: milestone.challangesNeeded, reward: milestone.reward, milestoneId: milestone.id)
                                    }
                                }
                                .padding()
                                .padding(.bottom, 50)
                            }
                        }
                    }
                    Text("Ibland kan man behöva klicka in på milstolpen för att få bekräftelse att den är klarad.")
                        .customFont(.caption)
                        .foregroundColor(.white)
                        .padding(.horizontal)
                        .padding(.bottom, 50)
                }
            }
        }
        .onAppear {
            Task { await viewModel.syncSubscriptionFromSession() }
        }
    }
}

struct MilestonesView_Previews: PreviewProvider {
    static var previews: some View {
        MilestonesView()
    }
}

//
//  UserAccolades.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-06-30.
//

import SwiftUI

@MainActor
final class userAccoladesViewModel: ObservableObject {
    @Published private(set) var completedChallanges: [Challanges] = []
    @Published private(set) var completedMilestones: [Milestone] = []
    @Published var showError = false
    
    func getcompletedChallanges() {
        
        Task {
            do {
                let authResult = try AuthenticationManager.shared.getAuthenticatedUser()
                let completedChallanges = try await UserManager.shared.getAllUserCompletedChallanges(userid: authResult.uid)
                var localArray: [Challanges] = []
                for completedChallange in completedChallanges {
                    let challange = ChallangesDatabase.challanges.filter { challange in
                        return challange.id == completedChallange.id
                    }
                    localArray.append(contentsOf: challange)
                }
                self.completedChallanges = localArray
            } catch {
                self.showError = true
            }

        }
    }
    func getcompletedMilestones() {
        
        Task {
            do {
                let authResult = try AuthenticationManager.shared.getAuthenticatedUser()
                let completedMilestones = try await UserManager.shared.getUserCompletedMilestones(userId: authResult.uid)
                var localArray: [Milestone] = []
                for completedMilestone in completedMilestones {
                    let milestone = MilestonesDatabase.milestones.filter { milestone in
                        return milestone.id == completedMilestone.id
                    }
                    localArray.append(contentsOf: milestone)
                }
                self.completedMilestones = localArray
            } catch {
                self.showError = true
            }

        }
    }
    
}

struct UserAccolades: View {
    
    @StateObject var viewModel = userAccoladesViewModel()
    @Binding var showBar: Bool
    
    var body: some View {
        NavigationStack {
            if viewModel.completedChallanges.isEmpty {
                ZStack {
                    Color("Color")
                        .edgesIgnoringSafeArea(.all)
                    Text("Du har inte klarat några utmaningar än. Ladda upp videos för att klara utmaningar och tjäna poäng!")
                        .customFont(.title)
                        .multilineTextAlignment(.center)
                        .foregroundColor(.white)
                        .padding()
                }
            } else {
                ZStack {
                    Color("Color").edgesIgnoringSafeArea(.all)
                    VStack {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack {
                                ForEach(viewModel.completedMilestones) { milestone in
                                    VStack {
                                        Image(milestone.reward)
                                            .resizable()
                                            .foregroundColor(.white)
                                            .frame(width: 70, height: 70)
                                            .padding(5)
                                        Text(milestone.name)
                                            .customFont(.headline)
                                            .foregroundColor(.white)
                                    }
                                }
                            }
                        }
                        .padding()
                        ScrollView(showsIndicators: false) {
                            VStack(spacing: 20) {
                                ForEach(viewModel.completedChallanges) { challange in
                                    NavigationLink {
                                        VideoPlayerForChallange(showBar: $showBar, challangeid: challange.id, challangeName: challange.title, challangePoints: challange.points)
                                    } label: {
                                        UserChallangeCellView(title: challange.title, points: challange.points)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                        }
                        Spacer()
                            .frame(height: UIScreen.main.bounds.height * 0.15, alignment: .top)
                    }
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(content: {
            ToolbarItem(placement: .navigationBarLeading) {
                CustomBackButton()
            }
        })
        .alert(UserError.failedLoading.description, isPresented: $viewModel.showError) { }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            viewModel.getcompletedChallanges()
            viewModel.getcompletedMilestones()
        }
    }
}

struct UserAccolades_Previews: PreviewProvider {
    static var previews: some View {
        UserAccolades(showBar: .constant(false))
    }
}

struct UserChallangeCellView: View {
    
    let title: String
    let points: Int
    
    var body: some View {
        ZStack(alignment: .leading) {
            HStack {
                VStack(alignment: .leading) {
                    Text(title)
                        .customFont(.title)
                        .foregroundColor(.white)
                        .minimumScaleFactor(0.5)
                    Text("\(points) poäng")
                        .customFont(.headline)
                        .foregroundColor(.white)
                }
                .padding(.horizontal, 25)
                Spacer()
                Divider()
                Image(systemName: "chevron.right")
                    .foregroundColor(.white)
                    .padding(.trailing, 30)
            }
            .frame(maxWidth: .infinity, minHeight: 80, maxHeight: 80)
            .background {
                RoundedRectangle(cornerRadius: 20)
                    .fill(
                        LinearGradient(colors: [.cyan, .indigo], startPoint: .leading, endPoint: .trailing)
                    )
            }
            .padding(.horizontal, 20)
        }
    }
}

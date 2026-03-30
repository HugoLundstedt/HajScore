//
//  VideoPlayerForLeaderboard.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-07-06.
//

import SwiftUI
import AVKit

struct VideoPlayerForLeaderboard: View {
    
    @StateObject var viewModel = VideoPlayerforleaderBoardViewModel()
    @Binding var showBar: Bool
    let challangeid: String
    let userid: String
    @State var showAlert = false
    @State var showSuccess = false
    
    var body: some View {
        ZStack {
            Color("Color")
                .edgesIgnoringSafeArea(.all)
            if let url = viewModel.url {
                ZStack(alignment: .topTrailing) {
                    Color("Color")
                        .edgesIgnoringSafeArea(.all)
                    VideoPlayer(player: AVPlayer(url: url))
                        .foregroundColor(Color("Color"))
                        .edgesIgnoringSafeArea(.all)
                    Button {
                        showAlert.toggle()
                    } label: {
                        Image(systemName: "exclamationmark.circle")
                            .frame(width: 80, height: 80)
                            .foregroundColor(.red)
                    }

                }
            } else {
                ProgressView()
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(content: {
            ToolbarItem(placement: .navigationBarLeading) {
                CustomBackButton()
            }
        })
        .onAppear {
            viewModel.getCurrentVideo(challangeID: challangeid, userid: userid)
            showBar = false
        }
        .onDisappear {
            showBar = true
        }
        .alert("Rapportera videon för att inte passa till utmaningen, eller att personen i videon inte hör till profilen", isPresented: $showAlert) {
            Button(role: .destructive) {
                viewModel.sendReport(frienduserId: userid)
                showSuccess.toggle()
            } label: {
                Text("Rapportera")
            }
        }
        .alert("Din rapport har skickats till teamet och användaren kommer granskas.", isPresented: $showSuccess) { }
    }
}
struct VideoPlayerForLeaderboard_Previews: PreviewProvider {
    static var previews: some View {
        VideoPlayerForLeaderboard(showBar: .constant(true), challangeid: "1", userid: "acefggfv")
    }
}

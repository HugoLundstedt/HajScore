//
//  VideoPlayerForChallange.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-07-05.
//

import SwiftUI
import AVKit

@MainActor
final class VideoPlayerForChallangeViewModel: ObservableObject {
    
    @Published var url: URL? = nil
    @Published var dismiss = false
    @Published var progressView = false
    
    func getCurrentVideo(challangeID: String) {
        Task {
            let authResult = try AuthenticationManager.shared.getAuthenticatedUser()
            let challange = try await UserManager.shared.getUserVideoPath(userid: authResult.uid, challangeID: challangeID)
            let path = challange.videoPath
            self.url = try await StorageManager.shared.getUrlForVideo(path: path)
        }
    }
    
    func removeCompletedChallange(challangeID: String, challangeName: String, points: Int) {
        Task {
            self.progressView = true
            let authResult = try AuthenticationManager.shared.getAuthenticatedUser()
            let challange = try await UserManager.shared.getUserVideoPath(userid: authResult.uid, challangeID: challangeID)
            let name = challange.videoName
            try await StorageManager.shared.removeVideo(path: name, videoName: challangeName)
            try await UserManager.shared.removeUserPoints(userid: authResult.uid, points: points)
            try await UserManager.shared.removeVideoReference(userid: authResult.uid, challangeID: challangeID)
            self.progressView = false
            self.dismiss = true
        }
    }

}

struct VideoPlayerForChallange: View {
    
    @Environment(\.presentationMode) var presentationMode: Binding<PresentationMode>
    @StateObject var viewModel = VideoPlayerForChallangeViewModel()
    @State var showRemoveAlert = false
    @Binding var showBar: Bool
    let challangeid: String
    let challangeName: String
    let challangePoints: Int
    var body: some View {
        ZStack {
            Color.black
                .edgesIgnoringSafeArea(.all)
            if let url = viewModel.url {
                ZStack(alignment: .topTrailing) {
                    VideoPlayer(player: AVPlayer(url: url))
                        .foregroundColor(Color("Color"))
                        .edgesIgnoringSafeArea(.all)
                    HStack {
                        Text(challangeName)
                            .customFont(.largeTitle)
                            .foregroundColor(.white)
                            .multilineTextAlignment(.leading)
                            .padding()
                        Spacer()
                        if viewModel.progressView == true {
                            ProgressView()
                        } else {
                            Button {
                                showRemoveAlert = true
                            } label: {
                                Image(systemName: "xmark.circle")
                                    .resizable()
                                    .frame(width: 40, height: 40)
                                    .foregroundColor(.red)
                            }
                        }
                    }
                    .padding()
                }
            } else {
                ProgressView()
            }
        }
        .alert("Är du säker på att du vill ta bort videon?", isPresented: $showRemoveAlert, actions: {
            Button("Ta bort videon", role: .destructive) {
                viewModel.removeCompletedChallange(challangeID: challangeid, challangeName:
                                                    challangeName, points: challangePoints)
            }
        })
        .navigationBarBackButtonHidden(true)
        .toolbar(content: {
            ToolbarItem(placement: .navigationBarLeading) {
                CustomBackButton()
            }
        })
        .onChange(of: viewModel.dismiss, perform: { newValue in
            presentationMode.wrappedValue.dismiss()
        })
        .onAppear {
            viewModel.getCurrentVideo(challangeID: challangeid)
            showBar = false
        }
        .onDisappear {
            showBar = true
        }
    }
}

struct VideoPlayerForChallange_Previews: PreviewProvider {
    static var previews: some View {
        VideoPlayerForChallange(showBar: .constant(false), challangeid: "1", challangeName: "jorden runt", challangePoints: 5)
    }
}

typealias VideoPlayerForChallenge = VideoPlayerForChallange
typealias VideoPlayerForChallengeViewModel = VideoPlayerForChallangeViewModel

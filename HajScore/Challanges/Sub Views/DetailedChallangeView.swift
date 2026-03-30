//
//  DetailedChallangeView.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-06-27.
//

import SwiftUI
import PhotosUI
import AVKit
import GoogleMobileAds

struct DetailedChallangeView: View {
    
    @StateObject var viewmodel = DetailedChallangeViewModel()
    
    @Environment(\.presentationMode) var presentationMode: Binding<PresentationMode>
    
    private let adViewControllerRepresentable = AdViewControllerRepresentable()
    private let adCoordinator = AdCoordinator()
    let title: String
    let description: String
    let youtubeURL: String?
    let currentID: String
    let thumbnail: String
    let currentChallangePoint: Int
    let currentChallangeMilestoneContribuation: String
    @State private var selectedVideo: PhotosPickerItem? = nil
    @State private var selectedVideoURL: URL? = nil
    @State var showSucess = false
    @Binding var showBar: Bool
    @State var showLoading2: Bool = false
    @State var showNoVideo = false
    
    var body: some View {
        ZStack {
            if viewmodel.showprogressView == true {
                ZStack {
                    Color("Color")
                        .edgesIgnoringSafeArea(.all)
                    ProgressView("Laddar upp videon...")
                        .foregroundColor(.white)
                        .allowsHitTesting(true)
                        .progressViewStyle(.circular)
                        .navigationBarBackButtonHidden(true)
                }
                .background {
                  adViewControllerRepresentable
                    .frame(width: .zero, height: .zero)
                }
                .onAppear {
                    showBar = false
                }
                .onDisappear {
                    if viewmodel.currentUser?.entitlements["Platinum"]?.isActive != true {
                        adCoordinator.presentAd(from: adViewControllerRepresentable.viewController)
                    }
                    SoundManager.shared.playCompletedSound()
                    presentationMode.wrappedValue.dismiss()
                    showBar = true
                    showSucess = true
                }
            } else if selectedVideo != nil {

                if let selectedVideo {
                    if let url = selectedVideoURL {
                        ZStack(alignment: .topTrailing) {
                            Color("Color").edgesIgnoringSafeArea(.all)
                            VideoPlayer(player: AVPlayer(url: url))
                                .foregroundColor(Color("Color"))
                                .edgesIgnoringSafeArea(.all)
                            HStack {
                                if showLoading2 == true {
                                    ZStack {
                                        Color("Color").edgesIgnoringSafeArea(.all)
                                        ProgressView()
                                    }
                                } else {
                                    Button {
                                        viewmodel.uploadVideo(item: selectedVideo, challangeName: title, challangeID: currentID, milestoneContribuation: currentChallangeMilestoneContribuation, completedChallangePoints: currentChallangePoint)
                                    } label: {
                                        Image(systemName: "plus.circle.fill")
                                            .resizable()
                                            .frame(width: 40, height: 40)
                                            .foregroundColor(.green)
                                    }
                                    Spacer()
                                    Button {
                                        self.selectedVideo = nil
                                        self.selectedVideoURL = nil
                                        self.showBar = true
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
                        .onAppear {
                            adCoordinator.loadAd()
                            self.showBar = false
                        }
                    } else {
                        ZStack {
                            Color("Color").edgesIgnoringSafeArea(.all)
                            ProgressView()
                        }
                    }
                }
            } else {
                NavigationStack {
                    ZStack(alignment: .top) {
                        Color("Color")
                            .edgesIgnoringSafeArea(.all)
                        VStack {
                            Text(title)
                                .customFont(.largeTitle)
                                .foregroundColor(.white)
                            Text("\(currentChallangePoint) poäng")
                                .customFont(.title)
                                .foregroundColor(.white)
                            if youtubeURL != nil {
                                Link(destination: URL(string: youtubeURL!)!) {
                                    ZStack {
                                        Circle()
                                            .fill(
                                                LinearGradient(colors: [.white, .red, .blue], startPoint: .topLeading, endPoint: .bottomTrailing)
                                            )
                                            .frame(width: 143, height: 143)
                                        Image("logo")
                                            .resizable()
                                            .frame(width: 140, height: 140)
                                            .padding()
                                    }
                                }
                            } else {
                                Image("logo")
                                    .resizable()
                                    .frame(width: 140, height: 140)
                                    .padding()
                                    .onTapGesture {
                                        showNoVideo = true
                                    }
                            }
                            Text(description)
                                .customFont(.body)
                                .foregroundColor(.white)
                                .padding(.horizontal)
                            Divider()
                                .padding(30)
                            ZStack {
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(
                                        LinearGradient(colors: [.white, .red, .blue], startPoint: .topLeading, endPoint: .bottomTrailing)
                                    )
                                    .frame(width: 160, height: 60)
                                PhotosPicker(selection: $selectedVideo, matching: .videos, photoLibrary: .shared()) {
                                    Text("Välj en video")
                                        .customFont(.headline)
                                        .foregroundColor(.black)
                                        .customButton()
                            }
                            }
                        }
                        .alert("Den här utmaningen har ingen förklarningsvideo än. Om inte beskrivningen räcker, kontakta oss på info@hajscore.se eller ge dig på en annan utmaning!", isPresented: $showNoVideo, actions: {
                        })
                        .alert("Uppladdningen misslyckaddes, vänligen försök igen.", isPresented: $viewmodel.showError, actions: {
                        })
                        .alert("Klart!", isPresented: $viewmodel.showSuccess, actions: {
                            
                        }, message: {
                            Text("Bra jobbat, videon är nu uppladdad!")
                        })
                        .navigationBarBackButtonHidden(false)
                    }
                }
            }
        }
            .onChange(of: selectedVideo) { newValue in
            Task {
                self.showLoading2 = true
                let movie = try await newValue?.loadTransferable(type: Movie.self)
                self.showLoading2 = false
                self.selectedVideoURL = movie?.url
            }
        }
            .background {
              adViewControllerRepresentable
                .frame(width: .zero, height: .zero)
            }
    }
}

struct DetailedChallangeView_Previews: PreviewProvider {
    static var previews: some View {
        DetailedChallangeView(title: "Jorden runt", description: "Jorden runt är ett trick som går ut på att få foten runt bollen ett helt varv medans man trixar bollen. Kolla på videon för att se exakt hur det ser ut!", youtubeURL: "https://www.youtube.com/watch?v=dk9VB21LX_I", currentID: "1", thumbnail: "Dubbel Jorden Runt", currentChallangePoint: 10, currentChallangeMilestoneContribuation: "trixmastary", showBar: .constant(false))
    }
}

struct Movie: Transferable {
    let url: URL

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(contentType: .movie) { movie in
            SentTransferredFile(movie.url)
        } importing: { received in
            let copy = URL.documentsDirectory.appending(path: "movie.mp4")

            if FileManager.default.fileExists(atPath: copy.path()) {
                try FileManager.default.removeItem(at: copy)
            }

            try FileManager.default.copyItem(at: received.file, to: copy)
            return Self.init(url: copy)
        }
    }
}


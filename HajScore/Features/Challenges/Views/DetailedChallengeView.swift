//
//  DetailedChallangeView.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-06-27.
//

import SwiftUI
import PhotosUI
import AVKit

struct DetailedChallangeView: View {
    
    @StateObject var viewmodel = DetailedChallangeViewModel()
    
    @Environment(\.presentationMode) var presentationMode: Binding<PresentationMode>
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
                GeometryReader { geo in
                    let w = geo.size.width
                    ZStack {
                        HajScoreGlassBackground()
                        VStack(spacing: 18) {
                            ProgressView()
                                .tint(.white)
                                .scaleEffect(1.25)
                            Text("Laddar upp videon…")
                                .customFont(.headline)
                                .foregroundColor(.white)
                            Text("Låt appen vara öppen — uppladdningen kan ta en stund.")
                                .customFont(.subheadline)
                                .foregroundColor(GlassTheme.secondaryLabel)
                                .multilineTextAlignment(.center)
                        }
                        .padding(IPhoneLayoutMetrics.glassCardInnerPadding(width: w))
                        .glassCard(innerPadding: 0)
                        .padding(.horizontal, IPhoneLayoutMetrics.horizontalPadding(width: w))
                        .frame(maxWidth: IPhoneLayoutMetrics.contentMaxWidth(width: w))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
                .allowsHitTesting(true)
                .onAppear {
                    showBar = false
                }
                .onDisappear {
                    SoundManager.shared.playCompletedSound()
                    presentationMode.wrappedValue.dismiss()
                    showBar = true
                    showSucess = true
                }
            } else if selectedVideo != nil {

                if let selectedVideo {
                    if let url = selectedVideoURL {
                        GeometryReader { geo in
                            let w = geo.size.width
                            let iconSize = min(48, max(36, w * 0.11))
                            ZStack(alignment: .bottom) {
                                HajScoreGlassBackground()
                                VideoPlayer(player: AVPlayer(url: url))
                                    .foregroundColor(Color("Color"))
                                    .edgesIgnoringSafeArea(.all)
                                if showLoading2 {
                                    ZStack {
                                        Color.black.opacity(0.45)
                                            .edgesIgnoringSafeArea(.all)
                                        ProgressView()
                                            .tint(.white)
                                            .scaleEffect(1.2)
                                    }
                                } else {
                                    VStack {
                                        Spacer(minLength: 0)
                                        HStack(spacing: min(14, w * 0.035)) {
                                            Button {
                                                self.selectedVideo = nil
                                                self.selectedVideoURL = nil
                                                self.showBar = true
                                            } label: {
                                                Image(systemName: "xmark.circle.fill")
                                                    .font(.system(size: iconSize))
                                                    .symbolRenderingMode(.palette)
                                                    .foregroundStyle(.white, Color.white.opacity(0.25))
                                            }
                                            .accessibilityLabel("Avbryt och välj annan video")

                                            Button {
                                                viewmodel.uploadVideo(item: selectedVideo, challangeName: title, challangeID: currentID, milestoneContribuation: currentChallangeMilestoneContribuation, completedChallangePoints: currentChallangePoint)
                                            } label: {
                                                Label("Ladda upp", systemImage: "arrow.up.circle.fill")
                                                    .fontWeight(.semibold)
                                                    .minimumScaleFactor(0.85)
                                                    .lineLimit(1)
                                                    .frame(maxWidth: .infinity)
                                            }
                                            .buttonStyle(GlassPrimaryButtonStyle(verticalPadding: IPhoneLayoutMetrics.primaryButtonVerticalPadding(width: w)))
                                        }
                                        .padding(.horizontal, IPhoneLayoutMetrics.horizontalPadding(width: w))
                                        .padding(.top, 10)
                                        .padding(.bottom, max(geo.safeAreaInsets.bottom, 12) + 8)
                                        .frame(maxWidth: .infinity)
                                        .background(
                                            LinearGradient(
                                                colors: [Color.black.opacity(0.78), Color.black.opacity(0)],
                                                startPoint: .bottom,
                                                endPoint: .top
                                            )
                                        )
                                    }
                                }
                            }
                        }
                        .onAppear {
                            self.showBar = false
                        }
                    } else {
                        ZStack {
                            HajScoreGlassBackground()
                            ProgressView()
                                .tint(.white)
                        }
                    }
                }
            } else {
                NavigationStack {
                    ZStack(alignment: .top) {
                        HajScoreGlassBackground()
                        GeometryReader { geo in
                            let w = geo.size.width
                            let hero = IPhoneLayoutMetrics.challengeHeroCircle(width: w)
                            let inner = max(hero - 4, 96)
                            ScrollView {
                                VStack(spacing: min(22, w * 0.055)) {
                                    Text(title)
                                        .customFont(w < 360 ? .title2 : .largeTitle)
                                        .foregroundColor(.white)
                                        .multilineTextAlignment(.center)
                                        .minimumScaleFactor(0.82)
                                    Text("\(currentChallangePoint) poäng")
                                        .customFont(.title3)
                                        .foregroundColor(GlassTheme.accentCyan)

                                    if youtubeURL != nil {
                                        Link(destination: URL(string: youtubeURL!)!) {
                                            ZStack {
                                                Circle()
                                                    .fill(
                                                        LinearGradient(
                                                            colors: [GlassTheme.accentPurple, GlassTheme.accentMagenta],
                                                            startPoint: .topLeading,
                                                            endPoint: .bottomTrailing
                                                        )
                                                    )
                                                    .frame(width: hero, height: hero)
                                                Image("logo")
                                                    .resizable()
                                                    .frame(width: inner, height: inner)
                                                    .padding()
                                            }
                                        }
                                        .accessibilityHint("Öppnar förklaringsvideo")
                                    } else {
                                        Image("logo")
                                            .resizable()
                                            .frame(width: inner, height: inner)
                                            .padding()
                                            .onTapGesture {
                                                showNoVideo = true
                                            }
                                    }

                                    VStack(alignment: .leading, spacing: 10) {
                                        uploadStepRow(number: 1, text: "Se hur utmaningen går till (om video finns).")
                                        uploadStepRow(number: 2, text: "Spela in din egen video i Fotbollsmålet.")
                                        uploadStepRow(number: 3, text: "Välj videon nedan och ladda upp för att få poäng.")
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)

                                    Text(description)
                                        .customFont(.body)
                                        .foregroundColor(.white.opacity(0.92))
                                        .frame(maxWidth: .infinity, alignment: .leading)

                                    PhotosPicker(selection: $selectedVideo, matching: .videos, photoLibrary: .shared()) {
                                        Text("Välj video från biblioteket")
                                            .customFont(.headline)
                                            .minimumScaleFactor(0.88)
                                            .multilineTextAlignment(.center)
                                    }
                                    .buttonStyle(GlassPrimaryButtonStyle(verticalPadding: IPhoneLayoutMetrics.primaryButtonVerticalPadding(width: w)))
                                }
                                .padding(.horizontal, IPhoneLayoutMetrics.glassCardInnerPadding(width: w))
                                .padding(.vertical, min(24, w * 0.06))
                                .glassCard(innerPadding: 0)
                                .padding(.horizontal, max(12, IPhoneLayoutMetrics.horizontalPadding(width: w) - 4))
                                .frame(maxWidth: IPhoneLayoutMetrics.contentMaxWidth(width: w))
                                .frame(maxWidth: .infinity)
                                .padding(.bottom, geo.safeAreaInsets.bottom + 8)
                            }
                        }
                        .alert("Den här utmaningen har ingen förklarningsvideo än. Om inte beskrivningen räcker, kontakta oss på info@hajscore.se eller ge dig på en annan utmaning!", isPresented: $showNoVideo, actions: {
                        })
                        .alert("Uppladdningen misslyckades", isPresented: $viewmodel.showError, actions: {
                            Button("OK", role: .cancel) {}
                        }, message: {
                            Text(viewmodel.uploadErrorMessage)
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
    }

    private func uploadStepRow(number: Int, text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(number)")
                .customFont(.caption)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .frame(width: 26, height: 26)
                .background(
                    Circle()
                        .fill(GlassTheme.accentPurple.opacity(0.55))
                )
            Text(text)
                .customFont(.subheadline)
                .foregroundColor(GlassTheme.secondaryLabel)
                .fixedSize(horizontal: false, vertical: true)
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

typealias DetailedChallengeView = DetailedChallangeView


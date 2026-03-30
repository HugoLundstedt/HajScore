//
//  ExplenationViews.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-07-04.
//

import SwiftUI
import PhotosUI

struct ExplenationViews: View {

    @State private var index = 1
    @Binding var showStartUpView: Bool
    @Binding var showTutorial: Bool

    var body: some View {
        ZStack {
            HajScoreGlassBackground()
            Group {
                switch index {
                case 1:
                    Explenation(index: $index)
                case 2:
                    Explenation2(index: $index, showStartUpView: $showStartUpView)
                case 3:
                    userCreation(index: $index, showStartUpView: $showStartUpView, showTutorial: $showTutorial)
                default:
                    Explenation(index: $index)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

struct ExplenationViews_Previews: PreviewProvider {
    static var previews: some View {
        userCreation(index: .constant(1), showStartUpView: .constant(false), showTutorial: .constant(false))
    }
}

struct Explenation: View {

    @Binding var index: Int

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let logoSize = min(220, max(140, w * 0.52))
            ScrollView {
                VStack(spacing: IPhoneLayoutMetrics.sectionSpacing(width: w)) {
                    Text("Välkommen till HajScore")
                        .foregroundColor(.white)
                        .customFont(w < 360 ? .title2 : .largeTitle)
                        .multilineTextAlignment(.center)
                        .minimumScaleFactor(0.75)

                    Text("Här är en snabb introduktion innan du börjar samla poäng.")
                        .foregroundColor(GlassTheme.secondaryLabel)
                        .customFont(.subheadline)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 8)

                    Image("logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: logoSize, height: logoSize)
                        .shadow(color: GlassTheme.accentPurple.opacity(0.4), radius: 20, y: 10)

                    Text("Ditt konto kan stängas av om du upprepade gånger laddar upp videor som bryter mot reglerna eller inte motsvarar utmaningen.")
                        .foregroundColor(.white.opacity(0.92))
                        .customFont(.body)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 4)

                    Button {
                        index = 2
                    } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [GlassTheme.accentPurple, GlassTheme.accentMagenta],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(height: 54)
                            HStack(spacing: 8) {
                                Text("Nästa")
                                    .customFont(.headline)
                                Image(systemName: "chevron.right")
                            }
                            .foregroundColor(.white)
                            .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .shadow(color: GlassTheme.accentPurple.opacity(0.35), radius: 14, y: 7)
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 8)
                }
                .padding(.horizontal, IPhoneLayoutMetrics.horizontalPadding(width: w))
                .padding(.vertical, 28)
                .padding(.bottom, geo.safeAreaInsets.bottom + 12)
            }
        }
    }
}

struct userCreation: View {

    @StateObject var viewModel = ProfileViewModel()
    @Binding var index: Int
    @Binding var showStartUpView: Bool
    @Binding var showTutorial: Bool
    @State var selectedPhoto: PhotosPickerItem? = nil
    @State private var selectedPhotoData: Data?
    @State private var showError = false
    @State private var showErrorImage = false
    let formatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .none
        return formatter
    }()

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            ZStack {
                if viewModel.loading {
                    ProgressView()
                        .tint(.white)
                } else {
                    ScrollView {
                        VStack(spacing: 20) {
                            Text("Din profil")
                                .customFont(.title2)
                                .foregroundColor(.white)
                            Text("Namn, födelseår och en profilbild.")
                                .foregroundColor(GlassTheme.secondaryLabel)
                                .customFont(.subheadline)
                                .multilineTextAlignment(.center)

                            VStack(alignment: .leading, spacing: 8) {
                                Text("Namn")
                                    .customFont(.subheadline)
                                    .foregroundColor(GlassTheme.secondaryLabel)
                                TextField("Ditt namn", text: $viewModel.name)
                                    .textContentType(.name)
                                    .customTextField(image: Image(systemName: "person"))
                                    .foregroundColor(.black)
                            }
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Födelseår")
                                    .customFont(.subheadline)
                                    .foregroundColor(GlassTheme.secondaryLabel)
                                TextField("ÅÅÅÅ", value: $viewModel.born, formatter: formatter)
                                    .keyboardType(.numberPad)
                                    .customTextField(image: Image(systemName: "pencil"))
                                    .foregroundColor(.black)
                            }

                            HStack(spacing: 16) {
                                PhotosPicker(selection: $selectedPhoto, matching: .any(of: [.images, .not(.livePhotos), .not(.videos)])) {
                                    Text("Välj profilbild")
                                        .customFont(.headline)
                                        .foregroundColor(.black)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 12)
                                        .background(
                                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                                .fill(Color.white)
                                        )
                                }
                                if let selectedPhotoData,
                                   let image = UIImage(data: selectedPhotoData) {
                                    Image(uiImage: image)
                                        .resizable()
                                        .frame(width: 72, height: 72)
                                        .scaledToFill()
                                        .clipShape(Circle())
                                        .overlay(Circle().stroke(Color.white.opacity(0.3), lineWidth: 2))
                                }
                            }

                            Button {
                                if selectedPhoto == nil {
                                    showErrorImage = true
                                } else {
                                    Task { @MainActor in
                                        do {
                                            try await viewModel.addUserBorn()
                                            try await viewModel.addUserName()
                                            guard let selectedPhoto else { throw UserError.failedUpload }
                                            try await viewModel.saveProfileImage(item: selectedPhoto)
                                            showStartUpView = false
                                            showTutorial = true
                                        } catch {
                                            showError = true
                                        }
                                    }
                                }
                            } label: {
                                HStack {
                                    Image(systemName: "arrow.right")
                                    Text("Fortsätt till appen")
                                        .customFont(.headline)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(
                                    LinearGradient(
                                        colors: [GlassTheme.accentPurple, GlassTheme.accentMagenta],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .foregroundColor(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                                .shadow(color: GlassTheme.accentPurple.opacity(0.35), radius: 14, y: 7)
                            }
                            .buttonStyle(.plain)

                            Text("Uppgifterna ska stämma så att scouter kan hitta dig.")
                                .customFont(.caption)
                                .foregroundColor(GlassTheme.secondaryLabel)
                                .multilineTextAlignment(.center)
                        }
                        .padding(IPhoneLayoutMetrics.glassCardInnerPadding(width: w) + 4)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 24, style: .continuous)
                                .strokeBorder(
                                    LinearGradient(
                                        colors: [.white.opacity(0.35), .white.opacity(0.08)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 1
                                )
                        )
                        .padding(.horizontal, IPhoneLayoutMetrics.horizontalPadding(width: w))
                        .padding(.top, geo.safeAreaInsets.top + 12)
                        .padding(.bottom, geo.safeAreaInsets.bottom + 24)
                    }
                    .task {
                        try? await viewModel.loadCurrentUser()
                    }
                    .onChange(of: selectedPhoto) { newItem in
                        Task {
                            if let data = try? await newItem?.loadTransferable(type: Data.self) {
                                selectedPhotoData = data
                            }
                        }
                    }
                    .alert("Kontrollera namn och födelseår (rimligt år, inte för långt namn).", isPresented: $showError, actions: {})
                    .alert("Välj en profilbild för att gå vidare.", isPresented: $showErrorImage, actions: {})
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

struct Explenation2: View {
    @State private var isOn = false
    @Binding var index: Int
    @Binding var showStartUpView: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            VStack(spacing: 0) {
                Text("Regler & villkor")
                    .customFont(.title2)
                    .foregroundColor(.white)
                    .padding(.top, geo.safeAreaInsets.top + 8)
                    .padding(.bottom, 6)

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        ruleBlock(
                            n: 1,
                            text: "Ladda inte upp videor som är onödigt långa. Vid upprepade överträdelser kan du bli avstängd eller få poängavdrag."
                        )
                        ruleBlock(
                            n: 2,
                            text: "Alla videor från ditt konto ska följa utmaningens kriterier. Felaktiga uppladdningar kan leda till avstängning. Rapportera misstänkta videor."
                        )
                        ruleBlock(
                            n: 3,
                            text: "Utmaningar du markerar som klara ska vara gjorda av dig. Att ladda upp någon annans prestation kan ge avstängning."
                        )
                        ruleBlock(
                            n: 4,
                            text: "På nästa steg anger du riktigt namn och födelseår. Felaktiga uppgifter kan leda till avstängning."
                        )
                        ruleBlock(
                            n: 5,
                            text: "Videorna ska vara tydliga så att det går att se att du klarat utmaningen."
                        )

                        Link(destination: URL(string: "https://hajscore.se/wp-content/uploads/sites/1955/2023/09/Integritetspolicy-for-Haj-Score.pdf")!) {
                            Label("Läs integritetspolicy & användaravtal", systemImage: "doc.text.fill")
                                .font(.subheadline.weight(.medium))
                                .foregroundColor(GlassTheme.accentCyan)
                                .padding(.vertical, 8)
                        }
                    }
                    .padding(.horizontal, IPhoneLayoutMetrics.horizontalPadding(width: w))
                    .padding(.bottom, 12)
                }

                VStack(alignment: .leading, spacing: 14) {
                    Toggle(isOn: $isOn) {
                        Text("Jag accepterar reglerna och användaravtalet.")
                            .customFont(.subheadline)
                            .foregroundColor(.white)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .toggleStyle(CheckboxToggleStyle())

                    Button {
                        index = 3
                    } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: isOn
                                            ? [GlassTheme.accentPurple, GlassTheme.accentMagenta]
                                            : [Color.white.opacity(0.25), Color.white.opacity(0.15)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(height: 52)
                            HStack(spacing: 8) {
                                Text("Fortsätt")
                                    .customFont(.headline)
                                Image(systemName: "chevron.right")
                            }
                            .foregroundColor(.white)
                            .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)
                    .disabled(!isOn)
                    .opacity(isOn ? 1 : 0.55)
                }
                .padding(18)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.15), lineWidth: 1)
                )
                .padding(.horizontal, IPhoneLayoutMetrics.horizontalPadding(width: w))
                .padding(.bottom, max(geo.safeAreaInsets.bottom, 12) + 8)
            }
        }
    }

    private func ruleBlock(n: Int, text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(n)")
                .font(.caption.weight(.bold))
                .foregroundColor(.white)
                .frame(width: 28, height: 28)
                .background(Circle().fill(GlassTheme.accentPurple.opacity(0.55)))
            Text(text)
                .customFont(.body)
                .foregroundColor(.white.opacity(0.92))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.white.opacity(0.06))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
        )
    }
}

struct CheckboxToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(alignment: .top, spacing: 12) {

            RoundedRectangle(cornerRadius: 5.0)
                .stroke(Color.white.opacity(0.6), lineWidth: 2)
                .frame(width: 25, height: 25)
                .cornerRadius(5.0)
                .overlay {
                    Image(systemName: configuration.isOn ? "checkmark" : "")
                        .foregroundColor(.white)
                        .font(.caption.weight(.bold))
                }
                .onTapGesture {
                    withAnimation(.spring()) {
                        configuration.isOn.toggle()
                    }
                }

            configuration.label
        }
    }
}

struct CustomTextField: ViewModifier {
    var image: Image
    func body(content: Content) -> some View {
        content
            .padding(15)
            .padding(.leading, 36)
            .background(.white)
            .mask(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(lineWidth: 1).fill(.black.opacity(0.1)))
            .overlay(image.frame(maxWidth: .infinity, alignment: .leading).padding(.leading, 8))
    }
}

extension View {
    func customTextField(image: Image) -> some View {
        modifier(CustomTextField(image: image))
    }
}

struct CustomButton: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(16)
            .padding(.horizontal, 8)
            .background(.white)
            .mask(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .foregroundStyle(.black)
            .shadow(color: .black.opacity(0.3), radius: 20, x: 0, y: 10)
    }
}

extension View {
    func customButton() -> some View {
        modifier(CustomButton())
    }
}

struct LargeButton: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(20)
            .frame(maxWidth: .infinity)
            .background(Color("Color2"))
            .foregroundColor(.white)
            .mask(RoundedRectangle(cornerRadius: 8))
            .shadow(color: Color("Color2").opacity(0.5), radius: 20, x: 0, y: 10)
    }
}

extension View {
    func largeButton() -> some View {
        modifier(LargeButton())
    }
}

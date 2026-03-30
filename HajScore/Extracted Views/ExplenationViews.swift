//
//  ExplenationViews.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-07-04.
//

import SwiftUI
import PhotosUI

struct ExplenationViews: View {
    
    @State var index = 1
    @Binding var showStartUpView: Bool
    @Binding var showTutorial: Bool
    
    var body: some View {
        if index == 1 {
            Explenation(index: $index)
        }
        if index == 2 {
            Explenation2(index: $index, showStartUpView: $showStartUpView)
        }
        if index == 3 {
            userCreation(index: $index, showStartUpView: $showStartUpView, showTutorial: $showTutorial)
        }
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
        VStack {
            Text("Välkommen till Haj Score!")
                .foregroundColor(.white)
                .customFont(.largeTitle)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.3)
                .padding()
            HStack(spacing: 15){
                
                Rectangle()
                .fill(Color("Color1"))
                .frame(height: 1)
                
                Text("")
                
                Rectangle()
                .fill(Color("Color1"))
                .frame(height: 1)
            }
            .padding(.horizontal, 30)
            .padding(.top, 50)
            
            Spacer()
            
            Image("logo")
                .resizable()
                .frame(width: 300, height: 300)
                .offset(y: 30)
            
            HStack(spacing: 15){
                
                Rectangle()
                .fill(Color("Color1"))
                .frame(height: 1)
                
                Text("")
                
                Rectangle()
                .fill(Color("Color1"))
                .frame(height: 1)
            }
            .padding(.horizontal, 30)
            .padding(.top, 50)
            
            
            Text("Ditt konto kommer bli avstängt om du laddar upp felaktiga videos!")
                .foregroundColor(.white)
                .padding()
                .customFont(.headline)
                .minimumScaleFactor(0.6)
            
            Button {
                self.index = 2
            } label: {
                ZStack{
                    Circle()
                        .fill(.white.opacity(0.8))
                        .frame(width: 80, height: 80)
                    Image(systemName: "chevron.right")
                        .resizable()
                        .foregroundColor(Color("Color"))
                        .frame(width: 20, height: 20)
                }
            }

        }
        .padding(50)
        .background(Color("Color"))
            .edgesIgnoringSafeArea(.all)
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
        ZStack {
            Color("Color")
                .edgesIgnoringSafeArea(.all)
            if viewModel.loading == true {
                ProgressView()
            } else {
                VStack(spacing: 24) {
                    Text("Skapa ditt konto")
                        .customFont(.largeTitle)
                        .minimumScaleFactor(0.3)
                    Text("Ange ditt fulla namn och året du föddes.")
                        .foregroundColor(.secondary)
                        .minimumScaleFactor(0.6)
                    VStack(alignment: .leading) {
                        Text("Namn")
                            .customFont(.subheadline)
                            .foregroundColor(.secondary)
                        TextField("", text: $viewModel.name)
                            .customTextField(image: Image(systemName: "person"))
                            .foregroundColor(.black)
                    }
                    VStack(alignment: .leading) {
                        Text("Vilket år är du född?")
                            .customFont(.subheadline)
                            .foregroundColor(.secondary)
                        TextField("", value: $viewModel.born, formatter: formatter)
                            .customTextField(image: Image(systemName: "pencil"))
                            .foregroundColor(.black)
                    }
                    
                    HStack {
                        PhotosPicker(selection: $selectedPhoto, matching: .any(of: [.images, .not(.livePhotos), .not(.videos)])) {
                            Text("Välj en profilbild.")
                                .foregroundColor(.black)
                                .padding()
                                .background {
                                    Rectangle()
                                        .foregroundColor(.white)
                                        .cornerRadius(15)
                                }
                        }
                        if let selectedPhotoData,
                            let image = UIImage(data: selectedPhotoData) {
                         
                            Image(uiImage: image)
                                .resizable()
                                .frame(width: 70, height: 70)
                                .scaledToFill()
                                .clipShape(Circle())
                                .padding(3)
                                .background(Circle().foregroundColor(.black))
                                .shadow(radius: 10)
                        }
                    }
                    
                    Button {
                        if selectedPhoto == nil {
                            showErrorImage.toggle()
                        } else {
                            Task {
                                do {
                                    try await viewModel.addUserBorn()
                                    try await viewModel.addUserName()
                                    guard let selectedPhoto else { throw UserError.failedUpload }
                                    try await viewModel.saveProfileImage(item: selectedPhoto)
                                    self.showStartUpView = false
                                    self.showTutorial = true
                                } catch {
                                    showError.toggle()
                                }
                            }
                        }
                    } label: {
                        HStack {
                            Image(systemName: "arrow.right")
                            Text("Fortsätt")
                                .customFont(.headline)
                        }
                        .largeButton()
                    }
                    
                    HStack {
                        Rectangle().frame(height: 1).opacity(0.1)
                        Text("OBS!").customFont(.subheadline2).foregroundColor(.black.opacity(0.3))
                        Rectangle().frame(height: 1).opacity(0.1)
                    }
                
                    Text("Ljug inte om ditt namn eller älder, då kommer scouter inte veta vem du är!")
                        .customFont(.subheadline)
                        .lineLimit(3)
                        .multilineTextAlignment(.leading)
                        .foregroundColor(.secondary)
                        .minimumScaleFactor(0.6)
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
                .alert("Din ålder eller ditt namn är felformulerat, se till att namnet inte är för långt, välj isånafall ett smeknamn och att ditt födelseår är rimligt.", isPresented: $showError, actions: { })
                .alert("Vänligen välj en profilbild.", isPresented: $showErrorImage, actions: { })

                .padding(30)
                .background(.regularMaterial)
                .mask(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .shadow(color: Color.black.opacity(0.3), radius: 5, x: 0, y: 3)
                .shadow(color: Color.black.opacity(0.3), radius: 30, x: 0, y: 30)
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(.linearGradient(colors: [.white.opacity(0.8), .white.opacity(0.1)], startPoint: .topLeading, endPoint: .bottomTrailing))
                )
            .padding()
            }
        }
    }
}

struct Explenation2: View {
    @State var isOn = false
    @Binding var index: Int
    @Binding var showStartUpView: Bool
    @State var showPolicy = false
    var body: some View {
        ZStack {
            Color("Color").edgesIgnoringSafeArea(.all)
            VStack {
                Text("Haj Score")
                    .customFont(.largeTitle)
                    .foregroundColor(.white)
                    .padding()
                Text("Regler:")
                    .customFont(.title2)
                    .foregroundColor(.white)
                Divider()
                ScrollView {
                    Group {
                        Text("1: Ladda inte upp videos som är onödigt långa, om vi märkar att detta sker kontinueligt på ditt konto så kan du bli avstängd eller få poängavdrag.")
                            .customFont(.body)
                            .foregroundColor(.white)
                            .padding()
                        Divider()
                        Text("2: Alla videos som laddas upp från ditt konto ska matcha utmaningens kriterier. Om du upptäcker att en video du ser av någon annan är felaktig, rapportera den. Uppladdning av felaktiga videoklipp straffas med att kontot kan bli avstängt.")
                            .customFont(.body)
                            .foregroundColor(.white)
                            .padding()
                        Divider()
                        Text("3: Samtliga utmaningar du klarar ska vara gjorda av dig, ännu en gång, rapportera konton som laddar upp videos på någon annan än sig själv. Om detta förekommer kan ditt konto bli avstängt.")
                            .customFont(.body)
                            .foregroundColor(.white)
                            .padding()
                    }
                    Divider()
                    Text("4: Ange ditt riktiga namn och födelseår på nästa slide. Felaktigt födelseår eller namn straffas med avstängning av konto.")
                        .customFont(.body)
                        .foregroundColor(.white)
                        .padding()
                    Divider()
                    Text("5: Kom ihåg att videorna ska vara tydliga och det ska lätt gå att se att du har klarat utmaningen!")
                        .customFont(.body)
                        .foregroundColor(.white)
                        .padding()
                    Divider()
                    Link("Klicka för att visa användaravtalet för Haj Score.", destination: URL(string: "https://hajscore.se/wp-content/uploads/sites/1955/2023/09/Integritetspolicy-for-Haj-Score.pdf")!)

                    Toggle("Jag acceperar samtliga regler inklusive användaravtalet.", isOn: $isOn)
                        .toggleStyle(CheckboxToggleStyle())
                        .foregroundColor(.white)
                        .padding()
                    if isOn {
                        Button {
                            self.index = 3
                        } label: {
                            ZStack{
                                Circle()
                                    .fill(.white.opacity(0.8))
                                    .frame(width: 80, height: 80)
                                Image(systemName: "chevron.right")
                                    .resizable()
                                    .foregroundColor(Color("Color"))
                                    .frame(width: 20, height: 20)
                            }
                        }
                    } else {
                        Circle()
                            .fill(.white.opacity(0.2))
                            .frame(width: 80, height: 80)
                        Image(systemName: "chevron.right")
                            .resizable()
                            .foregroundColor(Color("Color"))
                            .frame(width: 20, height: 20)
                    }
                }
                .padding()
            }
        }
    }
}

struct CheckboxToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack {
 
            RoundedRectangle(cornerRadius: 5.0)
                .stroke(lineWidth: 2)
                .frame(width: 25, height: 25)
                .cornerRadius(5.0)
                .overlay {
                    Image(systemName: configuration.isOn ? "checkmark" : "")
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

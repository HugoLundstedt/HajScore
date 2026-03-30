//
//  AllSettingsDetailedScreens.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-07-24.
//

import SwiftUI
import PhotosUI

struct ChangeNameScreen: View {
    
    @StateObject var viewModel = ProfileViewModel()
    @State var showConfirmationName = false
    @State private var showError = false
    @State private var showSuccess = false
    @Environment(\.presentationMode) var presentationMode: Binding<PresentationMode>
    
    var body: some View {
        ZStack(alignment: .center) {
            Color("Color").edgesIgnoringSafeArea(.all)
            VStack {
                Text("Ändra ditt namn")
                    .customFont(.largeTitle)
                    .foregroundColor(.white)
                
                TextField("", text: $viewModel.name)
                    .customTextField(image: Image(systemName: "pencil.circle"))
                    .foregroundColor(.black)
                Button {
                    self.showConfirmationName = true
                } label: {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10)
                        .fill(
                            LinearGradient(colors: [.red, .red.opacity(0.7)], startPoint: .leading, endPoint: .trailing)
                            )
                        .frame(maxWidth: .infinity, maxHeight: 80)
                        .padding()
                        Text("Ändra namn")
                            .foregroundColor(.white)
                            .customFont(.title3)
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
        .alert("Ditt namn har nu ändrats! Det kan ta någon minut innan det uppdateras i appen..", isPresented: $showSuccess) {
            Button("Okej", action: {
                presentationMode.wrappedValue.dismiss()
            })
        }
        .alert("Formatet på namnet du angav är felaktigt eller så har du dålig uppkoppling, försök igen.", isPresented: $showError) { }
        .alert("Vill du byta namn till \(viewModel.name)", isPresented: $showConfirmationName) {
            Button {
                Task {
                    do {
                        try await viewModel.addUserName()
                        showSuccess = true
                    } catch {
                        showError.toggle()
                    }
                }
            } label: {
                Text("Ändra namn")
            }
            Button("Avbryt", action: {})
        }
    }
}

struct AllSettingsDetailedScreens_Previews: PreviewProvider {
    static var previews: some View {
        ChangeProfileImageScreen()
    }
}

struct ChangeYearBornScreen: View {
    
    @StateObject var viewModel = ProfileViewModel()
    @State private var showSuccess = false
    @Environment(\.presentationMode) var presentationMode: Binding<PresentationMode>
    @State var showConfirmationBorn = false
    @State private var showError = false
    let formatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .none
        return formatter
    }()
    
    var body: some View {
        ZStack(alignment: .center) {
            Color("Color").edgesIgnoringSafeArea(.all)
            VStack {
                Text("Ändra året du föddes")
                    .customFont(.largeTitle)
                    .foregroundColor(.white)
                
                TextField("", value: $viewModel.born, formatter: formatter)
                    .customTextField(image: Image(systemName: "pencil"))
                    .foregroundColor(.black)
                Button {
                    self.showConfirmationBorn = true
                } label: {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10)
                        .fill(
                            LinearGradient(colors: [.red, .red.opacity(0.7)], startPoint: .leading, endPoint: .trailing)
                            )
                        .frame(maxWidth: .infinity, maxHeight: 80)
                        .padding()
                        Text("Ändra födelseår")
                            .foregroundColor(.white)
                            .customFont(.title3)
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
        .alert("Ditt födelseår har nu ändrats! Det kan ta någon minut innan det uppdateras i appen..", isPresented: $showSuccess) {
            Button("Okej", action: {
                presentationMode.wrappedValue.dismiss()
            })
        }
        .alert("Formatet på året du angav är felaktigt eller så har du dålig uppkoppling, försök igen.", isPresented: $showError) { }
        .alert("Vill du ändra ålder till \(String(viewModel.born))", isPresented: $showConfirmationBorn) {
            Button {
                Task {
                    do {
                        try await viewModel.addUserBorn()
                        showSuccess = true
                    } catch {
                        showError.toggle()
                    }
                }
            } label: {
                Text("Ändra födelseår")
            }
            Button("Avbryt", action: {})
        }
    }
}

struct ChangeProfileImageScreen: View {
    
    @StateObject var viewModel = ProfileViewModel()
    @State var showConfirmationImage = false
    @State var showError = false
    @State var selectedPhoto: PhotosPickerItem? = nil
    @State private var selectedPhotoData: Data?
    @State private var showSuccess = false
    @Environment(\.presentationMode) var presentationMode: Binding<PresentationMode>
    
    var body: some View {
        ZStack {
            Color("Color").edgesIgnoringSafeArea(.all)
            VStack {
                Text("Välj en ny profilbild")
                    .customFont(.largeTitle)
                    .foregroundColor(.white)
                HStack {
                    
                    if let selectedPhotoData,
                       let image = UIImage(data: selectedPhotoData) {
                        
                        VStack {
                            Image(uiImage: image)
                                .resizable()
                                .frame(width: 70, height: 70)
                                .scaledToFit()
                                .clipShape(Circle())
                                .padding(3)
                                .background(Circle().foregroundColor(.black))
                                .shadow(radius: 10)
                            Button {
                                showConfirmationImage.toggle()
                            } label: {
                                Text("Ändra profilbild")
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity, maxHeight: 80)
                                    .background {
                                        RoundedRectangle(cornerRadius: 10)
                                        .fill(
                                            LinearGradient(colors: [.red, .red.opacity(0.7)], startPoint: .leading, endPoint: .trailing)
                                            )
                                        .padding()
                                    }
                            }
                            
                        }
                    } else {
                        PhotosPicker(selection: $selectedPhoto, matching: .any(of: [.images, .not(.livePhotos), .not(.videos)])) {
                            Text("Välj en ny profilbild.")
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity, maxHeight: 80)
                                .background {
                                    RoundedRectangle(cornerRadius: 10)
                                    .fill(
                                        LinearGradient(colors: [.red, .red.opacity(0.7)], startPoint: .leading, endPoint: .trailing)
                                        )
                                    .padding()
                                }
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
            .onChange(of: selectedPhoto) { newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self) {
                        selectedPhotoData = data
                    }
                }
            }
            .alert("Vill du ändra profilbild?", isPresented: $showConfirmationImage) {
                Button {
                    Task {
                        do {
                            try await viewModel.saveProfileImage(item: selectedPhoto!)
                            showSuccess = true
                        } catch {
                            showError.toggle()
                        }
                    }
                } label: {
                    Text("Ändra profilbild")
                }
                Button("Avbryt", action: {})
            }
            .alert("Din profilbild har nu ändrats! Det kan ta någon minut innan det uppdateras i appen..", isPresented: $showSuccess) {
                Button("Okej", action: {
                    presentationMode.wrappedValue.dismiss()
                })
            }
            .alert("Fel! Bilden du angivit har fel format eller så uppstod ett nätverksfel.", isPresented: $showError) { }
        }
    }
}

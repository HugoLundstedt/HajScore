//
//  SignInAndSignUpViews.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-07-04.
//

import Foundation
import SwiftUI

struct SigningIn: View {
    
    @Binding var showStartUpView: Bool
    @State var index = 0
    @StateObject var viewModel = SignInViewModel()
    @Binding var showSignInView: Bool
    @State var showAlertForSignUp: Bool = false
    @State var showAlertForLogIn: Bool = false
    
    var body: some View{
        
        GeometryReader{_ in
            
            VStack{
                
                Image("logo")
                .resizable()
                .frame(width: 60, height: 60)
                
                ZStack{
                    
                    SignUP(showSignInView: $showSignInView, showStartUpView: $showStartUpView, index: self.$index, showAlert: $showAlertForSignUp)
                        // changing view order...
                        .zIndex(Double(self.index))
                    
                    Login(showSignInView: $showSignInView, index: self.$index, showAlert: $showAlertForLogIn)

                }
                
                HStack(spacing: 15){
                    
                    Rectangle()
                    .fill(Color("Color1"))
                    .frame(height: 1)
                    
                    Text("ELLER")
                    
                    Rectangle()
                    .fill(Color("Color1"))
                    .frame(height: 1)
                }
                .padding(.horizontal, 30)
                .padding(.top, 50)
                // because login button is moved 25 in y axis and 25 padding = 50
                
                Button(action: {
                        Task {
                            do {
                                try await viewModel.signInApple()
                                showSignInView = false
                            } catch {
                                print(error)
                            }
                        }
                    }, label: {
                        SignInWithAppleButtonViewRepresentable(type: .default, style: .black)
                            .allowsHitTesting(false)
                            .frame(maxWidth: .infinity, minHeight: 80, maxHeight: 100)
                   })
                .padding(30)
            }
            .padding(.vertical)
        }
        .background(Color("Color").edgesIgnoringSafeArea(.all))
    }
}


struct CShape: Shape {
    
    func path(in rect: CGRect) -> Path {
        
        return Path{path in

            // right side curve...
            
            path.move(to: CGPoint(x: rect.width, y: 100))
            path.addLine(to: CGPoint(x: rect.width, y: rect.height))
            path.addLine(to: CGPoint(x: 0, y: rect.height))
            path.addLine(to: CGPoint(x: 0, y: 0))
            
        }
    }
}


struct CShape1: Shape {
    
    func path(in rect: CGRect) -> Path {
        
        return Path{path in

            // left side curve...
            
            path.move(to: CGPoint(x: 0, y: 100))
            path.addLine(to: CGPoint(x: 0, y: rect.height))
            path.addLine(to: CGPoint(x: rect.width, y: rect.height))
            path.addLine(to: CGPoint(x: rect.width, y: 0))
            
        }
    }
}

struct SignUP: View {
    
    @StateObject var viewModel = SignInViewModel()
    @Binding var showSignInView: Bool
    @Binding var showStartUpView: Bool
    @Binding var index : Int
    @Binding var showAlert: Bool
    @State var loading = false
    @State var showPassword = false
    
    var body: some View{
        ZStack(alignment: .bottom) {
            if loading == true {
                ProgressView()
            } else {
                
                VStack{
                    
                    HStack{
                        
                        Spacer(minLength: 0)
                        
                        VStack(spacing: 10){
                            
                            Text("SignUp")
                                .foregroundColor(self.index == 1 ? .white : .gray)
                                .customFont(.title)
                                .fontWeight(.bold)
                            
                            Capsule()
                                .fill(self.index == 1 ? Color.blue : Color.clear)
                                .frame(width: 100, height: 5)
                        }
                    }
                    .padding(.top, 30)// for top curve...
                    
                    VStack{
                        
                        HStack(spacing: 15){
                            
                            Image(systemName: "envelope.fill")
                            .foregroundColor(Color("Color1"))
                            
                            TextField("Email Address", text: $viewModel.email)
                        }
                        
                        Divider().background(Color.white.opacity(0.5))
                    }
                    .padding(.horizontal)
                    .padding(.top, 40)
                    
                    VStack{
                        
                        HStack(spacing: 15){
                            
                            Image(systemName: "eye.slash.fill")
                            .foregroundColor(Color("Color1"))
                            .onTapGesture {
                                showPassword.toggle()
                            }
                            if showPassword == true {
                                TextField("Lösenord", text: $viewModel.password)
                            } else {
                                SecureField("Lösenord", text: $viewModel.password)
                            }
                        }
                        
                        Divider().background(Color.white.opacity(0.5))
                    }
                    .padding(.horizontal)
                    .padding(.top, 30)
                    
                    // replacing forget password with reenter password...
                    // so same height will be maintained...
                    
                    VStack{
                        
                        HStack(spacing: 15){
                            
                            Image(systemName: "circle.fill")
                            .foregroundColor(Color("Color1"))
                            Image(systemName: "circle.fill")
                            .foregroundColor(Color("Color1"))
                            Image(systemName: "circle.fill")
                            .foregroundColor(Color("Color1"))
                        }
                        
                        Divider().background(Color.white.opacity(0.5))
                    }
                    .padding(.horizontal)
                    .padding(.top, 30)
                }
                .padding()
                // bottom padding...
                .padding(.bottom, 65)
                .background(Color("Color2"))
                .clipShape(CShape1())
                // clipping the content shape also for tap gesture...
                .contentShape(CShape1())
                // shadow...
                .shadow(color: Color.black.opacity(0.3), radius: 5, x: 0, y: -5)
                .onTapGesture {
                
                    self.index = 1
                        
                }
                .cornerRadius(35)
                .padding(.horizontal,20)
                
                // Button...
                
                Button(action: {
                    Task {
                        do {
                            self.loading = true
                            try await viewModel.signUpUser()
                            self.loading = false
                            showSignInView = false
                            showStartUpView = true
                        }
                        catch {
                            showAlert.toggle()
                            self.loading = false
                        }
                    }
                }) {
                    
                    Text("Skapa konto")
                        .foregroundColor(.white)
                        .fontWeight(.bold)
                        .padding(.vertical)
                        .padding(.horizontal, 50)
                        .background(Color("Color1"))
                        .clipShape(Capsule())
                        // shadow...
                        .shadow(color: Color.white.opacity(0.1), radius: 5, x: 0, y: 5)
                    }
                // moving view down..
                .offset(y: 25)
                // hiding view when its in background...
                // only button...
                .opacity(self.index == 1 ? 1 : 0)
            }

        }
        .alert("Försök igen! Mailen eller lösenordet är fel formulerat!", isPresented: $showAlert) { }
    }
}

struct Login: View {
    
    @StateObject var viewModel = SignInViewModel()
    @Binding var showSignInView: Bool
    @Binding var index : Int
    @State var showFail = false
    @State var showSuccess = false
    @Binding var showAlert: Bool
    @State var loading = false
    @State var showPassword = false
    
    var body: some View{
        
        ZStack(alignment: .bottom) {
            if loading == true {
                ProgressView()
            } else {
                VStack{
                    
                    HStack{
                        
                        VStack(spacing: 10){
                            
                            Text("LogIn")
                                .foregroundColor(self.index == 0 ? .white : .gray)
                                .customFont(.title)
                                .fontWeight(.bold)
                            
                            Capsule()
                                .fill(self.index == 0 ? Color.blue : Color.clear)
                                .frame(width: 100, height: 5)
                        }
                        
                        Spacer(minLength: 0)
                    }
                    .padding(.top, 30)// for top curve...
                    
                    VStack{
                        
                        HStack(spacing: 15){
                            
                            Image(systemName: "envelope.fill")
                            .foregroundColor(Color("Color1"))
                            
                            TextField("Email Address", text: $viewModel.email)
                        }
                        
                        Divider().background(Color.white.opacity(0.5))
                    }
                    .padding(.horizontal)
                    .padding(.top, 40)
                    
                    VStack{
                        
                        HStack(spacing: 15){
                            
                            Image(systemName: "eye.slash.fill")
                            .foregroundColor(Color("Color1"))
                            .onTapGesture {
                                showPassword.toggle()
                            }
                            if showPassword == true {
                                TextField("Lösenord", text: $viewModel.password)
                            } else {
                                SecureField("Lösenord", text: $viewModel.password)
                            }
                        }
                        
                        Divider().background(Color.white.opacity(0.5))
                    }
                    .padding(.horizontal)
                    .padding(.top, 30)
                    
                    HStack{
                        
                        Spacer(minLength: 0)
                        
                        Button(action: {
                            
                        }) {
                            
                            NavigationLink {
                                NewPasswordView()
                            } label: {
                                Text("Glömt ditt lösenord?")
                                    .foregroundColor(.white.opacity(0.6))
                            }


                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 30)
                }
                .padding()
                // bottom padding...
                .padding(.bottom, 65)
                .background(Color("Color2"))
                .clipShape(CShape())
                .contentShape(CShape())
                .shadow(color: Color.black.opacity(0.3), radius: 5, x: 0, y: -5)
                .onTapGesture {
                
                    self.index = 0
                        
                }
                .cornerRadius(35)
                .padding(.horizontal,20)
                
                // Button...
                    Button(action: {
                        Task {
                            do {
                                self.loading = true
                                try await viewModel.signIn()
                                self.loading = false
                                showSignInView = false
                            } catch {
                                showAlert.toggle()
                                self.loading = false
                            }
                        }
                    }) {
                        
                        Text("Logga in")
                            .foregroundColor(.white)
                            .fontWeight(.bold)
                            .padding(.vertical)
                            .padding(.horizontal, 50)
                            .background(Color("Color1"))
                            .clipShape(Capsule())
                            // shadow...
                            .shadow(color: Color.white.opacity(0.1), radius: 5, x: 0, y: 5)
                    }
                // moving view down..
                .offset(y: 25)
                .opacity(self.index == 0 ? 1 : 0)
            }
        }
        .alert("Ett mail för att ändra ditt lösenord har skickats till \(viewModel.email) om mailen var anslutet till ett existerande konto.", isPresented: $showSuccess) { }
        .alert("Vänligen ange din mail i mail fältet ovanför för att skapa ett nytt lösenord.", isPresented: $showFail) { }
        .alert("Emailen eller lösenordet är felaktigt, vänligen försök igen eller byt lösenord", isPresented: $showAlert) { }
    }
}

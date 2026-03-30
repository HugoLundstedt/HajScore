//
//  SignInAndSignUpViews.swift
//  HajScore
//

import SwiftUI

private enum AuthMode: Int, CaseIterable {
    case login
    case register

    var title: String {
        switch self {
        case .login: return "Logga in"
        case .register: return "Skapa konto"
        }
    }
}

struct SigningIn: View {

    @Binding var showStartUpView: Bool
    @Binding var showSignInView: Bool

    @StateObject private var viewModel = SignInViewModel()
    @State private var authMode: AuthMode = .login
    @State private var confirmPassword = ""
    @State private var showPassword = false
    @State private var showConfirmPassword = false
    @State private var showSignUpAlert = false
    @State private var showLogInAlert = false
    @State private var showPasswordMismatch = false
    @FocusState private var focusedField: Field?

    private enum Field: Hashable {
        case email, password, confirm
    }

    var body: some View {
        ZStack {
            HajScoreGlassBackground()

            GeometryReader { geo in
                let w = geo.size.width
                ScrollView {
                    VStack(spacing: IPhoneLayoutMetrics.sectionSpacing(width: w)) {
                        header(width: w)

                        authSegmentPicker(width: w)
                            .padding(.horizontal, 4)

                    VStack(alignment: .leading, spacing: min(18, w * 0.045)) {
                        labeledFieldSimple(
                            title: "E-post",
                            icon: "envelope.fill",
                            content: {
                                TextField("din@mail.se", text: $viewModel.email)
                                    .textContentType(.emailAddress)
                                    .keyboardType(.emailAddress)
                                    .textInputAutocapitalization(.never)
                                    .autocorrectionDisabled()
                                    .foregroundColor(.white)
                                    .focused($focusedField, equals: .email)
                            }
                        )

                        labeledField(
                            title: "Lösenord",
                            icon: "lock.fill",
                            content: {
                                Group {
                                    if showPassword {
                                        TextField("Lösenord", text: $viewModel.password)
                                    } else {
                                        SecureField("Lösenord", text: $viewModel.password)
                                    }
                                }
                                .textContentType(authMode == .register ? .newPassword : .password)
                                .foregroundColor(.white)
                                .focused($focusedField, equals: .password)
                            },
                            trailing: {
                                Button {
                                    showPassword.toggle()
                                } label: {
                                    Image(systemName: showPassword ? "eye.fill" : "eye.slash.fill")
                                        .foregroundColor(GlassTheme.secondaryLabel)
                                }
                            }
                        )

                        if authMode == .register {
                            labeledField(
                                title: "Upprepa lösenord",
                                icon: "lock.rotation",
                                content: {
                                    Group {
                                        if showConfirmPassword {
                                            TextField("Samma som ovan", text: $confirmPassword)
                                        } else {
                                            SecureField("Samma som ovan", text: $confirmPassword)
                                        }
                                    }
                                    .foregroundColor(.white)
                                    .focused($focusedField, equals: .confirm)
                                },
                                trailing: {
                                    Button {
                                        showConfirmPassword.toggle()
                                    } label: {
                                        Image(systemName: showConfirmPassword ? "eye.fill" : "eye.slash.fill")
                                            .foregroundColor(GlassTheme.secondaryLabel)
                                    }
                                }
                            )
                        }

                        if authMode == .login {
                            HStack {
                                Spacer()
                                NavigationLink {
                                    NewPasswordView()
                                } label: {
                                    Text("Glömt lösenord?")
                                        .customFont(.subheadline)
                                        .foregroundColor(GlassTheme.secondaryLabel)
                                }
                            }
                        }

                        primaryActionButton(width: w)
                    }
                    .glassCard(innerPadding: IPhoneLayoutMetrics.glassCardInnerPadding(width: w))

                    orDivider

                    appleSignInSection(width: w)

                    Text("Genom att fortsätta godkänner du våra villkor och hur vi hanterar dina uppgifter.")
                        .customFont(.caption)
                        .foregroundColor(GlassTheme.secondaryLabel)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 8)
                }
                .frame(maxWidth: IPhoneLayoutMetrics.contentMaxWidth(width: w))
                .frame(maxWidth: .infinity)
                .padding(.horizontal, IPhoneLayoutMetrics.horizontalPadding(width: w))
                .padding(.top, 12)
                .padding(.bottom, IPhoneLayoutMetrics.scrollBottomInset(width: w))
                }
                .scrollDismissesKeyboard(.interactively)
            }

            if viewModel.loading {
                ZStack {
                    Color.black.opacity(0.35)
                        .ignoresSafeArea()
                    ProgressView()
                        .tint(.white)
                        .scaleEffect(1.2)
                }
            }
        }
        .onChange(of: authMode) { _ in
            confirmPassword = ""
        }
        .alert("Kunde inte skapa konto", isPresented: $showSignUpAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Kontrollera e-post och lösenord (minst 6 tecken) och försök igen.")
        }
        .alert("Inloggning misslyckades", isPresented: $showLogInAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("E-post eller lösenord stämmer inte. Försök igen eller återställ lösenord.")
        }
        .alert("Lösenorden matchar inte", isPresented: $showPasswordMismatch) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Skriv samma lösenord i båda fälten.")
        }
    }

    private func header(width: CGFloat) -> some View {
        let side = IPhoneLayoutMetrics.logoSide(width: width)
        return VStack(spacing: min(10, width * 0.025)) {
            Image("logo")
                .resizable()
                .scaledToFit()
                .frame(width: side, height: side)
                .shadow(color: GlassTheme.accentPurple.opacity(0.5), radius: 16, y: 4)

            Text("Välkommen till HajScore")
                .customFont(width < 360 ? .title3 : .title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.85)

            Text("Logga in eller skapa konto för att spara poäng och ladda upp videor.")
                .customFont(.subheadline)
                .foregroundColor(GlassTheme.secondaryLabel)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.9)
        }
    }

    private func authSegmentPicker(width: CGFloat) -> some View {
        HStack(spacing: 0) {
            ForEach(AuthMode.allCases, id: \.rawValue) { mode in
                Button {
                    withAnimation(.easeInOut(duration: 0.22)) {
                        authMode = mode
                    }
                } label: {
                    Text(mode.title)
                        .customFont(width < 360 ? .subheadline : .headline)
                        .minimumScaleFactor(0.78)
                        .lineLimit(1)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, width < 360 ? 10 : 12)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(authMode == mode ? Color.white.opacity(0.14) : Color.clear)
                        )
                        .foregroundColor(authMode == mode ? .white : GlassTheme.secondaryLabel)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
        )
    }

    private func labeledFieldSimple<Content: View>(
        title: String,
        icon: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        labeledField(title: title, icon: icon, content: content) { EmptyView() }
    }

    private func labeledField<Content: View, Trailing: View>(
        title: String,
        icon: String,
        @ViewBuilder content: () -> Content,
        @ViewBuilder trailing: () -> Trailing
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title.uppercased())
                .customFont(.caption2)
                .foregroundColor(GlassTheme.secondaryLabel)

            HStack(spacing: 12) {
                Image(systemName: icon)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [GlassTheme.accentPurple, GlassTheme.accentMagenta],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 22)

                content()
                    .frame(maxWidth: .infinity, alignment: .leading)

                trailing()
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.white.opacity(0.06))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.1), lineWidth: 1)
            )
        }
    }

    private func primaryActionButton(width: CGFloat) -> some View {
        Button {
            Task { @MainActor in
                switch authMode {
                case .login:
                    do {
                        try await viewModel.signIn()
                        showSignInView = false
                    } catch {
                        showLogInAlert = true
                    }
                case .register:
                    guard viewModel.password == confirmPassword else {
                        showPasswordMismatch = true
                        return
                    }
                    do {
                        try await viewModel.signUpUser()
                        showSignInView = false
                        try await Task.sleep(nanoseconds: 450_000_000)
                        showStartUpView = true
                    } catch {
                        showSignUpAlert = true
                    }
                }
            }
        } label: {
            Text(authMode == .login ? "Logga in" : "Skapa konto")
        }
        .buttonStyle(GlassPrimaryButtonStyle(verticalPadding: IPhoneLayoutMetrics.primaryButtonVerticalPadding(width: width)))
        .padding(.top, 4)
    }

    private var orDivider: some View {
        HStack(spacing: 14) {
            Rectangle()
                .fill(Color.white.opacity(0.2))
                .frame(height: 1)
            Text("eller")
                .customFont(.subheadline)
                .foregroundColor(GlassTheme.secondaryLabel)
            Rectangle()
                .fill(Color.white.opacity(0.2))
                .frame(height: 1)
        }
    }

    private func appleSignInSection(width: CGFloat) -> some View {
        let h = max(48, min(54, width * 0.132))
        return Button {
            Task {
                do {
                    try await viewModel.signInApple()
                    showSignInView = false
                } catch {
                    AppLogger.auth.error("Apple sign in failed in UI: \(error.localizedDescription, privacy: .public)")
                }
            }
        } label: {
            SignInWithAppleButtonViewRepresentable(type: .signIn, style: .whiteOutline)
                .allowsHitTesting(false)
                .frame(maxWidth: .infinity)
                .frame(height: h)
        }
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

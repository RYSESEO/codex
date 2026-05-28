import SwiftUI
import AuthenticationServices
import SwiftData

struct LoginView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var viewModel: AuthViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 32) {
                    headerSection
                    formSection
                    dividerSection
                    appleSignInSection
                    toggleSection
                }
                .padding(24)
            }
            .navigationBarHidden(true)
            .alert("Error", isPresented: $viewModel.showError) {
                Button("OK") {}
            } message: {
                Text(viewModel.errorMessage)
            }
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(spacing: 12) {
            Image(systemName: "brain.head.profile")
                .font(.system(size: 64))
                .foregroundStyle(.accent)
                .padding(.top, 40)

            Text("CodexLearn")
                .font(.largeTitle.bold())

            Text(viewModel.isSignUp ? "Create your account" : "Welcome back")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Form

    private var formSection: some View {
        VStack(spacing: 16) {
            if viewModel.isSignUp {
                TextField("Display Name", text: $viewModel.displayName)
                    .textFieldStyle(.roundedBorder)
                    .textContentType(.name)
                    .autocorrectionDisabled()
            }

            TextField("Email", text: $viewModel.email)
                .textFieldStyle(.roundedBorder)
                .textContentType(.emailAddress)
                .keyboardType(.emailAddress)
                .autocapitalization(.none)
                .autocorrectionDisabled()

            SecureField("Password", text: $viewModel.password)
                .textFieldStyle(.roundedBorder)
                .textContentType(viewModel.isSignUp ? .newPassword : .password)

            Button {
                Task {
                    if viewModel.isSignUp {
                        await viewModel.signUp(modelContext: modelContext)
                    } else {
                        await viewModel.signIn(modelContext: modelContext)
                    }
                }
            } label: {
                Group {
                    if viewModel.isLoading {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Text(viewModel.isSignUp ? "Create Account" : "Sign In")
                    }
                }
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding()
                .background(viewModel.isFormValid ? Color.accentColor : Color.gray)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .disabled(!viewModel.isFormValid || viewModel.isLoading)
        }
    }

    // MARK: - Divider

    private var dividerSection: some View {
        HStack {
            Rectangle().frame(height: 1).foregroundStyle(.quaternary)
            Text("or").font(.caption).foregroundStyle(.secondary)
            Rectangle().frame(height: 1).foregroundStyle(.quaternary)
        }
    }

    // MARK: - Apple Sign In

    private var appleSignInSection: some View {
        SignInWithAppleButton(.signIn) { request in
            request.requestedScopes = [.fullName, .email]
        } onCompletion: { result in
            AuthService.shared.handleSignInWithApple(
                result: result,
                modelContext: modelContext
            )
        }
        .signInWithAppleButtonStyle(.black)
        .frame(height: 50)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Toggle

    private var toggleSection: some View {
        Button {
            withAnimation { viewModel.isSignUp.toggle() }
        } label: {
            Text(viewModel.isSignUp ? "Already have an account? Sign In" : "Don't have an account? Sign Up")
                .font(.subheadline)
                .foregroundStyle(.accent)
        }
    }
}

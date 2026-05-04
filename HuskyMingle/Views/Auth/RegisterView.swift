import SwiftUI

struct RegisterView: View {
    @EnvironmentObject var auth: AuthService
    @Environment(\.dismiss) var dismiss

    @State private var name = ""
    @State private var username = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showVerify = false
    @State private var pendingUserId = ""
    @State private var pendingEmail = ""

    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)
    private let gold = Color(red: 255/255, green: 215/255, blue: 0)

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    VStack(spacing: 8) {
                        Text("Create Account")
                            .font(.system(size: 26, weight: .bold))
                            .foregroundColor(huskyRed)
                        Text("Join the Northeastern community")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 20)

                    VStack(spacing: 14) {
                        formField("Full Name", systemImage: "person", text: $name, contentType: .name)
                        formField("Username", systemImage: "at", text: $username, contentType: .username)
                        formField("NEU Email", systemImage: "envelope", text: $email,
                                  contentType: .emailAddress, keyboard: .emailAddress)
                        secureField("Password", systemImage: "lock", text: $password, contentType: .newPassword)
                        secureField("Confirm Password", systemImage: "lock.shield", text: $confirmPassword, contentType: .newPassword)
                    }
                    .padding(.horizontal)

                    if let error = errorMessage {
                        Text(error)
                            .font(.caption)
                            .foregroundColor(.red)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }

                    Button {
                        Task { await registerTapped() }
                    } label: {
                        if isLoading {
                            ProgressView().tint(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                        } else {
                            Text("Create Account")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                        }
                    }
                    .background(huskyRed)
                    .cornerRadius(14)
                    .disabled(isLoading || !isFormValid)
                    .padding(.horizontal)

                    Button { dismiss() } label: {
                        HStack(spacing: 4) {
                            Text("Already have an account?")
                                .foregroundColor(.secondary)
                            Text("Sign In")
                                .foregroundColor(huskyRed)
                                .fontWeight(.semibold)
                        }
                        .font(.subheadline)
                    }

                    Spacer(minLength: 40)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(huskyRed)
                }
            }
            .sheet(isPresented: $showVerify) {
                VerifyEmailView(userId: pendingUserId, email: pendingEmail)
            }
        }
    }

    private var isFormValid: Bool {
        !name.isEmpty && !username.isEmpty && !email.isEmpty &&
        !password.isEmpty && password == confirmPassword && password.count >= 6
    }

    @ViewBuilder
    private func formField(_ placeholder: String, systemImage: String, text: Binding<String>,
                           contentType: UITextContentType? = nil, keyboard: UIKeyboardType = .default) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(placeholder, systemImage: systemImage)
                .font(.caption)
                .foregroundColor(.secondary)
            TextField(placeholder, text: text)
                .textContentType(contentType)
                .keyboardType(keyboard)
                .autocapitalization(keyboard == .emailAddress ? .none : (placeholder == "Username" ? .none : .words))
                .autocorrectionDisabled()
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
        }
    }

    @ViewBuilder
    private func secureField(_ placeholder: String, systemImage: String, text: Binding<String>,
                              contentType: UITextContentType? = nil) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(placeholder, systemImage: systemImage)
                .font(.caption)
                .foregroundColor(.secondary)
            SecureField(placeholder, text: text)
                .textContentType(contentType)
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
        }
    }

    private func registerTapped() async {
        guard isFormValid else {
            if password != confirmPassword {
                errorMessage = "Passwords do not match."
            } else if password.count < 6 {
                errorMessage = "Password must be at least 6 characters."
            }
            return
        }
        isLoading = true
        errorMessage = nil
        do {
            let result = try await auth.register(email: email, password: password, username: username, name: name)
            pendingUserId = result.userId
            pendingEmail = result.email
            showVerify = true
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}

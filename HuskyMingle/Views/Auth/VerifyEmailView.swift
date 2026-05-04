import SwiftUI

struct VerifyEmailView: View {
    @EnvironmentObject var auth: AuthService
    @Environment(\.dismiss) var dismiss

    let userId: String
    let email: String

    @State private var code = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var didVerify = false

    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)
    private let gold = Color(red: 255/255, green: 215/255, blue: 0)

    var body: some View {
        NavigationStack {
            VStack(spacing: 32) {
                Spacer()

                VStack(spacing: 12) {
                    Image(systemName: "envelope.badge.fill")
                        .font(.system(size: 56))
                        .foregroundColor(huskyRed)
                    Text("Verify Your Email")
                        .font(.title2.bold())
                    Text("We sent a 6-digit code to\n**\(email)**")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Label("Verification Code", systemImage: "number")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    TextField("123456", text: $code)
                        .keyboardType(.numberPad)
                        .font(.system(size: 24, weight: .semibold, design: .monospaced))
                        .multilineTextAlignment(.center)
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                        .onChange(of: code) { _, newValue in
                            if newValue.count > 6 {
                                code = String(newValue.prefix(6))
                            }
                        }
                }
                .padding(.horizontal, 32)

                if let error = errorMessage {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }

                Button {
                    Task { await verifyTapped() }
                } label: {
                    if isLoading {
                        ProgressView().tint(.white)
                            .frame(maxWidth: .infinity).padding()
                    } else {
                        Text("Verify Email")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity).padding()
                    }
                }
                .background(huskyRed)
                .cornerRadius(14)
                .disabled(isLoading || code.count < 4)
                .padding(.horizontal, 32)

                Text("Didn't receive a code? Check your spam folder.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)

                Spacer()
            }
            .navigationTitle("Email Verification")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(huskyRed)
                }
            }
        }
    }

    private func verifyTapped() async {
        isLoading = true
        errorMessage = nil
        do {
            try await auth.verifyEmail(userId: userId, code: code)
            // After verification, need onboarding
            auth.needsOnboarding = true
            auth.isLoggedIn = true
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}

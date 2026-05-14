import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var auth: AuthService
    @Environment(\.dismiss) var dismiss
    @State private var showLogoutConfirm = false
    @State private var biometricEnabled: Bool = BiometricSettings.isEnabled

    private let huskyRed = Color.huskyRed
    private let bio = BiometricService.shared

    var body: some View {
        NavigationStack {
            List {
                Section("Account") {
                    settingsRow(icon: "person.circle.fill", title: "Edit Profile", color: huskyRed) {}
                    settingsRow(icon: "bell.badge.fill", title: "Notifications", color: .orange) {}
                    settingsRow(icon: "lock.shield.fill", title: "Privacy", color: .blue) {}
                }

                Section("Preferences") {
                    settingsRow(icon: "paintbrush.fill", title: "Appearance", color: .purple) {}
                    settingsRow(icon: "globe", title: "Language", color: .green) {}
                    settingsRow(icon: "accessibility", title: "Accessibility", color: .teal) {}
                }

                if bio.isAvailable {
                    Section("Security") {
                        Toggle(isOn: $biometricEnabled) {
                            HStack(spacing: AppTheme.Spacing.sm) {
                                Image(systemName: bio.systemImage)
                                    .foregroundColor(.white)
                                    .frame(width: 28, height: 28)
                                    .background(AppTheme.Colors.primary)
                                    .cornerRadius(6)
                                Text("Require \(bio.displayName)")
                            }
                        }
                        .onChange(of: biometricEnabled) { _, newValue in
                            BiometricSettings.isEnabled = newValue
                            HapticService.trigger(newValue ? .success : .selection)
                        }
                    }
                }

                Section("About") {
                    settingsRow(icon: "questionmark.circle.fill", title: "Help & Support", color: .gray) {}
                    settingsRow(icon: "doc.text.fill", title: "Terms of Service", color: .gray) {}
                    settingsRow(icon: "hand.raised.fill", title: "Privacy Policy", color: .gray) {}
                    HStack {
                        Label("Version", systemImage: "info.circle.fill")
                            .foregroundColor(.secondary)
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                            .font(.subheadline)
                    }
                }

                Section {
                    Button(role: .destructive) {
                        showLogoutConfirm = true
                    } label: {
                        HStack {
                            Image(systemName: "rectangle.portrait.and.arrow.right.fill")
                            Text("Sign Out")
                        }
                        .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") { dismiss() }.foregroundColor(huskyRed)
                }
            }
            .confirmationDialog("Sign Out", isPresented: $showLogoutConfirm) {
                Button("Sign Out", role: .destructive) { auth.logout() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Are you sure you want to sign out?")
            }
        }
    }

    @ViewBuilder
    private func settingsRow(icon: String, title: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(.white)
                    .frame(width: 28, height: 28)
                    .background(color)
                    .cornerRadius(6)
                Text(title)
                    .foregroundColor(.primary)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
}

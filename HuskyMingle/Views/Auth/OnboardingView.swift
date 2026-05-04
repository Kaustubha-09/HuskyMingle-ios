import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var auth: AuthService

    @State private var step = 0
    @State private var selectedInterests: Set<String> = []
    @State private var selectedSkills: Set<String> = []
    @State private var selectedLanguages: Set<String> = []
    @State private var isLoading = false
    @State private var errorMessage: String?

    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)
    private let gold = Color(red: 255/255, green: 215/255, blue: 0)

    private let interestOptions = [
        "Machine Learning", "Web Dev", "Mobile Apps", "Data Science",
        "Cybersecurity", "Robotics", "Game Dev", "Cloud Computing",
        "Blockchain", "AR/VR", "Design", "Research",
        "Startups", "Open Source", "Competitive Coding", "Networking"
    ]

    private let skillOptions = [
        "Swift", "Python", "JavaScript", "TypeScript", "Java", "C++",
        "React", "Node.js", "SwiftUI", "Flutter", "Kotlin", "Go",
        "SQL", "Docker", "AWS", "Git", "Figma", "TensorFlow"
    ]

    private let languageOptions = [
        "English", "Spanish", "Mandarin", "Hindi", "French", "Arabic",
        "Portuguese", "Bengali", "Russian", "Japanese", "Korean", "German",
        "Italian", "Turkish", "Vietnamese", "Tamil"
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Progress
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Rectangle().fill(Color(.systemGray5)).frame(height: 4)
                        Rectangle()
                            .fill(huskyRed)
                            .frame(width: geo.size.width * CGFloat(step + 1) / 3, height: 4)
                            .animation(.easeInOut, value: step)
                    }
                }
                .frame(height: 4)
                .padding(.horizontal)

                TabView(selection: $step) {
                    onboardingStep(
                        title: "What are you into?",
                        subtitle: "Select your interests to find like-minded Huskies",
                        options: interestOptions,
                        selected: $selectedInterests
                    ).tag(0)

                    onboardingStep(
                        title: "Your Skills",
                        subtitle: "Share your technical and creative skills",
                        options: skillOptions,
                        selected: $selectedSkills
                    ).tag(1)

                    onboardingStep(
                        title: "Languages",
                        subtitle: "What languages do you speak?",
                        options: languageOptions,
                        selected: $selectedLanguages
                    ).tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                // Error
                if let error = errorMessage {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                        .padding(.horizontal)
                }

                // Navigation buttons
                HStack(spacing: 16) {
                    if step > 0 {
                        Button("Back") { withAnimation { step -= 1 } }
                            .foregroundColor(huskyRed)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(huskyRed, lineWidth: 1.5))
                    }

                    Button {
                        if step < 2 {
                            withAnimation { step += 1 }
                        } else {
                            Task { await finishOnboarding() }
                        }
                    } label: {
                        if isLoading {
                            ProgressView().tint(.white).frame(maxWidth: .infinity).padding()
                        } else {
                            Text(step < 2 ? "Next" : "Get Started")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                        }
                    }
                    .background(huskyRed)
                    .cornerRadius(14)
                    .disabled(isLoading)
                }
                .padding([.horizontal, .bottom])
            }
            .navigationTitle("Set Up Your Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Skip") { skipOnboarding() }
                        .foregroundColor(.secondary)
                }
            }
        }
    }

    @ViewBuilder
    private func onboardingStep(
        title: String,
        subtitle: String,
        options: [String],
        selected: Binding<Set<String>>
    ) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(title)
                        .font(.title2.bold())
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal)
                .padding(.top, 24)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(options, id: \.self) { option in
                        let isSelected = selected.wrappedValue.contains(option)
                        Button {
                            if isSelected {
                                selected.wrappedValue.remove(option)
                            } else {
                                selected.wrappedValue.insert(option)
                            }
                        } label: {
                            Text(option)
                                .font(.subheadline)
                                .fontWeight(isSelected ? .semibold : .regular)
                                .foregroundColor(isSelected ? .white : .primary)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 10)
                                .frame(maxWidth: .infinity)
                                .background(isSelected ? huskyRed : Color(.systemGray6))
                                .cornerRadius(10)
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 20)
            }
        }
    }

    private func skipOnboarding() {
        auth.needsOnboarding = false
        auth.isLoggedIn = true
    }

    private func finishOnboarding() async {
        isLoading = true
        errorMessage = nil
        do {
            try await auth.completeOnboarding(
                interests: Array(selectedInterests),
                skills: Array(selectedSkills),
                languages: Array(selectedLanguages)
            )
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}

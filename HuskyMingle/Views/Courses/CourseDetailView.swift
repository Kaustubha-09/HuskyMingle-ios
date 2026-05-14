import SwiftUI

struct CourseDetailView: View {
    let course: NEUCourse
    @AppStorage("hm_enrolled_courses") private var enrolledRaw: String = ""

    private var enrolledCourses: Set<String> {
        get { Set(enrolledRaw.split(separator: ",").map(String.init)) }
    }

    private var isEnrolled: Bool {
        enrolledCourses.contains(course.code)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                header
                Divider().padding(.vertical, AppTheme.Spacing.xs)
                enrollSection
                Divider().padding(.vertical, AppTheme.Spacing.xs)
                classmatesSection
                Divider().padding(.vertical, AppTheme.Spacing.xs)
                reviewsSection
            }
            .padding(.bottom, AppTheme.Spacing.xl)
        }
        .navigationTitle(course.code)
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private var header: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
            Text(course.code)
                .font(AppTheme.Fonts.title(.heavy))
                .foregroundColor(AppTheme.Colors.primary)
            Text(course.title)
                .font(AppTheme.Fonts.title2(.semibold))
            HStack(spacing: AppTheme.Spacing.sm) {
                HMChip(text: course.department)
                HMChip(text: "\(course.credits) credits")
            }
        }
        .padding(.horizontal)
        .padding(.top, AppTheme.Spacing.md)
    }

    @ViewBuilder
    private var enrollSection: some View {
        Button {
            toggleEnroll()
        } label: {
            HStack {
                Image(systemName: isEnrolled ? "checkmark.circle.fill" : "plus.circle.fill")
                Text(isEnrolled ? "Enrolled · Tap to leave" : "I'm taking this")
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(isEnrolled ? AppTheme.Colors.primarySoft : AppTheme.Colors.primary)
            .foregroundColor(isEnrolled ? AppTheme.Colors.primary : .white)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md))
        }
        .padding(.horizontal)
    }

    @ViewBuilder
    private var classmatesSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            HStack {
                Text("Classmates")
                    .font(AppTheme.Fonts.headline())
                Spacer()
                Text(isEnrolled ? "Showing up after you enroll" : "Enroll to unlock")
                    .font(AppTheme.Fonts.caption())
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal)

            if isEnrolled {
                ContentUnavailableView(
                    "No classmates yet",
                    systemImage: "person.2",
                    description: Text("You're the first to mark this course on HuskyMingle. Tap *Find study partners* to invite from Explore.")
                )
                .frame(height: 160)
            } else {
                VStack(spacing: AppTheme.Spacing.xs) {
                    Image(systemName: "lock.fill")
                        .font(.title)
                        .foregroundColor(.secondary)
                    Text("Classmates appear here once you tell us you're enrolled.")
                        .font(AppTheme.Fonts.caption())
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, AppTheme.Spacing.xl)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, AppTheme.Spacing.lg)
                .background(AppTheme.Colors.surfaceSecondary)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md))
                .padding(.horizontal)
            }
        }
    }

    @ViewBuilder
    private var reviewsSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            Text("Reviews")
                .font(AppTheme.Fonts.headline())
                .padding(.horizontal)
            Text("No reviews yet. Be the first to share what worked for you in \(course.code).")
                .font(AppTheme.Fonts.caption())
                .foregroundColor(.secondary)
                .padding(.horizontal)
        }
    }

    private func toggleEnroll() {
        var current = enrolledCourses
        if current.contains(course.code) {
            current.remove(course.code)
            HapticService.trigger(.selection)
        } else {
            current.insert(course.code)
            HapticService.trigger(.success)
        }
        enrolledRaw = current.sorted().joined(separator: ",")
    }
}

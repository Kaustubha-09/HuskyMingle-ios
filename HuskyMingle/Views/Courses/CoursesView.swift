import SwiftUI

struct CoursesView: View {
    @ObservedObject private var catalog = CourseCatalogService.shared
    @State private var searchText = ""
    @State private var selectedDept: String? = nil

    private var filtered: [NEUCourse] {
        catalog.search(searchText, department: selectedDept)
    }

    var body: some View {
        VStack(spacing: 0) {
            deptFilter

            if filtered.isEmpty {
                ContentUnavailableView.search(text: searchText)
            } else {
                List(filtered) { course in
                    NavigationLink {
                        CourseDetailView(course: course)
                    } label: {
                        CourseRowView(course: course)
                    }
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("Courses")
        .navigationBarTitleDisplayMode(.large)
        .searchable(text: $searchText, prompt: "Search courses…")
    }

    @ViewBuilder
    private var deptFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: AppTheme.Spacing.xs) {
                deptPill(title: "All", isSelected: selectedDept == nil) {
                    selectedDept = nil
                }
                ForEach(catalog.departments, id: \.self) { dept in
                    deptPill(title: dept, isSelected: selectedDept == dept) {
                        selectedDept = (selectedDept == dept) ? nil : dept
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, AppTheme.Spacing.xs)
        }
    }

    @ViewBuilder
    private func deptPill(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button {
            HapticService.trigger(.selection)
            action()
        } label: {
            Text(title)
                .font(AppTheme.Fonts.caption(.semibold))
                .foregroundColor(isSelected ? .white : AppTheme.Colors.primary)
                .padding(.horizontal, AppTheme.Spacing.md)
                .padding(.vertical, AppTheme.Spacing.xs + 2)
                .background(isSelected ? AppTheme.Colors.primary : AppTheme.Colors.primarySoft)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Row

struct CourseRowView: View {
    let course: NEUCourse

    var body: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            VStack(spacing: 2) {
                Text(course.prefix)
                    .font(AppTheme.Fonts.caption2(.bold))
                    .foregroundColor(AppTheme.Colors.primary)
                Text(course.code.replacingOccurrences(of: course.prefix + " ", with: ""))
                    .font(AppTheme.Fonts.headline())
            }
            .frame(width: 60, height: 60)
            .background(AppTheme.Colors.primarySoft)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md))

            VStack(alignment: .leading, spacing: 3) {
                Text(course.title)
                    .font(AppTheme.Fonts.subheadline(.semibold))
                    .lineLimit(2)
                Text(course.department)
                    .font(AppTheme.Fonts.caption())
                    .foregroundColor(.secondary)
                Text("\(course.credits) cr")
                    .font(AppTheme.Fonts.caption2(.semibold))
                    .foregroundColor(AppTheme.Colors.primary)
            }

            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .contentShape(Rectangle())
    }
}

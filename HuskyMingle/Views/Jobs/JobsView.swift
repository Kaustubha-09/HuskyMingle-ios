import SwiftUI

struct JobsView: View {
    @State private var jobs: [Job] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var searchText = ""

    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)

    var filteredJobs: [Job] {
        guard !searchText.isEmpty else { return jobs }
        return jobs.filter {
            $0.title.localizedCaseInsensitiveContains(searchText) ||
            ($0.company?.localizedCaseInsensitiveContains(searchText) ?? false)
        }
    }

    var body: some View {
        Group {
            if isLoading && jobs.isEmpty {
                ProgressView("Loading jobs...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error = errorMessage, jobs.isEmpty {
                ContentUnavailableView {
                    Label("Failed to Load", systemImage: "briefcase.badge.exclamationmark")
                } description: {
                    Text(error)
                } actions: {
                    Button("Retry") { Task { await loadJobs() } }
                        .buttonStyle(.borderedProminent).tint(huskyRed)
                }
            } else {
                List(filteredJobs) { job in
                    JobRowView(job: job)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                }
                .listStyle(.plain)
                .searchable(text: $searchText, prompt: "Search jobs...")
                .refreshable { await loadJobs() }
            }
        }
        .navigationTitle("Jobs")
        .navigationBarTitleDisplayMode(.large)
        .task { await loadJobs() }
    }

    private func loadJobs() async {
        isLoading = true
        errorMessage = nil
        do {
            let response: JobsResponse = try await APIService.shared.get("/jobs")
            jobs = response.resolved
        } catch {
            do {
                let direct: [Job] = try await APIService.shared.get("/jobs")
                jobs = direct
            } catch {
                errorMessage = error.localizedDescription
            }
        }
        isLoading = false
    }
}

struct JobRowView: View {
    let job: Job
    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(job.title)
                        .font(.subheadline.weight(.semibold))
                    if let company = job.company {
                        Text(company)
                            .font(.caption)
                            .foregroundColor(huskyRed)
                    }
                }
                Spacer()
                Text(job.typeLabel)
                    .font(.caption.weight(.medium))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(huskyRed.opacity(0.1))
                    .foregroundColor(huskyRed)
                    .cornerRadius(6)
            }

            HStack(spacing: 12) {
                if let loc = job.location {
                    Label(loc, systemImage: "mappin.circle.fill")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                if let salary = job.salary {
                    Label(salary, systemImage: "dollarsign.circle.fill")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            if let desc = job.description {
                Text(desc)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }

            if let skills = job.requiredSkills, !skills.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(skills.prefix(4), id: \.self) { skill in
                            Text(skill)
                                .font(.system(size: 11))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color(.systemGray6))
                                .cornerRadius(6)
                        }
                    }
                }
            }
        }
        .padding(14)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.06), radius: 5, x: 0, y: 1)
    }
}

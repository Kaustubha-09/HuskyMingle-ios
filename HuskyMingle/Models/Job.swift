import Foundation

struct Job: Codable, Identifiable {
    let id: String
    let title: String
    let company: String?
    let location: String?
    let description: String?
    let jobType: String?
    let salary: String?
    let postedAt: String?
    let requiredSkills: [String]?
    let isApplied: Bool?
    let poster: Author?

    var typeLabel: String {
        jobType?.capitalized ?? "Job"
    }
}

struct JobsResponse: ListResponse {
    let jobs: [Job]?
    let data: [Job]?
    let items: [Job]?

    var resolved: [Job] {
        jobs ?? data ?? items ?? []
    }
}

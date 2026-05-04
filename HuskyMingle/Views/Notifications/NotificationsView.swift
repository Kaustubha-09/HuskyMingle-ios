import SwiftUI

struct NotificationsView: View {
    @State private var notifications: [HMNotification] = []
    @State private var isLoading = false
    @State private var errorMessage: String?

    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)

    var body: some View {
        Group {
            if isLoading && notifications.isEmpty {
                ProgressView("Loading notifications...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error = errorMessage, notifications.isEmpty {
                ContentUnavailableView {
                    Label("Failed to Load", systemImage: "bell.slash.fill")
                } description: {
                    Text(error)
                } actions: {
                    Button("Retry") { Task { await loadNotifications() } }
                        .buttonStyle(.borderedProminent).tint(huskyRed)
                }
            } else if notifications.isEmpty {
                ContentUnavailableView(
                    "No Notifications",
                    systemImage: "bell.slash",
                    description: Text("You're all caught up!")
                )
            } else {
                List(notifications) { notification in
                    NotificationRowView(notification: notification)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                }
                .listStyle(.plain)
                .refreshable { await loadNotifications() }
            }
        }
        .navigationTitle("Notifications")
        .navigationBarTitleDisplayMode(.large)
        .task { await loadNotifications() }
    }

    private func loadNotifications() async {
        isLoading = true
        errorMessage = nil
        do {
            let response: NotificationsResponse = try await APIService.shared.get("/notifications")
            notifications = response.resolved
        } catch {
            do {
                let direct: [HMNotification] = try await APIService.shared.get("/notifications")
                notifications = direct
            } catch {
                errorMessage = error.localizedDescription
            }
        }
        isLoading = false
    }
}

struct NotificationRowView: View {
    let notification: HMNotification
    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(notification.isRead == true ? Color(.systemGray5) : huskyRed.opacity(0.12))
                    .frame(width: 44, height: 44)
                Image(systemName: notification.icon)
                    .foregroundColor(notification.isRead == true ? .secondary : huskyRed)
            }

            VStack(alignment: .leading, spacing: 3) {
                if let actor = notification.actor {
                    Text(actor.displayName)
                        .font(.subheadline.weight(.semibold))
                }
                Text(notification.message ?? "New notification")
                    .font(.subheadline)
                    .foregroundColor(notification.isRead == true ? .secondary : .primary)
                    .lineLimit(2)
            }

            Spacer()

            if notification.isRead != true {
                Circle()
                    .fill(huskyRed)
                    .frame(width: 8, height: 8)
            }
        }
        .padding(12)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.04), radius: 4, x: 0, y: 1)
    }
}

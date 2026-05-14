import SwiftUI

struct CirclesView: View {
    @ObservedObject private var store = CirclesStore.shared
    @State private var showCreate = false

    var body: some View {
        Group {
            if store.circles.isEmpty {
                emptyState
            } else {
                List {
                    ForEach(store.circles) { circle in
                        NavigationLink {
                            CircleDetailView(circle: circle)
                        } label: {
                            CircleRowView(circle: circle)
                        }
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                    }
                    .onDelete { offsets in
                        for i in offsets { store.delete(store.circles[i]) }
                    }
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("Circles")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button { showCreate = true } label: {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(AppTheme.Colors.primary)
                }
            }
        }
        .sheet(isPresented: $showCreate) {
            CreateCircleView()
        }
    }

    @ViewBuilder
    private var emptyState: some View {
        VStack(spacing: AppTheme.Spacing.md) {
            Image(systemName: "person.3.fill")
                .font(.system(size: 56))
                .foregroundColor(AppTheme.Colors.primary)
            Text("No Circles yet")
                .font(AppTheme.Fonts.title2(.semibold))
            Text("Group your classmates, co-op cohort, or club so you can share + chat with just them.")
                .font(AppTheme.Fonts.subheadline())
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, AppTheme.Spacing.xl)
            Button {
                showCreate = true
            } label: {
                Label("New Circle", systemImage: "plus")
                    .padding(.horizontal, AppTheme.Spacing.lg)
                    .padding(.vertical, 12)
                    .background(AppTheme.Colors.primary)
                    .foregroundColor(.white)
                    .clipShape(Capsule())
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}

// MARK: - Row

struct CircleRowView: View {
    let circle: HMCircle

    var body: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            ZStack {
                Circle().fill(AppTheme.Colors.primarySoft).frame(width: 48, height: 48)
                Text(circle.emoji).font(.title2)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(circle.name)
                    .font(AppTheme.Fonts.subheadline(.semibold))
                Text("\(circle.memberHandles.count) member\(circle.memberHandles.count == 1 ? "" : "s")")
                    .font(AppTheme.Fonts.caption())
                    .foregroundColor(.secondary)
            }

            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .contentShape(Rectangle())
    }
}

import SwiftUI

struct DashboardView: View {
    @StateObject private var supabase = SupabaseService.shared
    @State private var showProfile = false
    @State private var selectedCard: DashboardCard?
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background
                LinearGradient(
                    colors: [
                        Color(red: 0.95, green: 0.95, blue: 0.97),
                        Color(red: 0.9, green: 0.92, blue: 0.95)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header Section
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Hello,")
                                        .font(.system(size: 20, weight: .regular))
                                        .foregroundStyle(.secondary)
                                    
                                    Text(supabase.userProfile?.fullName ?? "User")
                                        .font(.system(size: 32, weight: .bold))
                                        .foregroundStyle(.primary)
                                }
                                
                                Spacer()
                                
                                Button {
                                    showProfile = true
                                } label: {
                                    ZStack {
                                        Circle()
                                            .fill(
                                                LinearGradient(
                                                    colors: [.blue, .purple],
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                )
                                            )
                                            .frame(width: 50, height: 50)
                                        
                                        Text(getInitials())
                                            .font(.system(size: 20, weight: .semibold))
                                            .foregroundStyle(.white)
                                    }
                                    .shadow(color: .blue.opacity(0.3), radius: 8, x: 0, y: 4)
                                }
                            }
                            
                            Text("Welcome to your dashboard")
                                .font(.system(size: 16))
                                .foregroundStyle(.secondary)
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 20)
                        
                        // Stats Cards
                        HStack(spacing: 16) {
                            StatCard(
                                icon: "chart.line.uptrend.xyaxis",
                                title: "Activity",
                                value: "24",
                                color: .blue,
                                trend: "+12%"
                            )
                            
                            StatCard(
                                icon: "star.fill",
                                title: "Points",
                                value: "1.2K",
                                color: .orange,
                                trend: "+8%"
                            )
                        }
                        .padding(.horizontal, 24)
                        
                        // Quick Actions
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Quick Actions")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundStyle(.primary)
                                .padding(.horizontal, 24)
                            
                            LazyVGrid(columns: [
                                GridItem(.flexible(), spacing: 16),
                                GridItem(.flexible(), spacing: 16)
                            ], spacing: 16) {
                                ActionCard(
                                    card: DashboardCard(
                                        icon: "doc.text.fill",
                                        title: "Documents",
                                        subtitle: "View files",
                                        color: .blue
                                    )
                                )
                                .onTapGesture {
                                    withAnimation(.spring(response: 0.3)) {
                                        selectedCard = DashboardCard(
                                            icon: "doc.text.fill",
                                            title: "Documents",
                                            subtitle: "View files",
                                            color: .blue
                                        )
                                    }
                                }
                                
                                ActionCard(
                                    card: DashboardCard(
                                        icon: "bell.fill",
                                        title: "Notifications",
                                        subtitle: "3 new",
                                        color: .red
                                    )
                                )
                                .onTapGesture {
                                    withAnimation(.spring(response: 0.3)) {
                                        selectedCard = DashboardCard(
                                            icon: "bell.fill",
                                            title: "Notifications",
                                            subtitle: "3 new",
                                            color: .red
                                        )
                                    }
                                }
                                
                                ActionCard(
                                    card: DashboardCard(
                                        icon: "gear",
                                        title: "Settings",
                                        subtitle: "Preferences",
                                        color: .gray
                                    )
                                )
                                .onTapGesture {
                                    withAnimation(.spring(response: 0.3)) {
                                        selectedCard = DashboardCard(
                                            icon: "gear",
                                            title: "Settings",
                                            subtitle: "Preferences",
                                            color: .gray
                                        )
                                    }
                                }
                                
                                ActionCard(
                                    card: DashboardCard(
                                        icon: "chart.bar.fill",
                                        title: "Analytics",
                                        subtitle: "View stats",
                                        color: .green
                                    )
                                )
                                .onTapGesture {
                                    withAnimation(.spring(response: 0.3)) {
                                        selectedCard = DashboardCard(
                                            icon: "chart.bar.fill",
                                            title: "Analytics",
                                            subtitle: "View stats",
                                            color: .green
                                        )
                                    }
                                }
                            }
                            .padding(.horizontal, 24)
                        }
                        
                        // Recent Activity
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Recent Activity")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundStyle(.primary)
                                .padding(.horizontal, 24)
                            
                            VStack(spacing: 12) {
                                ActivityItem(
                                    icon: "checkmark.circle.fill",
                                    title: "Task completed",
                                    time: "2 hours ago",
                                    color: .green
                                )
                                
                                ActivityItem(
                                    icon: "message.fill",
                                    title: "New message received",
                                    time: "5 hours ago",
                                    color: .blue
                                )
                                
                                ActivityItem(
                                    icon: "folder.fill",
                                    title: "File uploaded",
                                    time: "1 day ago",
                                    color: .purple
                                )
                            }
                            .padding(.horizontal, 24)
                        }
                        .padding(.bottom, 30)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showProfile) {
                ProfileView()
            }
        }
        .alert(item: $selectedCard) { card in
            Alert(
                title: Text(card.title),
                message: Text("This feature is coming soon!"),
                dismissButton: .default(Text("OK"))
            )
        }
    }
    
    private func getInitials() -> String {
        let name = supabase.userProfile?.fullName ?? "U"
        let components = name.split(separator: " ")
        if components.count >= 2 {
            return "\(components[0].prefix(1))\(components[1].prefix(1))".uppercased()
        } else {
            return String(name.prefix(2)).uppercased()
        }
    }
}

// MARK: - Dashboard Card Model
struct DashboardCard: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
}

// MARK: - Stat Card Component
struct StatCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    let trend: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundStyle(color)
                
                Spacer()
                
                Text(trend)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.green)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(value)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(.primary)
                
                Text(title)
                    .font(.system(size: 14))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.white)
                .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 4)
        )
    }
}

// MARK: - Action Card Component
struct ActionCard: View {
    let card: DashboardCard
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(card.color.opacity(0.1))
                    .frame(width: 56, height: 56)
                
                Image(systemName: card.icon)
                    .font(.system(size: 26))
                    .foregroundStyle(card.color)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(card.title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.primary)
                
                Text(card.subtitle)
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.white)
                .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 4)
        )
    }
}

// MARK: - Activity Item Component
struct ActivityItem: View {
    let icon: String
    let title: String
    let time: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.1))
                    .frame(width: 44, height: 44)
                
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundStyle(color)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(.primary)
                
                Text(time)
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.secondary.opacity(0.5))
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.white)
                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
        )
    }
}

#Preview {
    DashboardView()
}

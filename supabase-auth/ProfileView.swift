import SwiftUI
import Auth

struct ProfileView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var supabase = SupabaseService.shared
    @State private var isEditing = false
    @State private var editedName = ""
    @State private var showSignOutAlert = false
    @State private var isLoading = false
    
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
                    VStack(spacing: 28) {
                        // Profile Header
                        VStack(spacing: 20) {
                            // Avatar
                            ZStack {
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [.blue, .purple],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 120, height: 120)
                                    .shadow(color: .blue.opacity(0.4), radius: 20, x: 0, y: 10)
                                
                                Text(getInitials())
                                    .font(.system(size: 44, weight: .bold))
                                    .foregroundStyle(.white)
                                
                                // Edit button overlay
                                VStack {
                                    Spacer()
                                    HStack {
                                        Spacer()
                                        Button {
                                            // Future: Image picker
                                        } label: {
                                            ZStack {
                                                Circle()
                                                    .fill(.white)
                                                    .frame(width: 36, height: 36)
                                                
                                                Image(systemName: "camera.fill")
                                                    .font(.system(size: 16))
                                                    .foregroundStyle(.blue)
                                            }
                                            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                                        }
                                    }
                                }
                                .frame(width: 120, height: 120)
                            }
                            .padding(.top, 30)
                            
                            // Name and Email
                            VStack(spacing: 8) {
                                if isEditing {
                                    TextField("Full Name", text: $editedName)
                                        .font(.system(size: 26, weight: .bold))
                                        .multilineTextAlignment(.center)
                                        .textFieldStyle(.roundedBorder)
                                        .frame(maxWidth: 250)
                                } else {
                                    Text(supabase.userProfile?.fullName ?? "User")
                                        .font(.system(size: 28, weight: .bold))
                                        .foregroundStyle(.primary)
                                }
                                
                                Text(supabase.userProfile?.email ?? "")
                                    .font(.system(size: 16))
                                    .foregroundStyle(.secondary)
                            }
                            
                            // Edit/Save Button
                            Button {
                                if isEditing {
                                    Task {
                                        await saveProfile()
                                    }
                                } else {
                                    isEditing = true
                                    editedName = supabase.userProfile?.fullName ?? ""
                                }
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: isEditing ? "checkmark.circle.fill" : "pencil.circle.fill")
                                        .font(.system(size: 16))
                                    Text(isEditing ? "Save Changes" : "Edit Profile")
                                        .font(.system(size: 15, weight: .semibold))
                                }
                                .foregroundStyle(.white)
                                .padding(.horizontal, 24)
                                .padding(.vertical, 12)
                                .background(
                                    LinearGradient(
                                        colors: [.blue, .purple],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(20)
                                .shadow(color: .blue.opacity(0.3), radius: 8, x: 0, y: 4)
                            }
                            .disabled(isLoading)
                            
                            if isEditing {
                                Button("Cancel") {
                                    isEditing = false
                                    editedName = ""
                                }
                                .font(.system(size: 15))
                                .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.horizontal, 24)
                        
                        // Profile Info Cards
                        VStack(spacing: 16) {
                            ProfileInfoCard(
                                icon: "calendar",
                                title: "Member Since",
                                value: formatDate(supabase.userProfile?.createdAt),
                                color: .orange
                            )
                            
                            ProfileInfoCard(
                                icon: "envelope.fill",
                                title: "Email",
                                value: supabase.userProfile?.email ?? "N/A",
                                color: .blue
                            )
                            
                            ProfileInfoCard(
                                icon: "person.fill",
                                title: "User ID",
                                value: supabase.currentUser?.id.uuidString.prefix(8).description ?? "N/A",
                                color: .purple
                            )
                        }
                        .padding(.horizontal, 24)
                        
                        // Settings Section
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Settings")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundStyle(.primary)
                                .padding(.horizontal, 24)
                            
                            VStack(spacing: 12) {
                                SettingsRow(
                                    icon: "bell.fill",
                                    title: "Notifications",
                                    color: .red
                                )
                                
                                SettingsRow(
                                    icon: "lock.fill",
                                    title: "Privacy",
                                    color: .green
                                )
                                
                                SettingsRow(
                                    icon: "questionmark.circle.fill",
                                    title: "Help & Support",
                                    color: .blue
                                )
                                
                                SettingsRow(
                                    icon: "info.circle.fill",
                                    title: "About",
                                    color: .gray
                                )
                            }
                            .padding(.horizontal, 24)
                        }
                        
                        // Sign Out Button
                        Button {
                            showSignOutAlert = true
                        } label: {
                            HStack {
                                Image(systemName: "arrow.right.square.fill")
                                    .font(.system(size: 18))
                                Text("Sign Out")
                                    .font(.system(size: 17, weight: .semibold))
                            }
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(
                                LinearGradient(
                                    colors: [.red, .orange],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(16)
                            .shadow(color: .red.opacity(0.3), radius: 10, x: 0, y: 5)
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 10)
                        .padding(.bottom, 40)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .alert("Sign Out", isPresented: $showSignOutAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Sign Out", role: .destructive) {
                    Task {
                        await signOut()
                    }
                }
            } message: {
                Text("Are you sure you want to sign out?")
            }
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
    
    private func formatDate(_ date: Date?) -> String {
        guard let date = date else { return "N/A" }
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
    
    private func saveProfile() async {
        guard !editedName.isEmpty else { return }
        
        isLoading = true
        
        do {
            try await supabase.updateProfile(fullName: editedName)
            isEditing = false
        } catch {
            print("Error updating profile: \(error)")
        }
        
        isLoading = false
    }
    
    private func signOut() async {
        do {
            try await supabase.signOut()
            dismiss()
        } catch {
            print("Error signing out: \(error)")
        }
    }
}

// MARK: - Profile Info Card
struct ProfileInfoCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(color.opacity(0.1))
                    .frame(width: 48, height: 48)
                
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundStyle(color)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
                
                Text(value)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(.primary)
            }
            
            Spacer()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.white)
                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
        )
    }
}

// MARK: - Settings Row
struct SettingsRow: View {
    let icon: String
    let title: String
    let color: Color
    
    var body: some View {
        Button {
            // Future: Navigate to settings
        } label: {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(color.opacity(0.1))
                        .frame(width: 40, height: 40)
                    
                    Image(systemName: icon)
                        .font(.system(size: 18))
                        .foregroundStyle(color)
                }
                
                Text(title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(.primary)
                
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
}

#Preview {
    ProfileView()
}

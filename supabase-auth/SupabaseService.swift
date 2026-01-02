import Foundation
import Combine
import Supabase
import SwiftUI

@MainActor
class SupabaseService: ObservableObject {
    static let shared = SupabaseService()
    
    // MARK: - Replace these with your actual Supabase credentials
    private let supabaseURL = "https://bxzrxjxauwavdkgbsggt.supabase.co"
    private let supabaseKey = "sb_publishable_k97qlLpaKlJgCMLR5a8_NQ_1014aFQ6"
    
    let client: SupabaseClient
    
    @Published var currentUser: User?
    @Published var isAuthenticated = false
    @Published var userProfile: UserProfile?
    
    private init() {
        client = SupabaseClient(
            supabaseURL: URL(string: supabaseURL)!,
            supabaseKey: supabaseKey
        )
        
        Task {
            await checkAuthStatus()
            await observeAuthChanges()
        }
    }
    
    // MARK: - Auth Status
    func checkAuthStatus() async {
        do {
            let session = try await client.auth.session
            currentUser = session.user
            isAuthenticated = true
            await fetchUserProfile()
        } catch {
            currentUser = nil
            isAuthenticated = false
        }
    }
    
    private func observeAuthChanges() async {
        for await state in client.auth.authStateChanges {
            switch state.event {
            case .signedIn, .initialSession, .tokenRefreshed, .userUpdated, .passwordRecovery:
                if let session = state.session {
                    currentUser = session.user
                    isAuthenticated = true
                    await fetchUserProfile()
                }
            case .signedOut:
                currentUser = nil
                isAuthenticated = false
                userProfile = nil
                
            default:
                continue
            }
        }
    }
    
    // MARK: - Authentication Methods
    func signUp(email: String, password: String, fullName: String) async throws {
        let response = try await client.auth.signUp(
            email: email,
            password: password
        )

        // Create user profile in database
        try await createUserProfile(userId: response.user.id, email: email, fullName: fullName)
    }
    
    func signIn(email: String, password: String) async throws {
        let session = try await client.auth.signIn(
            email: email,
            password: password
        )
        currentUser = session.user
        isAuthenticated = true
        await fetchUserProfile()
    }
    
    func signOut() async throws {
        try await client.auth.signOut()
        currentUser = nil
        isAuthenticated = false
        userProfile = nil
    }
    
    func resetPassword(email: String) async throws {
        try await client.auth.resetPasswordForEmail(email)
    }
    
    // MARK: - User Profile Methods
    private func createUserProfile(userId: UUID, email: String, fullName: String) async throws {
        let profile = ProfileInsert(
            id: userId,
            email: email,
            fullName: fullName
        )

        try await client
            .from("profiles")
            .insert(profile)
            .execute()
    }
    
    func fetchUserProfile() async {
        guard let userId = currentUser?.id else { return }
        
        do {
            let response: UserProfile = try await client
                .from("profiles")
                .select()
                .eq("id", value: userId.uuidString)
                .single()
                .execute()
                .value
            
            userProfile = response
        } catch {
            print("Error fetching profile: \(error)")
        }
    }
    
    func updateProfile(fullName: String? = nil, avatarUrl: String? = nil) async throws {
        guard let userId = currentUser?.id else { return }

        let updates = ProfileUpdate(
            fullName: fullName,
            avatarUrl: avatarUrl,
            updatedAt: ISO8601DateFormatter().string(from: Date())
        )

        try await client
            .from("profiles")
            .update(updates)
            .eq("id", value: userId.uuidString)
            .execute()
        
        await fetchUserProfile()
    }
}

// MARK: - Models
struct UserProfile: Codable, Identifiable {
    let id: UUID
    let email: String
    var fullName: String
    var avatarUrl: String?
    let createdAt: Date
    var updatedAt: Date?
    
    enum CodingKeys: String, CodingKey {
        case id
        case email
        case fullName = "full_name"
        case avatarUrl = "avatar_url"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

private struct ProfileInsert: Encodable {
    let id: UUID
    let email: String
    let fullName: String

    enum CodingKeys: String, CodingKey {
        case id
        case email
        case fullName = "full_name"
    }
}

private struct ProfileUpdate: Encodable {
    let fullName: String?
    let avatarUrl: String?
    let updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case fullName = "full_name"
        case avatarUrl = "avatar_url"
        case updatedAt = "updated_at"
    }
}

//
//  ContentView.swift
//  supabase-auth
//
//  Created by Ankit bansal on 02/01/26.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var supabase = SupabaseService.shared
    
    var body: some View {
        Group {
            if supabase.isAuthenticated {
                DashboardView()
            } else {
                AuthView()
            }
        }
        .animation(.easeInOut(duration: 0.3), value: supabase.isAuthenticated)
    }
}

#Preview {
    ContentView()
}

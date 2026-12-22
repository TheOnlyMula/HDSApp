//
//  RootView.swift
//  HDSApp
//
//  Created by Multazim Mesbah on 26/12/2026.
//

import SwiftUI
import Supabase

struct RootView: View {
    @State private var isSignedIn: Bool? 
    
    var body: some View {
        Group {
            switch isSignedIn {
            case .none: ProgressView()
            case .some(true): ContentView()
            case .some(false): LandingView()
            }
        }
        .task {
            for await (_, session) in supabase.auth.authStateChanges {
                isSignedIn = session != nil
            }
        }
    }
}

#Preview {
    RootView()
}

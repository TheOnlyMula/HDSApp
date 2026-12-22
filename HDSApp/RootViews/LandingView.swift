//
//  LandingView.swift
//  HDSApp
//
//  Created by Multazim Mesbah on 26/12/2026.
//

import SwiftUI

/// The first screen shown to signed-out users, offering a choice between logging in and signing up.
struct LandingView: View {
    /// The destinations reachable from the landing page.
    enum Route: Hashable {
        case signIn, signUp
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Spacer()

                Image(systemName: "car.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(.tint)
                    .accessibilityHidden(true)
                Text("Welcome to HDS")
                    .font(.largeTitle.bold())
                Text("Book and manage your driving lessons.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                Spacer()

                NavigationLink(value: Route.signIn) {
                    Text("Log In")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)

                NavigationLink(value: Route.signUp) {
                    Text("Sign Up")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
            .controlSize(.large)
            .padding()
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .signIn: SignInView()
                case .signUp: SignUpView()
                }
            }
        }
    }
}

#Preview {
    LandingView()
}

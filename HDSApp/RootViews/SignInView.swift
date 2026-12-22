//
//  SignInView.swift
//  HDSApp
//
//  Created by Multazim Mesbah on 26/12/2026.
//

import SwiftUI
import Supabase

struct SignInView: View {
    @State private var email = ""
    @State private var password = ""
    @State private var errorMessage: String?
    
    var body: some View {
        Form {
            TextField("Email", text: $email)
                .textContentType(.username)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            SecureField("Password", text: $password)
                .textContentType(.password)
            if let errorMessage { Text(errorMessage) }
            Button("Sign In") {
                Task {
                    do {
                        try await supabase.auth.signIn(email: email, password: password)
                    } catch {
                        print("Sign-in Failed: ", error)
                        errorMessage = "We couldn't sign you in. Check your email, password and internet connection"
                    }
                }
            }
            .frame(maxWidth: .infinity, minHeight: 44)
        }
        .navigationTitle("Log In")
    }
}

#Preview {
    NavigationStack {
        SignInView()
    }
}

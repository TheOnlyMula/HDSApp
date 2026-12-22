//
//  SignUpView.swift
//  HDSApp
//
//  Created by Multazim Mesbah on 26/12/2026.
//

import SwiftUI
import Supabase

struct SignUpView: View {
    /// Account Details
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    
    /// Personal Details
    @State private var firstName = ""
    @State private var lastName = ""
    @State private var licenceNumber = ""

    /// Address
    @State private var address1 = ""
    @State private var address2 = ""
    @State private var suburb = ""
    @State private var state = ""
    @State private var postcode = ""
    
    /// Logic
    @State private var errorMessage: String?
    @State private var infoMessage: String?
    @State private var isSubmitting = false

    /// Terms and Conditions
    @State private var hasAcceptedTerms = false
    @State private var isShowingTerms = false

    var body: some View {
        Form {
            Section("Email and Password") {
                TextField("Email", text: $email)
                    .textContentType(.username)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                SecureField("Password", text: $password)
                    .textContentType(.newPassword)
                SecureField("Confirm Password", text: $confirmPassword)
                    .textContentType(.newPassword)
            }
            
            Section("Personal Details") {
                TextField("First Name", text: $firstName)
                TextField("Last Name", text: $lastName)
                TextField("Licence Number", text: $licenceNumber)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            }
            
            Section("Address") {
                TextField("Address 1", text: $address1)
                TextField("Address 2", text: $address2)
                TextField("Suburb", text: $suburb)
                HStack {
                    TextField("State", text: $state)
                    Spacer()
                    TextField("Postcode", text: $postcode)
                }
            }
            
            Section("Terms and Conditions") {
                HStack(alignment: .firstTextBaseline) {
                    Button {
                        hasAcceptedTerms.toggle()
                    } label: {
                        Image(systemName: hasAcceptedTerms ? "checkmark.square.fill" : "square")
                            .foregroundStyle(hasAcceptedTerms ? Color.accentColor : .secondary)
                            .imageScale(.large)
                    }
                    .buttonStyle(.borderless)
                    .accessibilityLabel("Accept the terms and conditions")
                    .accessibilityValue(hasAcceptedTerms ? "Checked" : "Unchecked")

                    // Markdown link; the openURL override below shows the sheet instead of opening a browser.
                    Text("I accept the [terms and conditions](hds://terms)")
                        .environment(\.openURL, OpenURLAction { _ in
                            isShowingTerms = true
                            return .handled
                        })
                }
            }
            if let errorMessage {
                Text(errorMessage).foregroundStyle(.red)
            }
            if let infoMessage {
                Text(infoMessage)
            }
            Button("Sign Up") {
                Task { await signUp() }
            }
            .disabled(isSubmitting || email.isEmpty || password.isEmpty || !hasAcceptedTerms)
            .frame(maxWidth: .infinity, minHeight: 44)
        }
        .navigationTitle("Sign Up")
        .sheet(isPresented: $isShowingTerms) {
            TermsAndConditionsView()
        }
    }

    private func signUp() async {
        errorMessage = nil
        infoMessage = nil
        guard password == confirmPassword else {
            errorMessage = "Passwords don't match."
            return
        }

        isSubmitting = true
        defer { isSubmitting = false }
        do {
            let response = try await supabase.auth.signUp(email: email, password: password)
            // When email confirmation is enabled, Supabase returns no session until the
            // user confirms. Otherwise RootView picks up the new session automatically.
            if response.session == nil {
                infoMessage = "Check your email to confirm your account, then log in."
            }
        } catch {
            print("Sign-up Failed: ", error)
            errorMessage = "We couldn't create your account. Check your details and internet connection."
        }
    }
}

/// The terms and conditions shown in a sheet from the sign-up form.
struct TermsAndConditionsView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                // Placeholder copy – replace with the real terms and conditions.
                VStack(alignment: .leading, spacing: 16) {
                    Text("1. Introduction").font(.headline)
                    Text("Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.")
                    Text("2. Use of the App").font(.headline)
                    Text("Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat.")
                    Text("3. Bookings and Cancellations").font(.headline)
                    Text("Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur.")
                    Text("4. Privacy").font(.headline)
                    Text("Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum.")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
            }
            .navigationTitle("Terms and Conditions")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

#Preview("RootView") {
    RootView()
}

#Preview {
    NavigationStack {
        SignUpView()
    }
}

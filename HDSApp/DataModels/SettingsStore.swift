//
//  SettingsStore.swift
//  HDSApp
//
//  Created by Multazim Mesbah on 27/12/2026.
//

import Foundation
import Observation
import Supabase

enum SettingsError: Error {
    /// The signed-in user has no row in `Profiles`.
    case profileNotFound
}

/// Loads and saves the signed-in user's settings: their profile, instructor, default address and reminders.
@Observable
final class SettingsStore {
    private(set) var profile: Profile?
    /// The student's assigned instructor, or `nil` if none is assigned or it isn't visible to this user.
    private(set) var instructor: Profile?
    /// `nil` when the user hasn't saved a default address yet.
    private(set) var defaultAddress: DefaultAddress?
    /// `nil` when the user has no reminder row yet.
    private(set) var reminder: UserReminder?

    private(set) var isLoading = false
    private(set) var errorMessage: String?
    private(set) var saveErrorMessage: String?
    private(set) var lastLoaded: Date?

    init(profile: Profile? = nil,
         instructor: Profile? = nil,
         defaultAddress: DefaultAddress? = nil,
         reminder: UserReminder? = nil) {
        self.profile = profile
        self.instructor = instructor
        self.defaultAddress = defaultAddress
        self.reminder = reminder
        if profile != nil { lastLoaded = .now }
    }

    func load() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            let userID = try await supabase.auth.session.user.id

            async let profileRequest: [Profile] = supabase
                .from(Profile.tableName)
                .select()
                .eq("user_id", value: userID)
                .limit(1)
                .execute()
                .value
            // Address and reminders are optional rows, so fetch as arrays to allow "none".
            async let addressRequest: [DefaultAddress] = supabase
                .from(DefaultAddress.tableName)
                .select()
                .eq("user_id", value: userID)
                .limit(1)
                .execute()
                .value
            async let reminderRequest: [UserReminder] = supabase
                .from(UserReminder.tableName)
                .select()
                .eq("user_id", value: userID)
                .limit(1)
                .execute()
                .value

            let (profiles, addresses, reminders) = try await (profileRequest, addressRequest, reminderRequest)
            guard let newProfile = profiles.first else { throw SettingsError.profileNotFound }

            // The instructor lookup depends on the profile, so it runs afterwards.
            var newInstructor: Profile?
            if let instructorID = newProfile.instructorID {
                let rows: [Profile] = try await supabase
                    .from(Profile.tableName)
                    .select()
                    .eq("user_id", value: instructorID)
                    .limit(1)
                    .execute()
                    .value
                newInstructor = rows.first
            }

            profile = newProfile
            instructor = newInstructor
            defaultAddress = addresses.first
            reminder = reminders.first
            lastLoaded = .now
            errorMessage = nil
        } catch {
            guard !Task.isCancelled else { return }
            print("Loading settings failed:", error)
            errorMessage = "We couldn't load your settings. Check your internet connection and try again."
        }
    }

    func loadIfStale() async {
        if let lastLoaded, Date.now.timeIntervalSince(lastLoaded) < 60 { return }
        await load()
    }

    /// Updates the reminder straight away, then saves it; reverts if the save fails.
    func saveReminder(_ newReminder: UserReminder) async {
        let previous = reminder
        reminder = newReminder
        saveErrorMessage = nil
        do {
            try await supabase
                .from(UserReminder.tableName)
                .upsert(newReminder, onConflict: "user_id")
                .execute()
        } catch {
            print("Saving reminder failed:", error)
            reminder = previous
            saveErrorMessage = "We couldn't save your reminder settings. Please try again."
        }
    }
}

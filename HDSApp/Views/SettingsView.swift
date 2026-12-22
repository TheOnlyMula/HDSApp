//
//  SettingsView.swift
//  HDSApp
//
//  Created by Multazim Mesbah on 25/12/2026.
//

import SwiftUI

struct SettingsView: View {
    let store: SettingsStore
    // Not stored in the database yet.
    @State private var addToCalendar = true

    var body: some View {
        NavigationStack {
            Group {
                if let profile = store.profile {
                    settingsForm(for: profile)
                } else if let message = store.errorMessage {
                    ContentUnavailableView {
                        Label("Couldn't load settings", systemImage: "exclamationmark.triangle")
                    } description: {
                        Text(message)
                    } actions: {
                        Button("Try again") { Task { await store.load() } }
                            .disabled(store.isLoading)
                    }
                } else {
                    ProgressView("Loading settings")
                }
            }
            .navigationTitle("Settings")
            .toolbarTitleDisplayMode(.inlineLarge)
        }
        .task { await store.loadIfStale() }
    }

    private func settingsForm(for profile: Profile) -> some View {
        Form {
            Section("Your details") {
                LabeledContent("Name", value: profile.displayName)
                LabeledContent("Pronouns", value: profile.pronouns ?? "Not set")
                LabeledContent("Licence number", value: profile.licenceNumber)
                if profile.userType == .student {
                    LabeledContent("Your instructor", value: instructorName(for: profile))
                }
            }

            Section("Usual pick-up location") {
                if let defaultAddress = store.defaultAddress {
                    Text(defaultAddress.address.formatted)
                } else {
                    Text("Not set").foregroundStyle(.secondary)
                }
            }

            Section("Calendar") {
                Toggle("Add lessons to my calendar", isOn: $addToCalendar)
            }

            Section {
                let reminder = reminderBinding(for: profile)
                Toggle("Remind me to book", isOn: reminder.optIn.animation())

                if reminder.wrappedValue.optIn {
                    Picker("How often", selection: reminder.reminderFrequency) {
                        Text("Weekly").tag(ReminderFrequency.weekly as ReminderFrequency?)
                        Text("Fortnightly").tag(ReminderFrequency.fortnightly as ReminderFrequency?)
                    }
                    Picker("Send by", selection: reminder.channel) {
                        ForEach(ReminderChannel.allCases, id: \.self) { channel in
                            Text(channel.title).tag(channel as ReminderChannel?)
                        }
                    }
                }
            } header: {
                Text("Booking reminders")
            } footer: {
                if let saveError = store.saveErrorMessage {
                    Text(saveError).foregroundStyle(.red)
                } else {
                    Text("We'll remind you to book your next lesson.")
                }
            }
        }
        .refreshable { await store.load() }
        .safeAreaInset(edge: .top) {
            // Shown when a refresh fails but older data is still on screen.
            if let message = store.errorMessage {
                VStack {
                    Text(message)
                    Button("Try again") { Task { await store.load() } }
                        .frame(minHeight: 44)
                        .disabled(store.isLoading)
                }
                .padding()
            }
        }
    }

    private func instructorName(for profile: Profile) -> String {
        if let instructor = store.instructor { return instructor.displayName }
        return profile.instructorID == nil ? "Not assigned" : "Unavailable"
    }

    /// Reads the stored reminder (or an opted-out default) and saves every change to Supabase.
    private func reminderBinding(for profile: Profile) -> Binding<UserReminder> {
        Binding {
            store.reminder ?? UserReminder(userID: profile.id, optIn: false,
                                           channel: nil, reminderFrequency: nil)
        } set: { newValue in
            Task { await store.saveReminder(newValue) }
        }
    }
}

#Preview {
    SettingsView(store: SettingsStore(
        profile: .sample,
        instructor: Profile(id: Lesson.sampleInstructorID, licenceNumber: "87654321",
                            userType: .instructor, instructorID: nil,
                            fullName: "Alex Morgan", pronouns: nil),
        defaultAddress: .sample,
        reminder: .sample))
}

#Preview("Load error") {
    // Not signed in, so loading fails and the error state shows.
    SettingsView(store: SettingsStore())
}

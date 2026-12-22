//
//  UserReminders.swift
//  HDSApp
//

import Foundation

/// Mirrors the Postgres `reminders_channel` enum.
enum ReminderChannel: String, Codable, CaseIterable, Sendable {
    case pushNotifications = "push_notifications"
    case email
    case sms
}

/// Mirrors the Postgres `reminder_frequency` enum.
enum ReminderFrequency: String, Codable, CaseIterable, Sendable {
    case daily, weekly, fortnightly, monthly
}

/// A row in `public.UserReminders`: a user's lesson-reminder preferences.
struct UserReminder: Codable, Identifiable, Hashable, Sendable {
    static let tableName = "UserReminders"

    let userID: UUID
    var optIn: Bool
    /// Nullable in the database; `nil` values are omitted when encoding so the defaults apply.
    var channel: ReminderChannel?
    var reminderFrequency: ReminderFrequency?

    var id: UUID { userID }

    enum CodingKeys: String, CodingKey {
        case userID = "user_id"
        case optIn = "opt_in"
        case channel
        case reminderFrequency = "reminder_frequency"
    }
}

// MARK: - Sample Data

// UserReminders.swift
extension UserReminder {
    static let sample = UserReminder(userID: Lesson.sampleStudentID,
                                     optIn: true,
                                     channel: .sms,
                                     reminderFrequency: .weekly)
}

extension ReminderChannel {
    var title: String {
        switch self {
        case .pushNotifications: return "Push notification"
        case .email: return "Email"
        case .sms: return "Text message"
        }
    }
}

//
//  RecurringUnavailabilities.swift
//  HDSApp
//
//  Created by Multazim Mesbah on 24/12/2026.
//

import Foundation

/// Mirrors the Postgres `day_of_week` enum. Raw values must match the enum labels exactly.
enum DayOfWeek: String, Codable, CaseIterable, Sendable {
    case monday, tuesday, wednesday, thursday, friday, saturday, sunday

    var title: String { rawValue.capitalized }

    /// The matching `Calendar` weekday number (Sunday = 1 ... Saturday = 7).
    var calendarWeekday: Int {
        switch self {
        case .sunday: return 1
        case .monday: return 2
        case .tuesday: return 3
        case .wednesday: return 4
        case .thursday: return 5
        case .friday: return 6
        case .saturday: return 7
        }
    }

    /// The day of the week that `date` falls on in the given calendar.
    init(_ date: Date, calendar: Calendar = .current) {
        let weekday = calendar.component(.weekday, from: date)
        self = Self.allCases.first { $0.calendarWeekday == weekday } ?? .monday
    }
}

/// A wall-clock time with no date or time zone, matching Postgres `time without time zone`.
///
/// Supabase returns these columns as strings such as `"09:30:00"` (sometimes with fractional
/// seconds), which can't be decoded into `Date`. This type decodes and encodes that string form.
struct TimeOfDay: Codable, Hashable, Comparable, Sendable {
    let hour: Int
    let minute: Int
    let second: Int

    init(hour: Int, minute: Int, second: Int = 0) {
        self.hour = hour
        self.minute = minute
        self.second = second
    }

    /// Creates a time of day from the hour, minute and second of `date` in the given calendar.
    init(_ date: Date, calendar: Calendar = .current) {
        let parts = calendar.dateComponents([.hour, .minute, .second], from: date)
        self.init(hour: parts.hour ?? 0, minute: parts.minute ?? 0, second: parts.second ?? 0)
    }

    /// Seconds since midnight; used for ordering and comparisons.
    var secondsSinceMidnight: Int { hour * 3600 + minute * 60 + second }

    /// The Postgres string form, e.g. `"09:30:00"`.
    var postgresValue: String { String(format: "%02d:%02d:%02d", hour, minute, second) }

    /// Returns this time on the same day as `date`, for display with date formatters.
    func date(on date: Date, calendar: Calendar = .current) -> Date? {
        calendar.date(bySettingHour: hour, minute: minute, second: second, of: date)
    }

    static func < (lhs: TimeOfDay, rhs: TimeOfDay) -> Bool {
        lhs.secondsSinceMidnight < rhs.secondsSinceMidnight
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let raw = try container.decode(String.self)
        // Expected "HH:mm" or "HH:mm:ss[.ffffff]"
        let parts = raw.split(separator: ":")
        guard parts.count >= 2,
              let hour = Int(parts[0]),
              let minute = Int(parts[1]),
              (0...23).contains(hour), (0...59).contains(minute) else {
            throw DecodingError.dataCorruptedError(in: container,
                                                   debugDescription: "Invalid time value: \(raw)")
        }
        let second = parts.count > 2 ? Int(Double(parts[2]) ?? 0) : 0
        self.init(hour: hour, minute: minute, second: second)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(postgresValue)
    }
}

/// A row in `public.RecurringUnavailabilities`: a weekly time slot when a user isn't available.
struct RecurringUnavailability: Codable, Identifiable, Hashable, Sendable {
    static let tableName = "RecurringUnavailabilities"

    let id: UUID
    let userID: UUID
    /// `time without time zone`, so these are wall-clock times, not `Date`s.
    var startsAt: TimeOfDay
    var endsAt: TimeOfDay
    var dayOfWeek: DayOfWeek

    enum CodingKeys: String, CodingKey {
        case id
        case userID = "user_id"
        case startsAt = "starts_at"
        case endsAt = "ends_at"
        case dayOfWeek = "day_of_week"
    }

    init(id: UUID = UUID(), userID: UUID, dayOfWeek: DayOfWeek, startsAt: TimeOfDay, endsAt: TimeOfDay) {
        self.id = id
        self.userID = userID
        self.dayOfWeek = dayOfWeek
        self.startsAt = startsAt
        self.endsAt = endsAt
    }

    /// Whether a lesson from `start` to `end` (on a single day) overlaps this unavailable slot.
    func overlaps(start: Date, end: Date, calendar: Calendar = .current) -> Bool {
        guard DayOfWeek(start, calendar: calendar) == dayOfWeek else { return false }
        let lessonStart = TimeOfDay(start, calendar: calendar)
        let lessonEnd = TimeOfDay(end, calendar: calendar)
        return lessonStart < endsAt && startsAt < lessonEnd
    }
}

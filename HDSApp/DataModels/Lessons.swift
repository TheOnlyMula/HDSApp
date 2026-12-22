//
//  Lessons.swift
//  HDSApp
//
//  Created by Multazim Mesbah on 24/12/2026.
//

import Foundation

/// Mirrors the Postgres `lesson_status` enum. Raw values must match the enum labels exactly.
enum LessonStatus: String, Codable, CaseIterable, Sendable {
    case scheduled, pending, cancelled
}

/// How a lesson is shown in the UI. Adds `completed`, which isn't stored in the database:
/// a scheduled lesson whose end time has passed.
enum LessonDisplayStatus: CaseIterable, Sendable {
    case scheduled, pending, cancelled, completed

    /// User-facing name, e.g. "Pending".
    var title: String {
        switch self {
        case .scheduled: return "Scheduled"
        case .pending: return "Pending"
        case .cancelled: return "Cancelled"
        case .completed: return "Completed"
        }
    }

    var symbol: String {
        switch self {
        case .completed: return "checkmark.circle.fill"
        case .scheduled: return "calendar"
        case .pending: return "hourglass"
        case .cancelled: return "xmark.circle.fill"
        }
    }
}

/// Mirrors the Postgres `user_type` enum (used by `Profiles.user_type` and `Lessons.proposed_by`).
enum UserType: String, Codable, CaseIterable, Sendable {
    case student, instructor
}

/// A row in `public.Lessons`.
struct Lesson: Codable, Identifiable, Hashable, Sendable {
    static let tableName = "Lessons"

    let id: UUID
    let instructorID: UUID
    let studentID: UUID
    /// Set by the database (`now()`); never sent when inserting.
    let createdAt: Date
    var startsAt: Date
    var endsAt: Date
    let proposedBy: UserType
    /// `smallint` in Postgres, so it must stay within -32,768...32,767.
    var invoicedAmount: Int?
    var lessonStatus: LessonStatus
    var cancelledAt: Date?
    var cancelledBy: UUID?

    enum CodingKeys: String, CodingKey {
        case id = "lesson_id"
        case instructorID = "instructor_id"
        case studentID = "student_id"
        case createdAt = "created_at"
        case startsAt = "starts_at"
        case endsAt = "ends_at"
        case proposedBy = "proposed_by"
        case invoicedAmount = "invoiced_amount"
        case lessonStatus = "lesson_status"
        case cancelledAt = "cancelled_at"
        case cancelledBy = "cancelled_by"
    }

    /// Creates a lesson. The ID is generated on the client so related `LessonAddresses`
    /// rows can reference it in the same request flow.
    init(id: UUID = UUID(),
         instructorID: UUID,
         studentID: UUID,
         createdAt: Date = .now,
         startsAt: Date,
         endsAt: Date,
         proposedBy: UserType,
         invoicedAmount: Int? = nil,
         lessonStatus: LessonStatus = .pending,
         cancelledAt: Date? = nil,
         cancelledBy: UUID? = nil) {
        self.id = id
        self.instructorID = instructorID
        self.studentID = studentID
        self.createdAt = createdAt
        self.startsAt = startsAt
        self.endsAt = endsAt
        self.proposedBy = proposedBy
        self.invoicedAmount = invoicedAmount
        self.lessonStatus = lessonStatus
        self.cancelledAt = cancelledAt
        self.cancelledBy = cancelledBy
    }

    /// The status to show in the UI; scheduled lessons that have ended count as completed.
    func displayStatus(at now: Date = .now) -> LessonDisplayStatus {
        switch lessonStatus {
        case .pending: return .pending
        case .cancelled: return .cancelled
        case .scheduled: return endsAt <= now ? .completed : .scheduled
        }
    }

    /// Length of the lesson in whole minutes.
    var durationMinutes: Int {
        Int(endsAt.timeIntervalSince(startsAt) / 60)
    }

    /// Encodes everything except `created_at`, so the database default (`now()`) is used
    /// instead of the device clock. `nil` optionals are omitted.
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(instructorID, forKey: .instructorID)
        try container.encode(studentID, forKey: .studentID)
        try container.encode(startsAt, forKey: .startsAt)
        try container.encode(endsAt, forKey: .endsAt)
        try container.encode(proposedBy, forKey: .proposedBy)
        try container.encodeIfPresent(invoicedAmount, forKey: .invoicedAmount)
        try container.encode(lessonStatus, forKey: .lessonStatus)
        try container.encodeIfPresent(cancelledAt, forKey: .cancelledAt)
        try container.encodeIfPresent(cancelledBy, forKey: .cancelledBy)
    }
}

// MARK: - Sample data

extension Lesson {
    /// Placeholder IDs used until profiles are loaded from Supabase Auth.
    static let sampleStudentID = UUID()
    static let sampleInstructorID = UUID()

    static let samples: [Lesson] = [
        sample(createdOn: (2026, 12, 10), startsAt: (2026, 12, 15, 10, 0), minutes: 60, status: .scheduled, invoicedAmount: 75),
        sample(createdOn: (2026, 12, 12), startsAt: (2026, 12, 18, 16, 30), minutes: 60, status: .cancelled, cancelledOn: (2026, 12, 17)),
        sample(createdOn: (2026, 12, 20), startsAt: (2026, 12, 29, 9, 0), minutes: 90, status: .scheduled),
        sample(createdOn: (2026, 12, 21), startsAt: (2026, 12, 31, 14, 0), minutes: 180, status: .scheduled),
        sample(createdOn: (2026, 12, 23), startsAt: (2027, 1, 5, 11, 15), minutes: 60, status: .pending)
    ]

    /// Builds a sample lesson from readable calendar values in the device's time zone.
    private static func sample(
        createdOn created: (year: Int, month: Int, day: Int),
        startsAt start: (year: Int, month: Int, day: Int, hour: Int, minute: Int),
        minutes: Int,
        status: LessonStatus,
        invoicedAmount: Int? = nil,
        cancelledOn cancelled: (year: Int, month: Int, day: Int)? = nil
    ) -> Lesson {
        let calendar = Calendar.current
        func day(_ value: (year: Int, month: Int, day: Int)) -> Date {
            calendar.date(from: DateComponents(year: value.year, month: value.month, day: value.day, hour: 9)) ?? .now
        }
        let startsAt = calendar.date(from: DateComponents(year: start.year, month: start.month, day: start.day,
                                                          hour: start.hour, minute: start.minute)) ?? .now
        return Lesson(instructorID: sampleInstructorID,
                      studentID: sampleStudentID,
                      createdAt: day(created),
                      startsAt: startsAt,
                      endsAt: startsAt.addingTimeInterval(TimeInterval(minutes * 60)),
                      proposedBy: .student,
                      invoicedAmount: invoicedAmount,
                      lessonStatus: status,
                      cancelledAt: cancelled.map(day),
                      cancelledBy: cancelled == nil ? nil : sampleStudentID)
    }
}

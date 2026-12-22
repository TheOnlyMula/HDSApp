//
//  Profiles.swift
//  HDSApp
//

import Foundation

/// A row in `public.Profiles`. `user_id` is the Supabase Auth user ID.
struct Profile: Codable, Identifiable, Hashable, Sendable {
    static let tableName = "Profiles"

    let id: UUID
    var licenceNumber: String
    var userType: UserType
    /// For students, the instructor they're assigned to.
    var instructorID: UUID?
    var fullName: String?
    var pronouns: String?

    enum CodingKeys: String, CodingKey {
        case id = "user_id"
        case licenceNumber = "licence_number"
        case userType = "user_type"
        case instructorID = "instructor_id"
        case fullName = "full_name"
        case pronouns
    }

    /// The name to show in the UI, falling back when `full_name` hasn't been set.
    var displayName: String {
        guard let fullName, !fullName.isEmpty else { return "Unnamed \(userType.rawValue)" }
        return fullName
    }
}

// MARK: - Sample data

extension Profile {
    static let sample = Profile(id: Lesson.sampleStudentID,
                                licenceNumber: "12345678",
                                userType: .student,
                                instructorID: Lesson.sampleInstructorID,
                                fullName: "Sam Taylor",
                                pronouns: "They/them")
}

//
//  DefaultAddresses.swift
//  HDSApp
//

import Foundation

/// A row in `public.DefaultAddresses`: a user's saved address, used to pre-fill lesson requests.
struct DefaultAddress: Codable, Identifiable, Hashable, Sendable {
    static let tableName = "DefaultAddresses"

    /// One default address per user, so the user ID is the identity.
    let userID: UUID
    var address1: String
    var address2: String?
    var suburb: String
    var state: String
    var postcode: String

    var id: UUID { userID }

    enum CodingKeys: String, CodingKey {
        case userID = "user_id"
        case address1
        case address2
        case suburb
        case state
        case postcode
    }

    init(userID: UUID, address: PostalAddress) {
        self.userID = userID
        self.address1 = address.address1
        self.address2 = address.address2
        self.suburb = address.suburb
        self.state = address.state
        self.postcode = address.postcode
    }

    var address: PostalAddress {
        PostalAddress(address1: address1, address2: address2, suburb: suburb, state: state, postcode: postcode)
    }
}

// MARK: - Sample Data

extension DefaultAddress {
    static let sample = DefaultAddress(
        userID: Lesson.sampleStudentID,
        address: PostalAddress(address1: "12 Station St", address2: nil,
                               suburb: "Bankstown", state: "NSW", postcode: "2200"))
}

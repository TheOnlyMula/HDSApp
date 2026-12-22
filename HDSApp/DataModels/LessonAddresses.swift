//
//  LessonAddresses.swift
//  HDSApp
//
//  Created by Multazim Mesbah on 24/12/2026.
//

import Foundation

/// Mirrors the Postgres `lesson_address_type` enum. Raw values must match the enum labels exactly.
enum LessonAddressType: String, Codable, CaseIterable, Sendable {
    case pickup, dropoff

    var title: String {
        switch self {
        case .pickup: return "Pick-up"
        case .dropoff: return "Drop-off"
        }
    }

    var symbol: String {
        switch self {
        case .pickup: return "mappin.and.ellipse"
        case .dropoff: return "door.right.hand.open"
        }
    }
}

/// A row in `public.LessonAddresses`. Each lesson has at most one address per type.
struct LessonAddress: Codable, Identifiable, Hashable, Sendable {
    static let tableName = "LessonAddresses"

    let lessonID: UUID
    var address1: String
    var address2: String?
    var suburb: String
    var state: String
    var postcode: String
    let addressType: LessonAddressType

    /// The primary key is (`lesson_id`, `address_type`), so both parts make up the identity.
    var id: String { "\(lessonID.uuidString)-\(addressType.rawValue)" }

    enum CodingKeys: String, CodingKey {
        case lessonID = "lesson_id"
        case address1
        case address2
        case suburb
        case state
        case postcode
        case addressType = "address_type"
    }

    init(lessonID: UUID, addressType: LessonAddressType, address: PostalAddress) {
        self.lessonID = lessonID
        self.addressType = addressType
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

// MARK: - Sample data

extension LessonAddress {
    /// One pick-up address for each `Lesson.samples` entry.
    static let samples: [LessonAddress] = {
        let addresses = [
            PostalAddress(address1: "12 Station St", address2: nil, suburb: "Bankstown", state: "NSW", postcode: "2200"),
            PostalAddress(address1: "12 Station St", address2: nil, suburb: "Bankstown", state: "NSW", postcode: "2200"),
            PostalAddress(address1: "48 College Rd", address2: "Building B", suburb: "Kensington", state: "NSW", postcode: "2033"),
            PostalAddress(address1: "1 North Terrace", address2: "Shop 4", suburb: "Bankstown", state: "NSW", postcode: "2200"),
            PostalAddress(address1: "12 Station St", address2: nil, suburb: "Bankstown", state: "NSW", postcode: "2200")
        ]
        return zip(Lesson.samples, addresses).map { lesson, address in
            LessonAddress(lessonID: lesson.id, addressType: .pickup, address: address)
        }
    }()
}

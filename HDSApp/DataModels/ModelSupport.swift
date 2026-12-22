//
//  ModelSupport.swift
//  HDSApp
//
//  Shared value types used by the Supabase data models.
//

import Foundation

// MARK: - PostalAddress

/// The address columns shared by `LessonAddresses` and `DefaultAddresses`.
struct PostalAddress: Hashable, Sendable {
    var address1: String
    var address2: String?
    var suburb: String
    var state: String
    var postcode: String

    /// A single-line address, e.g. `"12 Station St, Unit 3, Bankstown NSW 2200"`.
    var formatted: String {
        let street = [address1, address2]
            .compactMap { $0 }
            .filter { !$0.isEmpty }
            .joined(separator: ", ")
        return "\(street), \(suburb) \(state) \(postcode)"
    }
}

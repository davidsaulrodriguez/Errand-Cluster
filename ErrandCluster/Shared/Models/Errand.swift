//
//  Errand.swift
//  ErrandCluster
//
//  Created by David Rodriguez on 3/26/26.
//


import Foundation
import SwiftData
import CoreLocation

enum ErrandCategory: String, CaseIterable, Codable {
    case shopping
    case groceries
    case admin
    case medical
    case personal
    case other
}

@Model
final class Errand {
    @Attribute(.unique) var id: UUID
    var title: String
    var notes: String?
    var categoryRaw: String

    var latitude: Double
    var longitude: Double
    var placeName: String?

    var deadline: Date?
    var isCompleted: Bool

    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        notes: String? = nil,
        category: ErrandCategory = .other,
        latitude: Double,
        longitude: Double,
        placeName: String? = nil,
        deadline: Date? = nil,
        isCompleted: Bool = false,
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.title = title
        self.notes = notes
        self.categoryRaw = category.rawValue
        self.latitude = latitude
        self.longitude = longitude
        self.placeName = placeName
        self.deadline = deadline
        self.isCompleted = isCompleted
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

// MARK: - Convenience

extension Errand {
    var category: ErrandCategory {
        get { ErrandCategory(rawValue: categoryRaw) ?? .other }
        set { categoryRaw = newValue.rawValue }
    }

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    func location() -> CLLocation {
        CLLocation(latitude: latitude, longitude: longitude)
    }
}

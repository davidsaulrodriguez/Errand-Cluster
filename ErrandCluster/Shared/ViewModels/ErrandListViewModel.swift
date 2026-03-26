//
//  ErrandListViewModel.swift
//  ErrandCluster
//
//  Created by David Rodriguez on 3/26/26.
//


import Foundation
import SwiftData
import CoreLocation
import Combine

@MainActor
final class ErrandListViewModel: ObservableObject {
    @Published var radiusKm: Double = 5
    @Published var plannedTrip: TripPlanner.PlannedTrip?

    init() {}

    func addSampleErrandsIfNeeded(using modelContext: ModelContext) {
        let fetch = FetchDescriptor<Errand>()
        if let count = try? modelContext.fetch(fetch).count, count > 0 {
            return
        }

        // For now, seed a few sample errands around a fixed point (e.g., Charlotte)
        let baseLat = 35.2271
        let baseLon = -80.8431

        let samples: [Errand] = [
            Errand(
                title: "Grocery store",
                category: .groceries,
                latitude: baseLat + 0.01,
                longitude: baseLon + 0.01,
                placeName: "Local Grocer"
            ),
            Errand(
                title: "Post office",
                category: .admin,
                latitude: baseLat + 0.015,
                longitude: baseLon - 0.005,
                placeName: "USPS"
            ),
            Errand(
                title: "Pharmacy",
                category: .medical,
                latitude: baseLat - 0.008,
                longitude: baseLon + 0.012,
                placeName: "Pharmacy"
            )
        ]

        for errand in samples {
            modelContext.insert(errand)
        }

        try? modelContext.save()
    }

    func delete(_ errand: Errand, using modelContext: ModelContext) {
        modelContext.delete(errand)
        try? modelContext.save()
    }

    func planTripFrom(anchorCoordinate: CLLocationCoordinate2D, anchorName: String? = nil, errands: [Errand]) {
        let radiusMeters = radiusKm * 1_000
        plannedTrip = TripPlanner.planTrip(
            anchorCoordinate: anchorCoordinate,
            anchorName: anchorName,
            radiusMeters: radiusMeters,
            errands: errands
        )
    }
}


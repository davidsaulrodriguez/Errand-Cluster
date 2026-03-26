//
//  TripPlanner.swift
//  ErrandCluster
//
//  Created by David Rodriguez on 3/26/26.
//


import Foundation
import CoreLocation

struct TripPlanner {
    struct PlannedStop: Identifiable {
        let id: UUID
        let errand: Errand
        let distanceFromPrevious: CLLocationDistance
    }

    struct PlannedTrip {
        let anchorCoordinate: CLLocationCoordinate2D
        let anchorName: String?
        let radiusMeters: CLLocationDistance
        let stops: [PlannedStop]
        let totalDistanceMeters: CLLocationDistance
    }
}

extension TripPlanner {
    
    static func planTrip(
        anchorCoordinate: CLLocationCoordinate2D,
        anchorName: String? = nil,
        radiusMeters: CLLocationDistance,
        errands: [Errand]
    ) -> PlannedTrip {
        let anchorLocation = CLLocation(latitude: anchorCoordinate.latitude,
                                        longitude: anchorCoordinate.longitude)
        
        // 1. Filter errands by radius
        let inRadius = errands.filter { errand in
            let distance = anchorLocation.distance(from: errand.location())
            return distance <= radiusMeters && !errand.isCompleted
        }
        
        guard !inRadius.isEmpty else {
            return PlannedTrip(
                anchorCoordinate: anchorCoordinate,
                anchorName: anchorName,
                radiusMeters: radiusMeters,
                stops: [],
                totalDistanceMeters: 0
            )
        }
        
        // 2. Greedy nearest-neighbor ordering
        var remaining = inRadius
        var orderedStops: [PlannedStop] = []
        
        var currentLocation = anchorLocation
        var totalDistance: CLLocationDistance = 0
        
        while !remaining.isEmpty {
            // find closest errand to currentLocation
            var bestIndex = 0
            var bestDistance = CLLocationDistance.greatestFiniteMagnitude
            
            for (index, candidate) in remaining.enumerated() {
                let distance = currentLocation.distance(from: candidate.location())
                if distance < bestDistance {
                    bestDistance = distance
                    bestIndex = index
                }
            }
            
            let nextErrand = remaining.remove(at: bestIndex)
            totalDistance += bestDistance
            
            let stop = PlannedStop(
                id: nextErrand.id,
                errand: nextErrand,
                distanceFromPrevious: bestDistance
            )
            orderedStops.append(stop)
            
            currentLocation = nextErrand.location()
        }
        
        return PlannedTrip(
            anchorCoordinate: anchorCoordinate,
            anchorName: anchorName,
            radiusMeters: radiusMeters,
            stops: orderedStops,
            totalDistanceMeters: totalDistance
        )
    }
}

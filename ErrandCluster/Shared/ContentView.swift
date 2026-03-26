//
//  ContentView.swift
//  ErrandCluster
//
//  Created by David Rodriguez on 3/26/26.
//

import SwiftUI
import SwiftData
import CoreLocation
import Combine

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Errand.createdAt, order: .reverse) private var errands: [Errand]
    
    @StateObject private var viewModel = ErrandListViewModel()
    
    var body: some View {
        NavigationStack {
            VStack {
                if errands.isEmpty {
                    ContentUnavailableView(
                        "No errands yet",
                        systemImage: "list.bullet",
                        description: Text("Tap “Seed sample errands” to add some test data.")
                    )
                } else {
                    List {
                        Section("Errands") {
                            ForEach(errands) { errand in
                                VStack(alignment: .leading) {
                                    Text(errand.title)
                                        .font(.headline)
                                    if let place = errand.placeName {
                                        Text(place)
                                            .font(.subheadline)
                                            .foregroundStyle(.secondary)
                                    }
                                    Text(errand.category.rawValue.capitalized)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .onDelete(perform: deleteItems)
                        }
                        
                        if let trip = viewModel.plannedTrip {
                            Section("Planned Trip") {
                                Text("Total extra distance: \(trip.totalDistanceMeters / 1000, specifier: "%.1f") km")
                                    .font(.subheadline)
                                
                                ForEach(trip.stops) { stop in
                                    HStack {
                                        VStack(alignment: .leading) {
                                            Text(stop.errand.title)
                                            if let place = stop.errand.placeName {
                                                Text(place)
                                                    .font(.caption)
                                                    .foregroundStyle(.secondary)
                                            }
                                        }
                                        Spacer()
                                        if stop.distanceFromPrevious > 0 {
                                            Text("\(stop.distanceFromPrevious / 1000, specifier: "%.1f") km")
                                                .font(.caption2)
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                
                VStack {
                    HStack {
                        Text("Radius: \(viewModel.radiusKm, specifier: "%.1f") km")
                        Slider(value: $viewModel.radiusKm, in: 1...25, step: 1)
                    }
                    .padding(.horizontal)
                    
                    HStack {
                        Button("Seed sample errands") {
                            viewModel.addSampleErrandsIfNeeded(using: modelContext)
                        }
                        .buttonStyle(.bordered)
                        
                        Spacer()
                        
                        Button("Plan from anchor") {
                            // For now, use the same fixed anchor as the seed points
                            let anchor = CLLocationCoordinate2D(latitude: 35.2271, longitude: -80.8431)
                            viewModel.planTripFrom(anchorCoordinate: anchor,
                                                   anchorName: "Home",
                                                   errands: errands)
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(errands.isEmpty)
                    }
                    .padding()
                }
            }
            .navigationTitle("Errand Cluster")
        }
    }
    
    private func deleteItems(at offsets: IndexSet) {
        for index in offsets {
            let errand = errands[index]
            viewModel.delete(errand, using: modelContext)
        }
    }
}

#Preview {
    let container: ModelContainer = try! ModelContainer(for: Errand.self)
    return ContentView()
        .modelContainer(container)
}

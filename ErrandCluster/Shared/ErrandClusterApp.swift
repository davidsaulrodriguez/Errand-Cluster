//
//  ErrandClusterApp.swift
//  ErrandCluster
//
//  Created by David Rodriguez on 3/26/26.
//

import SwiftUI
import SwiftData

@main
struct ErrandClusterApp: App {
    
    // Shared container for all platforms
        var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Errand.self
        ])
        
        let configurations = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )
        
        do {
            return try ModelContainer(
                for: schema,
                configurations: [configurations]
            )
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    } ()
    
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}


//
//  DexApp.swift
//  Dex
//
//  Created by Omar Bustanji on 30/12/2025.
//

import SwiftUI
import SwiftData

@main
struct DexApp: App {
    
    var sharedModelContainer: ModelContainer = {
        
        let schema = Schema([
            Pokemon.self
        ])
        
        let config = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )
        do {
            return try ModelContainer(
                for: schema,
                configurations: [config]
            )
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }()
    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(sharedModelContainer)
        }
    }
}

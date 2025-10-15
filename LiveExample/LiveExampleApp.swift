//
//  LiveExampleApp.swift
//  LiveExample
//
//  Created by Quang Tran Minh on 16/10/25.
//

import SwiftUI
import BackgroundTasks

@main
struct LiveExampleApp: App {
    var countdownManager = CountdownManager()
    
    init() {
        // Register background task when app launches
        countdownManager.registerBackgroundTask()
        
        // Request notification permissions
        countdownManager.requestNotificationPermission()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .backgroundTask(.appRefresh(CountdownManager.backgroundTaskIdentifier)) {
            // Handle background task at app level
            await handleBackgroundRefresh()
        }
    }
    
    private func handleBackgroundRefresh() async {
        // This will be called when the background task runs
        // The actual logic is handled in CountdownManager
    }
}

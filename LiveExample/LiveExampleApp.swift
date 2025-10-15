//
//  LiveExampleApp.swift
//  LiveExample
//
//  Created by Quang Tran Minh on 16/10/25.
//

import SwiftUI

@main
struct LiveExampleApp: App {
    var countdownManager = CountdownManager()
    
    init() {
        // Request notification permissions
        countdownManager.requestNotificationPermission()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

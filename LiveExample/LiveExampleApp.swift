//
//  LiveExampleApp.swift
//  LiveExample
//
//  Created by Quang Tran Minh on 16/10/25.
//

import SwiftUI

@main
struct LiveExampleApp: App {
    @StateObject private var countdownManager = CountdownManager()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(countdownManager)
        }
        .onChange(of: scenePhase) { newPhase in
            switch newPhase {
            case .active:
                print("App became active - refreshing activity state")
                countdownManager.refreshActivityState()
                countdownManager.handleAppBecomesActive()
            case .background:
                print("App going to background")
                countdownManager.handleAppGoingToBackground()
            case .inactive:
                print("App becoming inactive")
            @unknown default:
                print("Unknown scene phase: \(newPhase)")
            }
        }
    }
}

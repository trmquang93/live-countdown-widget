//
//  ContentView.swift
//  LiveExample
//
//  Created by Quang Tran Minh on 16/10/25.
//

import SwiftUI
import ActivityKit

struct ContentView: View {
    @EnvironmentObject var countdownManager: CountdownManager
    @State private var eventName: String = "Meeting"
    @State private var selectedDuration: TimeInterval = 300 // 5 minutes

    @State private var isCountingDown: Bool = false
    
    private let durationOptions: [String: TimeInterval] = [
        "1 minute": 60,
        "5 minutes": 300,
        "10 minutes": 600,
        "30 minutes": 1800,
        "1 hour": 3600
    ]
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Live Activity Countdown")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                if ActivityAuthorizationInfo().areActivitiesEnabled {
                    VStack(spacing: 16) {
                        Text("Activity Status: \(countdownManager.activity != nil ? "Active" : "Inactive")")
                            .foregroundColor(countdownManager.activity != nil ? .green : .gray)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Event Name:")
                                .font(.headline)
                            TextField("Enter event name", text: $eventName)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Duration:")
                                .font(.headline)
                            Picker("Duration", selection: $selectedDuration) {
                                ForEach(Array(durationOptions.keys.sorted()), id: \.self) { key in
                                    Text(key).tag(durationOptions[key] ?? 300)
                                }
                            }
                            .pickerStyle(MenuPickerStyle())
                        }
                        
                        if isCountingDown {
                            VStack(spacing: 8) {
                                Text(countdownManager.formatTime(countdownManager.currentTimeRemaining))
                                    .font(.system(size: 48, weight: .bold, design: .monospaced))
                                    .foregroundColor(countdownManager.currentTimeRemaining < 60 ? .red : .primary)
                                
                                HStack(spacing: 20) {
                                    Button(action: togglePause) {
                                        Label(countdownManager.isTimerPaused ? "Resume" : "Pause", systemImage: countdownManager.isTimerPaused ? "play.fill" : "pause.fill")
                                    }
                                    .buttonStyle(.bordered)
                                    .tint(.orange)
                                    
                                    Button(action: stopCountdown) {
                                        Label("Stop", systemImage: "stop.fill")
                                    }
                                    .buttonStyle(.bordered)
                                    .tint(.red)
                                }
                            }
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                        } else {
                            Button(action: startCountdown) {
                                Text("Start Countdown")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.blue)
                                    .cornerRadius(12)
                            }
                        }
                    }
                    .padding()
                } else {
                    Text("Live Activities are not available")
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                        .padding()
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("Countdown Live Activity")
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
            // Handle app going to background - calculate time
            countdownManager.handleAppGoingToBackground()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            // Handle app becoming active - calculate elapsed time
            countdownManager.handleAppBecomesActive()

            // Update UI state if countdown finished automatically
            if isCountingDown && countdownManager.activity == nil {
                isCountingDown = false
            }
        }
        .onAppear {
            // Sync UI state with the current activity state
            syncUIStateWithActivity()
        }
        .onChange(of: countdownManager.currentTimeRemaining) { _ in
            // Update UI state when countdown changes
            syncUIStateWithActivity()
        }
    }
    
    private func startCountdown() {
        countdownManager.startActivity(eventName: eventName, duration: selectedDuration)
        isCountingDown = true
    }
    
    private func togglePause() {
        if countdownManager.isTimerPaused {
            countdownManager.resumeActivity()
        } else {
            countdownManager.pauseActivity()
        }
    }
    
    private func stopCountdown() {
        countdownManager.stopActivity()
        isCountingDown = false
    }

    private func syncUIStateWithActivity() {
        // Update UI state based on whether there's an active activity
        if countdownManager.activity != nil {
            isCountingDown = true
            print("UI synced: Found active activity, setting isCountingDown = true")
        } else {
            isCountingDown = false
            print("UI synced: No active activity, setting isCountingDown = false")
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(CountdownManager())
}

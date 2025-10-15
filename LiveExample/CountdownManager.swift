//
//  CountdownManager.swift
//  LiveExample
//
//  Created by Quang Tran Minh on 16/10/25.
//

import ActivityKit
import Foundation
import SwiftUI
import UserNotifications
import Combine

@MainActor
class CountdownManager: ObservableObject {
    @Published var activity: Activity<CountdownActivityAttributes>? = nil
    @Published var currentTimeRemaining: TimeInterval = 0

    // Background task properties
    private var timer: Timer?
    private var startTime: Date?
    private var totalDuration: TimeInterval = 0
    private var isTimerRunning = false
    private var wasRunningInBackground = false
    private var backgroundStartTime: Date?
    private var cancellables = Set<AnyCancellable>()

    // Timer publisher for UI updates
    private let timerPublisher = Timer.publish(every: 1.0, on: .main, in: .common).autoconnect()
    
    var isTimerPaused: Bool {
        return !isTimerRunning && activity != nil
    }

    init() {
        setupTimerPublisher()
    }

    private func setupTimerPublisher() {
        timerPublisher
            .sink { [weak self] _ in
                self?.updateCountdown()
            }
            .store(in: &cancellables)
    }
    
    func startActivity(eventName: String, duration: TimeInterval) {
        // Stop any existing timer
        stopTimer()

        // Initialize timer properties
        self.totalDuration = duration
        self.isTimerRunning = true
        self.startTime = Date()
        self.wasRunningInBackground = false
        self.backgroundStartTime = nil

        // Initialize the current time remaining
        self.currentTimeRemaining = duration
        
        let attributes = CountdownActivityAttributes(
            eventName: eventName,
            totalTime: duration,
            startTime: Date()
        )
        
        let contentState = CountdownActivityAttributes.ContentState(
            isPaused: false,
            endTime: Date().addingTimeInterval(duration)
        )
        
        do {
            let activity = try Activity<CountdownActivityAttributes>.request(
                attributes: attributes,
                contentState: contentState,
                pushType: nil
            )
            
            self.activity = activity
            print("Countdown Live Activity started successfully")
            
            // Start the timer for UI updates only
            startCountdownTimer()
        } catch {
            print("Error starting countdown activity: \(error)")
        }
    }
    
    func pauseActivity() {
        guard isTimerRunning else { return }
        
        isTimerRunning = false
        stopTimer()
        
        // Update Live Activity with paused state
        updateLiveActivity(isPaused: true)
    }
    
    func resumeActivity() {
        guard !isTimerRunning && activity != nil else { return }
        
        isTimerRunning = true
        
        // Start timer again
        startCountdownTimer()
        
        // Update Live Activity with running state
        updateLiveActivity(isPaused: false)
    }
    
    private func updateLiveActivity(isPaused: Bool = false) {
        guard let activity = activity, let startTime = startTime else { return }
        
        let endTime = isPaused ? nil : startTime.addingTimeInterval(totalDuration)
        let contentState = CountdownActivityAttributes.ContentState(
            isPaused: isPaused,
            endTime: endTime
        )
        
        Task {
            do {
                try await activity.update(using: contentState)
            } catch {
                print("Error updating countdown activity: \(error)")
            }
        }
    }
    
    func stopActivity() {
        stopTimer()

        // Reset timer state
        currentTimeRemaining = 0
        isTimerRunning = false
        startTime = nil
        totalDuration = 0

        guard let activity = activity else { return }

        Task {
            do {
                try await activity.end(dismissalPolicy: .immediate)
                self.activity = nil
                print("Countdown Live Activity ended successfully")
            } catch {
                print("Error ending countdown activity: \(error)")
            }
        }
    }
    
    // MARK: - Timer and Background Task Methods
    
    private func startCountdownTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.updateCountdown()
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
        // Note: Don't remove cancellables here as the timer publisher should continue
        // for UI updates when countdown is running
    }
    
    private func updateCountdown() {
        guard isTimerRunning, let startTime = startTime else { return }

        // Calculate and publish the current time remaining
        let totalElapsed = Date().timeIntervalSince(startTime)
        let timeRemaining = max(0, totalDuration - totalElapsed)
        currentTimeRemaining = timeRemaining

        // Stop timer when countdown reaches zero
        if timeRemaining <= 0 {
            isTimerRunning = false

            // Update Live Activity to remove end time when completed
            updateLiveActivity(isPaused: false)

            // Send completion notification
            scheduleCompletionNotification()
        }
    }
    
    // Call this when app becomes active after being in background
    func handleAppBecomesActive() {
        guard wasRunningInBackground else { return }

        // Update Live Activity with current calculated time
        if isTimerRunning && activity != nil {
            // Calculate and update the current time remaining immediately
            if let startTime = startTime {
                let totalElapsed = Date().timeIntervalSince(startTime)
                let timeRemaining = max(0, totalDuration - totalElapsed)
                currentTimeRemaining = timeRemaining

                // Update Live Activity immediately
                updateLiveActivity(isPaused: false)

                // If countdown finished in background, stop it
                if timeRemaining <= 0 {
                    isTimerRunning = false
                    stopTimer()
                    scheduleCompletionNotification()
                }
                // Note: The timer publisher will continue updating automatically
            }
        }

        wasRunningInBackground = false
        backgroundStartTime = nil
    }
    
    // Call this when app goes to background
    func handleAppGoingToBackground() {
        if isTimerRunning {
            wasRunningInBackground = true
            backgroundStartTime = Date()
            
            // Stop the foreground timer to save resources
            // The countdown continues mathematically via currentTimeRemaining
            timer?.invalidate()
            timer = nil
        }
    }
    
  func scheduleCompletionNotification() {
        let content = UNMutableNotificationContent()
        content.title = "Countdown Complete! ⏰"
        content.body = "Your countdown has finished"
        content.sound = .default
        
        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil // Immediate trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling notification: \(error)")
            }
        }
    }
    
    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                print("Notification permission granted")
            } else if let error = error {
                print("Notification permission error: \(error)")
            }
        }
    }
    
    func formatTime(_ timeInterval: TimeInterval) -> String {
        let totalSeconds = Int(max(0, timeInterval))
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60
        
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }
}

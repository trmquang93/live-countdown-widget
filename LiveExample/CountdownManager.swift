//
//  CountdownManager.swift
//  LiveExample
//
//  Created by Quang Tran Minh on 16/10/25.
//

import ActivityKit
import Combine
import Foundation
import SwiftUI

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
        restoreExistingActivities()
    }

    private func setupTimerPublisher() {
        timerPublisher
            .sink { [weak self] _ in
                self?.updateCountdown()
            }
            .store(in: &cancellables)
    }

    // MARK: - Activity Restoration Methods

    private func restoreExistingActivities() {
        Task {
            await checkForExistingActivities()
        }
    }

    private func checkForExistingActivities() async {
        do {
            let activities = Activity<CountdownActivityAttributes>.activities

            // Filter for activities that are still valid
            let validActivities = activities.filter { activity in
                // Check if the activity should still be running
                let elapsed = Date().timeIntervalSince(activity.attributes.startTime)
                return elapsed < activity.attributes.totalTime
            }

            // If we have valid activities, restore the most recent one
            if let mostRecentActivity = validActivities.max(by: {
                $0.attributes.startTime < $1.attributes.startTime
            }) {
                await MainActor.run {
                    restoreActivity(mostRecentActivity)
                }
            }

            // Clean up any expired activities
            let expiredActivities = activities.filter { activity in
                let elapsed = Date().timeIntervalSince(activity.attributes.startTime)
                return elapsed >= activity.attributes.totalTime
            }

            for expiredActivity in expiredActivities {
                Task {
                    do {
                        try await expiredActivity.end(dismissalPolicy: .immediate)
                        print(
                            "Cleaned up expired activity: \(expiredActivity.attributes.eventName)")
                    } catch {
                        print("Error cleaning up expired activity: \(error)")
                    }
                }
            }

        } catch {
            print("Error checking for existing activities: \(error)")
        }
    }

    private func restoreActivity(_ activity: Activity<CountdownActivityAttributes>) {
        print("Restoring existing activity: \(activity.attributes.eventName)")

        // Restore the activity reference
        self.activity = activity

        // Restore timer state from activity attributes
        self.totalDuration = activity.attributes.totalTime
        self.startTime = activity.attributes.startTime

        // Calculate current time remaining
        let elapsed = Date().timeIntervalSince(activity.attributes.startTime)
        let timeRemaining = max(0, totalDuration - elapsed)
        self.currentTimeRemaining = timeRemaining

        // Determine if the activity should be running or paused based on content state
        if activity.contentState.isPaused {
            self.isTimerRunning = false
            print("Restored activity is paused")
        } else {
            // Check if the activity should still be running
            if timeRemaining > 0 {
                self.isTimerRunning = true
                print("Restored activity is running with \(formatTime(timeRemaining)) remaining")
                // Start the timer to continue updates
                startCountdownTimer()
            } else {
                // Activity has finished but wasn't properly cleaned up
                self.isTimerRunning = false
                print("Restored activity has finished, cleaning up...")
                Task {
                    do {
                        try await activity.end(dismissalPolicy: .immediate)
                        self.activity = nil
                    } catch {
                        print("Error ending finished activity: \(error)")
                    }
                }
            }
        }
    }

    // Public method to manually check for activities (called from app lifecycle)
    func refreshActivityState() {
        Task {
            await checkForExistingActivities()
        }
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

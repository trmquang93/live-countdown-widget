//
//  CountdownManager.swift
//  LiveExample
//
//  Created by Quang Tran Minh on 16/10/25.
//

import ActivityKit
import BackgroundTasks
import Foundation
import SwiftUI
import UserNotifications

@MainActor
class CountdownManager: ObservableObject {
    @Published var activity: Activity<CountdownActivityAttributes>? = nil
    
    // Background task properties
    private var backgroundTask: BGAppRefreshTask?
    private var timer: Timer?
    private var startTime: Date?
    private var totalDuration: TimeInterval = 0
    private var isTimerRunning = false
    private var wasRunningInBackground = false
    private var backgroundStartTime: Date?
    
    // Background task identifier
    static let backgroundTaskIdentifier = "com.liveexample.countdown.update"
    
    // Computed properties for UI
    var currentTimeRemaining: TimeInterval {
        guard let startTime = startTime else { return totalDuration }
        let totalElapsed = Date().timeIntervalSince(startTime)
        return max(0, totalDuration - totalElapsed)
    }
    
    var isTimerPaused: Bool {
        return !isTimerRunning && activity != nil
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
        
        let attributes = CountdownActivityAttributes(
            eventName: eventName,
            totalTime: duration,
            startTime: Date()
        )
        
        let contentState = CountdownActivityAttributes.ContentState(
            timeRemaining: duration,
            isPaused: false
        )
        
        do {
            let activity = try Activity<CountdownActivityAttributes>.request(
                attributes: attributes,
                contentState: contentState,
                pushType: nil
            )
            
            self.activity = activity
            print("Countdown Live Activity started successfully")
            
            // Start the timer and background task
            startCountdownTimer()
            scheduleBackgroundTask()
        } catch {
            print("Error starting countdown activity: \(error)")
        }
    }
    
    func pauseActivity() {
        guard isTimerRunning else { return }
        
        isTimerRunning = false
        stopTimer()
        
        // Update Live Activity with paused state
        let timeRemaining = currentTimeRemaining
        updateLiveActivity(timeRemaining: timeRemaining, isPaused: true)
    }
    
    func resumeActivity() {
        guard !isTimerRunning && activity != nil else { return }
        
        isTimerRunning = true
        
        // Start timer again
        startCountdownTimer()
        
        // Update Live Activity with running state
        let timeRemaining = currentTimeRemaining
        updateLiveActivity(timeRemaining: timeRemaining, isPaused: false)
    }
    
    private func updateLiveActivity(timeRemaining: TimeInterval, isPaused: Bool = false) {
        guard let activity = activity else { return }
        
        let contentState = CountdownActivityAttributes.ContentState(
            timeRemaining: timeRemaining,
            isPaused: isPaused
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
        lastActiveTime = Date()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.updateCountdown()
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
        
        // Cancel background task
        backgroundTask?.setTaskCompleted(success: false)
        backgroundTask = nil
    }
    
    private func updateCountdown() {
        guard isTimerRunning, let startTime = startTime else { return }
        
        let timeRemaining = currentTimeRemaining
        
        // Update Live Activity
        updateLiveActivity(timeRemaining: timeRemaining, isPaused: false)
        
        // Stop timer when countdown reaches zero
        if timeRemaining <= 0 {
            isTimerRunning = false
            stopTimer()
            
            // Send completion notification
            scheduleCompletionNotification()
        }
    }
    
    // Call this when app becomes active after being in background
    func handleAppBecomesActive() {
        guard wasRunningInBackground else { return }
        
        // Update Live Activity with current calculated time
        if isTimerRunning && activity != nil {
            let timeRemaining = currentTimeRemaining
            
            // Update Live Activity immediately
            updateLiveActivity(timeRemaining: timeRemaining, isPaused: false)
            
            // If countdown finished in background, stop it
            if timeRemaining <= 0 {
                isTimerRunning = false
                stopTimer()
                scheduleCompletionNotification()
            } else {
                // Restart the timer for foreground updates if there's still time
                startCountdownTimer()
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
    
    func scheduleBackgroundTask() {
        // Cancel any existing background task
        backgroundTask?.setTaskCompleted(success: false)
        
        BGTaskScheduler.shared.getPendingTaskRequests { requests in
            for request in requests {
                if request.identifier == Self.backgroundTaskIdentifier {
                    BGTaskScheduler.shared.cancel(taskRequestWithIdentifier: request.identifier)
                }
            }
        }
        
        let request = BGAppRefreshTaskRequest(identifier: Self.backgroundTaskIdentifier)
        
        // Schedule task to run every 30 seconds to update the countdown
        request.earliestBeginDate = Date(timeIntervalSinceNow: 30)
        
        do {
            try BGTaskScheduler.shared.submit(request)
            print("Background task scheduled successfully")
        } catch {
            print("Could not schedule background task: \(error)")
        }
    }
    
    func registerBackgroundTask() {
        BGTaskScheduler.shared.register(forTaskWithIdentifier: Self.backgroundTaskIdentifier, 
                                       using: nil) { task in
            self.handleBackgroundTask(task: task as! BGAppRefreshTask)
        }
    }
    
    private func handleBackgroundTask(task: BGAppRefreshTask) {
        self.backgroundTask = task
        
        // Schedule the next background task
        scheduleBackgroundTask()
        
        // Set up an expiration handler
        task.expirationHandler = {
            task.setTaskCompleted(success: false)
        }
        
        // Update countdown if timer is running
        if isTimerRunning {
            updateCountdown()
        }
        
        // Mark task as completed
        task.setTaskCompleted(success: true)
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

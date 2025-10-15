//
//  CountdownWidget.swift
//  CountdownWidget
//
//  Created by Quang Tran Minh on 16/10/25.
//

import WidgetKit
import SwiftUI
import ActivityKit
import Foundation

// Include the CountdownActivityAttributes definition for the widget extension
struct CountdownActivityAttributes: ActivityAttributes, Codable, Hashable {
    public struct ContentState: Codable, Hashable, Equatable {
        var timeRemaining: TimeInterval
        var isPaused: Bool
    }
    
    let eventName: String
    let totalTime: TimeInterval
    let startTime: Date
}

struct CountdownWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: CountdownActivityAttributes.self) { context in
            // Lock Screen presentation
            CountdownLockScreenView(
                eventName: context.attributes.eventName,
                timeRemaining: context.state.timeRemaining,
                totalTime: context.attributes.totalTime,
                isPaused: context.state.isPaused,
                isStale: context.isStale
            )
            .activityBackgroundTint(Color.black.opacity(0.1))
            .activitySystemActionForegroundColor(Color.black)
            
        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded presentation
                DynamicIslandExpandedRegion(.leading) {
                    HStack {
                        Image(systemName: "timer")
                            .foregroundColor(.primary)
                            .font(.caption)
                        Text(context.attributes.eventName)
                            .font(.caption)
                            .fontWeight(.medium)
                            .lineLimit(1)
                    }
                }
                
                DynamicIslandExpandedRegion(.trailing) {
                    VStack(alignment: .trailing) {
                        Text(formatTime(context.state.timeRemaining))
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(context.state.isPaused ? .orange : .primary)
                        
                        if context.state.isPaused {
                            Text("Paused")
                                .font(.caption2)
                                .foregroundColor(.orange)
                        }
                    }
                }
                
                DynamicIslandExpandedRegion(.bottom) {
                    // Progress bar
                    let progress = 1.0 - (context.state.timeRemaining / context.attributes.totalTime)
                    
                    VStack(spacing: 8) {
                        ProgressView(value: progress)
                            .progressViewStyle(LinearProgressViewStyle())
                            .tint(context.state.timeRemaining < 60 ? .red : .primary)
                        
                        HStack {
                            Text("Started: \(formatTime(context.attributes.startTime))")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                            
                            Spacer()
                            
                            if context.state.timeRemaining < 60 {
                                Text("Soon!")
                                    .font(.caption2)
                                    .foregroundColor(.red)
                            }
                        }
                    }
                    .padding(.horizontal)
                }
            } compactLeading: {
                // Compact leading presentation
                Image(systemName: context.state.isPaused ? "pause.circle.fill" : "timer")
                    .foregroundColor(context.state.isPaused ? .orange : .primary)
            } compactTrailing: {
                // Compact trailing presentation
                Text(formatTime(context.state.timeRemaining))
                    .font(.caption2)
                    .fontWeight(.semibold)
                    .foregroundColor(context.state.timeRemaining < 60 ? .red : .primary)
            } minimal: {
                // Minimal presentation
                VStack(spacing: 2) {
                    Image(systemName: context.state.isPaused ? "pause.circle.fill" : "timer")
                        .font(.caption2)
                        .foregroundColor(context.state.isPaused ? .orange : .primary)
                    
                    Text(formatTime(context.state.timeRemaining))
                        .font(.caption2)
                        .fontWeight(.bold)
                        .monospacedDigit()
                        .foregroundColor(context.state.timeRemaining < 60 ? .red : .primary)
                }
            }
        }
    }
    
    private func formatTime(_ timeInterval: TimeInterval) -> String {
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
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

struct CountdownLockScreenView: View {
    let eventName: String
    let timeRemaining: TimeInterval
    let totalTime: TimeInterval
    let isPaused: Bool
    let isStale: Bool
    
    private var progress: Double {
        1.0 - (timeRemaining / totalTime)
    }
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(eventName)
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(isStale ? .secondary : .primary)
                    
                    Text(isPaused ? "Paused" : "Countdown")
                        .font(.caption)
                        .foregroundColor(isPaused ? .orange : .secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text(formatTime(timeRemaining))
                        .font(.system(size: 24, weight: .bold, design: .monospaced))
                        .foregroundColor(timeRemaining < 60 ? .red : (isStale ? .secondary : .primary))
                    
                    if timeRemaining < 60 && !isPaused {
                        Text("Almost done!")
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
            }
            
            ProgressView(value: progress)
                .progressViewStyle(LinearProgressViewStyle())
                .tint(timeRemaining < 60 ? .red : (isPaused ? .orange : .primary))
                .scaleEffect(x: 1, y: 1.5, anchor: .center)
        }
        .padding()
        .opacity(isStale ? 0.7 : 1.0)
    }
    
    private func formatTime(_ timeInterval: TimeInterval) -> String {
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

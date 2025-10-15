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

struct CountdownActivityAttributes: ActivityAttributes, Codable, Hashable {
    public struct ContentState: Codable, Hashable, Equatable {
        var isPaused: Bool
        var endTime: Date?  // Store end time for timer components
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
                endTime: context.state.endTime,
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
                        if let endTime = context.state.endTime, !context.state.isPaused {
                            Text(endTime, style: .timer)
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.primary)
                        } else if let endTime = context.state.endTime {
                            Text(formatTime(endTime.timeIntervalSinceNow))
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.orange)
                        } else {
                            Text("--:--")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.secondary)
                        }
                        
                        if context.state.isPaused {
                            Text("Paused")
                                .font(.caption2)
                                .foregroundColor(.orange)
                        }
                    }
                }
                
                DynamicIslandExpandedRegion(.bottom) {
                    // Progress bar with timer interval for auto-updating
                    VStack(spacing: 8) {
                        if let endTime = context.state.endTime {
                            ProgressView(timerInterval: context.attributes.startTime...endTime, countsDown: true)
                                .progressViewStyle(LinearProgressViewStyle())
                                .tint(endTime.timeIntervalSinceNow < 60 ? .red : .primary)
                        } else {
                            ProgressView(value: 0.0)
                                .progressViewStyle(LinearProgressViewStyle())
                                .tint(.secondary)
                        }
                        
                        HStack {
                            Text("Started: \(formatTime(context.attributes.startTime))")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                            
                            Spacer()
                            
                            if let endTime = context.state.endTime, endTime.timeIntervalSinceNow < 60 && !context.state.isPaused {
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
                if let endTime = context.state.endTime, !context.state.isPaused {
                    Text(endTime, style: .timer)
                        .font(.caption2)
                        .fontWeight(.semibold)
                        .foregroundColor(endTime.timeIntervalSinceNow < 60 ? .red : .primary)
                } else if let endTime = context.state.endTime {
                    Text(formatTime(endTime.timeIntervalSinceNow))
                        .font(.caption2)
                        .fontWeight(.semibold)
                        .foregroundColor(.orange)
                } else {
                    Text("--:--")
                        .font(.caption2)
                        .fontWeight(.semibold)
                        .foregroundColor(.secondary)
                }
            } minimal: {
                // Minimal presentation
                VStack(spacing: 2) {
                    Image(systemName: context.state.isPaused ? "pause.circle.fill" : "timer")
                        .font(.caption2)
                        .foregroundColor(context.state.isPaused ? .orange : .primary)
                    
                    if let endTime = context.state.endTime, !context.state.isPaused {
                        Text(endTime, style: .timer)
                            .font(.caption2)
                            .fontWeight(.bold)
                            .monospacedDigit()
                            .foregroundColor(endTime.timeIntervalSinceNow < 60 ? .red : .primary)
                    } else if let endTime = context.state.endTime {
                        Text(formatTime(endTime.timeIntervalSinceNow))
                            .font(.caption2)
                            .fontWeight(.bold)
                            .monospacedDigit()
                            .foregroundColor(.orange)
                    } else {
                        Text("--:--")
                            .font(.caption2)
                            .fontWeight(.bold)
                            .monospacedDigit()
                            .foregroundColor(.secondary)
                    }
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
    let endTime: Date?
    let totalTime: TimeInterval
    let isPaused: Bool
    let isStale: Bool
    
    private var progress: Double {
        guard let endTime = endTime else { return 0.0 }
        let remaining = max(0, endTime.timeIntervalSinceNow)
        return 1.0 - (remaining / totalTime)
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
                    if let endTime = endTime, !isPaused {
                        Text(endTime, style: .timer)
                            .font(.system(size: 24, weight: .bold, design: .monospaced))
                            .foregroundColor(endTime.timeIntervalSinceNow < 60 ? .red : (isStale ? .secondary : .primary))
                        
                        if endTime.timeIntervalSinceNow < 60 {
                            Text("Almost done!")
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                    } else if let endTime = endTime {
                        Text(formatTime(endTime.timeIntervalSinceNow))
                            .font(.system(size: 24, weight: .bold, design: .monospaced))
                            .foregroundColor(.orange)
                    } else {
                        Text("--:--")
                            .font(.system(size: 24, weight: .bold, design: .monospaced))
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            if let endTime = endTime {
                ProgressView(timerInterval: Date()...endTime, countsDown: true)
                    .progressViewStyle(LinearProgressViewStyle())
                    .tint(endTime.timeIntervalSinceNow < 60 ? .red : (isPaused ? .orange : .primary))
                    .scaleEffect(x: 1, y: 1.5, anchor: .center)
            } else {
                ProgressView(value: 0.0)
                    .progressViewStyle(LinearProgressViewStyle())
                    .tint(.secondary)
                    .scaleEffect(x: 1, y: 1.5, anchor: .center)
            }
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

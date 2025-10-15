//
//  CountdownWidgetLiveActivity.swift
//  CountdownWidget
//
//  Created by Quang Tran Minh on 16/10/25.
//

import ActivityKit
import WidgetKit
import SwiftUI

struct CountdownWidgetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: CountdownActivityAttributes.self) { context in
            // Lock screen/banner UI goes here
            VStack(spacing: 8) {
                Text(context.attributes.eventName)
                    .font(.headline)
                    .fontWeight(.bold)
                
                Text(formatTime(timeRemaining(for: context)))
                    .font(.system(size: 36, weight: .bold, design: .monospaced))
                    .foregroundColor(timeRemaining(for: context) < 60 ? .red : .primary)
                
                if context.state.isPaused {
                    Text("Paused")
                        .font(.caption)
                        .foregroundColor(.orange)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.orange.opacity(0.2))
                        .cornerRadius(4)
                }
            }
            .padding()
            .activityBackgroundTint(Color.black)
            .activitySystemActionForegroundColor(Color.white)

        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded UI goes here.  Compose the expanded UI through
                // various regions, like leading/trailing/center/bottom
                DynamicIslandExpandedRegion(.leading) {
                    VStack(alignment: .leading) {
                        Text("Event")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(context.attributes.eventName)
                            .font(.headline)
                            .lineLimit(1)
                    }
                }
                DynamicIslandExpandedRegion(.trailing) {
                    VStack(alignment: .trailing) {
                        Text("Time Left")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(formatTime(timeRemaining(for: context)))
                            .font(.system(size: 24, weight: .bold, design: .monospaced))
                            .foregroundColor(timeRemaining(for: context) < 60 ? .red : .primary)
                    }
                }
                DynamicIslandExpandedRegion(.bottom) {
                    HStack {
                        if context.state.isPaused {
                            Label("Paused", systemImage: "pause.fill")
                                .font(.caption)
                                .foregroundColor(.orange)
                        } else {
                            Label("Running", systemImage: "play.fill")
                                .font(.caption)
                                .foregroundColor(.green)
                        }
                        
                        Spacer()
                        
                        Text(progressText(attributes: context.attributes))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 8)
                }
            } compactLeading: {
                Image(systemName: context.state.isPaused ? "pause.fill" : "play.fill")
                    .foregroundColor(context.state.isPaused ? .orange : .green)
            } compactTrailing: {
                Text(formatTimeShort(timeRemaining(for: context)))
                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                    .foregroundColor(timeRemaining(for: context) < 60 ? .red : .primary)
            } minimal: {
                Text(context.state.isPaused ? "⏸" : "⏱")
                    .font(.system(size: 16))
            }
            .widgetURL(URL(string: "countdown://"))
            .keylineTint(Color.red)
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
    
    private func formatTimeShort(_ timeInterval: TimeInterval) -> String {
        let totalSeconds = Int(max(0, timeInterval))
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        
        if minutes >= 60 {
            return String(format: "%dh", minutes / 60)
        } else {
            return String(format: "%d:%02d", minutes, seconds)
        }
    }
    
    private func progressText(attributes: CountdownActivityAttributes) -> String {
        let elapsed = Date().timeIntervalSince(attributes.startTime)
        let progress = min(1.0, elapsed / attributes.totalTime)
        let percentComplete = Int(progress * 100)
        return "\(percentComplete)% complete"
    }
    
    // Helper function to calculate time remaining from ContentState
    private func timeRemaining(for context: ActivityViewContext<CountdownActivityAttributes>) -> TimeInterval {
        guard let endTime = context.state.endTime else {
            // If no end time (paused or completed), calculate from attributes
            let elapsed = Date().timeIntervalSince(context.attributes.startTime)
            return max(0, context.attributes.totalTime - elapsed)
        }
        return max(0, endTime.timeIntervalSinceNow)
    }
}

extension CountdownActivityAttributes {
    fileprivate static var preview: CountdownActivityAttributes {
        CountdownActivityAttributes(
            eventName: "Meeting",
            totalTime: 300,
            startTime: Date().addingTimeInterval(-60)
        )
    }
}

extension CountdownActivityAttributes.ContentState {
    fileprivate static var running: CountdownActivityAttributes.ContentState {
        CountdownActivityAttributes.ContentState(
            isPaused: false,
            endTime: Date().addingTimeInterval(240)
        )
    }
     
    fileprivate static var paused: CountdownActivityAttributes.ContentState {
        CountdownActivityAttributes.ContentState(
            isPaused: true,
            endTime: nil
        )
    }
}

#Preview("Lock Screen", as: .content, using: CountdownActivityAttributes.preview) {
   CountdownWidgetLiveActivity()
} contentStates: {
    CountdownActivityAttributes.ContentState.running
    CountdownActivityAttributes.ContentState.paused
}

#Preview("Dynamic Island", as: .dynamicIsland(.expanded), using: CountdownActivityAttributes.preview) {
   CountdownWidgetLiveActivity()
} contentStates: {
    CountdownActivityAttributes.ContentState.running
}

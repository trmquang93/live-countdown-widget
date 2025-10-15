//
//  CountdownActivityAttributes.swift
//  LiveExample
//
//  Created by Quang Tran Minh on 16/10/25.
//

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

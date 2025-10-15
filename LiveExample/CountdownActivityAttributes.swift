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
        var timeRemaining: TimeInterval
        var isPaused: Bool
    }
    
    let eventName: String
    let totalTime: TimeInterval
    let startTime: Date
}

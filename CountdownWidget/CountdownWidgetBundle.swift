//
//  CountdownWidgetBundle.swift
//  CountdownWidget
//
//  Created by Quang Tran Minh on 16/10/25.
//

import WidgetKit
import SwiftUI

@main
struct CountdownWidgetBundle: WidgetBundle {
    var body: some Widget {
        CountdownWidget()
        CountdownWidgetControl()
        CountdownWidgetLiveActivity()
    }
}

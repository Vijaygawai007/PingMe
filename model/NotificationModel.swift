//
//  NotificationModel.swift
//  PingMe
//
//  Created by Vijay on 24/12/26.
//

import Foundation
import SwiftUI

struct AppNotification: Identifiable {
    let id = UUID()
    let title: String
    let message: String
    let time: String
    let icon: String
    let iconColor: Color
    var isUnread: Bool
}

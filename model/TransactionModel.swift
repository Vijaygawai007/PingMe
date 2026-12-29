//
//  SummaryItem.swift
//  PingMe
//
//  Created by Vijay on 20/12/26.
//

import Foundation
import SwiftUI

// 1. Data model for each summary card
struct Transaction: Identifiable {
    let id = UUID()
    let title: String
    let date: String
    let amount: Double
    let isIncome: Bool
    let icon: String
}


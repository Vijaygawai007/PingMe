//
//  SummaryItem.swift
//  PingMe
//
//  Created by Vijay on 20/12/26.
//
//
//  SummaryItem.swift
//  PingMe
//
//  Created by Vijay on 20/12/26.
//

import Foundation
import SwiftUI
internal import CoreData

struct Transaction: Identifiable {
    let id: UUID
    let title: String
    let date: String
    let amount: Double
    let isIncome: Bool
    let icon: String
    let billText: String
    let createdAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        date: String,
        amount: Double,
        isIncome: Bool,
        icon: String,
        billText: String = "",
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.date = date
        self.amount = amount
        self.isIncome = isIncome
        self.icon = icon
        self.billText = billText
        self.createdAt = createdAt
    }

    init(entity: TransactionEntity) {
        self.id = entity.id ?? UUID()
        self.title = entity.title ?? "Untitled"
        self.date = entity.date ?? ""
        self.amount = entity.amount
        self.isIncome = entity.isIncome
        self.icon = entity.icon ?? "doc.text.fill"
        self.billText = entity.billText ?? ""
        self.createdAt = entity.createdAt ?? Date()
    }
}

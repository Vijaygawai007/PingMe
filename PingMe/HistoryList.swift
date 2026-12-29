//
//  HistoryList.swift
//  PingMe
//
//  Created by Vijay on 24/12/26.
//
import SwiftUI

// 2. Transaction History List View (Card Style)
struct HistoryList: View {
    let transactions: [Transaction] = transac().trans
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Transactions")
                .font(.headline)
                .padding(.horizontal)
            
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(transactions) { item in
                        HStack(spacing: 14) {
                            // Icon Badge
                            Image(systemName: item.icon)
                                .font(.system(size: 16))
                                .foregroundStyle(item.isIncome ? .green : .red)
                                .frame(width: 44, height: 44)
                                .background((item.isIncome ? Color.green : Color.red).opacity(0.15))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            
                            // Title & Date
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.title)
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .foregroundStyle(.primary)
                                Text(item.date)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            
                            Spacer()
                            
                            // Amount
                            Text("\(item.isIncome ? "+" : "-")₹\(item.amount, specifier: "%.0f")")
                                .font(.subheadline)
                                .fontWeight(.bold)
                                .foregroundStyle(item.isIncome ? .green : .red)
                        }
                        .padding(14)
                        .background(Color(.systemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .shadow(color: .black.opacity(0.06), radius: 6, x: 0, y: 3)
                    }
                }
                .padding(.horizontal)
                .padding(.vertical, 6)
            }
        }
    }
}

#Preview {
    HistoryList()
}

//
//  charts.swift
//  PingMe
//
//  Created by Vijay on 29/12/26.
//

import SwiftUI
import Charts

// Helper struct to hold grouped chart totals
struct GroupedExpense: Identifiable {
    let id = UUID()
    let title: String
    let total: Double
}

struct charts: View {
    // Whenever this array changes in your parent view, SwiftUI automatically redraws this view
    let transactions: [Transaction]
    
    // MARK: - Live Computed Totals
    private var totalIncome: Double {
        transactions
            .filter { $0.isIncome && $0.amount.isFinite && $0.amount > 0 }
            .reduce(0) { $0 + $1.amount }
    }
    
    private var totalExpense: Double {
        transactions
            .filter { !$0.isIncome && $0.amount.isFinite && $0.amount > 0 }
            .reduce(0) { $0 + $1.amount }
    }
    
    private var totalSavings: Double {
        totalIncome - totalExpense
    }
    
    private var savingsRate: Double {
        guard totalIncome > 0 else { return 0 }
        return min(100, max(0, (totalSavings / totalIncome) * 100))
    }
    
    private var maxBarValue: Double {
        max(totalIncome, totalExpense, max(totalSavings, 0), 100) * 1.15
    }
    
    // Filter only expenses and group them by title
    private var groupedExpenses: [GroupedExpense] {
        let expensesOnly = transactions.filter { !$0.isIncome && $0.amount.isFinite && $0.amount > 0 }
        let grouped = Dictionary(grouping: expensesOnly, by: { $0.title })
        
        return grouped.map { title, items in
            GroupedExpense(
                title: title,
                total: items.reduce(0) { $0 + $1.amount }
            )
        }
        .sorted { $0.total > $1.total }
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                
                // --- 1. SAVINGS SUMMARY CARD ---
                HStack(spacing: 12) {
                    SummaryMiniCard(
                        title: "Income",
                        amount: totalIncome,
                        color: .green
                    )
                    SummaryMiniCard(
                        title: "Expense",
                        amount: totalExpense,
                        color: .red
                    )
                    SummaryMiniCard(
                        title: "Savings",
                        amount: totalSavings,
                        color: totalSavings >= 0 ? .blue : .orange
                    )
                }
                
                // Savings Rate Indicator
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Savings Progress")
                            .font(.subheadline.weight(.semibold))
                        Spacer()
                        Text(totalSavings >= 0 ? "\(Int(savingsRate))% of income saved" : "Overspent by ₹\(Int(abs(totalSavings)))")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(totalSavings >= 0 ? .blue : .orange)
                    }
                    
                    ProgressView(
                        value: min(max(totalSavings, 0), max(totalIncome, 1)),
                        total: max(totalIncome, 1)
                    )
                    .tint(totalSavings >= 0 ? .blue : .orange)
                    .scaleEffect(x: 1, y: 1.5, anchor: .center)
                }
                .padding()
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                
                // --- 2. INCOME VS EXPENSE VS SAVINGS BAR CHART ---
                VStack(alignment: .leading, spacing: 12) {
                    Text("Income vs Expense & Savings")
                        .font(.headline)
                    
                    Chart {
                        BarMark(
                            x: .value("Type", "Income"),
                            y: .value("Amount", totalIncome)
                        )
                        .foregroundStyle(.green.gradient)
                        .cornerRadius(8)
                        
                        BarMark(
                            x: .value("Type", "Expense"),
                            y: .value("Amount", totalExpense)
                        )
                        .foregroundStyle(.red.gradient)
                        .cornerRadius(8)
                        
                        BarMark(
                            x: .value("Type", "Savings"),
                            y: .value("Amount", max(totalSavings, 0))
                        )
                        .foregroundStyle(.blue.gradient)
                        .cornerRadius(8)
                    }
                    .chartYScale(domain: 0...maxBarValue)
                    .frame(height: 180)
                    .animation(.easeInOut(duration: 0.35), value: totalIncome + totalExpense)
                }
                .padding()
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                
                // --- 3. EXPENSE BREAKDOWN (DONUT CHART) ---
                VStack(alignment: .leading, spacing: 12) {
                    Text("Expense Breakdown")
                        .font(.headline)
                    
                    if groupedExpenses.isEmpty {
                        Text("No expenses to display yet.")
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, minHeight: 150)
                    } else {
                        Chart(groupedExpenses) { item in
                            SectorMark(
                                angle: .value("Amount", item.total),
                                innerRadius: .ratio(0.6),
                                angularInset: 2
                            )
                            .cornerRadius(6)
                            .foregroundStyle(by: .value("Title", item.title))
                        }
                        .frame(height: 220)
                        .animation(.easeInOut(duration: 0.35), value: totalExpense)
                        .chartBackground { chartProxy in
                            GeometryReader { geometry in
                                if let anchor = chartProxy.plotFrame {
                                    let frame = geometry[anchor]
                                    VStack(spacing: 2) {
                                        Text("Total Spent")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                        Text("₹\(Int(totalExpense))")
                                            .font(.title3.bold())
                                    }
                                    .position(x: frame.midX, y: frame.midY)
                                }
                            }
                        }
                    }
                }
                .padding()
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                
                // --- 4. TOP EXPENSES (BAR CHART) ---
                if !groupedExpenses.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Top Expenses")
                            .font(.headline)
                        
                        Chart(groupedExpenses) { item in
                            BarMark(
                                x: .value("Title", item.title),
                                y: .value("Amount", item.total)
                            )
                            .foregroundStyle(by: .value("Title", item.title))
                            .cornerRadius(8)
                        }
                        .frame(height: 200)
                        .chartLegend(.hidden)
                        .animation(.easeInOut(duration: 0.35), value: totalExpense)
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
            }
            .padding()
        }
    }
}

// Helper Mini Card View for Income, Expense & Savings
struct SummaryMiniCard: View {
    let title: String
    let amount: Double
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text("₹\(Int(amount))")
                .font(.subheadline.bold())
                .foregroundStyle(color)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// Preview with sample data
#Preview {
    charts(transactions: [])
}

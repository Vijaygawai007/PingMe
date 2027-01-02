//
//  HistoryList.swift
//  PingMe
//
//  Created by Vijay on 24/12/26.
//
import SwiftUI
internal import CoreData

struct HistoryList: View {
    @Environment(\.managedObjectContext) private var viewContext
    let selectedDate: Date
    
    // Directly fetches all saved records from Core Data & updates live
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \TransactionEntity.createdAt, ascending: false)],
        animation: .default
    )
    private var savedEntities: FetchedResults<TransactionEntity>
    
    // Only transactions from the selected date
    private var filteredEntities: [TransactionEntity] {
        savedEntities.filter { entity in
            guard let createdAt = entity.createdAt else { return false }
            return Calendar.current.isDate(createdAt, inSameDayAs: selectedDate)
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Transactions • \(selectedDate.formatted(.dateTime.month(.abbreviated).day()))")
                .font(.headline)
                .padding(.horizontal)
            
            if filteredEntities.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "doc.text.magnifyingglass")
                        .font(.system(size: 36))
                        .foregroundStyle(.secondary)
                    Text("No transactions on this date")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text("Tap + to scan a bill or pick another date.")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.top, 40)
            } else {
                List {
                    ForEach(filteredEntities) { item in
                        HStack(spacing: 14) {
                            Image(systemName: item.icon ?? "doc.text.fill")
                                .font(.system(size: 16))
                                .foregroundStyle(item.isIncome ? .green : .red)
                                .frame(width: 44, height: 44)
                                .background((item.isIncome ? Color.green : Color.red).opacity(0.15))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.title ?? "Untitled")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .foregroundStyle(.primary)
                                Text(item.date ?? "")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            
                            Spacer()
                            
                            Text("\(item.isIncome ? "+" : "-")₹\(item.amount, specifier: "%.0f")")
                                .font(.subheadline)
                                .fontWeight(.bold)
                                .foregroundStyle(item.isIncome ? .green : .red)
                        }
                        .padding(14)
                        .background(Color(.systemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                        .listRowBackground(Color.clear)
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                deleteTransaction(item)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .clipped()
            }
        }
        .background(Color(.systemBackground))
    }
    
    private func deleteTransaction(_ transaction: TransactionEntity) {
        withAnimation {
            viewContext.delete(transaction)
            do {
                try viewContext.save()
            } catch {
                print("Failed to delete transaction: \(error.localizedDescription)")
            }
        }
    }
}

#Preview {
    HistoryList(selectedDate: Date())
        .environment(\.managedObjectContext, PersistenceController.shared.container.viewContext)
}

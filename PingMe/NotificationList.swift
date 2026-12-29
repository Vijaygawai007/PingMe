//
//  NotificationList.swift
//  PingMe
//
//  Created by Vijay on 24/12/26.
//

import SwiftUI

// 2. Notification List View
struct NotificationList: View {
    @State private var notifications: [AppNotification] = [
        AppNotification(
            title: "Salary Credited",
            message: "₹12,500 has been added to your total balance.",
            time: "10m ago",
            icon: "arrow.down.left.circle.fill",
            iconColor: .green,
            isUnread: true
        ),
        AppNotification(
            title: "Electricity Bill Reminder",
            message: "Your upcoming bill of ₹1,800 is due tomorrow.",
            time: "2h ago",
            icon: "bolt.circle.fill",
            iconColor: .orange,
            isUnread: true
        ),
        AppNotification(
            title: "High Spending Alert",
            message: "You spent ₹1,200 on Groceries today.",
            time: "Yesterday",
            icon: "exclamationmark.triangle.fill",
            iconColor: .red,
            isUnread: false
        ),
        AppNotification(
            title: "Weekly Summary Ready",
            message: "Your expense report for this week is available.",
            time: "2 days ago",
            icon: "chart.bar.fill",
            iconColor: .blue,
            isUnread: false
        )
    ]
    
    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach($notifications) { $item in
                        HStack(alignment: .top, spacing: 14) {
                            // Icon Badge
                            Image(systemName: item.icon)
                                .font(.system(size: 20))
                                .foregroundStyle(item.iconColor)
                                .frame(width: 44, height: 44)
                                .background(item.iconColor.opacity(0.15))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            
                            // Title, Message & Time
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(item.title)
                                        .font(.subheadline)
                                        .fontWeight(item.isUnread ? .bold : .semibold)
                                        .foregroundStyle(.primary)
                                    
                                    Spacer()
                                    
                                    Text(item.time)
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                                
                                Text(item.message)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(2)
                            }
                            
                            // Unread Blue Dot
                            if item.isUnread {
                                Circle()
                                    .fill(Color.blue)
                                    .frame(width: 8, height: 8)
                                    .padding(.top, 6)
                            }
                        }
                        .padding(14)
                        .background(item.isUnread ? Color.blue.opacity(0.05) : Color(.systemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 3)
                        .onTapGesture {
                            item.isUnread = false // Mark as read when tapped
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.vertical, 12)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Notifications")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Mark all read") {
                        for index in notifications.indices {
                            notifications[index].isUnread = false
                        }
                    }
                    .font(.caption)
                }
            }
        }
    }
}

#Preview {
    NotificationList()
}

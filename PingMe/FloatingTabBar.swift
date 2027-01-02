//
//  FloatingTabBar.swift
//  PingMe
//
//  Created by Vijay on 24/12/26.
//
import SwiftUI
internal import CoreData

// 1. Tab Enum
enum TabItem: Int, CaseIterable {
    case home = 0
    case stats = 1
    case chat = 2
    case profile = 3
    
    var title: String {
        switch self {
        case .home: return "Home"
        case .stats: return "Stats"
        case .chat: return "Chat"
        case .profile: return "Profile"
        }
    }
    
    var icon: String {
        switch self {
        case .home: return "house.fill"
        case .stats: return "chart.bar.fill"
        case .chat: return "bubble.left.and.bubble.right.fill"
        case .profile: return "person.fill"
        }
    }
}

// 2. Floating Tab Bar Component
struct FloatingTabBar: View {
    @Binding var selectedTab: TabItem
    var onPlusTap: () -> Void
    
    var body: some View {
        HStack(spacing: 0) {
            tabButton(for: .home)
            tabButton(for: .stats)
            
            // Center Raised Plus (+) Button
            Button {
                onPlusTap()
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 56, height: 56)
                    .background(Color.color)
                    .clipShape(Circle())
                    .shadow(color: Color.color.opacity(0.4), radius: 8, x: 0, y: 4)
            }
            .buttonStyle(.plain)
            .frame(width: 68)
            .offset(y: -18)
            
            tabButton(for: .chat)
            tabButton(for: .profile)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            Capsule()
                .fill(Color.white)
                .shadow(color: .black.opacity(0.12), radius: 12, x: 0, y: 6)
        )
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
    }
    
    // Helper for each tab icon + label
    @ViewBuilder
    private func tabButton(for tab: TabItem) -> some View {
        let isSelected = selectedTab == tab
        
        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                selectedTab = tab
            }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: tab.icon)
                    .font(.system(size: 20, weight: isSelected ? .bold : .regular))
                Text(tab.title)
                    .font(.system(size: 10, weight: isSelected ? .semibold : .regular))
            }
            .foregroundStyle(isSelected ? Color.accentColor : .gray)
            .frame(maxWidth: .infinity, minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: main view
struct MainTabView: View {
    @State private var selectedTab: TabItem = .home
    @State private var showAddTransaction = false
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \TransactionEntity.createdAt, ascending: false)],
        animation: .default
    )
    private var savedEntities: FetchedResults<TransactionEntity>
   //*******************************
    private var transactions: [Transaction] {
        savedEntities.map(Transaction.init)
    }
  //*******************************
    var body: some View {
            ZStack(alignment: .bottom) {
                contentView
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.bottom, 76) // Keeps content and HistoryList above the tab bar
                    .zIndex(0)
                
                FloatingTabBar(selectedTab: $selectedTab) {
                    showAddTransaction = true
                }
                .zIndex(10) // Always sits on top to receive taps
            }
            .ignoresSafeArea(.keyboard, edges: .bottom)
            .sheet(isPresented: $showAddTransaction) {
                BillScannerSheet()
                    .environment(\.managedObjectContext, PersistenceController.shared.container.viewContext)
            }
        }
    
    @ViewBuilder
    private var contentView: some View {
        switch selectedTab {
        case .home:
            DashBoard()
        case .stats:
            Stats_Screen(transactions: transactions)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(.systemGroupedBackground))
        case .chat:
            Text("Chat View")
                .font(.title)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(.systemGroupedBackground))
        case .profile:
            Text("Profile View")
                .font(.title)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(.systemGroupedBackground))
        }
    }
}

#Preview {
    MainTabView()
        .environment(\.managedObjectContext, PersistenceController.shared.container.viewContext)
}

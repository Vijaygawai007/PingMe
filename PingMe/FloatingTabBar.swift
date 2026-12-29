//
//  FloatingTabBar.swift
//  PingMe
//
//  Created by Vijay on 24/12/26.
//
import SwiftUI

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
        HStack {
            // Left Tabs: Home & Stats
            tabButton(for: .home)
            Spacer()
            tabButton(for: .stats)
            
            Spacer()
            
            // Center Raised Plus (+) Button
            Button {
                onPlusTap()
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 56, height: 56)
                    .background(Color.color) // Matches your app's primary color
                    .clipShape(Circle())
                    .shadow(color: Color.color.opacity(0.4), radius: 8, x: 0, y: 4)
            }
            .offset(y: -18) // Floats the plus button slightly above the bar
            
            Spacer()
            
            // Right Tabs: Chat & Profile
            tabButton(for: .chat)
            Spacer()
            tabButton(for: .profile)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 10)
        .background(
            Capsule()
                .fill(Color.white)
                .shadow(color: .black.opacity(0.12), radius: 12, x: 0, y: 6)
        )
        .padding(.horizontal, 20)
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
            .foregroundStyle(isSelected ? Color.color : .gray)
            .frame(width: 56, height: 48)
            .contentShape(Rectangle()) // Makes the whole frame tappable
        }
        .buttonStyle(.plain)
    }
}
    
    // 3. Main Container View (Connects your screens together)
    struct MainTabView: View {
        @State private var selectedTab: TabItem = .home
        @State private var showAddTransaction = false
        
        var body: some View {
            ZStack(alignment: .bottom) {
                // Switch screens based on selected tab
                Group {
                    switch selectedTab {
                    case .home:
                        DashBoard()
                    case .stats:
                        Stats_Screen(transactions: transac().trans)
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
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .ignoresSafeArea(edges: .bottom)
                
                // Floating Tab Bar pinned to the bottom
                FloatingTabBar(selectedTab: $selectedTab) {
                    showAddTransaction = true
                }
                .zIndex(1) // Keeps tab bar clickable above all screens
            }
            .sheet(isPresented: $showAddTransaction) {
                Text("Add Transaction Screen")
                    .font(.headline)
                    .presentationDetents([.medium])
            }
        }
    }


#Preview {
    MainTabView()
}

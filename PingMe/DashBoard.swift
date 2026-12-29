//
//  DashBoard.swift
//  PingMe
//
//  Created by Vijay on 11/12/26.
//
import SwiftUI

struct DashBoard: View {
    @State private var selectedTab: TabItem = .home
    @State private var showAddTransaction = false
    
    var body: some View {
        VStack(spacing: 20) {
            backBgroud()
            HistoryList()
                .offset(y: -20)
                .frame(height: 400)
                .scrollIndicators(.hidden)
        }
        .safeAreaInset(edge: .bottom) {
            FloatingTabBar(selectedTab: $selectedTab) {
                showAddTransaction = true
            }
        }
        .sheet(isPresented: $showAddTransaction) {
            Text("Add Transaction Screen")
                .font(.headline)
                .presentationDetents([.medium])
        }
    }
}

#Preview {
    DashBoard()
}

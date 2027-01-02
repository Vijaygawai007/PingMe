//
//  DashBoard.swift
//  PingMe
//
//  Created by Vijay on 11/12/26.
//
import SwiftUI
internal import CoreData

struct DashBoard: View {
    @State private var selectedDate = Date()
    
    var body: some View {
        VStack(spacing: 0) {
            backBgroud(selectedDate: $selectedDate)
            
            HistoryList(selectedDate: selectedDate)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .scrollIndicators(.hidden)
                .padding(.top, -20) // Pulls the list up AND expands its bottom height to fill the space
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color(.systemBackground))
    }
}

#Preview {
    DashBoard()
        .environment(\.managedObjectContext, PersistenceController.shared.container.viewContext)
}

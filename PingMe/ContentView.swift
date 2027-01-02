//
//  ContentView.swift
//  PingMe
//
//  Created by Vijay on 10/12/26.
//
//
//

import SwiftUI
internal import CoreData

struct ContentView: View {
    @State private var isActive = false
    
    var body: some View {
        Group {
            if isActive {
                MainTabView()
                    .environment(\.managedObjectContext, PersistenceController.shared.container.viewContext)
                //                DashBoard()
                //                Stats_Screen(transactions: transac().trans)
            } else {
                ZStack {
                    Image("background")
                        .resizable()
                        .ignoresSafeArea()
                    
                    ZStack {
                        Image("expenceTralogo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 130, height: 130)
                            .offset(y: -100)
                        
                        Text("Expence Tracker")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundStyle(Color(.primary))
                        
                        Text("Scan. Track. Save")
                            .offset(y: 30)
                            .font(.system(size: 14))
                            .fontWeight(.ultraLight)
                        
                        VStack {
                            Text("Your personal")
                                .padding(2)
                            Text("Finance Companion")
                        }
                        .offset(y: 100)
                        .font(.system(size: 18))
                        .fontWeight(.bold)
                        .foregroundStyle(Color(.primary))
                        
                        ProgressView()
                            .progressViewStyle(.circular)
                            .tint(Color(.primary))
                            .scaleEffect(1.3)
                            .offset(y: 180)
                    }
                    .splashEntrance()
                }
            }
        }
        .task {
            try? await Task.sleep(for: .seconds(2.5))
            withAnimation(.easeInOut(duration: 0.5)) {
                isActive = true
            }
        }
    }
}
#Preview {
    ContentView()
        .environment(\.managedObjectContext, PersistenceController.shared.container.viewContext)
}

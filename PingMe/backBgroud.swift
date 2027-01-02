//
//  backBgroud.swift
//  PingMe
//
//  Created by Vijay on 23/12/26.
//

import SwiftUI

struct backBgroud: View {
    @Binding var selectedDate: Date
    
    @State private var showNotifications = false
    @State private var notificationCount = 2

    var body: some View {
        
        ZStack {
            // 1. Background Color
            Color.color
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                // Header with Person Icon, Text, and Notification Button
                HStack(spacing: 12) {
                    Image(systemName: "person.circle")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 40, height: 40)
                        .foregroundStyle(.white)
                    
                    Text("Person")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                    
                    Spacer() // Pushes notification button to the right edge
                    
                    // Notification Button with Badge
                    Button {
                        showNotifications = true
                    } label: {
                        ZStack(alignment: .topTrailing) {
                            Image(systemName: "bell.fill")
                                .font(.system(size: 20))
                                .foregroundStyle(.white)
                                .padding(10)
                                .background(Color.background.opacity(0.2))
                                .clipShape(Circle())
                            
                            // Badge (only shows when count > 0)
                            if notificationCount > 0 {
                                Text(notificationCount > 9 ? "9+" : "\(notificationCount)")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundStyle(.white)
                                    .frame(minWidth: 18, minHeight: 18)
                                    .padding(.horizontal, 4)
                                    .background(Color.red)
                                    .clipShape(Capsule())
                                    .offset(x: 4, y: -4)
                            }
                        }
                    }
                    .sheet(isPresented: $showNotifications) {
                        NotificationList()
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                .padding(.bottom, 30)

                // DashBoard Contents
                VStack {
                    Card(selectedDate: $selectedDate)
                        .offset(y: -20)
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(
                    UnevenRoundedRectangle(
                        topLeadingRadius: 80,
                        bottomLeadingRadius: 0,
                        bottomTrailingRadius: 0,
                        topTrailingRadius: 80
                    )
                    .fill(Color(.systemBackground)) // White in Light Mode, Black in Dark Mode
                    .ignoresSafeArea(edges: .bottom)
                )
            }
        }
    }
}

#Preview {
    backBgroud(selectedDate: .constant(Date()))
}

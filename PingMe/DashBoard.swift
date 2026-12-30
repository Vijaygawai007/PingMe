//
//  DashBoard.swift
//  PingMe
//
//  Created by Vijay on 11/12/26.
//
//
//  DashBoard.swift
//  PingMe
//
//  Created by Vijay on 11/12/26.
//
import SwiftUI

struct DashBoard: View {
    var body: some View {
        VStack(spacing: 8) {
            backBgroud()
            HistoryList()
                .offset(y: -65)
                .frame(width: 400,height: 400)
                .scrollIndicators(.hidden)
        }
    }
}

#Preview {
    DashBoard()
}

//
//  Stats_Screen.swift
//  PingMe
//
//  Created by Vijay on 29/12/26.
//
import SwiftUI

struct Stats_Screen: View {
    // 1. Add this property to accept your transactions array
    let transactions: [Transaction]
    
    var body: some View {
        
        VStack {
            // 2. Pass the transactions directly (no .init needed)
            charts(transactions: transactions)
                .scrollIndicators(.hidden)
        }
    }
}

#Preview {
    // 3. Pass sample data for the preview
    Stats_Screen(transactions: transac().trans)
}

import SwiftUI

struct Card: View {
    @State private var showCalendar = false
    @State private var selectedDate = Date()
    
    var body: some View {
        ZStack {
            // Card Background with Rounded Border
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.accentColor)
                .shadow(color:.black, radius: 7,x: 3,y: 5)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.card, lineWidth: 1.5)
                )
            
            // Card Content
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Total Balance")
                        .font(.headline)
                        .foregroundStyle(.white)
                    
                    Spacer()
                    
                    // Calendar Button with current date
                    Button {
                        showCalendar = true
                    } label: {
                        VStack(spacing: 0) {
                            Text(selectedDate.formatted(.dateTime.month(.abbreviated)).uppercased())
                                .font(.system(size: 9, weight: .bold))
                            Text(selectedDate.formatted(.dateTime.day()))
                                .font(.system(size: 16, weight: .bold))
                        }
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                        .background(Color.white.opacity(0.2))
                        .clipShape(Circle())
                    }
                }
                
//                Spacer()
                VStack{
                    Text("₹4,200")
                        .foregroundColor(.white)
                        .font(.title)
                        .bold()
                }
                // Side-by-side Rectangles (Income & Expense)
                HStack(spacing: 12) {
                    // Left Rectangle - Income (Green Arrow)
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Income")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.8))
                            Text("₹12,500")
                                .font(.title3)
                                .fontWeight(.bold)
                                .foregroundStyle(.white)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.green)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity)
                    .background(Color.green.opacity(0.2))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    
                    // Right Rectangle - Expense (Red Arrow)
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Expense")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.8))
                            Text("₹4,200")
                                .font(.title3)
                                .fontWeight(.bold)
                                .foregroundStyle(.white)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "arrow.down.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.red)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity)
                    .background(Color.red.opacity(0.2))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
            .padding(20)
        }
        .frame(width: 350, height: 200)
        .sheet(isPresented: $showCalendar) {
            CalendarSheetView(selectedDate: $selectedDate)
        }
    }
}

#Preview {
    Card()
}

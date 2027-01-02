import SwiftUI
internal import CoreData

struct Card: View {
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \TransactionEntity.createdAt, ascending: false)],
        animation: .default
    )
    private var savedEntities: FetchedResults<TransactionEntity>
    
    // Starting balance saved in UserDefaults (default ₹10,000)
    @AppStorage("startingBalance") private var startingBalance: Double = 10000
    
    @State private var showCalendar = false
    @Binding var selectedDate: Date
    
    // States for editing starting balance
    @State private var showBalanceEditor = false
    @State private var balanceInput = ""
    
    private var totalIncome: Double {
        savedEntities
            .filter { $0.isIncome && $0.amount.isFinite && $0.amount > 0 }
            .reduce(0) { $0 + $1.amount }
    }
    
    private var totalExpense: Double {
        savedEntities
            .filter { !$0.isIncome && $0.amount.isFinite && $0.amount > 0 }
            .reduce(0) { $0 + $1.amount }
    }
    
    private var totalBalance: Double {
        startingBalance + totalIncome - totalExpense
    }
    
    var body: some View {
        ZStack {
            // Card Background with Rounded Border
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.accentColor)
                .shadow(color: .black, radius: 7, x: 3, y: 5)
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
                
                // Tap balance or pencil icon to set/update starting balance
                Button {
                    balanceInput = String(format: "%.0f", startingBalance)
                    showBalanceEditor = true
                } label: {
                    HStack(spacing: 8) {
                        Text("\(totalBalance < 0 ? "-" : "")₹\(abs(totalBalance), specifier: "%.0f")")
                            .foregroundColor(.white)
                            .font(.title)
                            .bold()
                        
                        Image(systemName: "pencil.circle.fill")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.8))
                    }
                }
                .buttonStyle(.plain)
                
                // Side-by-side Rectangles (Income & Expense)
                HStack(spacing: 12) {
                    // Left Rectangle - Income (Green Arrow)
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Income")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.8))
                            Text("₹\(totalIncome, specifier: "%.0f")")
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
                            Text("₹\(totalExpense, specifier: "%.0f")")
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
        .alert("Set Starting Balance", isPresented: $showBalanceEditor) {
            TextField("Enter amount (₹)", text: $balanceInput)
                .keyboardType(.decimalPad)
            Button("Save") {
                if let newBalance = Double(balanceInput.replacingOccurrences(of: ",", with: "")) {
                    startingBalance = newBalance
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Your income will be added to and expenses deducted from this amount.")
        }
    }
}

#Preview {
    Card(selectedDate: .constant(Date()))
        .environment(\.managedObjectContext, PersistenceController.shared.container.viewContext)
}

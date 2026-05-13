import SwiftUI

struct BarcodeScannerView: View {
    @StateObject private var barcodeScanner = BarcodeScanner()
    @EnvironmentObject var nutritionManager: NutritionManager
    @State private var showingScannerView = false
    @State private var showingFoodDetails = false
    @State private var scannedFood: FoodSearchResult?
    @State private var customEntry: FoodEntry?
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(.systemBackground).ignoresSafeArea()
                
                VStack(spacing: 16) {
                    ScrollView {
                        VStack(spacing: 16) {
                            // Recent Entries
                            if let intake = nutritionManager.todayIntake, !intake.entries.isEmpty {
                                VStack(alignment: .leading, spacing: 12) {
                                    Text("Today's Entries")
                                        .font(.headline)
                                    
                                    ForEach(intake.entries.indices, id: \.self) { index in
                                        FoodEntryRow(entry: intake.entries[index], index: index)
                                    }
                                }
                                .padding()
                            } else {
                                Text("No entries yet")
                                    .foregroundColor(.gray)
                                    .padding()
                            }
                        }
                        .padding()
                    }
                    
                    Button(action: { showingScannerView = true }) {
                        HStack {
                            Image(systemName: "barcode.viewfinder")
                            Text("Scan Barcode")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(12)
                    }
                    .padding()
                }
            }
            .navigationTitle("Scan Food")
            .sheet(isPresented: $showingScannerView) {
                ScannerSheet(barcodeScanner: barcodeScanner, scannedFood: $scannedFood, showingDetails: $showingFoodDetails)
            }
            .sheet(isPresented: $showingFoodDetails) {
                if let food = scannedFood {
                    FoodDetailsView(food: food)
                }
            }
        }
    }
}

struct ScannerSheet: View {
    @ObservedObject var barcodeScanner: BarcodeScanner
    @Binding var scannedFood: FoodSearchResult?
    @Binding var showingDetails: Bool
    @Environment(\.dismiss) var dismiss
    @State private var isSearching = false
    
    var body: some View {
        ZStack {
            ScannerViewControllerRepresentable(barcodeScanner: barcodeScanner)
                .ignoresSafeArea()
            
            VStack {
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.white)
                    }
                    Spacer()
                }
                .padding()
                
                Spacer()
            }
            
            if isSearching {
                ProgressView()
                    .tint(.white)
            }
        }
        .onReceive(barcodeScanner.$scannedCode) { barcode in
            if let barcode = barcode {
                isSearching = true
                Task {
                    do {
                        // TODO: Search food database
                        // let food = try await FoodDatabaseManager.shared.searchFood(by: barcode)
                        // scannedFood = food
                        // showingDetails = true
                        // isSearching = false
                        // barcodeScanner.scannedCode = nil
                    } catch {
                        isSearching = false
                    }
                }
            }
        }
    }
}

struct ScannerViewControllerRepresentable: UIViewControllerRepresentable {
    let barcodeScanner: BarcodeScanner
    
    func makeUIViewController(context: Context) -> UIViewController {
        let controller = UIViewController()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            barcodeScanner.requestCameraPermission { granted in
                if granted {
                    barcodeScanner.startScanning(on: controller.view)
                }
            }
        }
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
}

struct FoodEntryRow: View {
    let entry: FoodEntry
    let index: Int
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(entry.name)
                        .font(.headline)
                    HStack(spacing: 8) {
                        Text("\(entry.quantity, specifier: "%.1f") \(entry.unit)")
                            .font(.caption)
                            .foregroundColor(.gray)
                        Text("• \(entry.source)")
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                }
                Spacer()
                Text("\(Int(entry.calories)) cal")
                    .font(.headline)
                    .foregroundColor(.orange)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

#Preview {
    BarcodeScannerView()
        .environmentObject(NutritionManager())
}

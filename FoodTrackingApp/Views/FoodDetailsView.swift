import SwiftUI

struct FoodDetailsView: View {
    let food: FoodSearchResult
    @EnvironmentObject var nutritionManager: NutritionManager
    @Environment(\.dismiss) var dismiss
    @State private var quantity: Double = 1
    @State private var customNutrition: NutritionFacts?
    @State private var isSaving = false
    
    var body: some View {
        NavigationView {
            Form {
                Section("Food Information") {
                    Text(food.name)
                    if let brand = food.brand {
                        Text(brand)
                            .foregroundColor(.gray)
                    }
                    Text("Barcode: \(food.barcode)")
                        .font(.caption)
                        .foregroundColor(.gray)
                    HStack {
                        Text("Source")
                        Spacer()
                        Text(food.source)
                            .fontWeight(.semibold)
                            .foregroundColor(.blue)
                    }
                }
                
                Section("Quantity") {
                    HStack {
                        Text("Amount")
                        Spacer()
                        TextField("Quantity", value: $quantity, format: .number)
                            .keyboardType(.decimalPad)
                            .frame(width: 80)
                        Text(food.servingUnit)
                            .foregroundColor(.gray)
                    }
                }
                
                Section("Nutrition Facts (per serving)") {
                    NutritionFactsRow(label: "Calories", value: food.nutritionFacts.calories, unit: "kcal")
                    NutritionFactsRow(label: "Protein", value: food.nutritionFacts.protein, unit: "g")
                    NutritionFactsRow(label: "Fat", value: food.nutritionFacts.fat, unit: "g")
                    NutritionFactsRow(label: "Saturated Fat", value: food.nutritionFacts.saturatedFat, unit: "g")
                    NutritionFactsRow(label: "Carbs", value: food.nutritionFacts.carbs, unit: "g")
                    NutritionFactsRow(label: "Sodium", value: food.nutritionFacts.sodium, unit: "mg")
                    NutritionFactsRow(label: "Fiber", value: food.nutritionFacts.fiber, unit: "g")
                }
                
                Section("Vitamins & Minerals") {
                    NutritionFactsRow(label: "Calcium", value: food.nutritionFacts.calcium, unit: "mg")
                    NutritionFactsRow(label: "Iron", value: food.nutritionFacts.iron, unit: "mg")
                    NutritionFactsRow(label: "Vitamin D", value: food.nutritionFacts.vitaminD, unit: "mcg")
                    NutritionFactsRow(label: "Vitamin C", value: food.nutritionFacts.vitaminC, unit: "mg")
                    NutritionFactsRow(label: "Potassium", value: food.nutritionFacts.potassium, unit: "mg")
                    NutritionFactsRow(label: "Magnesium", value: food.nutritionFacts.magnesium, unit: "mg")
                }
                
                Section {
                    Button(action: saveEntry) {
                        if isSaving {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                        } else {
                            Text("Add to Today")
                                .frame(maxWidth: .infinity)
                                .foregroundColor(.white)
                        }
                    }
                    .disabled(isSaving)
                    .listRowBackground(Color.blue)
                }
            }
            .navigationTitle("Edit Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
    
    private func saveEntry() {
        isSaving = true
        let entry = FoodEntry(
            name: food.name,
            barcode: food.barcode,
            source: food.source,
            quantity: quantity,
            unit: food.servingUnit,
            calories: food.nutritionFacts.calories * quantity,
            protein: food.nutritionFacts.protein * quantity,
            fat: food.nutritionFacts.fat * quantity,
            saturatedFat: food.nutritionFacts.saturatedFat * quantity,
            carbs: food.nutritionFacts.carbs * quantity,
            sodium: food.nutritionFacts.sodium * quantity,
            fiber: food.nutritionFacts.fiber * quantity,
            calcium: food.nutritionFacts.calcium * quantity,
            iron: food.nutritionFacts.iron * quantity,
            vitaminD: food.nutritionFacts.vitaminD * quantity,
            vitaminC: food.nutritionFacts.vitaminC * quantity,
            potassium: food.nutritionFacts.potassium * quantity,
            magnesium: food.nutritionFacts.magnesium * quantity
        )
        
        Task {
            await nutritionManager.addFoodEntry(entry)
            DispatchQueue.main.async {
                isSaving = false
                dismiss()
            }
        }
    }
}

struct NutritionFactsRow: View {
    let label: String
    let value: Double
    let unit: String
    
    var body: some View {
        HStack {
            Text(label)
            Spacer()
            Text("\(value, specifier: "%.1f") \(unit)")
                .fontWeight(.semibold)
        }
    }
}

#Preview {
    FoodDetailsView(
        food: FoodSearchResult(
            id: "1",
            barcode: "123456789",
            name: "Sample Food",
            brand: "Brand",
            source: "database",
            nutritionFacts: NutritionFacts(
                calories: 200,
                protein: 10,
                fat: 5,
                saturatedFat: 2,
                carbs: 30,
                sodium: 500,
                fiber: 3,
                calcium: 100,
                iron: 2,
                vitaminD: 5,
                vitaminC: 10,
                potassium: 300,
                magnesium: 50
            ),
            servingSize: 100,
            servingUnit: "g"
        )
    )
    .environmentObject(NutritionManager())
}

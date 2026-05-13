import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var profileManager: ProfileManager
    @EnvironmentObject var nutritionManager: NutritionManager
    @State private var unitPreference: String = "metric"
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(.systemBackground).ignoresSafeArea()
                
                VStack(spacing: 16) {
                    ScrollView {
                        VStack(spacing: 16) {
                            // Header
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Today's Summary")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                Text(DateFormatter.localizedString(from: Date(), dateStyle: .long, timeStyle: .none))
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                            
                            // Calories Section
                            VStack(spacing: 12) {
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text("Calories")
                                            .font(.headline)
                                        HStack(spacing: 4) {
                                            Text("Consumed:")
                                                .font(.caption)
                                            Text("\(Int(nutritionManager.todayIntake?.totalCalories ?? 0))")
                                                .fontWeight(.semibold)
                                        }
                                        HStack(spacing: 4) {
                                            Text("Burned:")
                                                .font(.caption)
                                            Text("\(Int(nutritionManager.caloriesBurned?.total ?? 0))")
                                                .fontWeight(.semibold)
                                        }
                                    }
                                    Spacer()
                                    VStack(alignment: .trailing) {
                                        Text("Goal")
                                            .font(.caption)
                                            .foregroundColor(.gray)
                                        Text("\(Int(profileManager.userProfile?.dailyGoals.calories ?? 0))")
                                            .font(.title3)
                                            .fontWeight(.bold)
                                    }
                                }
                                
                                ProgressView(
                                    value: (nutritionManager.todayIntake?.totalCalories ?? 0) /
                                    max(profileManager.userProfile?.dailyGoals.calories ?? 1, 1)
                                )
                                .tint(.orange)
                            }
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                            
                            // Key Macronutrients
                            VStack(spacing: 12) {
                                Text("Key Nutrients")
                                    .font(.headline)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                
                                NutrientProgressRow(
                                    label: "Protein",
                                    consumed: nutritionManager.todayIntake?.totalProtein ?? 0,
                                    goal: profileManager.userProfile?.dailyGoals.protein ?? 0,
                                    unit: "g",
                                    color: .red
                                )
                                
                                NutrientProgressRow(
                                    label: "Fat",
                                    consumed: nutritionManager.todayIntake?.totalFat ?? 0,
                                    goal: profileManager.userProfile?.dailyGoals.fat ?? 0,
                                    unit: "g",
                                    color: .yellow
                                )
                                
                                NutrientProgressRow(
                                    label: "Saturated Fat",
                                    consumed: nutritionManager.todayIntake?.totalSaturatedFat ?? 0,
                                    goal: profileManager.userProfile?.dailyGoals.saturatedFat ?? 0,
                                    unit: "g",
                                    color: .orange
                                )
                                
                                NutrientProgressRow(
                                    label: "Sodium",
                                    consumed: nutritionManager.todayIntake?.totalSodium ?? 0,
                                    goal: profileManager.userProfile?.dailyGoals.sodium ?? 0,
                                    unit: "mg",
                                    color: .blue
                                )
                            }
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                            
                            // Calorie Burn Breakdown
                            if let burned = nutritionManager.caloriesBurned {
                                VStack(spacing: 12) {
                                    Text("Calorie Burn Breakdown")
                                        .font(.headline)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                    
                                    HStack {
                                        VStack(alignment: .leading) {
                                            Text("From Steps")
                                                .font(.subheadline)
                                            Text("\(Int(burned.stepsCalories)) cal")
                                                .font(.title3)
                                                .fontWeight(.semibold)
                                        }
                                        Spacer()
                                        VStack(alignment: .trailing) {
                                            Text("From Exercise")
                                                .font(.subheadline)
                                            Text("\(Int(burned.exerciseCalories)) cal")
                                                .font(.title3)
                                                .fontWeight(.semibold)
                                        }
                                    }
                                    
                                    Divider()
                                    
                                    HStack {
                                        Text("Total Burned")
                                            .font(.headline)
                                        Spacer()
                                        Text("\(Int(burned.total)) cal")
                                            .font(.title3)
                                            .fontWeight(.bold)
                                            .foregroundColor(.green)
                                    }
                                }
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(12)
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Dashboard")
        }
    }
}

struct NutrientProgressRow: View {
    let label: String
    let consumed: Double
    let goal: Double
    let unit: String
    let color: Color
    
    var percentage: Double {
        goal > 0 ? (consumed / goal) * 100 : 0
    }
    
    var body: some View {
        VStack(spacing: 4) {
            HStack {
                Text(label)
                    .font(.subheadline)
                Spacer()
                Text("\(Int(consumed))/\(Int(goal)) \(unit)")
                    .font(.caption)
                    .fontWeight(.semibold)
            }
            ProgressView(
                value: min(percentage / 100, 1.0)
            )
            .tint(color)
        }
    }
}

#Preview {
    DashboardView()
        .environmentObject(ProfileManager())
        .environmentObject(NutritionManager())
}

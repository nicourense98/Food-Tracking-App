import Foundation
import FirebaseAuth
import FirebaseFirestore

@MainActor
class ProfileManager: ObservableObject {
    @Published var userProfile: UserProfile?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let db = Firestore.firestore()
    private var listener: ListenerRegistration?
    
    init() {
        setupProfileListener()
    }
    
    private func setupProfileListener() {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        listener = db.collection("users").document(userId)
            .collection("profile").document("data")
            .addSnapshotListener { [weak self] snapshot, error in
                if let error = error {
                    DispatchQueue.main.async {
                        self?.errorMessage = error.localizedDescription
                    }
                    return
                }
                
                if let data = snapshot?.data() {
                    do {
                        let jsonData = try JSONSerialization.data(withJSONObject: data)
                        let profile = try JSONDecoder().decode(UserProfile.self, from: jsonData)
                        DispatchQueue.main.async {
                            self?.userProfile = profile
                        }
                    } catch {
                        DispatchQueue.main.async {
                            self?.errorMessage = error.localizedDescription
                        }
                    }
                }
            }
    }
    
    func createProfile(_ profile: UserProfile) async {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        isLoading = true
        defer { isLoading = false }
        
        do {
            let encoder = JSONEncoder()
            let data = try encoder.encode(profile)
            let jsonObject = try JSONSerialization.jsonObject(with: data) as? [String: Any] ?? [:]
            try await db.collection("users").document(userId)
                .collection("profile").document("data").setData(jsonObject)
            self.userProfile = profile
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }
    
    func updateProfile(_ profile: UserProfile) async {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        isLoading = true
        defer { isLoading = false }
        
        do {
            let encoder = JSONEncoder()
            let data = try encoder.encode(profile)
            let jsonObject = try JSONSerialization.jsonObject(with: data) as? [String: Any] ?? [:]
            try await db.collection("users").document(userId)
                .collection("profile").document("data").updateData(jsonObject)
            self.userProfile = profile
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }
    
    func updateDailyWeight(_ weight: Double) async {
        guard var profile = userProfile else { return }
        profile.weight = weight
        profile.lastWeightUpdate = Date()
        await updateProfile(profile)
    }
    
    deinit {
        listener?.remove()
    }
}

struct UserProfile: Codable {
    var age: Int
    var biologicalSex: String // "male", "female"
    var height: Double // in cm
    var weight: Double // in kg
    var activityLevel: String // "sedentary", "light", "moderate", "active", "veryActive"
    var unitPreference: String // "metric" or "imperial"
    var lastWeightUpdate: Date = Date()
    
    // Calculated daily calorie burn (without exercise/steps)
    var bmrCalories: Double {
        calculateBMR()
    }
    
    // Daily nutritional goals based on profile
    var dailyGoals: DailyNutritionGoals {
        calculateDailyGoals()
    }
    
    private func calculateBMR() -> Double {
        // Mifflin-St Jeor equation
        let bmr: Double
        if biologicalSex.lowercased() == "male" {
            bmr = (10 * weight) + (6.25 * height) - (5 * Double(age)) + 5
        } else {
            bmr = (10 * weight) + (6.25 * height) - (5 * Double(age)) - 161
        }
        
        let activityMultiplier: Double
        switch activityLevel {
        case "sedentary":
            activityMultiplier = 1.2
        case "light":
            activityMultiplier = 1.375
        case "moderate":
            activityMultiplier = 1.55
        case "active":
            activityMultiplier = 1.725
        case "veryActive":
            activityMultiplier = 1.9
        default:
            activityMultiplier = 1.55
        }
        
        return bmr * activityMultiplier
    }
    
    private func calculateDailyGoals() -> DailyNutritionGoals {
        let calories = bmrCalories
        
        // Standard macronutrient ratios
        let protein = (calories * 0.3) / 4 // 30% of calories, 4 cal per gram
        let fat = (calories * 0.35) / 9 // 35% of calories, 9 cal per gram
        let carbs = (calories * 0.35) / 4 // 35% of calories, 4 cal per gram
        let saturatedFat = fat * 0.25 // 25% of total fat
        
        // Standard micronutrient goals (RDA based)
        let sodium = 2300.0 // mg, UL recommendation
        let fiber = biologicalSex.lowercased() == "male" ? 38.0 : 25.0 // g
        let calcium = 1000.0 // mg
        let iron = biologicalSex.lowercased() == "male" ? 8.0 : 18.0 // mg
        let vitaminD = 20.0 // mcg
        let vitaminC = biologicalSex.lowercased() == "male" ? 90.0 : 75.0 // mg
        let potassium = 2600.0 // mg for women, 3400 for men
        let magnesium = biologicalSex.lowercased() == "male" ? 400.0 : 310.0 // mg
        
        return DailyNutritionGoals(
            calories: calories,
            protein: protein,
            fat: fat,
            saturatedFat: saturatedFat,
            carbs: carbs,
            sodium: sodium,
            fiber: fiber,
            calcium: calcium,
            iron: iron,
            vitaminD: vitaminD,
            vitaminC: vitaminC,
            potassium: potassium,
            magnesium: magnesium
        )
    }
}

struct DailyNutritionGoals: Codable {
    let calories: Double
    let protein: Double
    let fat: Double
    let saturatedFat: Double
    let carbs: Double
    let sodium: Double
    let fiber: Double
    let calcium: Double
    let iron: Double
    let vitaminD: Double
    let vitaminC: Double
    let potassium: Double
    let magnesium: Double
}

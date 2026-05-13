import Foundation
import FirebaseAuth
import FirebaseFirestore

@MainActor
class NutritionManager: ObservableObject {
    @Published var todayIntake: DailyIntake?
    @Published var caloriesBurned: CaloriesBurned?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let db = Firestore.firestore()
    private var todayListener: ListenerRegistration?
    private var burnedListener: ListenerRegistration?
    
    init() {
        setupListeners()
    }
    
    private func setupListeners() {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        let today = Calendar.current.startOfDay(for: Date())
        let dateString = ISO8601DateFormatter().string(from: today).prefix(10)
        
        // Listen to today's intake
        todayListener = db.collection("users").document(userId)
            .collection("nutrition").document("\(dateString)")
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
                        let intake = try JSONDecoder().decode(DailyIntake.self, from: jsonData)
                        DispatchQueue.main.async {
                            self?.todayIntake = intake
                        }
                    } catch {
                        DispatchQueue.main.async {
                            self?.errorMessage = error.localizedDescription
                        }
                    }
                } else {
                    // Initialize today's intake if it doesn't exist
                    DispatchQueue.main.async {
                        self?.todayIntake = DailyIntake(date: today)
                    }
                }
            }
        
        // Listen to calories burned
        burnedListener = db.collection("users").document(userId)
            .collection("activity").document("\(dateString)")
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
                        let burned = try JSONDecoder().decode(CaloriesBurned.self, from: jsonData)
                        DispatchQueue.main.async {
                            self?.caloriesBurned = burned
                        }
                    } catch {
                        DispatchQueue.main.async {
                            self?.errorMessage = error.localizedDescription
                        }
                    }
                } else {
                    DispatchQueue.main.async {
                        self?.caloriesBurned = CaloriesBurned(date: today)
                    }
                }
            }
    }
    
    func addFoodEntry(_ entry: FoodEntry) async {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        isLoading = true
        defer { isLoading = false }
        
        do {
            var intake = todayIntake ?? DailyIntake(date: Date())
            intake.entries.append(entry)
            intake.updateTotals()
            
            let today = Calendar.current.startOfDay(for: Date())
            let dateString = ISO8601DateFormatter().string(from: today).prefix(10)
            
            let encoder = JSONEncoder()
            let data = try encoder.encode(intake)
            let jsonObject = try JSONSerialization.jsonObject(with: data) as? [String: Any] ?? [:]
            
            try await db.collection("users").document(userId)
                .collection("nutrition").document("\(dateString)").setData(jsonObject)
            
            self.todayIntake = intake
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }
    
    func updateFoodEntry(_ entry: FoodEntry, index: Int) async {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        isLoading = true
        defer { isLoading = false }
        
        do {
            guard var intake = todayIntake, index < intake.entries.count else { return }
            intake.entries[index] = entry
            intake.updateTotals()
            
            let today = Calendar.current.startOfDay(for: Date())
            let dateString = ISO8601DateFormatter().string(from: today).prefix(10)
            
            let encoder = JSONEncoder()
            let data = try encoder.encode(intake)
            let jsonObject = try JSONSerialization.jsonObject(with: data) as? [String: Any] ?? [:]
            
            try await db.collection("users").document(userId)
                .collection("nutrition").document("\(dateString)").setData(jsonObject)
            
            self.todayIntake = intake
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }
    
    func updateCaloriesBurned(_ burned: CaloriesBurned) async {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        isLoading = true
        defer { isLoading = false }
        
        do {
            let today = Calendar.current.startOfDay(for: Date())
            let dateString = ISO8601DateFormatter().string(from: today).prefix(10)
            
            let encoder = JSONEncoder()
            let data = try encoder.encode(burned)
            let jsonObject = try JSONSerialization.jsonObject(with: data) as? [String: Any] ?? [:]
            
            try await db.collection("users").document(userId)
                .collection("activity").document("\(dateString)").setData(jsonObject)
            
            self.caloriesBurned = burned
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }
    
    deinit {
        todayListener?.remove()
        burnedListener?.remove()
    }
}

struct DailyIntake: Codable {
    var date: Date
    var entries: [FoodEntry] = []
    
    // Totals
    var totalCalories: Double = 0
    var totalProtein: Double = 0
    var totalFat: Double = 0
    var totalSaturatedFat: Double = 0
    var totalCarbs: Double = 0
    var totalSodium: Double = 0
    var totalFiber: Double = 0
    var totalCalcium: Double = 0
    var totalIron: Double = 0
    var totalVitaminD: Double = 0
    var totalVitaminC: Double = 0
    var totalPotassium: Double = 0
    var totalMagnesium: Double = 0
    
    mutating func updateTotals() {
        totalCalories = entries.reduce(0) { $0 + $1.calories }
        totalProtein = entries.reduce(0) { $0 + $1.protein }
        totalFat = entries.reduce(0) { $0 + $1.fat }
        totalSaturatedFat = entries.reduce(0) { $0 + $1.saturatedFat }
        totalCarbs = entries.reduce(0) { $0 + $1.carbs }
        totalSodium = entries.reduce(0) { $0 + $1.sodium }
        totalFiber = entries.reduce(0) { $0 + $1.fiber }
        totalCalcium = entries.reduce(0) { $0 + $1.calcium }
        totalIron = entries.reduce(0) { $0 + $1.iron }
        totalVitaminD = entries.reduce(0) { $0 + $1.vitaminD }
        totalVitaminC = entries.reduce(0) { $0 + $1.vitaminC }
        totalPotassium = entries.reduce(0) { $0 + $1.potassium }
        totalMagnesium = entries.reduce(0) { $0 + $1.magnesium }
    }
}

struct FoodEntry: Codable, Identifiable {
    var id: String = UUID().uuidString
    var name: String
    var barcode: String
    var source: String // "database", "custom"
    var quantity: Double
    var unit: String // "g", "ml", "serving", etc.
    var timestamp: Date = Date()
    
    // Nutrition per serving/unit
    var calories: Double
    var protein: Double
    var fat: Double
    var saturatedFat: Double
    var carbs: Double
    var sodium: Double
    var fiber: Double
    var calcium: Double
    var iron: Double
    var vitaminD: Double
    var vitaminC: Double
    var potassium: Double
    var magnesium: Double
}

struct CaloriesBurned: Codable {
    var date: Date
    var stepsCalories: Double = 0
    var exerciseCalories: Double = 0
    
    var total: Double {
        stepsCalories + exerciseCalories
    }
    
    var activities: [ExerciseActivity] = []
}

struct ExerciseActivity: Codable, Identifiable {
    var id: String = UUID().uuidString
    var name: String
    var caloriesBurned: Double
    var duration: Int // in minutes
    var timestamp: Date = Date()
}

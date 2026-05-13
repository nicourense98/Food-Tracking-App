import Foundation
import HealthKit

class HealthKitManager: NSObject, ObservableObject {
    @Published var stepsToday: Double = 0
    @Published var caloriesBurnedFromSteps: Double = 0
    @Published var isAuthorized = false
    @Published var errorMessage: String?
    
    private let healthStore = HKHealthStore()
    private var stepsQuery: HKObserverQuery?
    private var caloriesQuery: HKObserverQuery?
    
    func requestHealthKitAuthorization() {
        guard HKHealthStore.isHealthDataAvailable() else {
            DispatchQueue.main.async {
                self.errorMessage = "HealthKit is not available on this device"
            }
            return
        }
        
        let typesToShare: Set<HKSampleType> = []
        let typesToRead: Set<HKObjectType> = [
            HKObjectType.quantityType(forIdentifier: .stepCount)!,
            HKObjectType.quantityType(forIdentifier: .activeEnergyBurned)!
        ]
        
        healthStore.requestAuthorization(toShare: typesToShare, read: typesToRead) { [weak self] success, error in
            DispatchQueue.main.async {
                if success {
                    self?.isAuthorized = true
                    self?.setupHealthKitObservers()
                } else if let error = error {
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    private func setupHealthKitObservers() {
        setupStepsObserver()
        setupCaloriesBurnedObserver()
    }
    
    private func setupStepsObserver() {
        guard let stepsType = HKObjectType.quantityType(forIdentifier: .stepCount) else { return }
        
        let query = HKObserverQuery(sampleType: stepsType, predicate: predicateForToday()) { [weak self] _, _, error in
            if let error = error {
                DispatchQueue.main.async {
                    self?.errorMessage = error.localizedDescription
                }
                return
            }
            self?.fetchTodaysSteps()
        }
        
        healthStore.execute(query)
        self.stepsQuery = query
    }
    
    private func setupCaloriesBurnedObserver() {
        guard let caloriesType = HKObjectType.quantityType(forIdentifier: .activeEnergyBurned) else { return }
        
        let query = HKObserverQuery(sampleType: caloriesType, predicate: predicateForToday()) { [weak self] _, _, error in
            if let error = error {
                DispatchQueue.main.async {
                    self?.errorMessage = error.localizedDescription
                }
                return
            }
            self?.fetchTodaysCaloriesBurned()
        }
        
        healthStore.execute(query)
        self.caloriesQuery = query
    }
    
    private func fetchTodaysSteps() {
        guard let stepsType = HKObjectType.quantityType(forIdentifier: .stepCount) else { return }
        
        let query = HKStatisticsQuery(quantityType: stepsType, quantitySamplePredicate: predicateForToday(), options: .cumulativeSum) { [weak self] _, result, error in
            if let error = error {
                DispatchQueue.main.async {
                    self?.errorMessage = error.localizedDescription
                }
                return
            }
            
            if let sum = result?.sumQuantity() {
                let steps = sum.doubleValue(for: HKUnit.count())
                DispatchQueue.main.async {
                    self?.stepsToday = steps
                    // Rough estimate: ~20 calories per 1000 steps
                    self?.caloriesBurnedFromSteps = (steps / 1000) * 20
                }
            }
        }
        
        healthStore.execute(query)
    }
    
    private func fetchTodaysCaloriesBurned() {
        guard let caloriesType = HKObjectType.quantityType(forIdentifier: .activeEnergyBurned) else { return }
        
        let query = HKStatisticsQuery(quantityType: caloriesType, quantitySamplePredicate: predicateForToday(), options: .cumulativeSum) { [weak self] _, result, error in
            if let error = error {
                DispatchQueue.main.async {
                    self?.errorMessage = error.localizedDescription
                }
                return
            }
            
            if let sum = result?.sumQuantity() {
                DispatchQueue.main.async {
                    // Note: This is already in calories from Apple Health
                    // We'll combine with steps calories in the main flow
                }
            }
        }
        
        healthStore.execute(query)
    }
    
    private func predicateForToday() -> NSPredicate {
        let calendar = Calendar.current
        let now = Date()
        let startOfDay = calendar.startOfDay(for: now)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
        
        return HKQuery.predicateForSamples(withStart: startOfDay, end: endOfDay, options: .strictStartDate)
    }
}

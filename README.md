# Food Tracking App - MVP

A personal food tracking application for iOS that monitors nutritional intake, integrates with health data sources, and provides insights into dietary and exercise patterns.

## Features (MVP)

### Core Functionality
- **Barcode Scanning**: Scan food barcodes to automatically log nutritional information
- **Manual Entry**: Add custom food items with adjusted nutritional values
- **Real-time Nutrient Tracking**: View daily intake of key nutrients and vitamins/minerals
- **Calorie Deficit/Surplus Calculation**: Combine food intake with exercise and step data

### Key Metrics (Dashboard)
- Total Calories (consumed vs. goal)
- Protein, Fat, Saturated Fat, Sodium intake with progress
- Calorie Burn Breakdown (Steps vs. Exercise)
- Quick view of all nutritional intake

### Profile Management
- Customizable health profile based on age, sex, height, weight, and activity level
- Automatic RDA calculation for nutritional goals
- Daily weight tracking that updates profile automatically
- Unit toggle (Metric/Imperial)

### Health Integrations
- **Apple HealthKit**: Automatic step and calorie burn tracking
- **Polar Flow**: Exercise data and activity type tracking (future phases)
- Data stored in cloud (Firebase)

### Data Management
- Cloud storage via Firebase
- Food database with source tracking (database vs. custom entries)
- Editable nutrition values that persist for future use

## Tech Stack

- **Frontend**: SwiftUI
- **Backend**: Firebase (Firestore, Authentication)
- **Barcode Scanning**: Vision Framework
- **Health Data**: HealthKit
- **Food Database**: Yuka API, Suppco API, OpenFoodFacts (TBD)

## Project Structure

```
FoodTrackingApp/
├── App/
│   └── FoodTrackingApp.swift
├── Managers/
│   ├── AuthenticationManager.swift
│   ├── ProfileManager.swift
│   ├── NutritionManager.swift
│   ├── BarcodeScanner.swift
│   ├── FoodDatabaseManager.swift
│   └── HealthKitManager.swift
└── Views/
    ├── MainTabView.swift
    ├── DashboardView.swift
    ├── BarcodeScannerView.swift
    ├── FoodDetailsView.swift
    ├── CalendarView.swift
    ├── SettingsView.swift
    └── LoginView.swift
```

## Getting Started

### Prerequisites
- Xcode 14+
- iOS 15.0+
- CocoaPods

### Installation

1. Clone the repository:
   ```bash
   git clone https://github.com/nicourense98/Food-Tracking-App.git
   cd Food-Tracking-App
   ```

2. Install dependencies:
   ```bash
   pod install
   ```

3. Open the workspace:
   ```bash
   open FoodTrackingApp.xcworkspace
   ```

4. Configure Firebase:
   - Add your `GoogleService-Info.plist` to the project
   - Update the bundle identifier in Xcode

5. Build and run on an iOS device or simulator

## Next Phases

- **Phase 2**: Calendar and graph visualizations with filtering
- **Phase 3**: Polar Flow integration for exercise tracking
- **Phase 4**: Enhanced food database with multi-source queries
- **Phase 5**: Detailed analytics and trend analysis
- **Phase 6**: Push notifications for goal reminders

## Notes

- This app is designed for personal use and cloud storage
- All health data is private and stored in Firebase under your user ID
- Barcode scanning requires camera permissions
- HealthKit integration requires explicit user authorization

## Future Considerations

- Implement actual barcode database API integrations
- Complete Polar Flow OAuth flow
- Add comprehensive error handling and logging
- Performance optimization for large datasets

# Food Tracking App

A personal food tracking application for iOS that monitors nutritional intake, integrates with Apple Health and Polar Flow for activity tracking, and provides real-time nutritional insights.

## MVP Features

- **Barcode Scanning**: Scan food/supplement barcodes to automatically log nutrition data
- **Daily Nutrition Tracking**: Monitor calories, protein, fat, saturated fat, sodium, and all micronutrients
- **Customizable Goals**: Set personalized nutritional goals based on health profile (age, sex, height, weight, activity level)
- **Daily Activity Tracking**: View calories burned from steps (Apple Health) and exercise (Polar Flow)
- **Main Dashboard**: At-a-glance view of daily intake and calorie balance
- **Calendar View**: See daily summaries across the year
- **Cloud Storage**: All data synced to Firebase
- **OAuth Integration**: Connect Apple Health and Polar Flow securely

## Tech Stack

- **Frontend**: SwiftUI + Combine
- **Barcode Scanning**: Vision Framework
- **Backend**: Firebase (Firestore + Authentication)
- **Barcode Database**: Multiple sources (Yuka, Suppco, OpenFoodFacts API)
- **External APIs**: Apple HealthKit, Polar Flow API

## Project Structure

```
Food-Tracking-App/
├── FoodTrackingApp/
│   ├── App/
│   │   └── FoodTrackingApp.swift
│   ├── Models/
│   │   ├── User.swift
│   │   ├── NutritionData.swift
│   │   ├── FoodEntry.swift
│   │   └── ActivityEntry.swift
│   ├── Views/
│   │   ├── MainDashboard.swift
│   │   ├── BarcodeScannerView.swift
│   │   ├── ProfileSetupView.swift
│   │   ├── CalendarView.swift
│   │   └── DailyDetailView.swift
│   ├── ViewModels/
│   │   ├── AuthViewModel.swift
│   │   ├── NutritionViewModel.swift
│   │   ├── ScannerViewModel.swift
│   │   └── ActivityViewModel.swift
│   ├── Services/
│   │   ├── FirebaseService.swift
│   │   ├── BarcodeService.swift
│   │   ├── HealthKitService.swift
│   │   ├── PolarFlowService.swift
│   │   └── NutritionCalculatorService.swift
│   ├── Utilities/
│   │   ├── Constants.swift
│   │   ├── Extensions.swift
│   │   └── UnitConverter.swift
│   └── Resources/
│       └── Assets.xcassets
└── FoodTrackingApp.xcodeproj
```

## Setup Instructions

### Prerequisites
- Xcode 15+
- iOS 15.0+
- CocoaPods for dependency management
- Firebase project setup
- Yuka/Suppco API keys (optional for enhanced barcode data)

### Installation

1. Clone the repository
2. Run `pod install` to install dependencies
3. Configure Firebase:
   - Add `GoogleService-Info.plist` to the Xcode project
4. Configure API keys in `Constants.swift`
5. Build and run the app

## Dependencies

```
- Firebase/Auth
- Firebase/Firestore
- Firebase/Analytics
- Alamofire (for API requests)
```

## Next Steps (Post-MVP)

- Graph visualizations (daily, weekly, monthly, yearly trends)
- Graph filtering and custom date ranges
- Enhanced barcode database fallbacks
- Meal planning and suggestions
- Data export functionality
- Widget support

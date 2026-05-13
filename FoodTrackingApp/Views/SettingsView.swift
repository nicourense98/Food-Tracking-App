import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @EnvironmentObject var profileManager: ProfileManager
    @State private var showingProfileSetup = false
    @State private var showingHealthKitSetup = false
    @State private var showingPolarFlowSetup = false
    
    var body: some View {
        NavigationView {
            Form {
                Section("Profile") {
                    if let profile = profileManager.userProfile {
                        HStack {
                            Text("Age")
                            Spacer()
                            Text("\(profile.age)")
                        }
                        HStack {
                            Text("Sex")
                            Spacer()
                            Text(profile.biologicalSex.capitalized)
                        }
                        HStack {
                            Text("Height")
                            Spacer()
                            Text(String(format: "%.1f cm", profile.height))
                        }
                        HStack {
                            Text("Weight")
                            Spacer()
                            Text(String(format: "%.1f kg", profile.weight))
                        }
                        HStack {
                            Text("Activity Level")
                            Spacer()
                            Text(profile.activityLevel.capitalized)
                        }
                    } else {
                        Button("Set Up Profile") {
                            showingProfileSetup = true
                        }
                    }
                }
                
                Section("Health Integrations") {
                    NavigationLink("Connect Apple Health", destination: Text("Apple Health Setup"))
                    NavigationLink("Connect Polar Flow", destination: Text("Polar Flow Setup"))
                }
                
                Section("Preferences") {
                    HStack {
                        Text("Units")
                        Spacer()
                        Picker("", selection: Binding(
                            get: { profileManager.userProfile?.unitPreference ?? "metric" },
                            set: { newValue in
                                if var profile = profileManager.userProfile {
                                    profile.unitPreference = newValue
                                    Task {
                                        await profileManager.updateProfile(profile)
                                    }
                                }
                            }
                        )) {
                            Text("Metric").tag("metric")
                            Text("Imperial").tag("imperial")
                        }
                        .pickerStyle(.segmented)
                    }
                }
                
                Section {
                    Button("Sign Out", role: .destructive) {
                        authManager.logout()
                    }
                }
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $showingProfileSetup) {
                ProfileSetupView()
                    .environmentObject(profileManager)
            }
        }
    }
}

struct ProfileSetupView: View {
    @EnvironmentObject var profileManager: ProfileManager
    @Environment(\.dismiss) var dismiss
    @State private var age = 25
    @State private var biologicalSex = "male"
    @State private var height = 180.0
    @State private var weight = 75.0
    @State private var activityLevel = "moderate"
    @State private var isSaving = false
    
    var body: some View {
        NavigationView {
            Form {
                Section("Basic Information") {
                    HStack {
                        Text("Age")
                        Spacer()
                        TextField("Age", value: $age, format: .number)
                            .keyboardType(.numberPad)
                            .frame(width: 60)
                    }
                    
                    Picker("Biological Sex", selection: $biologicalSex) {
                        Text("Male").tag("male")
                        Text("Female").tag("female")
                    }
                }
                
                Section("Physical Measurements") {
                    HStack {
                        Text("Height (cm)")
                        Spacer()
                        TextField("Height", value: $height, format: .number)
                            .keyboardType(.decimalPad)
                            .frame(width: 80)
                    }
                    
                    HStack {
                        Text("Weight (kg)")
                        Spacer()
                        TextField("Weight", value: $weight, format: .number)
                            .keyboardType(.decimalPad)
                            .frame(width: 80)
                    }
                }
                
                Section("Activity") {
                    Picker("Activity Level", selection: $activityLevel) {
                        Text("Sedentary").tag("sedentary")
                        Text("Light").tag("light")
                        Text("Moderate").tag("moderate")
                        Text("Active").tag("active")
                        Text("Very Active").tag("veryActive")
                    }
                }
                
                Section {
                    Button(action: saveProfile) {
                        if isSaving {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                        } else {
                            Text("Save Profile")
                                .frame(maxWidth: .infinity)
                                .foregroundColor(.white)
                        }
                    }
                    .disabled(isSaving)
                    .listRowBackground(Color.blue)
                }
            }
            .navigationTitle("Set Up Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Skip") { dismiss() }
                }
            }
        }
    }
    
    private func saveProfile() {
        isSaving = true
        let profile = UserProfile(
            age: age,
            biologicalSex: biologicalSex,
            height: height,
            weight: weight,
            activityLevel: activityLevel,
            unitPreference: "metric"
        )
        
        Task {
            if profileManager.userProfile == nil {
                await profileManager.createProfile(profile)
            } else {
                await profileManager.updateProfile(profile)
            }
            DispatchQueue.main.async {
                isSaving = false
                dismiss()
            }
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(AuthenticationManager())
        .environmentObject(ProfileManager())
}

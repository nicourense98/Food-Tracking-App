import SwiftUI

struct CalendarView: View {
    @EnvironmentObject var nutritionManager: NutritionManager
    @State private var selectedDate = Date()
    @State private var selectedView: CalendarViewType = .month
    
    enum CalendarViewType: String {
        case day = "Day"
        case week = "Week"
        case month = "Month"
        case year = "Year"
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(.systemBackground).ignoresSafeArea()
                
                VStack(spacing: 16) {
                    Picker("View", selection: $selectedView) {
                        Text(CalendarViewType.day.rawValue).tag(CalendarViewType.day)
                        Text(CalendarViewType.week.rawValue).tag(CalendarViewType.week)
                        Text(CalendarViewType.month.rawValue).tag(CalendarViewType.month)
                        Text(CalendarViewType.year.rawValue).tag(CalendarViewType.year)
                    }
                    .pickerStyle(.segmented)
                    .padding()
                    
                    VStack {
                        switch selectedView {
                        case .day:
                            DayCalendarView(selectedDate: $selectedDate)
                        case .week:
                            WeekCalendarView(selectedDate: $selectedDate)
                        case .month:
                            MonthCalendarView(selectedDate: $selectedDate)
                        case .year:
                            YearCalendarView(selectedDate: $selectedDate)
                        }
                    }
                    
                    Spacer()
                }
            }
            .navigationTitle("Calendar")
        }
    }
}

struct DayCalendarView: View {
    @Binding var selectedDate: Date
    
    var body: some View {
        VStack {
            Text(DateFormatter.localizedString(from: selectedDate, dateStyle: .long, timeStyle: .none))
                .font(.headline)
            // TODO: Show day details
            Spacer()
        }
        .padding()
    }
}

struct WeekCalendarView: View {
    @Binding var selectedDate: Date
    
    var body: some View {
        VStack {
            Text("Week of \(DateFormatter.localizedString(from: selectedDate, dateStyle: .short, timeStyle: .none))")
                .font(.headline)
            // TODO: Show week details
            Spacer()
        }
        .padding()
    }
}

struct MonthCalendarView: View {
    @Binding var selectedDate: Date
    
    var body: some View {
        VStack {
            Text(DateFormatter.localizedString(from: selectedDate, dateStyle: .long, timeStyle: .none))
                .font(.headline)
            // TODO: Show month details
            Spacer()
        }
        .padding()
    }
}

struct YearCalendarView: View {
    @Binding var selectedDate: Date
    
    var body: some View {
        VStack {
            Text("\(Calendar.current.component(.year, from: selectedDate))")
                .font(.headline)
            // TODO: Show year details
            Spacer()
        }
        .padding()
    }
}

#Preview {
    CalendarView()
        .environmentObject(NutritionManager())
}

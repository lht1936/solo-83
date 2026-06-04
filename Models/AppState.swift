import SwiftUI
import Combine

class AppState: ObservableObject {
    @Published var searchText: String = ""
    @Published var selectedCategory: ScreenshotCategory?
    @Published var selectedDateRange: DateRange = .all
    @Published var selectedScreenshots: Set<ScreenshotItem.ID> = []
    @Published var isMonitoring: Bool = true
}

enum DateRange: String, CaseIterable, Identifiable {
    case today = "今天"
    case week = "本周"
    case month = "本月"
    case all = "全部"
    
    var id: String { rawValue }
    
    var startDate: Date? {
        let calendar = Calendar.current
        switch self {
        case .today:
            return calendar.startOfDay(for: Date())
        case .week:
            return calendar.date(byAdding: .day, value: -7, to: Date())
        case .month:
            return calendar.date(byAdding: .month, value: -1, to: Date())
        case .all:
            return nil
        }
    }
}

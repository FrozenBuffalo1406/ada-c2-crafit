import SwiftUI
import Combine

class HistoryViewModel: ObservableObject {
    @Published var selectedFilter: FilterOption = .all
    @Published var historyItems: [TrackNode] = []
    @Published var isLoading: Bool = false
    
    private var allItems: [TrackNode] = []
    
    init() {
        loadData()
    }
    
    func loadData() {
        allItems = mockHistoryData
        filterAndSort()
    }
    
    func selectFilter(_ filter: FilterOption) {
        selectedFilter = filter
        filterAndSort()
    }
    
    private func filterAndSort() {
        let filtered: [TrackNode]
        
        switch selectedFilter {
        case .all:
            filtered = allItems
        case .success:
            filtered = allItems.filter { $0.status == .success }
        case .failed:
            filtered = allItems.filter { $0.status == .failed }
        case .upcoming:
            filtered = allItems.filter { $0.status == .future }
        }
        
        // Sort by date descending, then by status priority
        historyItems = filtered.sorted { first, second in
            if first.date != second.date {
                return first.date > second.date
            }
            return first.status.sortPriority > second.status.sortPriority
        }
    }
    
    var emptyMessage: String {
        switch selectedFilter {
        case .all:
            return "No history yet"
        case .success:
            return "No successful sessions - keep trying!"
        case .failed:
            return "No failed sessions - great job!"
        case .upcoming:
            return "No upcoming sessions"
        }
    }
    
    var isEmpty: Bool {
        historyItems.isEmpty
    }
}
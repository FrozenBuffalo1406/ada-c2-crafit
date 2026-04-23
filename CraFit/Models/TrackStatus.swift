import Foundation

enum TrackStatus: String, CaseIterable {
    case success
    case failed
    case future
    
    var sortPriority: Int {
        switch self {
        case .future: return 2
        case .failed: return 1
        case .success: return 0
        }
    }
}

enum FilterOption: String, CaseIterable {
    case all
    case success
    case failed
    case upcoming
    
    var displayName: String {
        switch self {
        case .all: return "All"
        case .success: return "Success"
        case .failed: return "Failed"
        case .upcoming: return "Upcoming"
        }
    }
}
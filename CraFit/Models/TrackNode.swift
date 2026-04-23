import SwiftUI

struct TrackNode: Identifiable {
    let id = UUID()
    let time: String
    let status: TrackStatus
    let description: String
    let date: Date
}

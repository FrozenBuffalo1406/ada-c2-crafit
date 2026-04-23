import SwiftUI

let mockHistoryData: [TrackNode] = [
    TrackNode(time: "18:00", status: TrackStatus.future, description: "Upcoming Session", date: Date()),
    TrackNode(time: "15:00", status: TrackStatus.future, description: "Upcoming Session", date: Date()),
    TrackNode(time: "12:00", status: TrackStatus.success, description: "Craving Resisted!", date: Date()),
    TrackNode(time: "09:30", status: TrackStatus.failed, description: "Gave in to snacks", date: Date()),
    TrackNode(time: "08:00", status: TrackStatus.success, description: "Morning Meditation", date: Date()),
    TrackNode(time: "06:00", status: TrackStatus.success, description: "Healthy Breakfast", date: Date()),
    TrackNode(time: "18:00", status: TrackStatus.failed, description: "Late Night Snacking", date: Date()),
    TrackNode(time: "15:00", status: TrackStatus.failed, description: "Sweet Cravings", date: Date()),
    TrackNode(time: "12:00", status: TrackStatus.success, description: "Lunch Focus", date: Date()),
    TrackNode(time: "09:30", status: TrackStatus.failed, description: "Coffee Break Binged", date: Date()),
    TrackNode(time: "08:00", status: TrackStatus.success, description: "Morning Workout", date: Date()),
    TrackNode(time: "06:00", status: TrackStatus.success, description: "Hydration Check", date: Date()),
    TrackNode(time: "18:00", status: TrackStatus.failed, description: "Stress Eating", date: Date()),
    TrackNode(time: "15:00", status: TrackStatus.success, description: "Breathing Session", date: Date()),
    TrackNode(time: "12:00", status: TrackStatus.success, description: "Mindful Eating", date: Date()),
    TrackNode(time: "09:30", status: TrackStatus.failed, description: "Desk Snacking", date: Date()),
    TrackNode(time: "08:00", status: TrackStatus.success, description: "Yoga Practice", date: Date()),
    TrackNode(time: "06:00", status: TrackStatus.success, description: "Green Smoothie", date: Date())
]

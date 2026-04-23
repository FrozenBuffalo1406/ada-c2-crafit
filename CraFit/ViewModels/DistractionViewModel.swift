import SwiftUI
import Combine

class DistractionViewModel: ObservableObject {
    @Published var steps: Int = 0
    @Published var objectsFound: Int = 0
    @Published var stepsGoal: Int = 500
    @Published var objectsGoal: Int = 10
    @Published var isRunning: Bool = false
    
    var stepsProgress: Double {
        min(Double(steps) / Double(stepsGoal), 1.0)
    }
    
    var objectsProgress: Double {
        min(Double(objectsFound) / Double(objectsGoal), 1.0)
    }
    
    var isSucceeded: Bool {
        steps >= stepsGoal || objectsFound >= objectsGoal
    }
    
    init() {
        isRunning = true
    }
    
    func incrementSteps(by amount: Int = 10) {
        steps += amount
    }
    
    func incrementObjects(by amount: Int = 1) {
        objectsFound += amount
    }
    
    func reset() {
        steps = 0
        objectsFound = 0
    }
}
//
//  CraFitApp.swift
//  CraFit
//
//  Created by Ahmad Fauzi Rizky on 10/04/26.
//

import SwiftUI

@main
struct CraFitApp: App {
    @State private var hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
    
    var body: some Scene {
        WindowGroup {
            if hasCompletedOnboarding {
                ContentView()
            } else {
                OnboardingView()
                    .onAppear {
                        UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
                    }
            }
        }
    }
}
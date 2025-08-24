//  NotaLabApp.swift
//  NotaLab
//
//  Created by Felipe on 19/8/2025.
//  Updated on 24/8/2025 - Onboarding Integration
//

import SwiftUI

@main
struct NotaLabApp: App {
    @StateObject private var onboardingManager = OnboardingManager()
    
    var body: some Scene {
        WindowGroup {
            Group {
                if onboardingManager.shouldShowWelcome {
                    WelcomeView(onboardingManager: onboardingManager)
                } else {
                    ContentView()
                        .environmentObject(onboardingManager)
                }
            }
        }
    }
}
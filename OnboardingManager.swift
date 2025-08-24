//
//  OnboardingManager.swift
//  NotaLab
//
//  Created by Felipe on 24/8/2025.
//  Onboarding system for new user experience
//

import SwiftUI
import Combine

// MARK: - Onboarding Keys
enum OnboardingKeys {
    static let hasSeenWelcome = "hasSeenWelcome"
    static let hasCompletedTutorial = "hasCompletedTutorial"
    static let tutorialStep = "currentTutorialStep"
    static let onboardingVersion = "onboardingVersion"
}

// MARK: - Onboarding Manager
class OnboardingManager: ObservableObject {
    @Published var shouldShowWelcome: Bool
    @Published var shouldShowTutorial: Bool
    @Published var currentTutorialStep: Int
    
    private let currentOnboardingVersion = 1
    
    init() {
        let hasSeenWelcome = UserDefaults.standard.bool(forKey: OnboardingKeys.hasSeenWelcome)
        let hasCompletedTutorial = UserDefaults.standard.bool(forKey: OnboardingKeys.hasCompletedTutorial)
        let savedVersion = UserDefaults.standard.integer(forKey: OnboardingKeys.onboardingVersion)
        
        // Show onboarding if first time or version changed
        let shouldShowOnboarding = !hasSeenWelcome || savedVersion != currentOnboardingVersion
        
        self.shouldShowWelcome = shouldShowOnboarding
        self.shouldShowTutorial = shouldShowOnboarding || !hasCompletedTutorial
        self.currentTutorialStep = UserDefaults.standard.integer(forKey: OnboardingKeys.tutorialStep)
    }
    
    // MARK: - Welcome Flow
    func completeWelcome() {
        UserDefaults.standard.set(true, forKey: OnboardingKeys.hasSeenWelcome)
        UserDefaults.standard.set(currentOnboardingVersion, forKey: OnboardingKeys.onboardingVersion)
        shouldShowWelcome = false
    }
    
    func skipWelcome() {
        completeWelcome()
        shouldShowTutorial = false
        completeTutorial()
    }
    
    // MARK: - Tutorial Flow
    func startTutorial() {
        shouldShowTutorial = true
        currentTutorialStep = 0
        saveTutorialStep()
    }
    
    func nextTutorialStep() {
        currentTutorialStep += 1
        saveTutorialStep()
    }
    
    func previousTutorialStep() {
        if currentTutorialStep > 0 {
            currentTutorialStep -= 1
            saveTutorialStep()
        }
    }
    
    func completeTutorial() {
        UserDefaults.standard.set(true, forKey: OnboardingKeys.hasCompletedTutorial)
        UserDefaults.standard.set(currentOnboardingVersion, forKey: OnboardingKeys.onboardingVersion)
        shouldShowTutorial = false
        currentTutorialStep = 0
        saveTutorialStep()
    }
    
    func skipTutorial() {
        completeTutorial()
    }
    
    private func saveTutorialStep() {
        UserDefaults.standard.set(currentTutorialStep, forKey: OnboardingKeys.tutorialStep)
    }
    
    // MARK: - Reset Functions (for testing/debugging)
    func resetOnboarding() {
        UserDefaults.standard.removeObject(forKey: OnboardingKeys.hasSeenWelcome)
        UserDefaults.standard.removeObject(forKey: OnboardingKeys.hasCompletedTutorial)
        UserDefaults.standard.removeObject(forKey: OnboardingKeys.tutorialStep)
        UserDefaults.standard.removeObject(forKey: OnboardingKeys.onboardingVersion)
        
        shouldShowWelcome = true
        shouldShowTutorial = true
        currentTutorialStep = 0
    }
    
    // MARK: - Tutorial Configuration
    var totalTutorialSteps: Int {
        return 4 // Número total de pasos del tutorial
    }
    
    var isLastTutorialStep: Bool {
        return currentTutorialStep >= totalTutorialSteps - 1
    }
    
    var tutorialProgress: Double {
        return Double(currentTutorialStep + 1) / Double(totalTutorialSteps)
    }
}

// MARK: - Tutorial Step Content
struct TutorialStepContent {
    let title: String
    let description: String
    let imageName: String
    let actionText: String?
    
    static let steps: [TutorialStepContent] = [
        TutorialStepContent(
            title: "Sistema Educacional Chileno",
            description: "NotaLab utiliza el algoritmo oficial del Ministerio de Educación de Chile para convertir puntajes en notas con dos segmentos lineales y redondeo preciso.",
            imageName: "graduationcap.fill",
            actionText: nil
        ),
        TutorialStepContent(
            title: "Configuración de Parámetros",
            description: "Define el puntaje máximo, porcentaje de exigencia, rango de notas y otros parámetros según tu evaluación específica.",
            imageName: "slider.horizontal.3",
            actionText: "Configurar"
        ),
        TutorialStepContent(
            title: "Interpretación de Resultados",
            description: "Visualiza la escala completa de notas, identifica rangos de aprobación y analiza la distribución de puntajes de manera clara.",
            imageName: "chart.line.uptrend.xyaxis",
            actionText: "Ver Escala"
        ),
        TutorialStepContent(
            title: "Gestión de Perfiles",
            description: "Guarda tus configuraciones favoritas como perfiles personalizados para reutilizar en diferentes evaluaciones y contextos educativos.",
            imageName: "person.2.fill",
            actionText: "Gestionar"
        )
    ]
}
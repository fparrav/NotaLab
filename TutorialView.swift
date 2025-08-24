//
//  TutorialView.swift
//  NotaLab
//
//  Created by Felipe on 24/8/2025.
//  Interactive tutorial for new users
//

import SwiftUI

struct TutorialView: View {
    @ObservedObject var onboardingManager: OnboardingManager
    @Environment(\.dismiss) private var dismiss
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    
    // Animation states
    @State private var contentOpacity: Double = 0
    @State private var slideOffset: CGFloat = 100
    @State private var showContent: Bool = false
    
    private var currentStep: TutorialStepContent {
        let stepIndex = min(onboardingManager.currentTutorialStep, TutorialStepContent.steps.count - 1)
        return TutorialStepContent.steps[stepIndex]
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                LinearGradient(
                    colors: [Color.surfacePrimary, Color.surfaceSecondary],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Progress Header
                    progressHeader
                    
                    // Main Content
                    ScrollView {
                        VStack(spacing: 32) {
                            Spacer(minLength: 20)
                            
                            // Step Content
                            stepContentView
                            
                            // Interactive Demo (if applicable)
                            interactiveDemoView
                            
                            Spacer(minLength: 40)
                        }
                        .padding(.horizontal, horizontalPadding)
                    }
                    
                    // Navigation Footer
                    navigationFooter
                }
            }
            .navigationTitle("Tutorial")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Saltar") {
                        onboardingManager.completeTutorial()
                        dismiss()
                    }
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color.primaryBlue)
                }
            }
            .onAppear {
                startContentAnimation()
            }
            .onChange(of: onboardingManager.currentTutorialStep) { _ in
                withAnimation(.easeInOut(duration: 0.3)) {
                    showContent = false
                    contentOpacity = 0
                    slideOffset = 100
                }
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    startContentAnimation()
                }
            }
        }
    }
    
    // MARK: - View Components
    
    private var progressHeader: some View {
        GlassCard(padding: 20) {
            VStack(spacing: 16) {
                // Progress Bar
                HStack {
                    Text("Paso \(onboardingManager.currentTutorialStep + 1) de \(onboardingManager.totalTutorialSteps)")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color.textSecondary)
                    
                    Spacer()
                    
                    Text("\(Int(onboardingManager.tutorialProgress * 100))%")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color.primaryBlue)
                }
                
                ProgressView(value: onboardingManager.tutorialProgress)
                    .tint(Color.primaryBlue)
                    .scaleEffect(y: 2)
            }
        }
        .padding(.horizontal, horizontalPadding)
        .padding(.bottom, 8)
    }
    
    private var stepContentView: some View {
        GlassCard {
            VStack(spacing: 24) {
                // Icon
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.primaryBlue.opacity(0.2), Color.secondaryLavender.opacity(0.2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 80, height: 80)
                    
                    Image(systemName: currentStep.imageName)
                        .font(.system(size: 32, weight: .medium))
                        .foregroundColor(Color.primaryBlue)
                }
                
                // Title
                Text(currentStep.title)
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(Color.textPrimary)
                    .multilineTextAlignment(.center)
                
                // Description
                Text(currentStep.description)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(Color.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, 8)
            }
        }
        .opacity(contentOpacity)
        .offset(y: slideOffset)
    }
    
    @ViewBuilder
    private var interactiveDemoView: some View {
        switch onboardingManager.currentTutorialStep {
        case 1: // Configuración de Parámetros
            configurationDemoView
        case 2: // Interpretación de Resultados
            resultsDemoView
        case 3: // Gestión de Perfiles
            profilesDemoView
        default:
            EmptyView()
        }
    }
    
    private var configurationDemoView: some View {
        GlassCard {
            VStack(spacing: 16) {
                Text("Ejemplo de Configuración")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(Color.textPrimary)
                
                VStack(spacing: 12) {
                    DemoParameter(label: "Puntaje Máximo", value: "100", icon: "number")
                    DemoParameter(label: "Exigencia", value: "60%", icon: "percent")
                    DemoParameter(label: "Nota Mínima", value: "1.0", icon: "minus.circle")
                    DemoParameter(label: "Nota Máxima", value: "7.0", icon: "plus.circle")
                }
                
                Text("Estos parámetros definen cómo se calcula tu escala de notas")
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(Color.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
        .opacity(showContent ? 1 : 0)
        .scaleEffect(showContent ? 1 : 0.95)
    }
    
    private var resultsDemoView: some View {
        GlassCard {
            VStack(spacing: 16) {
                Text("Ejemplo de Escala")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(Color.textPrimary)
                
                VStack(spacing: 8) {
                    DemoScaleRow(puntaje: "100", nota: "7.0", isApproved: true)
                    DemoScaleRow(puntaje: "85", nota: "6.1", isApproved: true)
                    DemoScaleRow(puntaje: "70", nota: "5.2", isApproved: true)
                    DemoScaleRow(puntaje: "60", nota: "4.0", isApproved: true)
                    DemoScaleRow(puntaje: "50", nota: "3.1", isApproved: false)
                    DemoScaleRow(puntaje: "30", nota: "2.2", isApproved: false)
                    DemoScaleRow(puntaje: "0", nota: "1.0", isApproved: false)
                }
                
                Text("Verde: Aprobado • Rojo: Reprobado")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(Color.textSecondary)
            }
        }
        .opacity(showContent ? 1 : 0)
        .scaleEffect(showContent ? 1 : 0.95)
    }
    
    private var profilesDemoView: some View {
        GlassCard {
            VStack(spacing: 16) {
                Text("Gestión de Perfiles")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(Color.textPrimary)
                
                VStack(spacing: 8) {
                    DemoProfileRow(name: "Evaluación Estándar", exigencia: "60%")
                    DemoProfileRow(name: "Prueba Difícil", exigencia: "50%")
                    DemoProfileRow(name: "Examen Final", exigencia: "70%")
                }
                
                Text("Guarda configuraciones para reutilizar en diferentes evaluaciones")
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(Color.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
        .opacity(showContent ? 1 : 0)
        .scaleEffect(showContent ? 1 : 0.95)
    }
    
    private var navigationFooter: some View {
        GlassCard(padding: 20) {
            HStack(spacing: 16) {
                // Previous Button
                if onboardingManager.currentTutorialStep > 0 {
                    ModernButton(
                        title: "Anterior",
                        action: {
                            onboardingManager.previousTutorialStep()
                        },
                        style: .secondary,
                        size: .regular
                    )
                } else {
                    Spacer()
                }
                
                Spacer()
                
                // Next/Finish Button
                ModernButton(
                    title: onboardingManager.isLastTutorialStep ? "Finalizar" : "Siguiente",
                    action: {
                        if onboardingManager.isLastTutorialStep {
                            onboardingManager.completeTutorial()
                            dismiss()
                        } else {
                            onboardingManager.nextTutorialStep()
                        }
                    },
                    style: .primary,
                    size: .regular
                )
            }
        }
        .padding(.horizontal, horizontalPadding)
    }
    
    // MARK: - Computed Properties
    
    private var horizontalPadding: CGFloat {
        switch horizontalSizeClass {
        case .compact: return 20
        case .regular: return max(40, (UIScreen.main.bounds.width - 600) / 2)
        default: return 20
        }
    }
    
    // MARK: - Animations
    
    private func startContentAnimation() {
        withAnimation(.easeOut(duration: 0.5)) {
            contentOpacity = 1
            slideOffset = 0
        }
        
        withAnimation(.easeOut(duration: 0.6).delay(0.2)) {
            showContent = true
        }
    }
}

// MARK: - Supporting Views

struct DemoParameter: View {
    let label: String
    let value: String
    let icon: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color.primaryBlue)
                .frame(width: 20)
            
            Text(label)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color.textPrimary)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Color.primaryBlue)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.surfaceSecondary.opacity(0.3))
        .cornerRadius(8)
    }
}

struct DemoScaleRow: View {
    let puntaje: String
    let nota: String
    let isApproved: Bool
    
    var body: some View {
        HStack {
            Text("Puntaje: \(puntaje)")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color.textPrimary)
            
            Spacer()
            
            Text("Nota: \(nota)")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(isApproved ? Color.green : Color.red)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(isApproved ? Color.green.opacity(0.1) : Color.red.opacity(0.1))
        .cornerRadius(6)
    }
}

struct DemoProfileRow: View {
    let name: String
    let exigencia: String
    
    var body: some View {
        HStack {
            Image(systemName: "person.crop.circle.fill")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Color.primaryBlue)
            
            Text(name)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color.textPrimary)
            
            Spacer()
            
            Text(exigencia)
                .font(.system(size: 12, weight: .regular))
                .foregroundColor(Color.textSecondary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.surfaceSecondary.opacity(0.3))
        .cornerRadius(8)
    }
}

// MARK: - Preview
struct TutorialView_Previews: PreviewProvider {
    static var previews: some View {
        TutorialView(onboardingManager: OnboardingManager())
    }
}
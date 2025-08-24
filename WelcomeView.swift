//
//  WelcomeView.swift
//  NotaLab
//
//  Created by Felipe on 24/8/2025.
//  Welcome screen for new users
//

import SwiftUI

struct WelcomeView: View {
    @ObservedObject var onboardingManager: OnboardingManager
    @State private var showingTutorial: Bool = false
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    
    // Animations
    @State private var logoScale: CGFloat = 0.5
    @State private var titleOpacity: Double = 0
    @State private var contentOffset: CGFloat = 50
    @State private var buttonsOpacity: Double = 0
    
    var body: some View {
        ZStack {
            // Background Gradient
            LinearGradient(
                colors: [Color.surfacePrimary, Color.surfaceSecondary],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 0) {
                    Spacer(minLength: 60)
                    
                    // Logo and App Name
                    logoSection
                    
                    Spacer(minLength: 40)
                    
                    // Main Content
                    contentSection
                    
                    Spacer(minLength: 40)
                    
                    // Action Buttons
                    actionSection
                    
                    Spacer(minLength: 60)
                }
                .padding(.horizontal, horizontalPadding)
            }
        }
        .onAppear {
            startAnimations()
        }
        .sheet(isPresented: $showingTutorial) {
            TutorialView(onboardingManager: onboardingManager)
        }
    }
    
    // MARK: - View Components
    
    private var logoSection: some View {
        VStack(spacing: 16) {
            // App Icon/Logo
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.primaryBlue, Color.secondaryLavender],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 120, height: 120)
                
                Image(systemName: "graduationcap.fill")
                    .font(.system(size: 50, weight: .medium))
                    .foregroundColor(.white)
            }
            .scaleEffect(logoScale)
            .shadow(color: Color.primaryBlue.opacity(0.3), radius: 20, x: 0, y: 10)
            
            // App Name
            Text("NotaLab")
                .font(.system(size: 42, weight: .bold, design: .rounded))
                .foregroundColor(Color.textPrimary)
                .opacity(titleOpacity)
        }
    }
    
    private var contentSection: some View {
        GlassCard {
            VStack(spacing: 24) {
                // Welcome Title
                Text("¡Bienvenido!")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundColor(Color.textPrimary)
                    .multilineTextAlignment(.center)
                
                // Description
                VStack(spacing: 16) {
                    Text("Generador de Escalas de Notas")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(Color.primaryBlue)
                        .multilineTextAlignment(.center)
                    
                    Text("NotaLab utiliza el algoritmo oficial del Ministerio de Educación de Chile para convertir puntajes en notas de manera precisa y profesional.")
                        .font(.system(size: 16, weight: .regular))
                        .foregroundColor(Color.textSecondary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                }
                
                // Features List
                VStack(spacing: 12) {
                    FeatureRow(
                        icon: "checkmark.circle.fill",
                        title: "Cálculo Preciso",
                        description: "Algoritmo oficial chileno"
                    )
                    
                    FeatureRow(
                        icon: "slider.horizontal.3",
                        title: "Configurable",
                        description: "Parámetros personalizables"
                    )
                    
                    FeatureRow(
                        icon: "person.2.fill",
                        title: "Gestión de Perfiles",
                        description: "Guarda configuraciones"
                    )
                    
                    FeatureRow(
                        icon: "chart.line.uptrend.xyaxis",
                        title: "Visualización Clara",
                        description: "Escalas fáciles de interpretar"
                    )
                }
                .padding(.top, 8)
            }
        }
        .offset(y: contentOffset)
        .opacity(titleOpacity)
    }
    
    private var actionSection: some View {
        VStack(spacing: 16) {
            // Start Tutorial Button
            ModernButton(
                title: "Comenzar Tutorial",
                action: {
                    showingTutorial = true
                    onboardingManager.startTutorial()
                },
                style: .primary,
                size: .large
            )
            
            // Skip Tutorial Button
            ModernButton(
                title: "Saltar Tutorial",
                action: {
                    onboardingManager.skipWelcome()
                },
                style: .tertiary,
                size: .regular
            )
            
            // Info Text
            Text("Puedes acceder al tutorial más tarde desde la configuración")
                .font(.system(size: 12, weight: .regular))
                .foregroundColor(Color.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.top, 8)
        }
        .opacity(buttonsOpacity)
    }
    
    // MARK: - Computed Properties
    
    private var horizontalPadding: CGFloat {
        switch horizontalSizeClass {
        case .compact: return 24
        case .regular: return max(60, (UIScreen.main.bounds.width - 600) / 2)
        default: return 24
        }
    }
    
    // MARK: - Animations
    
    private func startAnimations() {
        // Logo animation
        withAnimation(.spring(response: 0.8, dampingFraction: 0.6)) {
            logoScale = 1.0
        }
        
        // Title animation
        withAnimation(.easeOut(duration: 0.6).delay(0.2)) {
            titleOpacity = 1.0
        }
        
        // Content animation
        withAnimation(.easeOut(duration: 0.8).delay(0.4)) {
            contentOffset = 0
        }
        
        // Buttons animation
        withAnimation(.easeOut(duration: 0.6).delay(0.8)) {
            buttonsOpacity = 1.0
        }
    }
}

// MARK: - Supporting Views

struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Color.primaryBlue)
                .frame(width: 20)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color.textPrimary)
                
                Text(description)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(Color.textSecondary)
            }
            
            Spacer()
        }
    }
}

// MARK: - Preview
struct WelcomeView_Previews: PreviewProvider {
    static var previews: some View {
        WelcomeView(onboardingManager: OnboardingManager())
    }
}
//
//  AboutView.swift
//  NotaLab
//
//  Created by Felipe on 24/8/2025.
//  About screen with author information and app details
//

import SwiftUI

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    
    // Animation states
    @State private var contentOpacity: Double = 0
    @State private var headerOffset: CGFloat = -30
    @State private var cardsOffset: CGFloat = 50
    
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
                
                ScrollView {
                    LazyVStack(spacing: 24) {
                        Spacer(minLength: 20)
                        
                        // App Header
                        appHeaderSection
                        
                        // Developer Section
                        developerSection
                        
                        // Purpose Section
                        purposeSection
                        
                        // Acknowledgments Section
                        acknowledgmentsSection
                        
                        // Technical Section
                        technicalSection
                        
                        // Version Section
                        versionSection
                        
                        Spacer(minLength: 40)
                    }
                    .padding(.horizontal, horizontalPadding)
                }
            }
            .navigationTitle("Acerca de")
            .navigationBarTitleDisplayMode(.large)
            .navigationBarBackButtonHidden(false)
            .onAppear {
                startAnimations()
            }
        }
    }
    
    // MARK: - View Sections
    
    private var appHeaderSection: some View {
        GlassCard {
            VStack(spacing: 16) {
                // App Icon
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.primaryBlue, Color.secondaryLavender],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 80, height: 80)
                    
                    Image(systemName: "graduationcap.fill")
                        .font(.system(size: 36, weight: .medium))
                        .foregroundColor(.white)
                }
                .shadow(color: Color.primaryBlue.opacity(0.3), radius: 15, x: 0, y: 8)
                
                // App Info
                VStack(spacing: 8) {
                    Text("NotaLab")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(Color.textPrimary)
                    
                    Text("Generador de Escala de Notas")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color.primaryBlue)
                    
                    Text("Sistema Educacional Chileno")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(Color.textSecondary)
                }
            }
        }
        .offset(y: headerOffset)
        .opacity(contentOpacity)
    }
    
    private var developerSection: some View {
        GlassCard {
            VStack(spacing: 16) {
                SectionHeader("👨‍💻 Desarrollador")
                
                VStack(spacing: 12) {
                    // Developer Info
                    InfoRow(
                        icon: "person.circle.fill",
                        label: "Nombre",
                        value: "Felipe Parra"
                    )
                    
                    // GitHub Info
                    HStack {
                        Image(systemName: "link.circle.fill")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Color.primaryBlue)
                            .frame(width: 24)
                        
                        Text("GitHub")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color.textPrimary)
                        
                        Spacer()
                        
                        Button("@fparrav") {
                            if let url = URL(string: "https://github.com/fparrav") {
                                UIApplication.shared.open(url)
                            }
                        }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color.primaryBlue)
                    }
                    
                    // Repository Link
                    HStack {
                        Image(systemName: "folder.circle.fill")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Color.primaryBlue)
                            .frame(width: 24)
                        
                        Text("Repositorio")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color.textPrimary)
                        
                        Spacer()
                        
                        Button("NotaLab") {
                            if let url = URL(string: "https://github.com/fparrav/NotaLab") {
                                UIApplication.shared.open(url)
                            }
                        }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color.primaryBlue)
                    }
                }
            }
        }
        .offset(y: cardsOffset)
        .opacity(contentOpacity)
    }
    
    private var purposeSection: some View {
        GlassCard {
            VStack(spacing: 16) {
                SectionHeader("🎯 Propósito del Proyecto")
                
                VStack(spacing: 12) {
                    InfoRow(
                        icon: "book.circle.fill",
                        label: "Enfoque",
                        value: "Educativo y Práctica"
                    )
                    
                    InfoRow(
                        icon: "swift",
                        label: "Objetivo",
                        value: "Aprendizaje de Swift"
                    )
                    
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: "lightbulb.circle.fill")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(Color.primaryBlue)
                                .frame(width: 24)
                            
                            Text("Descripción")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Color.textPrimary)
                            
                            Spacer()
                        }
                        
                        Text("Este proyecto fue desarrollado con fines educativos para practicar programación en Swift y SwiftUI, implementando el algoritmo oficial del sistema educacional chileno.")
                            .font(.system(size: 13, weight: .regular))
                            .foregroundColor(Color.textSecondary)
                            .multilineTextAlignment(.leading)
                            .lineSpacing(2)
                            .padding(.leading, 32)
                    }
                }
            }
        }
        .offset(y: cardsOffset)
        .opacity(contentOpacity)
    }
    
    private var acknowledgmentsSection: some View {
        GlassCard {
            VStack(spacing: 16) {
                SectionHeader("🙏 Agradecimientos")
                
                VStack(spacing: 12) {
                    // escaladenotas.cl inspiration
                    HStack {
                        Image(systemName: "heart.circle.fill")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Color.red)
                            .frame(width: 24)
                        
                        Text("Inspiración")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color.textPrimary)
                        
                        Spacer()
                        
                        Button("escaladenotas.cl") {
                            if let url = URL(string: "https://escaladenotas.cl") {
                                UIApplication.shared.open(url)
                            }
                        }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color.primaryBlue)
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: "info.circle.fill")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(Color.primaryBlue)
                                .frame(width: 24)
                            
                            Text("Reconocimiento")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Color.textPrimary)
                            
                            Spacer()
                        }
                        
                        Text("Agradecimiento especial a escaladenotas.cl como fuente de inspiración para la implementación del algoritmo educacional chileno.")
                            .font(.system(size: 13, weight: .regular))
                            .foregroundColor(Color.textSecondary)
                            .multilineTextAlignment(.leading)
                            .lineSpacing(2)
                            .padding(.leading, 32)
                    }
                }
            }
        }
        .offset(y: cardsOffset)
        .opacity(contentOpacity)
    }
    
    private var technicalSection: some View {
        GlassCard {
            VStack(spacing: 16) {
                SectionHeader("🤖 Herramientas y Tecnología")
                
                VStack(spacing: 12) {
                    InfoRow(
                        icon: "swift",
                        label: "Lenguaje",
                        value: "Swift 6"
                    )
                    
                    InfoRow(
                        icon: "iphone",
                        label: "Framework",
                        value: "SwiftUI"
                    )
                    
                    InfoRow(
                        icon: "gear.circle.fill",
                        label: "Plataforma",
                        value: "iOS 16+"
                    )
                    
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: "brain.head.profile")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(Color.primaryBlue)
                                .frame(width: 24)
                            
                            Text("Asistencia IA")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Color.textPrimary)
                            
                            Spacer()
                        }
                        
                        Text("Desarrollo asistido por herramientas de inteligencia artificial para optimización de código y mejores prácticas.")
                            .font(.system(size: 13, weight: .regular))
                            .foregroundColor(Color.textSecondary)
                            .multilineTextAlignment(.leading)
                            .lineSpacing(2)
                            .padding(.leading, 32)
                    }
                }
            }
        }
        .offset(y: cardsOffset)
        .opacity(contentOpacity)
    }
    
    private var versionSection: some View {
        GlassCard {
            VStack(spacing: 16) {
                SectionHeader("📱 Información de la Aplicación")
                
                VStack(spacing: 12) {
                    InfoRow(
                        icon: "app.badge.checkmark",
                        label: "Versión",
                        value: "1.0.0"
                    )
                    
                    InfoRow(
                        icon: "calendar.circle.fill",
                        label: "Fecha",
                        value: "Agosto 2025"
                    )
                    
                    InfoRow(
                        icon: "checkmark.shield.fill",
                        label: "Algoritmo",
                        value: "MINEDUC Oficial"
                    )
                    
                    InfoRow(
                        icon: "doc.circle.fill",
                        label: "Licencia",
                        value: "MIT License"
                    )
                }
            }
        }
        .offset(y: cardsOffset)
        .opacity(contentOpacity)
    }
    
    // MARK: - Computed Properties
    
    private var horizontalPadding: CGFloat {
        switch horizontalSizeClass {
        case .compact: return 20
        case .regular: return max(40, (UIScreen.main.bounds.width - 700) / 2)
        default: return 20
        }
    }
    
    // MARK: - Animations
    
    private func startAnimations() {
        withAnimation(.easeOut(duration: 0.6)) {
            contentOpacity = 1
            headerOffset = 0
        }
        
        withAnimation(.easeOut(duration: 0.8).delay(0.2)) {
            cardsOffset = 0
        }
    }
}

// MARK: - Supporting Views

struct InfoRow: View {
    let icon: String
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Color.primaryBlue)
                .frame(width: 24)
            
            Text(label)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color.textPrimary)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Color.textSecondary)
        }
    }
}

// MARK: - Preview
struct AboutView_Previews: PreviewProvider {
    static var previews: some View {
        AboutView()
    }
}
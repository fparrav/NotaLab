//
//  ContentView.swift
//  NotaLab
//
//  Created by Felipe on 19/8/2025.
//  Modernized on 22/8/2025 - Modern UI with Glass Effects
//

import SwiftUI

struct ContentView: View {
    // Form State
    @State private var puntajeMaximo: String = "100"
    @State private var porcentajeExigencia: String = "50"
    @State private var notaMinima: String = "1.0"
    @State private var notaMaxima: String = "7.0"
    @State private var notaAprobacion: String = "4.0"
    @State private var incremento: Double = 0.1
    @State private var ordenAscendente: Bool = true
    
    // UI State
    @State private var showScaleView: Bool = false
    @State private var showSaveProfileModal: Bool = false
    @State private var showEditProfileSheet: Bool = false
    @State private var showAboutView: Bool = false
    @State private var profileToEdit: ConfigurationProfile? = nil
    @State private var selectedProfile: ConfigurationProfile? = nil
    @State private var showingAdvancedOptions: Bool = false
    
    // Profile Management
    @StateObject private var profileManager = ProfileManager()
    
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    
    private let incrementoOptions: [Double] = [0.01, 0.05, 0.1, 0.25, 0.5, 1.0]
    
    // Layout adaptativo
    private var horizontalPadding: CGFloat {
        switch horizontalSizeClass {
        case .compact: return 20
        case .regular: return max(40, (UIScreen.main.bounds.width - 700) / 2)
        default: return 20
        }
    }
    
    private var dynamicSpacing: CGFloat {
        verticalSizeClass == .compact ? 16 : 24
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background Gradient
                LinearGradient(
                    colors: [Color.surfacePrimary, Color.surfaceSecondary],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    LazyVStack(spacing: dynamicSpacing) {
                        headerSection
                        profileManagementSection
                        formSection
                        advancedOptionsSection
                        actionSection
                        footerSection
                    }
                    .padding(.horizontal, horizontalPadding)
                    .padding(.vertical, 16)
                }
            }
            .navigationTitle("NotaLab")
            .navigationBarTitleDisplayMode(.large)
            .onAppear {
                loadLastConfigurationOrDefault()
            }
        }
        .sheet(isPresented: $showScaleView) {
            scaleViewSheet
        }
        .sheet(isPresented: $showSaveProfileModal) {
            SaveProfileModal(
                profileManager: profileManager,
                currentConfiguration: currentConfigurationProfile,
                isPresented: $showSaveProfileModal
            )
        }
        .sheet(isPresented: $showEditProfileSheet) {
            EditProfileSheet(
                profileManager: profileManager,
                profileToEdit: $profileToEdit,
                isPresented: $showEditProfileSheet
            )
        }
        .sheet(isPresented: $showAboutView) {
            AboutView()
        }
    }
    
    // MARK: - View Sections
    
    private var headerSection: some View {
        GlassCard {
            VStack(spacing: 12) {
                Text("Generador de Escala de Notas")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundColor(Color.textPrimary)
                    .multilineTextAlignment(.center)
                
                Text("Sistema Educacional Chileno")
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(Color.textSecondary)
                
                Text("Algoritmo oficial del Ministerio de Educación")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color.primaryBlue)
            }
        }
    }
    
    private var profileManagementSection: some View {
        VStack(spacing: 16) {
            // Profile Selector
            ProfileSelectorView(
                profileManager: profileManager,
                selectedProfile: $selectedProfile
            )
            .onChange(of: selectedProfile) { profile in
                if let profile = profile {
                    loadConfigurationFromProfile(profile)
                }
            }
            
            // Profile Actions
            HStack(spacing: 12) {
                ModernButton(
                    title: "Guardar Perfil",
                    action: { showSaveProfileModal = true },
                    style: .secondary,
                    size: .small
                )
                
                ModernButton(
                    title: "Editar",
                    action: {
                        profileToEdit = selectedProfile
                        showEditProfileSheet = true
                    },
                    style: .tertiary,
                    size: .small,
                    isDisabled: selectedProfile == nil
                )
                
                ModernButton(
                    title: "Nuevo",
                    action: {
                        profileToEdit = nil
                        showEditProfileSheet = true
                    },
                    style: .tertiary,
                    size: .small
                )
            }
        }
    }
    
    private var formSection: some View {
        GlassCard {
            VStack(spacing: 20) {
                SectionHeader("Configuración de Parámetros")
                
                VStack(spacing: 16) {
                    // Puntaje máximo
                    ModernTextField(
                        title: "Puntaje Máximo",
                        text: $puntajeMaximo,
                        placeholder: "Ej: 100",
                        keyboardType: .decimalPad,
                        validation: validatePuntajeMaximo()
                    )
                    
                    // Porcentaje de exigencia
                    ModernTextField(
                        title: "Exigencia (%)",
                        text: $porcentajeExigencia,
                        placeholder: "Ej: 50",
                        keyboardType: .decimalPad,
                        validation: validatePorcentajExigencia()
                    )
                    
                    // Nota mínima
                    ModernTextField(
                        title: "Nota Mínima",
                        text: $notaMinima,
                        placeholder: "Ej: 1.0",
                        keyboardType: .decimalPad,
                        validation: validateNotaMinima()
                    )
                    
                    // Nota máxima
                    ModernTextField(
                        title: "Nota Máxima",
                        text: $notaMaxima,
                        placeholder: "Ej: 7.0",
                        keyboardType: .decimalPad,
                        validation: validateNotaMaxima()
                    )
                    
                    // Nota aprobación
                    ModernTextField(
                        title: "Nota Aprobación",
                        text: $notaAprobacion,
                        placeholder: "Ej: 4.0",
                        keyboardType: .decimalPad,
                        validation: validateNotaAprobacion()
                    )
                }
            }
        }
        .onChange(of: puntajeMaximo) { _ in autoSaveConfiguration() }
        .onChange(of: porcentajeExigencia) { _ in autoSaveConfiguration() }
        .onChange(of: notaMinima) { _ in autoSaveConfiguration() }
        .onChange(of: notaMaxima) { _ in autoSaveConfiguration() }
        .onChange(of: notaAprobacion) { _ in autoSaveConfiguration() }
    }
    
    private var advancedOptionsSection: some View {
        GlassCard {
            VStack(spacing: 16) {
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        showingAdvancedOptions.toggle()
                    }
                }) {
                    HStack {
                        Text("Opciones Avanzadas")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(Color.textPrimary)
                        
                        Spacer()
                        
                        Image(systemName: showingAdvancedOptions ? "chevron.up" : "chevron.down")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color.primaryBlue)
                    }
                }
                .buttonStyle(PlainButtonStyle())
                
                if showingAdvancedOptions {
                    VStack(spacing: 16) {
                        LabeledDivider(label: "Configuración Adicional")
                        
                        // Incremento
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Incremento")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(Color.textPrimary)
                            
                            ModernSegmentedControl(
                                options: incrementoOptions.map { String(format: "%.2f", $0) },
                                selection: Binding(
                                    get: { incrementoOptions.firstIndex(of: incremento) ?? 2 },
                                    set: { incremento = incrementoOptions[$0] }
                                )
                            )
                        }
                        
                        // Orden
                        HStack {
                            Text("Orden Ascendente")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(Color.textPrimary)
                            
                            Spacer()
                            
                            Toggle("", isOn: $ordenAscendente)
                                .tint(Color.primaryBlue)
                        }
                    }
                    .transition(.opacity.combined(with: .slide))
                }
            }
        }
        .onChange(of: incremento) { _ in autoSaveConfiguration() }
        .onChange(of: ordenAscendente) { _ in autoSaveConfiguration() }
    }
    
    private var actionSection: some View {
        ModernButton(
            title: "Generar Escala de Notas",
            action: generateScale,
            style: .primary,
            size: .large,
            isDisabled: !isValidConfiguration
        )
    }
    
    private var footerSection: some View {
        GlassCard(padding: 16) {
            VStack(spacing: 8) {
                HStack {
                    Image(systemName: "info.circle")
                        .foregroundColor(Color.primaryBlue)
                    Text("Versión 1.0")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color.primaryBlue)
                    
                    Spacer()
                    
                    Button("Acerca de") {
                        showAboutView = true
                    }
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color.primaryBlue)
                }
                
                Text("Cálculo preciso de escalas según normativas chilenas con gestión de perfiles personalizables.")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(Color.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
        }
    }
    
    // MARK: - Computed Properties
    
    private var currentConfigurationProfile: ConfigurationProfile {
        return ConfigurationProfile(
            name: "Configuración Actual",
            puntajeMaximo: Double(puntajeMaximo) ?? 100,
            porcentajeExigencia: Double(porcentajeExigencia) ?? 50,
            notaMinima: Double(notaMinima) ?? 1.0,
            notaMaxima: Double(notaMaxima) ?? 7.0,
            notaAprobacion: Double(notaAprobacion) ?? 4.0,
            incremento: incremento,
            ordenAscendente: ordenAscendente
        )
    }
    
    private var isValidConfiguration: Bool {
        return currentConfigurationProfile.isValid
    }
    
    private var scaleViewSheet: some View {
        Group {
            if isValidConfiguration {
                ScaleView(
                    puntajeMaximo: Double(puntajeMaximo) ?? 100,
                    porcentajeExigencia: Double(porcentajeExigencia) ?? 50,
                    notaMinima: Double(notaMinima) ?? 1.0,
                    notaMaxima: Double(notaMaxima) ?? 7.0,
                    notaAprobacion: Double(notaAprobacion) ?? 4.0,
                    incremento: incremento,
                    ordenAscendente: ordenAscendente
                )
            } else {
                Text("Configuración inválida")
            }
        }
    }
    
    // MARK: - Functions
    
    private func generateScale() {
        guard isValidConfiguration else { return }
        
        // Auto-save configuration before generating
        profileManager.saveLastConfiguration(currentConfigurationProfile)
        
        // Show scale view
        showScaleView = true
        
        // Add haptic feedback
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
    }
    
    private func loadLastConfigurationOrDefault() {
        if let lastConfig = profileManager.lastConfiguration {
            loadConfigurationFromProfile(lastConfig)
            selectedProfile = lastConfig
        } else {
            // Load default profile if available
            loadConfigurationFromProfile(ConfigurationProfile.defaultProfile)
        }
    }
    
    private func loadConfigurationFromProfile(_ profile: ConfigurationProfile) {
        let params = profile.parametersAsStrings
        
        puntajeMaximo = params.puntajeMaximo
        porcentajeExigencia = params.porcentajeExigencia
        notaMinima = params.notaMinima
        notaMaxima = params.notaMaxima
        notaAprobacion = params.notaAprobacion
        incremento = profile.incremento
        ordenAscendente = profile.ordenAscendente
    }
    
    // Auto-save with debounce
    @State private var autoSaveTask: Task<Void, Never>?
    
    private func autoSaveConfiguration() {
        // Cancel previous task
        autoSaveTask?.cancel()
        
        // Create new debounced task
        autoSaveTask = Task {
            try? await Task.sleep(nanoseconds: 1_000_000_000) // 1 second delay
            
            if !Task.isCancelled {
                await MainActor.run {
                    profileManager.saveLastConfiguration(currentConfigurationProfile)
                }
            }
        }
    }
    
    // MARK: - Validation Functions
    
    private func validatePuntajeMaximo() -> ModernTextField.ValidationState {
        guard let value = Double(puntajeMaximo) else {
            return puntajeMaximo.isEmpty ? .none : .invalid
        }
        return value > 0 ? .valid : .invalid
    }
    
    private func validatePorcentajExigencia() -> ModernTextField.ValidationState {
        guard let value = Double(porcentajeExigencia) else {
            return porcentajeExigencia.isEmpty ? .none : .invalid
        }
        return value > 0 && value <= 100 ? .valid : .invalid
    }
    
    private func validateNotaMinima() -> ModernTextField.ValidationState {
        guard let minValue = Double(notaMinima),
              let maxValue = Double(notaMaxima) else {
            return notaMinima.isEmpty ? .none : .invalid
        }
        return minValue < maxValue ? .valid : .invalid
    }
    
    private func validateNotaMaxima() -> ModernTextField.ValidationState {
        guard let minValue = Double(notaMinima),
              let maxValue = Double(notaMaxima) else {
            return notaMaxima.isEmpty ? .none : .invalid
        }
        return maxValue > minValue ? .valid : .invalid
    }
    
    private func validateNotaAprobacion() -> ModernTextField.ValidationState {
        guard let minValue = Double(notaMinima),
              let maxValue = Double(notaMaxima),
              let aprobValue = Double(notaAprobacion) else {
            return notaAprobacion.isEmpty ? .none : .invalid
        }
        return aprobValue >= minValue && aprobValue <= maxValue ? .valid : .invalid
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}

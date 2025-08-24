//
//  ProfileManagementViews.swift
//  NotaLab
//
//  Created by Felipe on 22/8/2025.
//

import SwiftUI

// MARK: - Profile Selector View

struct ProfileSelectorView: View {
    @ObservedObject var profileManager: ProfileManager
    @Binding var selectedProfile: ConfigurationProfile?
    @State private var showingAllProfiles = false
    
    var body: some View {
        GlassCard(padding: 16) {
            VStack(spacing: 12) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Perfil Activo")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Color.textPrimary)
                        
                        Text(selectedProfile?.name ?? "Ninguno seleccionado")
                            .font(.system(size: 14, weight: .regular))
                            .foregroundColor(Color.textSecondary)
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            showingAllProfiles.toggle()
                        }
                    }) {
                        Image(systemName: showingAllProfiles ? "chevron.up" : "chevron.down")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color.primaryBlue)
                    }
                }
                
                // Quick Access Profiles
                if !showingAllProfiles {
                    quickAccessSection
                } else {
                    allProfilesSection
                }
            }
        }
    }
    
    private var quickAccessSection: some View {
        VStack(spacing: 8) {
            lastConfigurationRow
            recentProfilesRows
        }
    }
    
    private var lastConfigurationRow: some View {
        Group {
            if let lastConfig = profileManager.lastConfiguration {
                ProfileQuickAccessRow(
                    title: "Última Configuración",
                    subtitle: "Configuración más reciente",
                    isActive: selectedProfile?.id == lastConfig.id,
                    badge: "RECIENTE"
                ) {
                    selectedProfile = lastConfig
                }
            }
        }
    }
    
    private var recentProfilesRows: some View {
        ForEach(profileManager.getProfilesSortedByLastUsed().prefix(2), id: \.id) { profile in
            ProfileQuickAccessRow(
                title: profile.name,
                subtitle: getProfileSubtitle(profile),
                isActive: selectedProfile?.id == profile.id,
                badge: nil
            ) {
                selectedProfile = profile
                profileManager.setActiveProfile(profile)
            }
        }
    }
    
    private var allProfilesSection: some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                lastConfigurationRowForAll
                allProfilesRows
            }
        }
        .frame(maxHeight: 200)
    }
    
    private var lastConfigurationRowForAll: some View {
        Group {
            if let lastConfig = profileManager.lastConfiguration {
                ProfileQuickAccessRow(
                    title: "Última Configuración",
                    subtitle: "Configuración más reciente",
                    isActive: selectedProfile?.id == lastConfig.id,
                    badge: "RECIENTE"
                ) {
                    selectedProfile = lastConfig
                }
                
                LabeledDivider(label: "Perfiles Guardados")
            }
        }
    }
    
    private var allProfilesRows: some View {
        ForEach(profileManager.getProfilesSortedByLastUsed(), id: \.id) { profile in
            ProfileQuickAccessRow(
                title: profile.name,
                subtitle: getProfileSubtitle(profile),
                isActive: selectedProfile?.id == profile.id,
                badge: getProfileBadge(profile)
            ) {
                selectedProfile = profile
                profileManager.setActiveProfile(profile)
            }
        }
    }
    
    private func getProfileSubtitle(_ profile: ConfigurationProfile) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = Locale(identifier: "es_ES")
        formatter.unitsStyle = .short
        
        if let lastUsed = profile.lastUsed {
            return "Usado " + formatter.localizedString(for: lastUsed, relativeTo: Date())
        } else {
            return "Creado " + formatter.localizedString(for: profile.dateCreated, relativeTo: Date())
        }
    }
    
    private func getProfileBadge(_ profile: ConfigurationProfile) -> String? {
        return profileManager.getDefaultProfile()?.id == profile.id ? "DEFECTO" : nil
    }
}

// MARK: - Profile Quick Access Row

struct ProfileQuickAccessRow: View {
    let title: String
    let subtitle: String
    let isActive: Bool
    let badge: String?
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Circle()
                    .fill(isActive ? Color.profileActive : Color.primaryBlue.opacity(0.3))
                    .frame(width: 10, height: 10)
                
                VStack(alignment: .leading, spacing: 2) {
                    HStack {
                        Text(title)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(Color.textPrimary)
                            .lineLimit(1)
                        
                        if let badge = badge {
                            Text(badge)
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(
                                    Capsule()
                                        .fill(badge == "RECIENTE" ? Color.tertiaryMint : Color.profileActive)
                                )
                        }
                    }
                    
                    Text(subtitle)
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(Color.textSecondary)
                        .lineLimit(1)
                }
                
                Spacer()
                
                if isActive {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color.profileActive)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(isActive ? Color.profileActive.opacity(0.1) : Color.clear)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(isActive ? Color.profileActive.opacity(0.3) : Color.clear, lineWidth: 1)
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Save Profile Modal

struct SaveProfileModal: View {
    @ObservedObject var profileManager: ProfileManager
    let currentConfiguration: ConfigurationProfile
    @Binding var isPresented: Bool
    
    @State private var profileName: String = ""
    @State private var showingError: Bool = false
    @State private var errorMessage: String = ""
    @State private var isSaving: Bool = false
    
    var isValidName: Bool {
        profileManager.isValidProfileName(profileName)
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 8) {
                    Text("Guardar Perfil")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(Color.textPrimary)
                    
                    Text("Asigna un nombre a esta configuración para usarla después")
                        .font(.system(size: 16, weight: .regular))
                        .foregroundColor(Color.textSecondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 20)
                
                // Profile Preview
                GlassCard {
                    VStack(spacing: 12) {
                        Text("Vista Previa de Configuración")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Color.textPrimary)
                        
                        VStack(spacing: 8) {
                            ConfigPreviewRow(label: "Puntaje Máximo", value: String(format: "%.0f", currentConfiguration.puntajeMaximo))
                            ConfigPreviewRow(label: "Exigencia", value: String(format: "%.0f", currentConfiguration.porcentajeExigencia) + "%")
                            ConfigPreviewRow(label: "Rango de Notas", value: String(format: "%.1f", currentConfiguration.notaMinima) + " - " + String(format: "%.1f", currentConfiguration.notaMaxima))
                            ConfigPreviewRow(label: "Nota Aprobación", value: String(format: "%.1f", currentConfiguration.notaAprobacion))
                        }
                    }
                }
                
                // Name Input
                ModernTextField(
                    title: "Nombre del Perfil",
                    text: $profileName,
                    placeholder: "Ej: Matemáticas Básica",
                    validation: profileName.isEmpty ? .none : (isValidName ? .valid : .invalid),
                    helpText: profileName.isEmpty ? "Ingresa un nombre único para este perfil" : 
                             (isValidName ? "Nombre disponible" : "Este nombre no está disponible")
                )
                
                Spacer()
                
                // Action Buttons
                VStack(spacing: 12) {
                    ModernButton(
                        title: "Guardar Perfil",
                        action: saveProfile,
                        style: .primary,
                        size: .large,
                        isLoading: isSaving,
                        isDisabled: !isValidName || profileName.isEmpty
                    )
                    
                    ModernButton(
                        title: "Cancelar",
                        action: { isPresented = false },
                        style: .tertiary,
                        size: .regular
                    )
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
            .background(Color.surfacePrimary)
            .alert("Error al Guardar", isPresented: $showingError) {
                Button("OK") { }
            } message: {
                Text(errorMessage)
            }
        }
    }
    
    private func saveProfile() {
        guard isValidName else { return }
        
        isSaving = true
        
        let newProfile = ConfigurationProfile(
            name: profileName.trimmingCharacters(in: .whitespaces),
            puntajeMaximo: currentConfiguration.puntajeMaximo,
            porcentajeExigencia: currentConfiguration.porcentajeExigencia,
            notaMinima: currentConfiguration.notaMinima,
            notaMaxima: currentConfiguration.notaMaxima,
            notaAprobacion: currentConfiguration.notaAprobacion,
            incremento: currentConfiguration.incremento,
            ordenAscendente: currentConfiguration.ordenAscendente
        )
        
        profileManager.saveProfile(newProfile)
        
        // Simular delay para mostrar loading
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            isSaving = false
            isPresented = false
        }
    }
}

// MARK: - Edit Profile Sheet

struct EditProfileSheet: View {
    @ObservedObject var profileManager: ProfileManager
    @Binding var profileToEdit: ConfigurationProfile?
    @Binding var isPresented: Bool
    
    @State private var editedProfile: ConfigurationProfile = ConfigurationProfile.defaultProfile
    @State private var showingDeleteConfirmation: Bool = false
    @State private var isSaving: Bool = false
    
    var isValidName: Bool {
        profileManager.isValidProfileName(editedProfile.name, excludingProfile: profileToEdit)
    }
    
    var hasChanges: Bool {
        guard let original = profileToEdit else { return false }
        return editedProfile != original
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Profile Name
                    ModernTextField(
                        title: "Nombre del Perfil",
                        text: $editedProfile.name,
                        placeholder: "Nombre del perfil",
                        validation: editedProfile.name.isEmpty ? .none : (isValidName ? .valid : .invalid),
                        helpText: isValidName ? "Nombre disponible" : "Este nombre no está disponible"
                    )
                    
                    // Configuration Parameters
                    GlassCard {
                        VStack(spacing: 16) {
                            SectionHeader("Parámetros de Configuración")
                            
                            VStack(spacing: 12) {
                                ConfigurationParameterRow(
                                    label: "Puntaje Máximo",
                                    value: $editedProfile.puntajeMaximo,
                                    formatter: "%.0f"
                                )
                                
                                ConfigurationParameterRow(
                                    label: "Exigencia (%)",
                                    value: $editedProfile.porcentajeExigencia,
                                    formatter: "%.0f"
                                )
                                
                                ConfigurationParameterRow(
                                    label: "Nota Mínima",
                                    value: $editedProfile.notaMinima,
                                    formatter: "%.1f"
                                )
                                
                                ConfigurationParameterRow(
                                    label: "Nota Máxima",
                                    value: $editedProfile.notaMaxima,
                                    formatter: "%.1f"
                                )
                                
                                ConfigurationParameterRow(
                                    label: "Nota Aprobación",
                                    value: $editedProfile.notaAprobacion,
                                    formatter: "%.1f"
                                )
                                
                                // Incremento Picker
                                HStack {
                                    Text("Incremento")
                                        .font(.system(size: 15, weight: .medium))
                                        .foregroundColor(Color.textPrimary)
                                    
                                    Spacer()
                                    
                                    Menu {
                                        ForEach([0.01, 0.05, 0.1, 0.25, 0.5, 1.0], id: \.self) { value in
                                            Button(String(format: "%.2f", value)) {
                                                editedProfile.incremento = value
                                            }
                                        }
                                    } label: {
                                        Text(String(format: "%.2f", editedProfile.incremento))
                                            .font(.system(size: 16, weight: .medium))
                                            .foregroundColor(Color.primaryBlue)
                                    }
                                }
                                
                                // Orden Toggle
                                HStack {
                                    Text("Orden Ascendente")
                                        .font(.system(size: 15, weight: .medium))
                                        .foregroundColor(Color.textPrimary)
                                    
                                    Spacer()
                                    
                                    Toggle("", isOn: $editedProfile.ordenAscendente)
                                        .tint(Color.primaryBlue)
                                }
                            }
                        }
                    }
                    
                    // Delete Section
                    if profileToEdit != nil {
                        GlassCard {
                            VStack(spacing: 12) {
                                SectionHeader("Zona de Peligro", subtitle: "Estas acciones no se pueden deshacer")
                                
                                ModernButton(
                                    title: "Eliminar Perfil",
                                    action: { showingDeleteConfirmation = true },
                                    style: .destructive,
                                    size: .regular
                                )
                            }
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 16)
            }
            .navigationTitle(profileToEdit == nil ? "Nuevo Perfil" : "Editar Perfil")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") {
                        isPresented = false
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Guardar") {
                        saveChanges()
                    }
                    .disabled(!isValidName || !hasChanges || editedProfile.name.isEmpty)
                }
            }
            .confirmationDialog("Eliminar Perfil", isPresented: $showingDeleteConfirmation) {
                Button("Eliminar", role: .destructive) {
                    deleteProfile()
                }
                Button("Cancelar", role: .cancel) { }
            } message: {
                Text("¿Estás seguro de que quieres eliminar este perfil? Esta acción no se puede deshacer.")
            }
        }
        .onAppear {
            if let profile = profileToEdit {
                editedProfile = profile
            }
        }
    }
    
    private func saveChanges() {
        isSaving = true
        
        if let _ = profileToEdit {
            profileManager.updateProfile(editedProfile)
        } else {
            profileManager.saveProfile(editedProfile)
        }
        
        // Simular delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            isSaving = false
            isPresented = false
        }
    }
    
    private func deleteProfile() {
        guard let profile = profileToEdit else { return }
        
        profileManager.deleteProfile(id: profile.id)
        isPresented = false
    }
}

// MARK: - Helper Views

struct ConfigPreviewRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color.textSecondary)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Color.textPrimary)
        }
    }
}

struct ConfigurationParameterRow: View {
    let label: String
    @Binding var value: Double
    let formatter: String
    
    @State private var textValue: String = ""
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(Color.textPrimary)
            
            Spacer()
            
            TextField("0", text: $textValue)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Color.primaryBlue)
                .multilineTextAlignment(.trailing)
                .keyboardType(.decimalPad)
                .frame(width: 80)
                .onAppear {
                    textValue = String(format: formatter, value)
                }
                .onChange(of: textValue) { newValue in
                    if let newDouble = Double(newValue) {
                        value = newDouble
                    }
                }
                .onChange(of: value) { newValue in
                    textValue = String(format: formatter, newValue)
                }
        }
    }
}
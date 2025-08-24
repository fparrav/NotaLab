//
//  ProfileManager.swift
//  NotaLab
//
//  Created by Felipe on 22/8/2025.
//

import Foundation
import SwiftUI

/// Manager para gestionar perfiles de configuración y persistencia
class ProfileManager: ObservableObject {
    @Published var profiles: [ConfigurationProfile] = []
    @Published var activeProfile: ConfigurationProfile?
    @Published var lastConfiguration: ConfigurationProfile?
    @Published var settings: ProfileManagerSettings = .default
    
    private let userDefaults = UserDefaults.standard
    private let profilesKey = "SavedProfiles"
    private let lastConfigKey = "LastConfiguration"
    private let settingsKey = "ProfileManagerSettings"
    
    init() {
        loadSettings()
        loadProfiles()
        loadLastConfiguration()
        initializePredefinedProfiles()
    }
    
    // MARK: - Profile Management
    
    /// Guarda un nuevo perfil
    func saveProfile(_ profile: ConfigurationProfile) {
        // Verificar límite máximo de perfiles
        if profiles.count >= settings.maxProfiles {
            print("Límite máximo de perfiles alcanzado")
            return
        }
        
        // Verificar nombre único
        if profiles.contains(where: { $0.name.lowercased() == profile.name.lowercased() && $0.id != profile.id }) {
            print("Ya existe un perfil con ese nombre")
            return
        }
        
        // Agregar o actualizar perfil
        if let existingIndex = profiles.firstIndex(where: { $0.id == profile.id }) {
            profiles[existingIndex] = profile
        } else {
            profiles.append(profile)
        }
        
        persistProfiles()
        setActiveProfile(profile)
    }
    
    /// Elimina un perfil por ID
    func deleteProfile(id: UUID) {
        profiles.removeAll { $0.id == id }
        
        // Si era el perfil activo, limpiar
        if activeProfile?.id == id {
            activeProfile = nil
        }
        
        // Si era el perfil por defecto, limpiar configuración
        if settings.defaultProfileID == id {
            settings.defaultProfileID = nil
            persistSettings()
        }
        
        persistProfiles()
    }
    
    /// Actualiza un perfil existente
    func updateProfile(_ profile: ConfigurationProfile) {
        guard let index = profiles.firstIndex(where: { $0.id == profile.id }) else {
            return
        }
        
        profiles[index] = profile
        
        // Actualizar perfil activo si es el mismo
        if activeProfile?.id == profile.id {
            activeProfile = profile
        }
        
        persistProfiles()
    }
    
    /// Establece un perfil como activo
    func setActiveProfile(_ profile: ConfigurationProfile?) {
        guard let profile = profile else {
            activeProfile = nil
            return
        }
        
        let updatedProfile = profile.withUpdatedLastUsed()
        activeProfile = updatedProfile
        
        // Actualizar en la lista si existe
        if let index = profiles.firstIndex(where: { $0.id == profile.id }) {
            profiles[index] = updatedProfile
        }
        
        persistProfiles()
    }
    
    /// Obtiene un perfil por ID
    func getProfile(by id: UUID) -> ConfigurationProfile? {
        return profiles.first { $0.id == id }
    }
    
    /// Duplica un perfil con un nuevo nombre
    func duplicateProfile(_ profile: ConfigurationProfile, newName: String) {
        let duplicatedProfile = ConfigurationProfile(
            name: newName,
            puntajeMaximo: profile.puntajeMaximo,
            porcentajeExigencia: profile.porcentajeExigencia,
            notaMinima: profile.notaMinima,
            notaMaxima: profile.notaMaxima,
            notaAprobacion: profile.notaAprobacion,
            incremento: profile.incremento,
            ordenAscendente: profile.ordenAscendente
        )
        
        saveProfile(duplicatedProfile)
    }
    
    // MARK: - Last Configuration Management
    
    /// Guarda la última configuración usada
    func saveLastConfiguration(_ config: ConfigurationProfile) {
        let lastConfig = ConfigurationProfile(
            name: "Última Configuración",
            puntajeMaximo: config.puntajeMaximo,
            porcentajeExigencia: config.porcentajeExigencia,
            notaMinima: config.notaMinima,
            notaMaxima: config.notaMaxima,
            notaAprobacion: config.notaAprobacion,
            incremento: config.incremento,
            ordenAscendente: config.ordenAscendente,
            lastUsed: Date()
        )
        
        lastConfiguration = lastConfig
        persistLastConfiguration()
    }
    
    /// Carga la última configuración guardada
    func loadLastConfiguration() {
        guard let data = userDefaults.data(forKey: lastConfigKey),
              let config = try? JSONDecoder().decode(ConfigurationProfile.self, from: data) else {
            // Si no hay configuración guardada, usar la por defecto
            lastConfiguration = ConfigurationProfile.defaultProfile
            return
        }
        
        lastConfiguration = config
    }
    
    // MARK: - Settings Management
    
    /// Establece un perfil como predeterminado
    func setDefaultProfile(_ profile: ConfigurationProfile?) {
        settings.defaultProfileID = profile?.id
        persistSettings()
    }
    
    /// Obtiene el perfil predeterminado
    func getDefaultProfile() -> ConfigurationProfile? {
        guard let defaultID = settings.defaultProfileID else { return nil }
        return getProfile(by: defaultID)
    }
    
    // MARK: - Utility Methods
    
    /// Obtiene perfiles ordenados por fecha de último uso
    func getProfilesSortedByLastUsed() -> [ConfigurationProfile] {
        return profiles.sorted { profile1, profile2 in
            let date1 = profile1.lastUsed ?? profile1.dateCreated
            let date2 = profile2.lastUsed ?? profile2.dateCreated
            return date1 > date2
        }
    }
    
    /// Busca perfiles por nombre
    func searchProfiles(query: String) -> [ConfigurationProfile] {
        guard !query.isEmpty else { return profiles }
        
        return profiles.filter {
            $0.name.localizedCaseInsensitiveContains(query)
        }
    }
    
    /// Valida un nombre de perfil
    func isValidProfileName(_ name: String, excludingProfile: ConfigurationProfile? = nil) -> Bool {
        let trimmedName = name.trimmingCharacters(in: .whitespaces)
        
        // Verificar que no esté vacío
        guard !trimmedName.isEmpty else { return false }
        
        // Verificar longitud máxima
        guard trimmedName.count <= 30 else { return false }
        
        // Verificar que no sea un nombre reservado
        let reservedNames = ["Última Configuración", "Default", "Predeterminado"]
        guard !reservedNames.contains(where: { $0.localizedCaseInsensitiveCompare(trimmedName) == .orderedSame }) else {
            return false
        }
        
        // Verificar unicidad
        let existingProfile = profiles.first { profile in
            profile.name.localizedCaseInsensitiveCompare(trimmedName) == .orderedSame &&
            profile.id != excludingProfile?.id
        }
        
        return existingProfile == nil
    }
    
    // MARK: - Persistence
    
    /// Persiste los perfiles en UserDefaults
    private func persistProfiles() {
        do {
            let data = try JSONEncoder().encode(profiles)
            userDefaults.set(data, forKey: profilesKey)
        } catch {
            print("Error al guardar perfiles: \(error)")
        }
    }
    
    /// Carga los perfiles desde UserDefaults
    private func loadProfiles() {
        guard let data = userDefaults.data(forKey: profilesKey),
              let loadedProfiles = try? JSONDecoder().decode([ConfigurationProfile].self, from: data) else {
            return
        }
        
        profiles = loadedProfiles
    }
    
    /// Persiste la última configuración
    private func persistLastConfiguration() {
        guard let lastConfig = lastConfiguration else { return }
        
        do {
            let data = try JSONEncoder().encode(lastConfig)
            userDefaults.set(data, forKey: lastConfigKey)
        } catch {
            print("Error al guardar última configuración: \(error)")
        }
    }
    
    /// Persiste las configuraciones del manager
    private func persistSettings() {
        do {
            let data = try JSONEncoder().encode(settings)
            userDefaults.set(data, forKey: settingsKey)
        } catch {
            print("Error al guardar configuraciones: \(error)")
        }
    }
    
    /// Carga las configuraciones del manager
    private func loadSettings() {
        guard let data = userDefaults.data(forKey: settingsKey),
              let loadedSettings = try? JSONDecoder().decode(ProfileManagerSettings.self, from: data) else {
            return
        }
        
        settings = loadedSettings
    }
    
    /// Inicializa perfiles predefinidos si es la primera vez
    private func initializePredefinedProfiles() {
        // Solo agregar perfiles predefinidos si no hay perfiles guardados
        guard profiles.isEmpty else { return }
        
        // Agregar solo el perfil estándar inicialmente
        profiles.append(ConfigurationProfile.defaultProfile)
        persistProfiles()
    }
    
    // MARK: - Import/Export (Future Implementation)
    
    /// Exporta un perfil a un diccionario para compartir
    func exportProfile(_ profile: ConfigurationProfile) -> [String: Any] {
        return [
            "name": profile.name,
            "puntajeMaximo": profile.puntajeMaximo,
            "porcentajeExigencia": profile.porcentajeExigencia,
            "notaMinima": profile.notaMinima,
            "notaMaxima": profile.notaMaxima,
            "notaAprobacion": profile.notaAprobacion,
            "incremento": profile.incremento,
            "ordenAscendente": profile.ordenAscendente,
            "exportDate": Date()
        ]
    }
    
    /// Importa un perfil desde un diccionario
    func importProfile(from data: [String: Any], name: String? = nil) -> ConfigurationProfile? {
        guard let puntajeMaximo = data["puntajeMaximo"] as? Double,
              let porcentajeExigencia = data["porcentajeExigencia"] as? Double,
              let notaMinima = data["notaMinima"] as? Double,
              let notaMaxima = data["notaMaxima"] as? Double,
              let notaAprobacion = data["notaAprobacion"] as? Double,
              let incremento = data["incremento"] as? Double,
              let ordenAscendente = data["ordenAscendente"] as? Bool else {
            return nil
        }
        
        let profileName = name ?? (data["name"] as? String) ?? "Perfil Importado"
        
        let profile = ConfigurationProfile(
            name: profileName,
            puntajeMaximo: puntajeMaximo,
            porcentajeExigencia: porcentajeExigencia,
            notaMinima: notaMinima,
            notaMaxima: notaMaxima,
            notaAprobacion: notaAprobacion,
            incremento: incremento,
            ordenAscendente: ordenAscendente
        )
        
        return profile.isValid ? profile : nil
    }
}
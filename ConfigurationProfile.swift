//
//  ConfigurationProfile.swift
//  NotaLab
//
//  Created by Felipe on 22/8/2025.
//

import Foundation

/// Modelo de datos para almacenar perfiles de configuración
struct ConfigurationProfile: Codable, Identifiable, Equatable {
    let id: UUID
    var name: String
    var puntajeMaximo: Double
    var porcentajeExigencia: Double
    var notaMinima: Double
    var notaMaxima: Double
    var notaAprobacion: Double
    var incremento: Double
    var ordenAscendente: Bool
    var dateCreated: Date
    var lastUsed: Date?
    
    init(
        id: UUID = UUID(),
        name: String,
        puntajeMaximo: Double,
        porcentajeExigencia: Double,
        notaMinima: Double,
        notaMaxima: Double,
        notaAprobacion: Double,
        incremento: Double,
        ordenAscendente: Bool,
        dateCreated: Date = Date(),
        lastUsed: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.puntajeMaximo = puntajeMaximo
        self.porcentajeExigencia = porcentajeExigencia
        self.notaMinima = notaMinima
        self.notaMaxima = notaMaxima
        self.notaAprobacion = notaAprobacion
        self.incremento = incremento
        self.ordenAscendente = ordenAscendente
        self.dateCreated = dateCreated
        self.lastUsed = lastUsed
    }
    
    /// Perfil predeterminado estándar chileno
    static let defaultProfile = ConfigurationProfile(
        name: "Configuración Estándar",
        puntajeMaximo: 100,
        porcentajeExigencia: 50,
        notaMinima: 1.0,
        notaMaxima: 7.0,
        notaAprobacion: 4.0,
        incremento: 0.1,
        ordenAscendente: true
    )
    
    /// Perfil para educación básica
    static let basicEducationProfile = ConfigurationProfile(
        name: "Educación Básica",
        puntajeMaximo: 100,
        porcentajeExigencia: 60,
        notaMinima: 1.0,
        notaMaxima: 7.0,
        notaAprobacion: 4.0,
        incremento: 0.1,
        ordenAscendente: true
    )
    
    /// Perfil para educación media
    static let highSchoolProfile = ConfigurationProfile(
        name: "Educación Media",
        puntajeMaximo: 100,
        porcentajeExigencia: 50,
        notaMinima: 1.0,
        notaMaxima: 7.0,
        notaAprobacion: 4.0,
        incremento: 0.1,
        ordenAscendente: true
    )
    
    /// Perfil para universidad
    static let universityProfile = ConfigurationProfile(
        name: "Universidad",
        puntajeMaximo: 100,
        porcentajeExigencia: 55,
        notaMinima: 1.0,
        notaMaxima: 7.0,
        notaAprobacion: 4.0,
        incremento: 0.1,
        ordenAscendente: true
    )
    
    /// Perfil de exigencia alta
    static let highDemandProfile = ConfigurationProfile(
        name: "Exigencia Alta",
        puntajeMaximo: 100,
        porcentajeExigencia: 70,
        notaMinima: 1.0,
        notaMaxima: 7.0,
        notaAprobacion: 4.0,
        incremento: 0.1,
        ordenAscendente: true
    )
    
    /// Perfiles predefinidos
    static let predefinedProfiles: [ConfigurationProfile] = [
        defaultProfile,
        basicEducationProfile,
        highSchoolProfile,
        universityProfile,
        highDemandProfile
    ]
    
    /// Valida si la configuración es válida
    var isValid: Bool {
        return puntajeMaximo > 0 &&
               porcentajeExigencia > 0 && porcentajeExigencia <= 100 &&
               notaMinima < notaMaxima &&
               notaAprobacion >= notaMinima && notaAprobacion <= notaMaxima &&
               incremento > 0 &&
               !name.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    /// Crea una copia del perfil con la fecha de último uso actualizada
    func withUpdatedLastUsed() -> ConfigurationProfile {
        var updated = self
        updated.lastUsed = Date()
        return updated
    }
    
    /// Convierte los parámetros a strings para usar en la UI
    var parametersAsStrings: (
        puntajeMaximo: String,
        porcentajeExigencia: String,
        notaMinima: String,
        notaMaxima: String,
        notaAprobacion: String
    ) {
        return (
            puntajeMaximo: String(format: "%.0f", puntajeMaximo),
            porcentajeExigencia: String(format: "%.0f", porcentajeExigencia),
            notaMinima: String(format: "%.1f", notaMinima),
            notaMaxima: String(format: "%.1f", notaMaxima),
            notaAprobacion: String(format: "%.1f", notaAprobacion)
        )
    }
}

/// Configuraciones del ProfileManager
struct ProfileManagerSettings: Codable {
    var defaultProfileID: UUID?
    var autoSaveEnabled: Bool
    var maxProfiles: Int
    
    static let `default` = ProfileManagerSettings(
        defaultProfileID: nil,
        autoSaveEnabled: true,
        maxProfiles: 50
    )
}
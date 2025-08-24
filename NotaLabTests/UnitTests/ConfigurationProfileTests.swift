//
//  ConfigurationProfileTests.swift
//  NotaLabTests
//
//  Created by Test Suite on 22/8/2025.
//

import XCTest
@testable import NotaLab

final class ConfigurationProfileTests: XCTestCase {
    
    // MARK: - Test Cases for Profile Creation and Validation
    
    func testCreacionPerfilValido() {
        let perfil = ConfigurationProfile(
            name: "Test Profile",
            puntajeMaximo: 100,
            porcentajeExigencia: 50,
            notaMinima: 1.0,
            notaMaxima: 7.0,
            notaAprobacion: 4.0,
            incremento: 0.1,
            ordenAscendente: true
        )
        
        XCTAssertTrue(perfil.isValid, "El perfil válido debería pasar la validación")
        XCTAssertEqual(perfil.name, "Test Profile")
        XCTAssertEqual(perfil.puntajeMaximo, 100)
        XCTAssertEqual(perfil.porcentajeExigencia, 50)
        XCTAssertEqual(perfil.notaMinima, 1.0)
        XCTAssertEqual(perfil.notaMaxima, 7.0)
        XCTAssertEqual(perfil.notaAprobacion, 4.0)
        XCTAssertEqual(perfil.incremento, 0.1)
        XCTAssertTrue(perfil.ordenAscendente)
    }
    
    func testValidacionPerfilInvalido() {
        // Caso 1: Puntaje máximo inválido (≤ 0)
        let perfilPuntajeInvalido = ConfigurationProfile(
            name: "Invalid Score",
            puntajeMaximo: 0,
            porcentajeExigencia: 50,
            notaMinima: 1.0,
            notaMaxima: 7.0,
            notaAprobacion: 4.0,
            incremento: 0.1,
            ordenAscendente: true
        )
        
        XCTAssertFalse(perfilPuntajeInvalido.isValid, "Puntaje máximo ≤ 0 debería ser inválido")
        
        // Caso 2: Porcentaje de exigencia inválido (> 100%)
        let perfilExigenciaInvalida = ConfigurationProfile(
            name: "Invalid Percentage",
            puntajeMaximo: 100,
            porcentajeExigencia: 150,
            notaMinima: 1.0,
            notaMaxima: 7.0,
            notaAprobacion: 4.0,
            incremento: 0.1,
            ordenAscendente: true
        )
        
        XCTAssertFalse(perfilExigenciaInvalida.isValid, "Porcentaje > 100% debería ser inválido")
        
        // Caso 3: Nota mínima >= nota máxima
        let perfilNotasInvalidas = ConfigurationProfile(
            name: "Invalid Grades",
            puntajeMaximo: 100,
            porcentajeExigencia: 50,
            notaMinima: 7.0,
            notaMaxima: 1.0,
            notaAprobacion: 4.0,
            incremento: 0.1,
            ordenAscendente: true
        )
        
        XCTAssertFalse(perfilNotasInvalidas.isValid, "Nota mínima >= máxima debería ser inválido")
        
        // Caso 4: Nota de aprobación fuera de rango
        let perfilAprobacionInvalida = ConfigurationProfile(
            name: "Invalid Approval",
            puntajeMaximo: 100,
            porcentajeExigencia: 50,
            notaMinima: 1.0,
            notaMaxima: 7.0,
            notaAprobacion: 8.0,
            incremento: 0.1,
            ordenAscendente: true
        )
        
        XCTAssertFalse(perfilAprobacionInvalida.isValid, "Nota de aprobación fuera de rango debería ser inválido")
        
        // Caso 5: Incremento inválido (≤ 0)
        let perfilIncrementoInvalido = ConfigurationProfile(
            name: "Invalid Increment",
            puntajeMaximo: 100,
            porcentajeExigencia: 50,
            notaMinima: 1.0,
            notaMaxima: 7.0,
            notaAprobacion: 4.0,
            incremento: 0.0,
            ordenAscendente: true
        )
        
        XCTAssertFalse(perfilIncrementoInvalido.isValid, "Incremento ≤ 0 debería ser inválido")
        
        // Caso 6: Nombre vacío
        let perfilNombreVacio = ConfigurationProfile(
            name: "   ",
            puntajeMaximo: 100,
            porcentajeExigencia: 50,
            notaMinima: 1.0,
            notaMaxima: 7.0,
            notaAprobacion: 4.0,
            incremento: 0.1,
            ordenAscendente: true
        )
        
        XCTAssertFalse(perfilNombreVacio.isValid, "Nombre vacío debería ser inválido")
    }
    
    // MARK: - Test Cases for Predefined Profiles
    
    func testPerfilesPredefinidos() {
        let perfilesPredefinidos = ConfigurationProfile.predefinedProfiles
        
        XCTAssertEqual(perfilesPredefinidos.count, 5, "Deberían existir 5 perfiles predefinidos")
        
        // Verificar que todos los perfiles predefinidos sean válidos
        for perfil in perfilesPredefinidos {
            XCTAssertTrue(perfil.isValid, "Perfil predefinido '\(perfil.name)' debería ser válido")
            XCTAssertFalse(perfil.name.isEmpty, "Perfil predefinido debería tener nombre")
        }
        
        // Verificar perfiles específicos
        let perfilDefault = ConfigurationProfile.defaultProfile
        XCTAssertEqual(perfilDefault.name, "Configuración Estándar")
        XCTAssertEqual(perfilDefault.porcentajeExigencia, 50)
        XCTAssertTrue(perfilDefault.isValid)
        
        let perfilBasica = ConfigurationProfile.basicEducationProfile
        XCTAssertEqual(perfilBasica.name, "Educación Básica")
        XCTAssertEqual(perfilBasica.porcentajeExigencia, 60)
        XCTAssertTrue(perfilBasica.isValid)
        
        let perfilMedia = ConfigurationProfile.highSchoolProfile
        XCTAssertEqual(perfilMedia.name, "Educación Media")
        XCTAssertEqual(perfilMedia.porcentajeExigencia, 50)
        XCTAssertTrue(perfilMedia.isValid)
        
        let perfilUniversidad = ConfigurationProfile.universityProfile
        XCTAssertEqual(perfilUniversidad.name, "Universidad")
        XCTAssertEqual(perfilUniversidad.porcentajeExigencia, 55)
        XCTAssertTrue(perfilUniversidad.isValid)
        
        let perfilAltaExigencia = ConfigurationProfile.highDemandProfile
        XCTAssertEqual(perfilAltaExigencia.name, "Exigencia Alta")
        XCTAssertEqual(perfilAltaExigencia.porcentajeExigencia, 70)
        XCTAssertTrue(perfilAltaExigencia.isValid)
    }
    
    // MARK: - Test Cases for String Conversion
    
    func testConversionParametrosString() {
        let perfil = ConfigurationProfile(
            name: "Test Conversion",
            puntajeMaximo: 100.0,
            porcentajeExigencia: 50.5,
            notaMinima: 1.2,
            notaMaxima: 6.8,
            notaAprobacion: 4.3,
            incremento: 0.1,
            ordenAscendente: true
        )
        
        let parametrosString = perfil.parametersAsStrings
        
        XCTAssertEqual(parametrosString.puntajeMaximo, "100", "Puntaje máximo debería convertirse a '100'")
        XCTAssertEqual(parametrosString.porcentajeExigencia, "51", "Porcentaje debería redondearse a '51'")
        XCTAssertEqual(parametrosString.notaMinima, "1.2", "Nota mínima debería ser '1.2'")
        XCTAssertEqual(parametrosString.notaMaxima, "6.8", "Nota máxima debería ser '6.8'")
        XCTAssertEqual(parametrosString.notaAprobacion, "4.3", "Nota aprobación debería ser '4.3'")
    }
    
    // MARK: - Test Cases for Date Management
    
    func testActualizacionFechaUso() {
        let perfilOriginal = ConfigurationProfile.defaultProfile
        XCTAssertNil(perfilOriginal.lastUsed, "Perfil original no debería tener fecha de último uso")
        
        let perfilActualizado = perfilOriginal.withUpdatedLastUsed()
        XCTAssertNotNil(perfilActualizado.lastUsed, "Perfil actualizado debería tener fecha de último uso")
        
        // Verificar que la fecha sea reciente (dentro de los últimos 5 segundos)
        let ahora = Date()
        let diferencia = ahora.timeIntervalSince(perfilActualizado.lastUsed!)
        XCTAssertLessThan(diferencia, 5.0, "La fecha de último uso debería ser reciente")
    }
    
    // MARK: - Test Cases for Equality and Identity
    
    func testEqualityComparison() {
        let perfil1 = ConfigurationProfile(
            name: "Test Profile",
            puntajeMaximo: 100,
            porcentajeExigencia: 50,
            notaMinima: 1.0,
            notaMaxima: 7.0,
            notaAprobacion: 4.0,
            incremento: 0.1,
            ordenAscendente: true
        )
        
        let perfil2 = ConfigurationProfile(
            id: perfil1.id, // Mismo ID
            name: "Test Profile",
            puntajeMaximo: 100,
            porcentajeExigencia: 50,
            notaMinima: 1.0,
            notaMaxima: 7.0,
            notaAprobacion: 4.0,
            incremento: 0.1,
            ordenAscendente: true
        )
        
        let perfil3 = ConfigurationProfile(
            name: "Different Profile",
            puntajeMaximo: 100,
            porcentajeExigencia: 50,
            notaMinima: 1.0,
            notaMaxima: 7.0,
            notaAprobacion: 4.0,
            incremento: 0.1,
            ordenAscendente: true
        )
        
        XCTAssertEqual(perfil1, perfil2, "Perfiles con mismo ID y contenido deberían ser iguales")
        XCTAssertNotEqual(perfil1, perfil3, "Perfiles con diferente ID deberían ser diferentes")
    }
    
    // MARK: - Test Cases for Codable Compliance
    
    func testCodableCompliance() throws {
        let perfilOriginal = ConfigurationProfile(
            name: "Codable Test",
            puntajeMaximo: 85.5,
            porcentajeExigencia: 65.2,
            notaMinima: 1.5,
            notaMaxima: 6.5,
            notaAprobacion: 4.2,
            incremento: 0.2,
            ordenAscendente: false
        )
        
        // Codificar a JSON
        let encoder = JSONEncoder()
        let jsonData = try encoder.encode(perfilOriginal)
        
        // Decodificar desde JSON
        let decoder = JSONDecoder()
        let perfilDecodificado = try decoder.decode(ConfigurationProfile.self, from: jsonData)
        
        // Verificar que los datos se mantuvieron
        XCTAssertEqual(perfilOriginal.id, perfilDecodificado.id)
        XCTAssertEqual(perfilOriginal.name, perfilDecodificado.name)
        XCTAssertEqual(perfilOriginal.puntajeMaximo, perfilDecodificado.puntajeMaximo)
        XCTAssertEqual(perfilOriginal.porcentajeExigencia, perfilDecodificado.porcentajeExigencia)
        XCTAssertEqual(perfilOriginal.notaMinima, perfilDecodificado.notaMinima)
        XCTAssertEqual(perfilOriginal.notaMaxima, perfilDecodificado.notaMaxima)
        XCTAssertEqual(perfilOriginal.notaAprobacion, perfilDecodificado.notaAprobacion)
        XCTAssertEqual(perfilOriginal.incremento, perfilDecodificado.incremento)
        XCTAssertEqual(perfilOriginal.ordenAscendente, perfilDecodificado.ordenAscendente)
    }
    
    // MARK: - Test Cases for Profile Manager Settings
    
    func testProfileManagerSettings() {
        let settings = ProfileManagerSettings.default
        
        XCTAssertNil(settings.defaultProfileID, "Settings por defecto no deberían tener perfil por defecto")
        XCTAssertTrue(settings.autoSaveEnabled, "Auto-guardado debería estar habilitado por defecto")
        XCTAssertEqual(settings.maxProfiles, 50, "Máximo de perfiles debería ser 50")
        
        // Test de codificación/decodificación
        let encoder = JSONEncoder()
        let decoder = JSONDecoder()
        
        XCTAssertNoThrow({
            let data = try encoder.encode(settings)
            let decodedSettings = try decoder.decode(ProfileManagerSettings.self, from: data)
            XCTAssertEqual(settings.autoSaveEnabled, decodedSettings.autoSaveEnabled)
            XCTAssertEqual(settings.maxProfiles, decodedSettings.maxProfiles)
        }, "ProfileManagerSettings debería ser codificable/decodificable")
    }
    
    // MARK: - Performance Tests
    
    func testPerformanceProfileValidation() {
        let perfiles = Array(0..<1000).map { index in
            ConfigurationProfile(
                name: "Profile \(index)",
                puntajeMaximo: 100,
                porcentajeExigencia: Double(index % 100 + 1),
                notaMinima: 1.0,
                notaMaxima: 7.0,
                notaAprobacion: 4.0,
                incremento: 0.1,
                ordenAscendente: index % 2 == 0
            )
        }
        
        measure {
            for perfil in perfiles {
                _ = perfil.isValid
            }
        }
    }
    
    func testPerformanceStringConversion() {
        let perfil = ConfigurationProfile.defaultProfile
        
        measure {
            for _ in 0..<1000 {
                _ = perfil.parametersAsStrings
            }
        }
    }
}
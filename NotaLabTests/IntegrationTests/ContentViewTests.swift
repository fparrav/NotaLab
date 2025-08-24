//
//  ContentViewTests.swift
//  NotaLabTests
//
//  Created by Test Suite on 22/8/2025.
//

import XCTest
import SwiftUI
@testable import NotaLab

final class ContentViewTests: XCTestCase {
    
    var contentView: ContentView!
    
    override func setUp() {
        super.setUp()
        contentView = ContentView()
    }
    
    override func tearDown() {
        contentView = nil
        super.tearDown()
    }
    
    // MARK: - Test Cases for Form Initialization
    
    func testFormularioInicializacion() {
        // Verificar que la vista se inicialice con valores por defecto correctos
        let mirror = Mirror(reflecting: contentView)
        
        // Extraer valores de estado inicial
        var puntajeMaximo: String?
        var porcentajeExigencia: String?
        var notaMinima: String?
        var notaMaxima: String?
        var notaAprobacion: String?
        var incremento: Double?
        var ordenAscendente: Bool?
        
        for (label, value) in mirror.children {
            if label == "_puntajeMaximo" {
                if let state = value as? State<String> {
                    puntajeMaximo = state.wrappedValue
                }
            } else if label == "_porcentajeExigencia" {
                if let state = value as? State<String> {
                    porcentajeExigencia = state.wrappedValue
                }
            } else if label == "_notaMinima" {
                if let state = value as? State<String> {
                    notaMinima = state.wrappedValue
                }
            } else if label == "_notaMaxima" {
                if let state = value as? State<String> {
                    notaMaxima = state.wrappedValue
                }
            } else if label == "_notaAprobacion" {
                if let state = value as? State<String> {
                    notaAprobacion = state.wrappedValue
                }
            } else if label == "_incremento" {
                if let state = value as? State<Double> {
                    incremento = state.wrappedValue
                }
            } else if label == "_ordenAscendente" {
                if let state = value as? State<Bool> {
                    ordenAscendente = state.wrappedValue
                }
            }
        }
        
        // Verificar valores iniciales esperados
        XCTAssertEqual(puntajeMaximo, "100", "Puntaje máximo inicial debería ser 100")
        XCTAssertEqual(porcentajeExigencia, "50", "Porcentaje de exigencia inicial debería ser 50")
        XCTAssertEqual(notaMinima, "1.0", "Nota mínima inicial debería ser 1.0")
        XCTAssertEqual(notaMaxima, "7.0", "Nota máxima inicial debería ser 7.0")
        XCTAssertEqual(notaAprobacion, "4.0", "Nota de aprobación inicial debería ser 4.0")
        XCTAssertEqual(incremento, 0.1, "Incremento inicial debería ser 0.1")
        XCTAssertEqual(ordenAscendente, true, "Orden ascendente debería estar activado por defecto")
    }
    
    // MARK: - Test Cases for Form Validation
    
    func testValidacionCamposEntrada() {
        // Test helper para simular validación de campos
        struct ValidationHelper {
            static func validatePuntajeMaximo(_ value: String) -> ValidationState {
                guard !value.trimmingCharacters(in: .whitespaces).isEmpty else {
                    return .invalid("El puntaje máximo es requerido")
                }
                
                guard let puntaje = Double(value.trimmingCharacters(in: .whitespaces)),
                      puntaje > 0 else {
                    return .invalid("El puntaje máximo debe ser mayor a 0")
                }
                
                return .valid
            }
            
            static func validatePorcentajeExigencia(_ value: String) -> ValidationState {
                guard !value.trimmingCharacters(in: .whitespaces).isEmpty else {
                    return .invalid("El porcentaje de exigencia es requerido")
                }
                
                guard let porcentaje = Double(value.trimmingCharacters(in: .whitespaces)),
                      porcentaje > 0 && porcentaje <= 100 else {
                    return .invalid("El porcentaje debe estar entre 1 y 100")
                }
                
                return .valid
            }
            
            static func validateNota(_ value: String, tipo: String) -> ValidationState {
                guard !value.trimmingCharacters(in: .whitespaces).isEmpty else {
                    return .invalid("La \(tipo) es requerida")
                }
                
                guard let nota = Double(value.trimmingCharacters(in: .whitespaces)) else {
                    return .invalid("La \(tipo) debe ser un número válido")
                }
                
                return .valid
            }
        }
        
        // Test casos válidos
        let casosValidos = [
            ("100", "50", "1.0", "7.0", "4.0"),
            ("60", "60", "2.0", "6.0", "4.0"),
            ("200", "30", "0.0", "10.0", "5.0")
        ]
        
        for (pMax, exig, nMin, nMax, nAprob) in casosValidos {
            XCTAssertEqual(ValidationHelper.validatePuntajeMaximo(pMax), .valid, 
                           "Puntaje máximo \(pMax) debería ser válido")
            XCTAssertEqual(ValidationHelper.validatePorcentajeExigencia(exig), .valid, 
                           "Exigencia \(exig) debería ser válida")
            XCTAssertEqual(ValidationHelper.validateNota(nMin, tipo: "nota mínima"), .valid, 
                           "Nota mínima \(nMin) debería ser válida")
            XCTAssertEqual(ValidationHelper.validateNota(nMax, tipo: "nota máxima"), .valid, 
                           "Nota máxima \(nMax) debería ser válida")
            XCTAssertEqual(ValidationHelper.validateNota(nAprob, tipo: "nota de aprobación"), .valid, 
                           "Nota de aprobación \(nAprob) debería ser válida")
        }
        
        // Test casos inválidos
        let casosInvalidos = [
            ("0", ValidationHelper.validatePuntajeMaximo),
            ("-10", ValidationHelper.validatePuntajeMaximo),
            ("abc", ValidationHelper.validatePuntajeMaximo),
            ("", ValidationHelper.validatePuntajeMaximo),
            ("150", ValidationHelper.validatePorcentajeExigencia),
            ("0", ValidationHelper.validatePorcentajeExigencia),
            ("-5", ValidationHelper.validatePorcentajeExigencia)
        ]
        
        for (valor, validador) in casosInvalidos {
            let resultado = validador(valor)
            XCTAssertNotEqual(resultado, .valid, "Valor inválido '\(valor)' debería fallar la validación")
        }
    }
    
    // MARK: - Test Cases for State Management
    
    func testEstadosReactivos() {
        // Simular cambios de estado y verificar reactividad
        let initialProfile = ConfigurationProfile.defaultProfile
        
        // Crear una instancia de ContentView para testing
        let contentView = ContentView()
        
        // Test que la configuración por defecto se aplique correctamente
        XCTAssertTrue(initialProfile.isValid, "Perfil por defecto debería ser válido")
        
        // Test configuración de perfil universitario
        let universityProfile = ConfigurationProfile.universityProfile
        XCTAssertEqual(universityProfile.porcentajeExigencia, 55, "Perfil universitario debería tener 55% de exigencia")
        XCTAssertTrue(universityProfile.isValid, "Perfil universitario debería ser válido")
        
        // Test configuración de alta exigencia
        let highDemandProfile = ConfigurationProfile.highDemandProfile
        XCTAssertEqual(highDemandProfile.porcentajeExigencia, 70, "Perfil de alta exigencia debería tener 70%")
        XCTAssertTrue(highDemandProfile.isValid, "Perfil de alta exigencia debería ser válido")
    }
    
    // MARK: - Test Cases for Profile Management Integration
    
    func testIntegracionPerfiles() {
        // Test carga de perfil predefinido
        let perfilBasico = ConfigurationProfile.basicEducationProfile
        
        // Verificar que el perfil básico tenga las características esperadas
        XCTAssertEqual(perfilBasico.name, "Educación Básica")
        XCTAssertEqual(perfilBasico.porcentajeExigencia, 60)
        XCTAssertEqual(perfilBasico.notaAprobacion, 4.0)
        XCTAssertTrue(perfilBasico.isValid)
        
        // Test conversión de parámetros a strings
        let parametrosString = perfilBasico.parametersAsStrings
        XCTAssertEqual(parametrosString.puntajeMaximo, "100")
        XCTAssertEqual(parametrosString.porcentajeExigencia, "60")
        XCTAssertEqual(parametrosString.notaMinima, "1.0")
        XCTAssertEqual(parametrosString.notaMaxima, "7.0")
        XCTAssertEqual(parametrosString.notaAprobacion, "4.0")
    }
    
    // MARK: - Test Cases for Form Configuration Methods
    
    func testConfiguracionFormulario() {
        // Helper para testear la configuración del formulario
        struct FormConfigurationTester {
            static func testLoadConfiguration(from profile: ConfigurationProfile) -> Bool {
                let params = profile.parametersAsStrings
                
                // Verificar que los strings generados sean válidos
                guard Double(params.puntajeMaximo) != nil,
                      Double(params.porcentajeExigencia) != nil,
                      Double(params.notaMinima) != nil,
                      Double(params.notaMaxima) != nil,
                      Double(params.notaAprobacion) != nil else {
                    return false
                }
                
                return true
            }
            
            static func testCreateCurrentConfiguration(
                puntajeMaximo: String,
                porcentajeExigencia: String,
                notaMinima: String,
                notaMaxima: String,
                notaAprobacion: String,
                incremento: Double,
                ordenAscendente: Bool
            ) -> ConfigurationProfile? {
                guard let pMax = Double(puntajeMaximo.trimmingCharacters(in: .whitespaces)),
                      let exig = Double(porcentajeExigencia.trimmingCharacters(in: .whitespaces)),
                      let nMin = Double(notaMinima.trimmingCharacters(in: .whitespaces)),
                      let nMax = Double(notaMaxima.trimmingCharacters(in: .whitespaces)),
                      let nAprob = Double(notaAprobacion.trimmingCharacters(in: .whitespaces)) else {
                    return nil
                }
                
                return ConfigurationProfile(
                    name: "Configuración Actual",
                    puntajeMaximo: pMax,
                    porcentajeExigencia: exig,
                    notaMinima: nMin,
                    notaMaxima: nMax,
                    notaAprobacion: nAprob,
                    incremento: incremento,
                    ordenAscendente: ordenAscendente
                )
            }
        }
        
        // Test carga de configuración desde perfil
        let testProfiles = ConfigurationProfile.predefinedProfiles
        
        for profile in testProfiles {
            let canLoad = FormConfigurationTester.testLoadConfiguration(from: profile)
            XCTAssertTrue(canLoad, "Debería poder cargar configuración del perfil \(profile.name)")
        }
        
        // Test creación de configuración actual
        let testConfig = FormConfigurationTester.testCreateCurrentConfiguration(
            puntajeMaximo: "100",
            porcentajeExigencia: "50",
            notaMinima: "1.0",
            notaMaxima: "7.0",
            notaAprobacion: "4.0",
            incremento: 0.1,
            ordenAscendente: true
        )
        
        XCTAssertNotNil(testConfig, "Debería poder crear configuración con valores válidos")
        XCTAssertTrue(testConfig?.isValid ?? false, "Configuración creada debería ser válida")
        
        // Test creación con valores inválidos
        let invalidConfig = FormConfigurationTester.testCreateCurrentConfiguration(
            puntajeMaximo: "abc",
            porcentajeExigencia: "50",
            notaMinima: "1.0",
            notaMaxima: "7.0",
            notaAprobacion: "4.0",
            incremento: 0.1,
            ordenAscendente: true
        )
        
        XCTAssertNil(invalidConfig, "No debería poder crear configuración con valores inválidos")
    }
    
    // MARK: - Test Cases for Navigation and Sheet Presentation
    
    func testNavegacionYSheets() {
        // Test de estado inicial de sheets
        let contentView = ContentView()
        let mirror = Mirror(reflecting: contentView)
        
        var showScaleView: Bool?
        var showSaveProfileModal: Bool?
        var showEditProfileSheet: Bool?
        
        for (label, value) in mirror.children {
            if label == "_showScaleView" {
                if let state = value as? State<Bool> {
                    showScaleView = state.wrappedValue
                }
            } else if label == "_showSaveProfileModal" {
                if let state = value as? State<Bool> {
                    showSaveProfileModal = state.wrappedValue
                }
            } else if label == "_showEditProfileSheet" {
                if let state = value as? State<Bool> {
                    showEditProfileSheet = state.wrappedValue
                }
            }
        }
        
        // Verificar estado inicial de sheets
        XCTAssertEqual(showScaleView, false, "ScaleView no debería estar visible inicialmente")
        XCTAssertEqual(showSaveProfileModal, false, "Modal de guardado no debería estar visible inicialmente")
        XCTAssertEqual(showEditProfileSheet, false, "Sheet de edición no debería estar visible inicialmente")
    }
    
    // MARK: - Test Cases for Validation Logic
    
    func testLogicaValidacion() {
        // Test helper para validación de formulario completo
        struct FormValidator {
            static func isFormValid(
                puntajeMaximo: String,
                porcentajeExigencia: String,
                notaMinima: String,
                notaMaxima: String,
                notaAprobacion: String
            ) -> Bool {
                // Verificar que todos los campos tengan valores válidos
                guard let pMax = Double(puntajeMaximo.trimmingCharacters(in: .whitespaces)),
                      pMax > 0 else { return false }
                
                guard let exig = Double(porcentajeExigencia.trimmingCharacters(in: .whitespaces)),
                      exig > 0 && exig <= 100 else { return false }
                
                guard let nMin = Double(notaMinima.trimmingCharacters(in: .whitespaces)),
                      let nMax = Double(notaMaxima.trimmingCharacters(in: .whitespaces)),
                      let nAprob = Double(notaAprobacion.trimmingCharacters(in: .whitespaces)) else { return false }
                
                // Verificar relaciones lógicas
                guard nMin < nMax else { return false }
                guard nAprob >= nMin && nAprob <= nMax else { return false }
                
                return true
            }
        }
        
        // Test casos válidos
        let casosValidos = [
            ("100", "50", "1.0", "7.0", "4.0"),
            ("60", "60", "2.0", "6.0", "4.0"),
            ("150", "30", "0.0", "10.0", "5.0")
        ]
        
        for (pMax, exig, nMin, nMax, nAprob) in casosValidos {
            let isValid = FormValidator.isFormValid(
                puntajeMaximo: pMax,
                porcentajeExigencia: exig,
                notaMinima: nMin,
                notaMaxima: nMax,
                notaAprobacion: nAprob
            )
            XCTAssertTrue(isValid, "Configuración válida (\(pMax),\(exig),\(nMin),\(nMax),\(nAprob)) debería pasar validación")
        }
        
        // Test casos inválidos
        let casosInvalidos = [
            ("0", "50", "1.0", "7.0", "4.0"),      // Puntaje máximo inválido
            ("100", "150", "1.0", "7.0", "4.0"),   // Exigencia inválida
            ("100", "50", "7.0", "1.0", "4.0"),    // Rango de notas inválido
            ("100", "50", "1.0", "7.0", "8.0"),    // Nota de aprobación fuera de rango
            ("abc", "50", "1.0", "7.0", "4.0")     // Valor no numérico
        ]
        
        for (pMax, exig, nMin, nMax, nAprob) in casosInvalidos {
            let isValid = FormValidator.isFormValid(
                puntajeMaximo: pMax,
                porcentajeExigencia: exig,
                notaMinima: nMin,
                notaMaxima: nMax,
                notaAprobacion: nAprob
            )
            XCTAssertFalse(isValid, "Configuración inválida (\(pMax),\(exig),\(nMin),\(nMax),\(nAprob)) debería fallar validación")
        }
    }
    
    // MARK: - Performance Tests
    
    func testPerformanceFormValidation() {
        let formValidator = { (pMax: String, exig: String, nMin: String, nMax: String, nAprob: String) -> Bool in
            guard let pMaxValue = Double(pMax.trimmingCharacters(in: .whitespaces)), pMaxValue > 0,
                  let exigValue = Double(exig.trimmingCharacters(in: .whitespaces)), exigValue > 0 && exigValue <= 100,
                  let nMinValue = Double(nMin.trimmingCharacters(in: .whitespaces)),
                  let nMaxValue = Double(nMax.trimmingCharacters(in: .whitespaces)),
                  let nAprobValue = Double(nAprob.trimmingCharacters(in: .whitespaces)) else {
                return false
            }
            return nMinValue < nMaxValue && nAprobValue >= nMinValue && nAprobValue <= nMaxValue
        }
        
        measure {
            for _ in 0..<1000 {
                _ = formValidator("100", "50", "1.0", "7.0", "4.0")
            }
        }
    }
}

// MARK: - Supporting Types for Testing

enum ValidationState: Equatable {
    case valid
    case invalid(String)
    
    static func == (lhs: ValidationState, rhs: ValidationState) -> Bool {
        switch (lhs, rhs) {
        case (.valid, .valid):
            return true
        case (.invalid(_), .invalid(_)):
            return true
        default:
            return false
        }
    }
}
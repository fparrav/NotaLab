//
//  TestUtilities.swift
//  NotaLabTests
//
//  Created by Test Suite on 22/8/2025.
//

import Foundation
import XCTest
@testable import NotaLab

// MARK: - Mock Objects

/// Mock object para NotaCalculadora que permite simular diferentes comportamientos
struct MockNotaCalculadora {
    var shouldFailCalculation: Bool = false
    var predefinedResult: Double?
    var shouldReturnInvalidScale: Bool = false
    var calculationDelay: Double = 0.0
    
    private let baseCalculadora: NotaCalculadora
    
    init(
        puntajeMaximo: Double = 100.0,
        porcentajeExigencia: Double = 50.0,
        puntajeObtenido: Double = 0.0,
        notaMinima: Double = 1.0,
        notaMaxima: Double = 7.0,
        notaAprobacion: Double = 4.0
    ) {
        self.baseCalculadora = NotaCalculadora(
            puntajeMaximo: puntajeMaximo,
            porcentajeExigencia: porcentajeExigencia,
            puntajeObtenido: puntajeObtenido,
            notaMinima: notaMinima,
            notaMaxima: notaMaxima,
            notaAprobacion: notaAprobacion
        )
    }
    
    func calcularNota() -> Double {
        // Simular delay si está configurado
        if calculationDelay > 0 {
            Thread.sleep(forTimeInterval: calculationDelay)
        }
        
        // Retornar error si está configurado
        if shouldFailCalculation {
            return 1.0
        }
        
        // Retornar resultado predefinido si existe
        if let predefined = predefinedResult {
            return predefined
        }
        
        // Usar cálculo real
        return baseCalculadora.calcularNota()
    }
    
    func calcularNotaRedondeada() -> Double {
        if shouldFailCalculation {
            return 1.0
        }
        
        if let predefined = predefinedResult {
            return Double(String(format: "%.1f", predefined)) ?? predefined
        }
        
        return baseCalculadora.calcularNotaRedondeada()
    }
    
    func generarEscalaCompleta() -> [(nota: Double, puntajeMinimo: Double, puntajeMaximo: Double)] {
        if shouldReturnInvalidScale {
            return []
        }
        
        if shouldFailCalculation {
            return [(nota: 1.0, puntajeMinimo: 0.0, puntajeMaximo: 0.0)]
        }
        
        return baseCalculadora.generarEscalaCompleta()
    }
}

/// Mock object para ConfigurationProfile con datos de prueba
struct MockConfigurationProfile {
    static func createValidProfile(name: String = "Mock Profile") -> ConfigurationProfile {
        return ConfigurationProfile(
            name: name,
            puntajeMaximo: 100,
            porcentajeExigencia: 50,
            notaMinima: 1.0,
            notaMaxima: 7.0,
            notaAprobacion: 4.0,
            incremento: 0.1,
            ordenAscendente: true
        )
    }
    
    static func createInvalidProfile(type: InvalidProfileType) -> ConfigurationProfile {
        switch type {
        case .emptyName:
            return ConfigurationProfile(
                name: "",
                puntajeMaximo: 100,
                porcentajeExigencia: 50,
                notaMinima: 1.0,
                notaMaxima: 7.0,
                notaAprobacion: 4.0,
                incremento: 0.1,
                ordenAscendente: true
            )
        case .invalidPuntajeMaximo:
            return ConfigurationProfile(
                name: "Invalid Max Score",
                puntajeMaximo: 0,
                porcentajeExigencia: 50,
                notaMinima: 1.0,
                notaMaxima: 7.0,
                notaAprobacion: 4.0,
                incremento: 0.1,
                ordenAscendente: true
            )
        case .invalidExigencia:
            return ConfigurationProfile(
                name: "Invalid Exigencia",
                puntajeMaximo: 100,
                porcentajeExigencia: 150,
                notaMinima: 1.0,
                notaMaxima: 7.0,
                notaAprobacion: 4.0,
                incremento: 0.1,
                ordenAscendente: true
            )
        case .invalidNotaRange:
            return ConfigurationProfile(
                name: "Invalid Nota Range",
                puntajeMaximo: 100,
                porcentajeExigencia: 50,
                notaMinima: 7.0,
                notaMaxima: 1.0,
                notaAprobacion: 4.0,
                incremento: 0.1,
                ordenAscendente: true
            )
        case .invalidIncremento:
            return ConfigurationProfile(
                name: "Invalid Incremento",
                puntajeMaximo: 100,
                porcentajeExigencia: 50,
                notaMinima: 1.0,
                notaMaxima: 7.0,
                notaAprobacion: 4.0,
                incremento: 0,
                ordenAscendente: true
            )
        }
    }
    
    enum InvalidProfileType {
        case emptyName
        case invalidPuntajeMaximo
        case invalidExigencia
        case invalidNotaRange
        case invalidIncremento
    }
}

// MARK: - Test Data Providers

/// Proveedor de datos de prueba para diferentes casos de test
struct TestDataProviders {
    
    // MARK: - Configuraciones Válidas
    static let validConfigurations: [ConfigurationProfile] = [
        ConfigurationProfile(
            name: "Configuración Básica",
            puntajeMaximo: 100,
            porcentajeExigencia: 50,
            notaMinima: 1.0,
            notaMaxima: 7.0,
            notaAprobacion: 4.0,
            incremento: 0.1,
            ordenAscendente: true
        ),
        ConfigurationProfile(
            name: "Educación Media",
            puntajeMaximo: 60,
            porcentajeExigencia: 60,
            notaMinima: 2.0,
            notaMaxima: 6.0,
            notaAprobacion: 4.0,
            incremento: 0.2,
            ordenAscendente: false
        ),
        ConfigurationProfile(
            name: "Universidad",
            puntajeMaximo: 150,
            porcentajeExigencia: 55,
            notaMinima: 1.0,
            notaMaxima: 7.0,
            notaAprobacion: 4.0,
            incremento: 0.1,
            ordenAscendente: true
        )
    ]
    
    // MARK: - Entradas Inválidas para String Conversion
    static let invalidInputs: [(campo: String, valor: String)] = [
        ("puntajeMaximo", ""),
        ("puntajeMaximo", "abc"),
        ("puntajeMaximo", "100x"),
        ("porcentajeExigencia", "150"),
        ("porcentajeExigencia", "-10"),
        ("notaMinima", "8.0"),
        ("notaMaxima", "0.5"),
        ("notaAprobacion", "10")
    ]
    
    // MARK: - Casos Edge para Cálculos
    static let edgeCases: [(puntaje: Double, exigencia: Double, notaEsperada: Double)] = [
        (0.0, 50.0, 1.0),      // Puntaje mínimo
        (50.0, 50.0, 4.0),     // Puntaje de aprobación exacto
        (100.0, 50.0, 7.0),    // Puntaje máximo
        (25.0, 50.0, 2.5),     // Puntaje intermedio bajo
        (75.0, 50.0, 5.5),     // Puntaje intermedio alto
        (60.0, 60.0, 4.0),     // Cambio en exigencia
        (80.0, 80.0, 4.0)      // Alta exigencia
    ]
    
    // MARK: - Casos de Redondeo Específicos
    static let roundingCases: [(input: Double, expected: Double)] = [
        (5.549, 5.5),
        (5.550, 5.6),
        (4.049, 4.0),
        (4.051, 4.1),
        (6.994, 6.9),
        (6.995, 7.0),
        (1.001, 1.0),
        (1.999, 2.0)
    ]
    
    // MARK: - Configuraciones de Performance Testing
    static let performanceTestConfigurations: [ConfigurationProfile] = [
        ConfigurationProfile(
            name: "Performance Test 1",
            puntajeMaximo: 1000,
            porcentajeExigencia: 50,
            notaMinima: 1.0,
            notaMaxima: 7.0,
            notaAprobacion: 4.0,
            incremento: 0.01,
            ordenAscendente: true
        ),
        ConfigurationProfile(
            name: "Performance Test 2",
            puntajeMaximo: 500,
            porcentajeExigencia: 75,
            notaMinima: 0.0,
            notaMaxima: 10.0,
            notaAprobacion: 5.0,
            incremento: 0.05,
            ordenAscendente: false
        )
    ]
    
    // MARK: - Sistemas Educativos Internacionales
    static let internationalSystems: [ConfigurationProfile] = [
        // Sistema Estadounidense (A-F)
        ConfigurationProfile(
            name: "Sistema US (A-F)",
            puntajeMaximo: 100,
            porcentajeExigencia: 60,
            notaMinima: 0.0,
            notaMaxima: 4.0,
            notaAprobacion: 2.0,
            incremento: 0.1,
            ordenAscendente: true
        ),
        // Sistema Europeo ECTS
        ConfigurationProfile(
            name: "Sistema ECTS",
            puntajeMaximo: 100,
            porcentajeExigencia: 50,
            notaMinima: 1.0,
            notaMaxima: 5.0,
            notaAprobacion: 4.0,
            incremento: 0.1,
            ordenAscendente: false
        ),
        // Sistema 0-10
        ConfigurationProfile(
            name: "Sistema 0-10",
            puntajeMaximo: 100,
            porcentajeExigencia: 50,
            notaMinima: 0.0,
            notaMaxima: 10.0,
            notaAprobacion: 5.0,
            incremento: 0.1,
            ordenAscendente: true
        )
    ]
}

// MARK: - Test Extensions

extension XCTestCase {
    
    /// Verifica que una nota esté dentro del rango válido
    func assertNoteInRange(_ nota: Double, min: Double = 1.0, max: Double = 7.0, file: StaticString = #file, line: UInt = #line) {
        XCTAssertGreaterThanOrEqual(nota, min, "Nota debería ser >= \(min)", file: file, line: line)
        XCTAssertLessThanOrEqual(nota, max, "Nota debería ser <= \(max)", file: file, line: line)
    }
    
    /// Verifica que un puntaje esté dentro del rango válido
    func assertScoreInRange(_ puntaje: Double, max: Double, file: StaticString = #file, line: UInt = #line) {
        XCTAssertGreaterThanOrEqual(puntaje, 0.0, "Puntaje debería ser >= 0", file: file, line: line)
        XCTAssertLessThanOrEqual(puntaje, max, "Puntaje debería ser <= \(max)", file: file, line: line)
    }
    
    /// Verifica que una escala esté correctamente ordenada
    func assertScaleOrdered(_ escala: [(nota: Double, puntajeMinimo: Double, puntajeMaximo: Double)], ascending: Bool = true, file: StaticString = #file, line: UInt = #line) {
        for i in 0..<(escala.count - 1) {
            if ascending {
                XCTAssertLessThanOrEqual(escala[i].nota, escala[i + 1].nota, 
                                         "Escala debería estar ordenada ascendentemente", file: file, line: line)
            } else {
                XCTAssertGreaterThanOrEqual(escala[i].nota, escala[i + 1].nota, 
                                            "Escala debería estar ordenada descendentemente", file: file, line: line)
            }
        }
    }
    
    /// Verifica que el redondeo chileno funcione correctamente
    func assertChileanRounding(_ input: Double, expected: Double, accuracy: Double = 0.01, file: StaticString = #file, line: UInt = #line) {
        let calculadora = NotaCalculadora(
            puntajeMaximo: 100,
            porcentajeExigencia: 50,
            puntajeObtenido: input * 100 / 7, // Ajuste para obtener la nota deseada
            notaMinima: 1.0,
            notaMaxima: 7.0,
            notaAprobacion: 4.0
        )
        
        let resultado = calculadora.calcularNotaRedondeada()
        XCTAssertEqual(resultado, expected, accuracy: accuracy, 
                       "Redondeo chileno de \(input) debería ser \(expected)", file: file, line: line)
    }
}

// MARK: - Extensions for MockConfigurationProfile

extension MockConfigurationProfile.InvalidProfileType: CaseIterable {}

// MARK: - Test Configuration Constants

struct TestConstants {
    static let defaultTimeout: TimeInterval = 5.0
    static let performanceIterations = 1000
    static let maxScaleGenerationTime: TimeInterval = 0.1
    static let maxCalculationTime: TimeInterval = 0.001
    
    // Tolerancias para comparaciones numéricas
    static let noteAccuracy: Double = 0.01
    static let scoreAccuracy: Double = 0.1
    static let percentageAccuracy: Double = 0.01
    
    // Límites del sistema
    static let maxPuntaje: Double = 10000
    static let minPuntaje: Double = 0.1
    static let maxExigencia: Double = 100.0
    static let minExigencia: Double = 1.0
}
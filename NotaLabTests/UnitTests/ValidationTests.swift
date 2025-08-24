//
//  ValidationTests.swift
//  NotaLabTests
//
//  Created by Test Suite on 22/8/2025.
//

import XCTest
@testable import NotaLab

final class ValidationTests: XCTestCase {
    
    // MARK: - Test Cases for Puntaje Máximo Validation
    
    func testValidacionPuntajeMaximo() {
        // Casos válidos
        let casosValidos = [1.0, 50.0, 100.0, 150.0, 200.0]
        
        for puntaje in casosValidos {
            let calculadora = NotaCalculadora(
                puntajeMaximo: puntaje,
                porcentajeExigencia: 50,
                puntajeObtenido: puntaje * 0.5
            )
            
            let nota = calculadora.calcularNota()
            XCTAssertGreaterThanOrEqual(nota, 1.0, "Puntaje máximo \(puntaje) debería ser válido")
            XCTAssertLessThanOrEqual(nota, 7.0, "Nota calculada debería estar en rango válido")
        }
        
        // Casos inválidos
        let casosInvalidos = [0.0, -1.0, -50.0]
        
        for puntaje in casosInvalidos {
            let calculadora = NotaCalculadora(
                puntajeMaximo: puntaje,
                porcentajeExigencia: 50,
                puntajeObtenido: 10
            )
            
            let nota = calculadora.calcularNota()
            XCTAssertEqual(nota, 1.0, "Puntaje máximo inválido \(puntaje) debería retornar nota mínima")
        }
    }
    
    // MARK: - Test Cases for Porcentaje Exigencia Validation
    
    func testValidacionPorcentajeExigencia() {
        // Casos válidos en los límites
        let casosLimite = [
            (porcentaje: 1.0, descripcion: "mínimo válido"),
            (porcentaje: 50.0, descripcion: "estándar"),
            (porcentaje: 100.0, descripcion: "máximo válido")
        ]
        
        for caso in casosLimite {
            let calculadora = NotaCalculadora(
                puntajeMaximo: 100,
                porcentajeExigencia: caso.porcentaje,
                puntajeObtenido: caso.porcentaje
            )
            
            let nota = calculadora.calcularNota()
            XCTAssertEqual(nota, 4.0, accuracy: 0.01, 
                           "Porcentaje \(caso.descripcion) (\(caso.porcentaje)%) debería dar nota de aprobación")
        }
        
        // Casos con diferentes porcentajes de exigencia
        let casosVariados = [
            (exigencia: 30.0, puntaje: 30.0, notaEsperada: 4.0),
            (exigencia: 60.0, puntaje: 60.0, notaEsperada: 4.0),
            (exigencia: 80.0, puntaje: 80.0, notaEsperada: 4.0)
        ]
        
        for caso in casosVariados {
            let calculadora = NotaCalculadora(
                puntajeMaximo: 100,
                porcentajeExigencia: caso.exigencia,
                puntajeObtenido: caso.puntaje
            )
            
            let nota = calculadora.calcularNota()
            XCTAssertEqual(nota, caso.notaEsperada, accuracy: 0.01,
                           "Exigencia \(caso.exigencia)% con puntaje \(caso.puntaje) debería dar \(caso.notaEsperada)")
        }
    }
    
    // MARK: - Test Cases for Rango Notas Validation
    
    func testValidacionRangoNotas() {
        // Test con diferentes rangos de notas válidos
        let rangosValidos = [
            (min: 1.0, max: 7.0, aprobacion: 4.0),
            (min: 2.0, max: 6.0, aprobacion: 4.0),
            (min: 0.0, max: 10.0, aprobacion: 5.0),
            (min: 1.0, max: 5.0, aprobacion: 3.0)
        ]
        
        for rango in rangosValidos {
            let calculadora = NotaCalculadora(
                puntajeMaximo: 100,
                porcentajeExigencia: 50,
                puntajeObtenido: 0,
                notaMinima: rango.min,
                notaMaxima: rango.max,
                notaAprobacion: rango.aprobacion
            )
            
            let notaMinima = calculadora.calcularNota()
            XCTAssertEqual(notaMinima, rango.min, accuracy: 0.01, "Nota mínima debería respetar el rango")
            
            let calculadoraMaxima = NotaCalculadora(
                puntajeMaximo: 100,
                porcentajeExigencia: 50,
                puntajeObtenido: 100,
                notaMinima: rango.min,
                notaMaxima: rango.max,
                notaAprobacion: rango.aprobacion
            )
            
            let notaMaxima = calculadoraMaxima.calcularNota()
            XCTAssertEqual(notaMaxima, rango.max, accuracy: 0.01, "Nota máxima debería respetar el rango")
        }
    }
    
    func testValidacionRangoNotasInvalido() {
        // Casos donde nota mínima >= nota máxima
        let rangosInvalidos = [
            (min: 7.0, max: 1.0, aprobacion: 4.0),
            (min: 5.0, max: 5.0, aprobacion: 5.0),
            (min: 6.0, max: 4.0, aprobacion: 5.0)
        ]
        
        for rango in rangosInvalidos {
            let profile = ConfigurationProfile(
                name: "Test Invalid Range",
                puntajeMaximo: 100,
                porcentajeExigencia: 50,
                notaMinima: rango.min,
                notaMaxima: rango.max,
                notaAprobacion: rango.aprobacion,
                incremento: 0.1,
                ordenAscendente: true
            )
            
            XCTAssertFalse(profile.isValid, 
                           "Rango inválido (min: \(rango.min), max: \(rango.max)) debería fallar validación")
        }
    }
    
    // MARK: - Test Cases for Incremento Validation
    
    func testValidacionIncremento() {
        // Casos válidos de incremento
        let incrementosValidos = [0.1, 0.2, 0.5, 1.0]
        
        for incremento in incrementosValidos {
            let profile = ConfigurationProfile(
                name: "Test Incremento \(incremento)",
                puntajeMaximo: 100,
                porcentajeExigencia: 50,
                notaMinima: 1.0,
                notaMaxima: 7.0,
                notaAprobacion: 4.0,
                incremento: incremento,
                ordenAscendente: true
            )
            
            XCTAssertTrue(profile.isValid, "Incremento \(incremento) debería ser válido")
        }
        
        // Casos inválidos de incremento
        let incrementosInvalidos = [0.0, -0.1, -1.0]
        
        for incremento in incrementosInvalidos {
            let profile = ConfigurationProfile(
                name: "Test Incremento Inválido",
                puntajeMaximo: 100,
                porcentajeExigencia: 50,
                notaMinima: 1.0,
                notaMaxima: 7.0,
                notaAprobacion: 4.0,
                incremento: incremento,
                ordenAscendente: true
            )
            
            XCTAssertFalse(profile.isValid, "Incremento \(incremento) debería ser inválido")
        }
    }
    
    // MARK: - Test Cases for Campos Vacíos Validation
    
    func testValidacionCamposVacios() {
        // Test nombres vacíos y con solo espacios
        let nombresInvalidos = ["", "   ", "\t", "\n", "  \t  \n  "]
        
        for nombre in nombresInvalidos {
            let profile = ConfigurationProfile(
                name: nombre,
                puntajeMaximo: 100,
                porcentajeExigencia: 50,
                notaMinima: 1.0,
                notaMaxima: 7.0,
                notaAprobacion: 4.0,
                incremento: 0.1,
                ordenAscendente: true
            )
            
            XCTAssertFalse(profile.isValid, "Nombre vacío '\(nombre)' debería ser inválido")
        }
        
        // Test nombres válidos
        let nombresValidos = ["Test", "  Valid Name  ", "Configuración Básica", "Profile123"]
        
        for nombre in nombresValidos {
            let profile = ConfigurationProfile(
                name: nombre,
                puntajeMaximo: 100,
                porcentajeExigencia: 50,
                notaMinima: 1.0,
                notaMaxima: 7.0,
                notaAprobacion: 4.0,
                incremento: 0.1,
                ordenAscendente: true
            )
            
            XCTAssertTrue(profile.isValid, "Nombre '\(nombre)' debería ser válido")
        }
    }
    
    // MARK: - Test Cases for String to Double Conversion Validation
    
    func testValidacionConversionStringDouble() {
        // Casos de conversión válida
        let conversionesValidas = [
            ("100", 100.0),
            ("50.5", 50.5),
            ("0", 0.0),
            ("7.0", 7.0),
            ("  75  ", 75.0) // Con espacios
        ]
        
        for (string, esperado) in conversionesValidas {
            let valorConvertido = Double(string.trimmingCharacters(in: .whitespaces))
            XCTAssertNotNil(valorConvertido, "String '\(string)' debería convertirse a Double")
            XCTAssertEqual(valorConvertido!, esperado, accuracy: 0.01, 
                           "Conversión de '\(string)' debería dar \(esperado)")
        }
        
        // Casos de conversión inválida
        let conversionesInvalidas = ["", "abc", "100x", "12.34.56", "infinito", "NaN"]
        
        for string in conversionesInvalidas {
            let valorConvertido = Double(string.trimmingCharacters(in: .whitespaces))
            XCTAssertNil(valorConvertido, "String inválido '\(string)' no debería convertirse a Double")
        }
    }
    
    // MARK: - Test Cases for Boundary Value Analysis
    
    func testAnalisisValoresLimite() {
        // Test valores en los límites exactos
        let casosBorde = [
            // (puntajeMaximo, porcentajeExigencia, puntajeObtenido, validez)
            (puntajeMaximo: 0.1, porcentajeExigencia: 1.0, puntajeObtenido: 0.1, esValido: true),
            (puntajeMaximo: 1000.0, porcentajeExigencia: 99.9, puntajeObtenido: 999.0, esValido: true),
            (puntajeMaximo: -0.1, porcentajeExigencia: 50.0, puntajeObtenido: 0.0, esValido: false),
            (puntajeMaximo: 100.0, porcentajeExigencia: 100.1, puntajeObtenido: 50.0, esValido: false),
            (puntajeMaximo: 100.0, porcentajeExigencia: 0.0, puntajeObtenido: 50.0, esValido: false)
        ]
        
        for caso in casosBorde {
            let profile = ConfigurationProfile(
                name: "Boundary Test",
                puntajeMaximo: caso.puntajeMaximo,
                porcentajeExigencia: caso.porcentajeExigencia,
                notaMinima: 1.0,
                notaMaxima: 7.0,
                notaAprobacion: 4.0,
                incremento: 0.1,
                ordenAscendente: true
            )
            
            if caso.esValido {
                XCTAssertTrue(profile.isValid, 
                              "Caso borde válido (max:\(caso.puntajeMaximo), exig:\(caso.porcentajeExigencia)) debería pasar")
            } else {
                XCTAssertFalse(profile.isValid, 
                               "Caso borde inválido (max:\(caso.puntajeMaximo), exig:\(caso.porcentajeExigencia)) debería fallar")
            }
        }
    }
    
    // MARK: - Test Cases for Data Consistency
    
    func testConsistenciaDatos() {
        // Verificar que los cálculos sean consistentes con diferentes configuraciones
        let configuraciones = [
            (max: 60.0, exig: 40.0, min: 2.0, max_nota: 6.0, aprob: 4.0),
            (max: 200.0, exig: 80.0, min: 0.0, max_nota: 10.0, aprob: 6.0),
            (max: 50.0, exig: 30.0, min: 1.5, max_nota: 5.5, aprob: 3.5)
        ]
        
        for config in configuraciones {
            // Test puntaje de aprobación exacto
            let calculadoraAprobacion = NotaCalculadora(
                puntajeMaximo: config.max,
                porcentajeExigencia: config.exig,
                puntajeObtenido: config.max * (config.exig / 100.0),
                notaMinima: config.min,
                notaMaxima: config.max_nota,
                notaAprobacion: config.aprob
            )
            
            let notaAprobacion = calculadoraAprobacion.calcularNota()
            XCTAssertEqual(notaAprobacion, config.aprob, accuracy: 0.01,
                           "Puntaje de aprobación exacto debería dar nota de aprobación")
            
            // Test puntaje mínimo
            let calculadoraMinima = NotaCalculadora(
                puntajeMaximo: config.max,
                porcentajeExigencia: config.exig,
                puntajeObtenido: 0.0,
                notaMinima: config.min,
                notaMaxima: config.max_nota,
                notaAprobacion: config.aprob
            )
            
            let notaMinima = calculadoraMinima.calcularNota()
            XCTAssertEqual(notaMinima, config.min, accuracy: 0.01,
                           "Puntaje mínimo debería dar nota mínima")
            
            // Test puntaje máximo
            let calculadoraMaxima = NotaCalculadora(
                puntajeMaximo: config.max,
                porcentajeExigencia: config.exig,
                puntajeObtenido: config.max,
                notaMinima: config.min,
                notaMaxima: config.max_nota,
                notaAprobacion: config.aprob
            )
            
            let notaMaxima = calculadoraMaxima.calcularNota()
            XCTAssertEqual(notaMaxima, config.max_nota, accuracy: 0.01,
                           "Puntaje máximo debería dar nota máxima")
        }
    }
    
    // MARK: - Performance Tests
    
    func testPerformanceValidacion() {
        let profiles = Array(0..<1000).map { index in
            ConfigurationProfile(
                name: "Profile \(index)",
                puntajeMaximo: Double(index % 200 + 1),
                porcentajeExigencia: Double(index % 100 + 1),
                notaMinima: 1.0,
                notaMaxima: 7.0,
                notaAprobacion: 4.0,
                incremento: 0.1,
                ordenAscendente: true
            )
        }
        
        measure {
            for profile in profiles {
                _ = profile.isValid
            }
        }
    }
}
//
//  NotaCalculadoraTests.swift
//  NotaLabTests
//
//  Created by Test Suite on 22/8/2025.
//

import XCTest
@testable import NotaLab

final class NotaCalculadoraTests: XCTestCase {
    
    // MARK: - Test Cases for Basic Calculations
    
    func testCalcularNotaBasico() {
        // Caso básico: 75/100 puntos con 50% de exigencia debería dar 5.5
        let calculadora = NotaCalculadora(
            puntajeMaximo: 100,
            porcentajeExigencia: 50,
            puntajeObtenido: 75,
            notaMinima: 1.0,
            notaMaxima: 7.0,
            notaAprobacion: 4.0
        )
        
        let notaCalculada = calculadora.calcularNota()
        let notaEsperada = 5.5
        
        XCTAssertEqual(notaCalculada, notaEsperada, accuracy: 0.01, 
                       "La nota básica debería ser 5.5 para 75/100 con 50% de exigencia")
    }
    
    func testCalcularNotaAprobacionMinima() {
        // Caso de aprobación mínima: 50/100 puntos con 50% de exigencia debería dar 4.0
        let calculadora = NotaCalculadora(
            puntajeMaximo: 100,
            porcentajeExigencia: 50,
            puntajeObtenido: 50,
            notaMinima: 1.0,
            notaMaxima: 7.0,
            notaAprobacion: 4.0
        )
        
        let notaCalculada = calculadora.calcularNota()
        let notaEsperada = 4.0
        
        XCTAssertEqual(notaCalculada, notaEsperada, accuracy: 0.01,
                       "La nota de aprobación mínima debería ser 4.0 para 50/100 con 50% de exigencia")
    }
    
    func testCalcularNotaPuntajeMaximo() {
        // Caso de puntaje máximo: 100/100 puntos debería dar 7.0
        let calculadora = NotaCalculadora(
            puntajeMaximo: 100,
            porcentajeExigencia: 50,
            puntajeObtenido: 100,
            notaMinima: 1.0,
            notaMaxima: 7.0,
            notaAprobacion: 4.0
        )
        
        let notaCalculada = calculadora.calcularNota()
        let notaEsperada = 7.0
        
        XCTAssertEqual(notaCalculada, notaEsperada, accuracy: 0.01,
                       "La nota máxima debería ser 7.0 para puntaje completo")
    }
    
    func testCalcularNotaPuntajeMinimo() {
        // Caso de puntaje mínimo: 0/100 puntos debería dar 1.0
        let calculadora = NotaCalculadora(
            puntajeMaximo: 100,
            porcentajeExigencia: 50,
            puntajeObtenido: 0,
            notaMinima: 1.0,
            notaMaxima: 7.0,
            notaAprobacion: 4.0
        )
        
        let notaCalculada = calculadora.calcularNota()
        let notaEsperada = 1.0
        
        XCTAssertEqual(notaCalculada, notaEsperada, accuracy: 0.01,
                       "La nota mínima debería ser 1.0 para puntaje cero")
    }
    
    func testCalcularNotaAltaExigencia() {
        // Caso de alta exigencia: 80/100 puntos con 70% de exigencia
        let calculadora = NotaCalculadora(
            puntajeMaximo: 100,
            porcentajeExigencia: 70,
            puntajeObtenido: 80,
            notaMinima: 1.0,
            notaMaxima: 7.0,
            notaAprobacion: 4.0
        )
        
        let notaCalculada = calculadora.calcularNota()
        
        // Con 70% de exigencia, 80 puntos deberían dar aproximadamente 4.9
        XCTAssertGreaterThan(notaCalculada, 4.0, "Con alta exigencia debería superar la nota de aprobación")
        XCTAssertLessThan(notaCalculada, 5.5, "Con alta exigencia no debería ser muy alta")
    }
    
    // MARK: - Test Cases for Edge Cases and Validation
    
    func testCalcularNotaConPuntajeInvalido() {
        // Caso con puntaje negativo
        let calculadoraNegativa = NotaCalculadora(
            puntajeMaximo: 100,
            porcentajeExigencia: 50,
            puntajeObtenido: -10,
            notaMinima: 1.0,
            notaMaxima: 7.0,
            notaAprobacion: 4.0
        )
        
        let notaNegativa = calculadoraNegativa.calcularNota()
        XCTAssertEqual(notaNegativa, 1.0, "Puntaje negativo debería retornar nota mínima")
        
        // Caso con puntaje mayor al máximo
        let calculadoraExcesiva = NotaCalculadora(
            puntajeMaximo: 100,
            porcentajeExigencia: 50,
            puntajeObtenido: 150,
            notaMinima: 1.0,
            notaMaxima: 7.0,
            notaAprobacion: 4.0
        )
        
        let notaExcesiva = calculadoraExcesiva.calcularNota()
        XCTAssertEqual(notaExcesiva, 7.0, "Puntaje excesivo debería retornar nota máxima")
    }
    
    func testCalcularNotaConPuntajeMaximoInvalido() {
        // Caso con puntaje máximo cero o negativo
        let calculadora = NotaCalculadora(
            puntajeMaximo: 0,
            porcentajeExigencia: 50,
            puntajeObtenido: 50,
            notaMinima: 1.0,
            notaMaxima: 7.0,
            notaAprobacion: 4.0
        )
        
        let nota = calculadora.calcularNota()
        XCTAssertEqual(nota, 1.0, "Puntaje máximo inválido debería retornar nota mínima")
    }
    
    // MARK: - Test Cases for Chilean Rounding Method
    
    func testRedondeoMetodoChileno() {
        // Casos específicos de redondeo según el método chileno
        let casosRedondeo = [
            (puntaje: 85.0, exigencia: 60.0, notaEsperadaRedondeo: 5.5),
            (puntaje: 75.5, exigencia: 50.0, notaEsperadaRedondeo: 5.6),
            (puntaje: 60.2, exigencia: 50.0, notaEsperadaRedondeo: 4.6)
        ]
        
        for caso in casosRedondeo {
            let calculadora = NotaCalculadora(
                puntajeMaximo: 100,
                porcentajeExigencia: caso.exigencia,
                puntajeObtenido: caso.puntaje,
                notaMinima: 1.0,
                notaMaxima: 7.0,
                notaAprobacion: 4.0
            )
            
            let notaRedondeada = calculadora.calcularNotaRedondeada()
            
            XCTAssertEqual(notaRedondeada, caso.notaEsperadaRedondeo, accuracy: 0.1,
                           "El redondeo chileno debería funcionar correctamente para \(caso.puntaje) puntos")
        }
    }
    
    // MARK: - Test Cases for Complete Scale Generation
    
    func testGenerarEscalaCompleta() {
        let calculadora = NotaCalculadora(
            puntajeMaximo: 100,
            porcentajeExigencia: 50,
            puntajeObtenido: 0,
            notaMinima: 1.0,
            notaMaxima: 7.0,
            notaAprobacion: 4.0
        )
        
        let escala = calculadora.generarEscalaCompleta()
        
        // Verificar que la escala no esté vacía
        XCTAssertFalse(escala.isEmpty, "La escala generada no debería estar vacía")
        
        // Verificar que contenga entradas para todas las notas del rango
        let notasEnEscala = escala.map { $0.nota }
        
        XCTAssertTrue(notasEnEscala.contains { $0 >= 1.0 && $0 <= 1.1 }, "Debería contener nota mínima")
        XCTAssertTrue(notasEnEscala.contains { $0 >= 6.9 && $0 <= 7.0 }, "Debería contener nota máxima")
        XCTAssertTrue(notasEnEscala.contains { $0 >= 3.9 && $0 <= 4.1 }, "Debería contener nota de aprobación")
        
        // Verificar que los puntajes sean coherentes
        for entrada in escala {
            XCTAssertGreaterThanOrEqual(entrada.puntajeMinimo, 0, "Puntaje mínimo debería ser >= 0")
            XCTAssertLessThanOrEqual(entrada.puntajeMaximo, 100, "Puntaje máximo debería ser <= 100")
            XCTAssertGreaterThanOrEqual(entrada.nota, 1.0, "Nota debería ser >= 1.0")
            XCTAssertLessThanOrEqual(entrada.nota, 7.0, "Nota debería ser <= 7.0")
        }
    }
    
    func testEscalaCompletaOrdenamiento() {
        let calculadora = NotaCalculadora()
        let escala = calculadora.generarEscalaCompleta()
        
        // Verificar que la escala esté ordenada ascendentemente por nota
        for i in 0..<(escala.count - 1) {
            XCTAssertLessThanOrEqual(escala[i].nota, escala[i + 1].nota, 
                                     "La escala debería estar ordenada ascendentemente")
        }
    }
    
    // MARK: - Performance Tests
    
    func testPerformanceCalcularNota() {
        let calculadora = NotaCalculadora(
            puntajeMaximo: 100,
            porcentajeExigencia: 50,
            puntajeObtenido: 75
        )
        
        measure {
            for _ in 0..<1000 {
                _ = calculadora.calcularNota()
            }
        }
    }
    
    func testPerformanceGenerarEscalaCompleta() {
        let calculadora = NotaCalculadora()
        
        measure {
            _ = calculadora.generarEscalaCompleta()
        }
    }
    
    // MARK: - Test Cases for Different Educational Systems
    
    func testSistemaEducativoBasico() {
        // Configuración típica de educación básica (60% exigencia)
        let calculadora = NotaCalculadora(
            puntajeMaximo: 100,
            porcentajeExigencia: 60,
            puntajeObtenido: 60,
            notaMinima: 1.0,
            notaMaxima: 7.0,
            notaAprobacion: 4.0
        )
        
        let nota = calculadora.calcularNota()
        XCTAssertEqual(nota, 4.0, accuracy: 0.01, "60% de exigencia debería dar nota de aprobación")
    }
    
    func testSistemaEducativoUniversitario() {
        // Configuración típica universitaria (55% exigencia)
        let calculadora = NotaCalculadora(
            puntajeMaximo: 100,
            porcentajeExigencia: 55,
            puntajeObtenido: 55,
            notaMinima: 1.0,
            notaMaxima: 7.0,
            notaAprobacion: 4.0
        )
        
        let nota = calculadora.calcularNota()
        XCTAssertEqual(nota, 4.0, accuracy: 0.01, "55% de exigencia debería dar nota de aprobación")
    }
    
    // MARK: - Test Cases for Boundary Values
    
    func testValoresLimite() {
        // Test con valores en los límites exactos
        let testCases = [
            (puntaje: 0.0, exigencia: 50.0, notaEsperada: 1.0),
            (puntaje: 50.0, exigencia: 50.0, notaEsperada: 4.0),
            (puntaje: 100.0, exigencia: 50.0, notaEsperada: 7.0),
            (puntaje: 0.0, exigencia: 100.0, notaEsperada: 1.0),
            (puntaje: 100.0, exigencia: 100.0, notaEsperada: 4.0)
        ]
        
        for testCase in testCases {
            let calculadora = NotaCalculadora(
                puntajeMaximo: 100,
                porcentajeExigencia: testCase.exigencia,
                puntajeObtenido: testCase.puntaje,
                notaMinima: 1.0,
                notaMaxima: 7.0,
                notaAprobacion: 4.0
            )
            
            let nota = calculadora.calcularNota()
            XCTAssertEqual(nota, testCase.notaEsperada, accuracy: 0.01,
                           "Valor límite \(testCase.puntaje)/\(testCase.exigencia) falló")
        }
    }
}
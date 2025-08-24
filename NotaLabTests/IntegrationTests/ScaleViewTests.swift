//
//  ScaleViewTests.swift
//  NotaLabTests
//
//  Created by Test Suite on 22/8/2025.
//

import XCTest
import SwiftUI
@testable import NotaLab

final class ScaleViewTests: XCTestCase {
    
    var scaleView: ScaleView!
    
    override func setUp() {
        super.setUp()
        // Configuración estándar para tests
        scaleView = ScaleView(
            puntajeMaximo: 100,
            porcentajeExigencia: 50,
            notaMinima: 1.0,
            notaMaxima: 7.0,
            notaAprobacion: 4.0,
            incremento: 0.1,
            ordenAscendente: true
        )
    }
    
    override func tearDown() {
        scaleView = nil
        super.tearDown()
    }
    
    // MARK: - Test Cases for Scale Generation
    
    func testRenderizadoEscala() {
        // Test que la escala se genere correctamente
        let escala = generarEscalaCompletaHelper(
            puntajeMaximo: 100,
            porcentajeExigencia: 50,
            notaMinima: 1.0,
            notaMaxima: 7.0,
            notaAprobacion: 4.0
        )
        
        XCTAssertFalse(escala.isEmpty, "La escala generada no debería estar vacía")
        
        // Verificar que contenga notas en el rango esperado
        let notas = escala.map { $0.nota }
        let notaMinima = notas.min() ?? 0.0
        let notaMaxima = notas.max() ?? 0.0
        
        XCTAssertGreaterThanOrEqual(notaMinima, 1.0, "La nota mínima debería ser >= 1.0")
        XCTAssertLessThanOrEqual(notaMaxima, 7.0, "La nota máxima debería ser <= 7.0")
        
        // Verificar que contenga la nota de aprobación
        let contieneMNotaAprobacion = notas.contains { abs($0 - 4.0) < 0.1 }
        XCTAssertTrue(contieneMNotaAprobacion, "La escala debería contener la nota de aprobación (4.0)")
    }
    
    func testEscalaConDiferentesParametros() {
        // Test con diferentes configuraciones
        let configuraciones = [
            (max: 60.0, exig: 60.0, min: 2.0, max_nota: 6.0, aprob: 4.0),
            (max: 200.0, exig: 30.0, min: 0.0, max_nota: 10.0, aprob: 5.0),
            (max: 50.0, exig: 80.0, min: 1.5, max_nota: 5.5, aprob: 3.5)
        ]
        
        for config in configuraciones {
            let escala = generarEscalaCompletaHelper(
                puntajeMaximo: config.max,
                porcentajeExigencia: config.exig,
                notaMinima: config.min,
                notaMaxima: config.max_nota,
                notaAprobacion: config.aprob
            )
            
            XCTAssertFalse(escala.isEmpty, "Escala con configuración \(config) no debería estar vacía")
            
            // Verificar rangos
            let notas = escala.map { $0.nota }
            let puntajes = escala.flatMap { [$0.puntajeMinimo, $0.puntajeMaximo] }
            
            XCTAssertGreaterThanOrEqual(notas.min() ?? 0, config.min, 
                                        "Nota mínima debería respetar configuración")
            XCTAssertLessThanOrEqual(notas.max() ?? 0, config.max_nota, 
                                     "Nota máxima debería respetar configuración")
            XCTAssertGreaterThanOrEqual(puntajes.min() ?? 0, 0, 
                                        "Puntajes deberían ser >= 0")
            XCTAssertLessThanOrEqual(puntajes.max() ?? 0, config.max, 
                                     "Puntajes deberían ser <= puntaje máximo")
        }
    }
    
    // MARK: - Test Cases for Sorting and Ordering
    
    func testOrdenAscendenteDescendente() {
        // Test orden ascendente
        let escalaAscendente = generarEscalaCompletaHelper(
            puntajeMaximo: 100,
            porcentajeExigencia: 50,
            notaMinima: 1.0,
            notaMaxima: 7.0,
            notaAprobacion: 4.0
        )
        
        // Verificar orden ascendente por nota
        for i in 0..<(escalaAscendente.count - 1) {
            XCTAssertLessThanOrEqual(escalaAscendente[i].nota, escalaAscendente[i + 1].nota,
                                     "Escala ascendente debería estar ordenada por nota")
        }
        
        // Test orden descendente simulado
        let escalaDescendente = escalaAscendente.reversed()
        
        for i in 0..<(Array(escalaDescendente).count - 1) {
            let current = Array(escalaDescendente)[i]
            let next = Array(escalaDescendente)[i + 1]
            XCTAssertGreaterThanOrEqual(current.nota, next.nota,
                                        "Escala descendente debería estar ordenada inversamente")
        }
    }
    
    func testOrdenamientoConsistencia() {
        // Verificar que el ordenamiento sea consistente con los datos
        let escala = generarEscalaCompletaHelper(
            puntajeMaximo: 100,
            porcentajeExigencia: 50,
            notaMinima: 1.0,
            notaMaxima: 7.0,
            notaAprobacion: 4.0
        )
        
        // Verificar consistencia: notas más altas deberían corresponder a puntajes más altos
        for i in 0..<(escala.count - 1) {
            let current = escala[i]
            let next = escala[i + 1]
            
            if current.nota < next.nota {
                XCTAssertLessThanOrEqual(current.puntajeMinimo, next.puntajeMinimo,
                                         "Puntajes deberían ser consistentes con notas")
            }
        }
    }
    
    // MARK: - Test Cases for Scale Table Formatting
    
    func testFormateoTabla() {
        // Test que los valores se formateen correctamente
        let escala = generarEscalaCompletaHelper(
            puntajeMaximo: 100,
            porcentajeExigencia: 50,
            notaMinima: 1.0,
            notaMaxima: 7.0,
            notaAprobacion: 4.0
        )
        
        for entrada in escala {
            // Verificar que las notas tengan máximo 1 decimal
            let notaString = String(format: "%.1f", entrada.nota)
            let notaFromString = Double(notaString) ?? 0.0
            XCTAssertEqual(entrada.nota, notaFromString, accuracy: 0.01,
                           "Nota debería mantener formato con 1 decimal")
            
            // Verificar que los puntajes sean números válidos
            XCTAssertFalse(entrada.puntajeMinimo.isNaN, "Puntaje mínimo no debería ser NaN")
            XCTAssertFalse(entrada.puntajeMaximo.isNaN, "Puntaje máximo no debería ser NaN")
            XCTAssertFalse(entrada.puntajeMinimo.isInfinite, "Puntaje mínimo no debería ser infinito")
            XCTAssertFalse(entrada.puntajeMaximo.isInfinite, "Puntaje máximo no debería ser infinito")
        }
    }
    
    func testFormateoEspecial() {
        // Test formateo de casos especiales
        let casosEspeciales = [
            (nota: 1.0, descripcion: "nota mínima"),
            (nota: 4.0, descripcion: "nota de aprobación"),
            (nota: 7.0, descripcion: "nota máxima"),
            (nota: 3.95, descripcion: "nota cercana a aprobación"),
            (nota: 4.05, descripcion: "nota apenas aprobatoria")
        ]
        
        for caso in casosEspeciales {
            let notaFormateada = String(format: "%.1f", caso.nota)
            XCTAssertFalse(notaFormateada.isEmpty, "Formato de \(caso.descripcion) no debería estar vacío")
            
            // Verificar que el formato tenga el patrón esperado (número.decimal)
            let regex = try! NSRegularExpression(pattern: "^\\d+\\.\\d$")
            let range = NSRange(location: 0, length: notaFormateada.utf16.count)
            let matches = regex.numberOfMatches(in: notaFormateada, range: range)
            XCTAssertEqual(matches, 1, "Formato de \(caso.descripcion) debería ser válido")
        }
    }
    
    // MARK: - Test Cases for Search Functionality
    
    func testFuncionalidadBusqueda() {
        // Helper para simular búsqueda
        struct SearchHelper {
            static func filterEscala(
                _ escala: [(nota: Double, puntajeMinimo: Double, puntajeMaximo: Double)],
                searchText: String
            ) -> [(nota: Double, puntajeMinimo: Double, puntajeMaximo: Double)] {
                if searchText.isEmpty {
                    return escala
                }
                
                let searchLower = searchText.lowercased().trimmingCharacters(in: .whitespaces)
                
                return escala.filter { entrada in
                    let notaString = String(format: "%.1f", entrada.nota)
                    let puntajeMinString = String(format: "%.1f", entrada.puntajeMinimo)
                    let puntajeMaxString = String(format: "%.1f", entrada.puntajeMaximo)
                    
                    return notaString.lowercased().contains(searchLower) ||
                           puntajeMinString.lowercased().contains(searchLower) ||
                           puntajeMaxString.lowercased().contains(searchLower)
                }
            }
        }
        
        let escalaCompleta = generarEscalaCompletaHelper(
            puntajeMaximo: 100,
            porcentajeExigencia: 50,
            notaMinima: 1.0,
            notaMaxima: 7.0,
            notaAprobacion: 4.0
        )
        
        // Test búsqueda por nota
        let resultadosNota4 = SearchHelper.filterEscala(escalaCompleta, searchText: "4.0")
        XCTAssertFalse(resultadosNota4.isEmpty, "Búsqueda por '4.0' debería retornar resultados")
        
        let contieneNota4 = resultadosNota4.contains { abs($0.nota - 4.0) < 0.01 }
        XCTAssertTrue(contieneNota4, "Resultados deberían contener nota 4.0")
        
        // Test búsqueda por puntaje
        let resultadosPuntaje50 = SearchHelper.filterEscala(escalaCompleta, searchText: "50")
        XCTAssertFalse(resultadosPuntaje50.isEmpty, "Búsqueda por '50' debería retornar resultados")
        
        // Test búsqueda vacía
        let resultadosVacios = SearchHelper.filterEscala(escalaCompleta, searchText: "")
        XCTAssertEqual(resultadosVacios.count, escalaCompleta.count, 
                       "Búsqueda vacía debería retornar todos los resultados")
        
        // Test búsqueda sin resultados
        let resultadosSinCoincidencias = SearchHelper.filterEscala(escalaCompleta, searchText: "xyz123")
        XCTAssertTrue(resultadosSinCoincidencias.isEmpty, 
                      "Búsqueda sin coincidencias debería retornar array vacío")
    }
    
    // MARK: - Test Cases for Configuration Summary
    
    func testResumenConfiguracion() {
        // Test que el resumen de configuración sea correcto
        let configuraciones = [
            (max: 100.0, exig: 50.0, min: 1.0, max_nota: 7.0, aprob: 4.0),
            (max: 60.0, exig: 60.0, min: 2.0, max_nota: 6.0, aprob: 4.0),
            (max: 200.0, exig: 30.0, min: 0.0, max_nota: 10.0, aprob: 5.0)
        ]
        
        for config in configuraciones {
            let scaleView = ScaleView(
                puntajeMaximo: config.max,
                porcentajeExigencia: config.exig,
                notaMinima: config.min,
                notaMaxima: config.max_nota,
                notaAprobacion: config.aprob,
                incremento: 0.1,
                ordenAscendente: true
            )
            
            // Verificar que la configuración se mantenga
            XCTAssertEqual(scaleView.puntajeMaximo, config.max, "Puntaje máximo debería mantenerse")
            XCTAssertEqual(scaleView.porcentajeExigencia, config.exig, "Exigencia debería mantenerse")
            XCTAssertEqual(scaleView.notaMinima, config.min, "Nota mínima debería mantenerse")
            XCTAssertEqual(scaleView.notaMaxima, config.max_nota, "Nota máxima debería mantenerse")
            XCTAssertEqual(scaleView.notaAprobacion, config.aprob, "Nota aprobación debería mantenerse")
        }
    }
    
    // MARK: - Test Cases for Performance
    
    func testPerformanceGeneracionEscala() {
        measure {
            for _ in 0..<100 {
                let _ = generarEscalaCompletaHelper(
                    puntajeMaximo: 100,
                    porcentajeExigencia: 50,
                    notaMinima: 1.0,
                    notaMaxima: 7.0,
                    notaAprobacion: 4.0
                )
            }
        }
    }
    
    func testPerformanceBusqueda() {
        let escalaCompleta = generarEscalaCompletaHelper(
            puntajeMaximo: 100,
            porcentajeExigencia: 50,
            notaMinima: 1.0,
            notaMaxima: 7.0,
            notaAprobacion: 4.0
        )
        
        let searchTerms = ["4.0", "50", "75", "1.0", "7.0"]
        
        measure {
            for term in searchTerms {
                let _ = escalaCompleta.filter { entrada in
                    let notaString = String(format: "%.1f", entrada.nota)
                    let puntajeString = String(format: "%.1f", entrada.puntajeMinimo)
                    return notaString.contains(term) || puntajeString.contains(term)
                }
            }
        }
    }
    
    // MARK: - Test Cases for Edge Cases
    
    func testCasosEspeciales() {
        // Test con incremento muy pequeño
        let escalaIncrementoMinimo = generarEscalaCompletaHelper(
            puntajeMaximo: 10,
            porcentajeExigencia: 50,
            notaMinima: 1.0,
            notaMaxima: 7.0,
            notaAprobacion: 4.0
        )
        
        XCTAssertFalse(escalaIncrementoMinimo.isEmpty, "Escala con puntaje máximo pequeño debería funcionar")
        
        // Test con rango de notas estrecho
        let escalaRangoEstrecho = generarEscalaCompletaHelper(
            puntajeMaximo: 100,
            porcentajeExigencia: 50,
            notaMinima: 3.5,
            notaMaxima: 4.5,
            notaAprobacion: 4.0
        )
        
        XCTAssertFalse(escalaRangoEstrecho.isEmpty, "Escala con rango estrecho debería funcionar")
        
        let notas = escalaRangoEstrecho.map { $0.nota }
        XCTAssertGreaterThanOrEqual(notas.min() ?? 0, 3.5, "Nota mínima debería respetar límite")
        XCTAssertLessThanOrEqual(notas.max() ?? 0, 4.5, "Nota máxima debería respetar límite")
        
        // Test con exigencia muy alta
        let escalaAltaExigencia = generarEscalaCompletaHelper(
            puntajeMaximo: 100,
            porcentajeExigencia: 95,
            notaMinima: 1.0,
            notaMaxima: 7.0,
            notaAprobacion: 4.0
        )
        
        XCTAssertFalse(escalaAltaExigencia.isEmpty, "Escala con alta exigencia debería funcionar")
    }
    
    // MARK: - Helper Methods
    
    private func generarEscalaCompletaHelper(
        puntajeMaximo: Double,
        porcentajeExigencia: Double,
        notaMinima: Double,
        notaMaxima: Double,
        notaAprobacion: Double
    ) -> [(nota: Double, puntajeMinimo: Double, puntajeMaximo: Double)] {
        let calculadora = NotaCalculadora(
            puntajeMaximo: puntajeMaximo,
            porcentajeExigencia: porcentajeExigencia,
            puntajeObtenido: 0,
            notaMinima: notaMinima,
            notaMaxima: notaMaxima,
            notaAprobacion: notaAprobacion
        )
        
        return calculadora.generarEscalaCompleta()
    }
}
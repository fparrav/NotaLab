//
//  PerformanceTests.swift
//  NotaLabUITests
//
//  Created by Test Suite on 22/8/2025.
//

import XCTest

final class PerformanceTests: XCTestCase {
    
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        let expectation = expectation(description: "Setup app")
        Task { @MainActor in
            let application = XCUIApplication()
            application.launch()
            await MainActor.run {
                self.app = application
            }
            expectation.fulfill()
        }
        wait(for: [expectation], timeout: 10.0)
    }
    
    override func tearDownWithError() throws {
        let expectation = expectation(description: "Teardown app")
        Task { @MainActor in
            await MainActor.run {
                self.app = nil
            }
            expectation.fulfill()
        }
        wait(for: [expectation], timeout: 5.0)
    }
    
    // MARK: - App Launch Performance Tests
    
    func testAppLaunchPerformance() throws {
        // Test del tiempo de inicio de la aplicación
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
    
    func testColdStartPerformance() throws {
        // Test de inicio en frío (primera vez)
        let coldStartApp = XCUIApplication()
        
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            coldStartApp.launch()
            
            // Esperar a que todos los elementos principales estén cargados
            _ = coldStartApp.staticTexts["Generador de Escala de Notas"].waitForExistence(timeout: 10.0)
            _ = coldStartApp.buttons["Generar Escala de Notas"].waitForExistence(timeout: 5.0)
        }
    }
    
    func testWarmStartPerformance() throws {
        // Test de inicio en caliente (app ya en memoria)
        app.terminate()
        
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            app.launch()
            
            // Verificar carga rápida de elementos principales
            _ = app.staticTexts["Generador de Escala de Notas"].waitForExistence(timeout: 3.0)
        }
    }
    
    // MARK: - Scale Generation Performance Tests
    
    func testScaleGenerationPerformance() throws {
        // Test del tiempo de generación de escalas
        configurarParametrosBasicos()
        
        measure(metrics: [XCTClockMetric()]) {
            let generarButton = app.buttons["Generar Escala de Notas"]
            generarButton.tap()
            
            // Medir tiempo hasta que aparezca la escala completa
            _ = app.staticTexts["Escala de Notas Generada"].waitForExistence(timeout: 10.0)
            
            // Cerrar la vista para el siguiente ciclo
            let listoButton = app.buttons["Listo"]
            if listoButton.exists {
                listoButton.tap()
            }
            
            _ = app.staticTexts["Generador de Escala de Notas"].waitForExistence(timeout: 5.0)
        }
    }
    
    func testLargeScaleGenerationPerformance() throws {
        // Test con escalas grandes (puntaje máximo alto, incremento pequeño)
        configurarParametrosExtendidos()
        
        measure(metrics: [XCTClockMetric(), XCTMemoryMetric()]) {
            let generarButton = app.buttons["Generar Escala de Notas"]
            generarButton.tap()
            
            // Medir tiempo y memoria para escala grande
            _ = app.staticTexts["Escala de Notas Generada"].waitForExistence(timeout: 15.0)
            
            // Esperar a que se renderice completamente
            sleep(2)
            
            let listoButton = app.buttons["Listo"]
            if listoButton.exists {
                listoButton.tap()
            }
        }
    }
    
    func testMultipleScaleGenerationsPerformance() throws {
        // Test de múltiples generaciones consecutivas
        let configurations = [
            ("60", "60", "2.0", "6.0", "4.0"),
            ("100", "50", "1.0", "7.0", "4.0"),
            ("150", "30", "0.0", "10.0", "5.0"),
            ("200", "80", "1.5", "5.5", "3.5")
        ]
        
        measure(metrics: [XCTClockMetric()]) {
            for (pMax, exig, nMin, nMax, nAprob) in configurations {
                // Configurar parámetros
                configurarParametros(
                    puntajeMaximo: pMax,
                    exigencia: exig,
                    notaMinima: nMin,
                    notaMaxima: nMax,
                    notaAprobacion: nAprob
                )
                
                // Generar escala
                app.buttons["Generar Escala de Notas"].tap()
                _ = app.staticTexts["Escala de Notas Generada"].waitForExistence(timeout: 10.0)
                
                // Cerrar
                let listoButton = app.buttons["Listo"]
                if listoButton.exists {
                    listoButton.tap()
                }
                _ = app.staticTexts["Generador de Escala de Notas"].waitForExistence(timeout: 3.0)
            }
        }
    }
    
    // MARK: - UI Rendering Performance Tests
    
    func testScrollPerformance() throws {
        // Test de performance de scroll en vista de escala
        configurarParametrosBasicos()
        app.buttons["Generar Escala de Notas"].tap()
        
        _ = app.staticTexts["Escala de Notas Generada"].waitForExistence(timeout: 5.0)
        
        measure(metrics: [XCTClockMetric()]) {
            // Realizar múltiples scrolls para medir performance
            for _ in 0..<10 {
                app.swipeUp()
                usleep(100000) // 0.1 segundos
                app.swipeDown()
                usleep(100000)
            }
        }
    }
    
    func testTableRenderingPerformance() throws {
        // Test de renderizado de tabla con muchos elementos
        configurarParametrosExtendidos()
        app.buttons["Generar Escala de Notas"].tap()
        
        measure(metrics: [XCTClockMetric(), XCTMemoryMetric()]) {
            // Esperar a que se renderice la tabla completa
            _ = app.staticTexts["Escala de Notas Generada"].waitForExistence(timeout: 15.0)
            
            // Scroll completo para forzar renderizado de todos los elementos
            for _ in 0..<5 {
                app.swipeUp()
                usleep(200000) // 0.2 segundos
            }
            
            for _ in 0..<5 {
                app.swipeDown()
                usleep(200000)
            }
        }
    }
    
    // MARK: - Search Performance Tests
    
    func testSearchPerformance() throws {
        // Test de performance de búsqueda en escala
        configurarParametrosBasicos()
        app.buttons["Generar Escala de Notas"].tap()
        
        _ = app.staticTexts["Escala de Notas Generada"].waitForExistence(timeout: 5.0)
        
        let searchField = app.textFields["Buscar por puntaje o nota..."]
        guard searchField.exists else {
            XCTSkip("Campo de búsqueda no disponible")
        }
        
        let searchTerms = ["4.0", "50", "75", "1.0", "7.0", "90", "3.5"]
        
        measure(metrics: [XCTClockMetric()]) {
            for term in searchTerms {
                searchField.tap()
                searchField.clearAndType(term)
                
                // Esperar a que se actualicen los resultados
                usleep(300000) // 0.3 segundos
                
                // Limpiar búsqueda
                let clearButton = app.buttons["xmark.circle.fill"]
                if clearButton.exists {
                    clearButton.tap()
                } else {
                    searchField.clearAndType("")
                }
                
                usleep(100000) // 0.1 segundos
            }
        }
    }
    
    func testLargeDatasetSearchPerformance() throws {
        // Test de búsqueda en dataset grande
        configurarParametrosExtendidos()
        app.buttons["Generar Escala de Notas"].tap()
        
        _ = app.staticTexts["Escala de Notas Generada"].waitForExistence(timeout: 15.0)
        
        let searchField = app.textFields["Buscar por puntaje o nota..."]
        guard searchField.exists else {
            XCTSkip("Campo de búsqueda no disponible")
        }
        
        measure(metrics: [XCTClockMetric(), XCTMemoryMetric()]) {
            // Búsquedas que deberían retornar muchos resultados
            let broadSearchTerms = ["5", "1", "0", "9"]
            
            for term in broadSearchTerms {
                searchField.tap()
                searchField.clearAndType(term)
                
                // Esperar procesamiento de resultados
                sleep(1)
                
                // Limpiar
                let clearButton = app.buttons["xmark.circle.fill"]
                if clearButton.exists {
                    clearButton.tap()
                } else {
                    searchField.clearAndType("")
                }
                
                usleep(200000)
            }
        }
    }
    
    // MARK: - Memory Performance Tests
    
    func testMemoryUsageDuringScaleGeneration() throws {
        // Test de uso de memoria durante generación de escalas
        measure(metrics: [XCTMemoryMetric()]) {
            // Generar múltiples escalas para verificar que no haya memory leaks
            for _ in 0..<5 {
                configurarParametrosBasicos()
                app.buttons["Generar Escala de Notas"].tap()
                
                _ = app.staticTexts["Escala de Notas Generada"].waitForExistence(timeout: 5.0)
                
                let listoButton = app.buttons["Listo"]
                if listoButton.exists {
                    listoButton.tap()
                }
                
                _ = app.staticTexts["Generador de Escala de Notas"].waitForExistence(timeout: 3.0)
            }
        }
    }
    
    func testMemoryLeakPrevention() throws {
        // Test para verificar que no haya memory leaks
        measure(metrics: [XCTMemoryMetric()]) {
            // Ciclo de navegación intensivo
            for i in 0..<10 {
                let puntajeMaximo = String(50 + (i * 10))
                let exigencia = String(40 + (i * 2))
                
                configurarParametros(
                    puntajeMaximo: puntajeMaximo,
                    exigencia: exigencia,
                    notaMinima: "1.0",
                    notaMaxima: "7.0",
                    notaAprobacion: "4.0"
                )
                
                app.buttons["Generar Escala de Notas"].tap()
                _ = app.staticTexts["Escala de Notas Generada"].waitForExistence(timeout: 5.0)
                
                // Realizar algunas interacciones
                app.swipeUp()
                app.swipeDown()
                
                let listoButton = app.buttons["Listo"]
                if listoButton.exists {
                    listoButton.tap()
                }
                
                _ = app.staticTexts["Generador de Escala de Notas"].waitForExistence(timeout: 3.0)
            }
        }
    }
    
    // MARK: - Form Input Performance Tests
    
    func testFormInputPerformance() throws {
        // Test de performance de entrada de datos en formulario
        let inputCombinations = [
            ("100", "50", "1.0", "7.0", "4.0"),
            ("60", "60", "2.0", "6.0", "4.0"),
            ("200", "30", "0.0", "10.0", "5.0"),
            ("150", "80", "1.5", "5.5", "3.5"),
            ("300", "45", "2.5", "8.0", "5.0")
        ]
        
        measure(metrics: [XCTClockMetric()]) {
            for (pMax, exig, nMin, nMax, nAprob) in inputCombinations {
                configurarParametros(
                    puntajeMaximo: pMax,
                    exigencia: exig,
                    notaMinima: nMin,
                    notaMaxima: nMax,
                    notaAprobacion: nAprob
                )
                
                // Simular validación
                usleep(50000) // 0.05 segundos
            }
        }
    }
    
    // MARK: - Profile Management Performance Tests
    
    func testProfileLoadingPerformance() throws {
        // Test de performance de carga de perfiles
        measure(metrics: [XCTClockMetric()]) {
            // Simular interacción con selector de perfiles
            let profileSelector = app.buttons.containing(.staticText, identifier: "Configuración Estándar").firstMatch
            if profileSelector.exists {
                profileSelector.tap()
                
                // Esperar a que aparezcan las opciones
                usleep(500000) // 0.5 segundos
                
                // Seleccionar diferentes perfiles
                let profiles = ["Educación Básica", "Educación Media", "Universidad", "Exigencia Alta"]
                
                for profile in profiles {
                    let profileButton = app.buttons[profile]
                    if profileButton.exists {
                        profileButton.tap()
                        usleep(200000) // 0.2 segundos
                        
                        // Volver al selector
                        if profileSelector.exists {
                            profileSelector.tap()
                            usleep(200000)
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Helper Methods
    
    private func configurarParametrosBasicos() {
        configurarParametros(
            puntajeMaximo: "100",
            exigencia: "50",
            notaMinima: "1.0",
            notaMaxima: "7.0",
            notaAprobacion: "4.0"
        )
    }
    
    private func configurarParametrosExtendidos() {
        // Configuración que genera una escala más grande
        configurarParametros(
            puntajeMaximo: "500",
            exigencia: "30",
            notaMinima: "0.0",
            notaMaxima: "10.0",
            notaAprobacion: "5.0"
        )
    }
    
    private func configurarParametros(
        puntajeMaximo: String,
        exigencia: String,
        notaMinima: String,
        notaMaxima: String,
        notaAprobacion: String
    ) {
        let campos = [
            ("Puntaje Máximo", puntajeMaximo),
            ("Exigencia (%)", exigencia),
            ("Nota Mínima", notaMinima),
            ("Nota Máxima", notaMaxima),
            ("Nota de Aprobación", notaAprobacion)
        ]
        
        for (identifier, value) in campos {
            let field = app.textFields[identifier]
            if field.exists {
                field.tap()
                field.clearAndType(value)
            }
        }
    }
}

// MARK: - XCUIElement Performance Extensions

extension XCUIElement {
    func clearAndType(_ text: String) {
        guard self.exists else { return }
        
        self.tap()
        
        // Método optimizado para performance
        if self.value as? String != nil {
            self.press(forDuration: 1.0)
            let selectAllMenuItem = XCUIApplication().menuItems["Select All"]
            if selectAllMenuItem.exists {
                selectAllMenuItem.tap()
            }
        }
        
        self.typeText(text)
    }
}
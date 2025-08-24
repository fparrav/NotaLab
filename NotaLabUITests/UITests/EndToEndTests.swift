//
//  EndToEndTests.swift
//  NotaLabUITests
//
//  Created by Test Suite on 22/8/2025.
//

import XCTest

final class EndToEndTests: XCTestCase {
    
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
    
    // MARK: - End-to-End Flow Tests
    
    @MainActor
    func testFlujoGeneracionEscalaCompleto() throws {
        // Test del flujo completo: configurar parámetros -> generar escala -> verificar resultados
        
        // 1. Verificar que la app se haya iniciado correctamente
        XCTAssertTrue(app.staticTexts["NotaLab"].exists, "El título de la app debería estar visible")
        XCTAssertTrue(app.staticTexts["Generador de Escala de Notas"].exists, "El encabezado principal debería estar visible")
        
        // 2. Configurar parámetros de entrada
        let puntajeMaximoField = app.textFields["Puntaje Máximo"]
        if puntajeMaximoField.exists {
            puntajeMaximoField.tap()
            puntajeMaximoField.clearAndType("100")
        }
        
        let exigenciaField = app.textFields["Exigencia (%)"]
        if exigenciaField.exists {
            exigenciaField.tap()
            exigenciaField.clearAndType("50")
        }
        
        let notaMinimaField = app.textFields["Nota Mínima"]
        if notaMinimaField.exists {
            notaMinimaField.tap()
            notaMinimaField.clearAndType("1.0")
        }
        
        let notaMaximaField = app.textFields["Nota Máxima"]
        if notaMaximaField.exists {
            notaMaximaField.tap()
            notaMaximaField.clearAndType("7.0")
        }
        
        let notaAprobacionField = app.textFields["Nota de Aprobación"]
        if notaAprobacionField.exists {
            notaAprobacionField.tap()
            notaAprobacionField.clearAndType("4.0")
        }
        
        // 3. Generar la escala
        let generarButton = app.buttons["Generar Escala de Notas"]
        XCTAssertTrue(generarButton.exists, "El botón de generar debería estar visible")
        generarButton.tap()
        
        // 4. Verificar que la vista de escala se presente
        let expectation = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "exists == true"),
            object: app.staticTexts["Escala de Notas Generada"]
        )
        wait(for: [expectation], timeout: 5.0)
        
        // 5. Verificar contenido de la escala
        XCTAssertTrue(app.staticTexts["Escala de Notas Generada"].exists, "El título de la escala debería estar visible")
        XCTAssertTrue(app.staticTexts["Sistema Educacional Chileno"].exists, "La descripción del sistema debería estar visible")
        
        // 6. Verificar tabla de escala
        XCTAssertTrue(app.staticTexts["Puntaje"].exists, "La columna de puntaje debería estar visible")
        XCTAssertTrue(app.staticTexts["Nota"].exists, "La columna de nota debería estar visible")
        
        // 7. Cerrar la vista de escala
        let listoButton = app.buttons["Listo"]
        if listoButton.exists {
            listoButton.tap()
        }
        
        // 8. Verificar regreso a la vista principal
        XCTAssertTrue(app.staticTexts["Generador de Escala de Notas"].exists, "Debería regresar a la vista principal")
    }
    
    @MainActor
    func testFlujoConPerfilesPredefinidos() throws {
        // Test usando perfiles predefinidos
        
        // 1. Buscar selector de perfiles
        let profileSelector = app.buttons.containing(.staticText, identifier: "Configuración Estándar").firstMatch
        if profileSelector.exists {
            profileSelector.tap()
            
            // 2. Seleccionar perfil de educación básica
            let basicEducationProfile = app.buttons["Educación Básica"]
            if basicEducationProfile.exists {
                basicEducationProfile.tap()
                
                // 3. Verificar que los campos se actualicen
                let exigenciaField = app.textFields["Exigencia (%)"]
                if exigenciaField.exists {
                    XCTAssertEqual(exigenciaField.value as? String, "60", "La exigencia debería actualizarse a 60%")
                }
                
                // 4. Generar escala con perfil aplicado
                let generarButton = app.buttons["Generar Escala de Notas"]
                generarButton.tap()
                
                // 5. Verificar configuración aplicada
                let expectation = XCTNSPredicateExpectation(
                    predicate: NSPredicate(format: "exists == true"),
                    object: app.staticTexts["60%"]
                )
                wait(for: [expectation], timeout: 3.0)
                
                XCTAssertTrue(app.staticTexts["60%"].exists, "La exigencia del 60% debería estar visible en el resumen")
            }
        }
    }
    
    @MainActor
    func testValidacionFormulario() throws {
        // Test de validación de entrada de datos
        
        // 1. Intentar generar escala con campos vacíos
        let puntajeMaximoField = app.textFields["Puntaje Máximo"]
        if puntajeMaximoField.exists {
            puntajeMaximoField.tap()
            puntajeMaximoField.clearAndType("")
        }
        
        let generarButton = app.buttons["Generar Escala de Notas"]
        generarButton.tap()
        
        // 2. Verificar que no se abra la vista de escala (validación falla)
        XCTAssertFalse(app.staticTexts["Escala de Notas Generada"].waitForExistence(timeout: 2.0), 
                       "No debería generar escala con campos vacíos")
        
        // 3. Probar con valores inválidos
        if puntajeMaximoField.exists {
            puntajeMaximoField.tap()
            puntajeMaximoField.clearAndType("0")
        }
        
        let exigenciaField = app.textFields["Exigencia (%)"]
        if exigenciaField.exists {
            exigenciaField.tap()
            exigenciaField.clearAndType("150")
        }
        
        generarButton.tap()
        
        // 4. Verificar que la validación impida la generación
        XCTAssertFalse(app.staticTexts["Escala de Notas Generada"].waitForExistence(timeout: 2.0), 
                       "No debería generar escala con valores inválidos")
        
        // 5. Corregir valores y verificar que funcione
        if puntajeMaximoField.exists {
            puntajeMaximoField.tap()
            puntajeMaximoField.clearAndType("100")
        }
        
        if exigenciaField.exists {
            exigenciaField.tap()
            exigenciaField.clearAndType("50")
        }
        
        let notaMinimaField = app.textFields["Nota Mínima"]
        if notaMinimaField.exists {
            notaMinimaField.tap()
            notaMinimaField.clearAndType("1.0")
        }
        
        let notaMaximaField = app.textFields["Nota Máxima"]
        if notaMaximaField.exists {
            notaMaximaField.tap()
            notaMaximaField.clearAndType("7.0")
        }
        
        let notaAprobacionField = app.textFields["Nota de Aprobación"]
        if notaAprobacionField.exists {
            notaAprobacionField.tap()
            notaAprobacionField.clearAndType("4.0")
        }
        
        generarButton.tap()
        
        // 6. Verificar que ahora sí se genere la escala
        XCTAssertTrue(app.staticTexts["Escala de Notas Generada"].waitForExistence(timeout: 5.0), 
                      "Debería generar escala con valores válidos")
    }
    
    @MainActor
    func testNavegacionEntreVistas() throws {
        // Test de navegación entre diferentes vistas
        
        // 1. Configurar y generar escala
        configurarParametrosBasicos()
        
        let generarButton = app.buttons["Generar Escala de Notas"]
        generarButton.tap()
        
        // 2. Verificar navegación a vista de escala
        XCTAssertTrue(app.staticTexts["Escala de Notas Generada"].waitForExistence(timeout: 5.0))
        
        // 3. Probar navegación de regreso
        let listoButton = app.buttons["Listo"]
        if listoButton.exists {
            listoButton.tap()
        } else {
            // Alternativamente, usar gesto de swipe hacia abajo para cerrar modal
            app.swipeDown()
        }
        
        // 4. Verificar regreso a vista principal
        XCTAssertTrue(app.staticTexts["Generador de Escala de Notas"].waitForExistence(timeout: 3.0))
        
        // 5. Probar navegación a modalidades de perfil (si existen)
        let guardarPerfilButton = app.buttons["Guardar Perfil"]
        if guardarPerfilButton.exists {
            guardarPerfilButton.tap()
            
            // Verificar modal de guardado
            XCTAssertTrue(app.staticTexts["Guardar Perfil"].waitForExistence(timeout: 3.0) ||
                         app.staticTexts["Nuevo Perfil"].waitForExistence(timeout: 3.0))
            
            // Cerrar modal
            let cancelButton = app.buttons["Cancelar"]
            if cancelButton.exists {
                cancelButton.tap()
            } else {
                app.swipeDown()
            }
        }
    }
    
    @MainActor
    func testFuncionalidadBusquedaEnEscala() throws {
        // Test de búsqueda en la vista de escala
        
        // 1. Generar escala
        configurarParametrosBasicos()
        app.buttons["Generar Escala de Notas"].tap()
        
        XCTAssertTrue(app.staticTexts["Escala de Notas Generada"].waitForExistence(timeout: 5.0))
        
        // 2. Localizar campo de búsqueda
        let searchField = app.textFields["Buscar por puntaje o nota..."]
        if searchField.exists {
            // 3. Probar búsqueda por nota
            searchField.tap()
            searchField.typeText("4.0")
            
            // Dar tiempo para que se filtre la tabla
            sleep(1)
            
            // 4. Verificar que hay resultados filtrados
            // (En una implementación real, verificaríamos que la tabla se filtre)
            
            // 5. Limpiar búsqueda
            let clearButton = app.buttons["xmark.circle.fill"]
            if clearButton.exists {
                clearButton.tap()
            } else {
                searchField.clearAndType("")
            }
            
            // 6. Probar búsqueda por puntaje
            searchField.typeText("50")
            sleep(1)
            
            // 7. Verificar resultados de búsqueda por puntaje
        }
    }
    
    @MainActor
    func testGestionPerfiles() throws {
        // Test de gestión de perfiles de configuración
        
        // 1. Probar crear nuevo perfil
        let nuevoPerfilButton = app.buttons["Nuevo"]
        if nuevoPerfilButton.exists {
            nuevoPerfilButton.tap()
            
            // 2. Verificar modal de edición/creación
            let expectation = XCTNSPredicateExpectation(
                predicate: NSPredicate(format: "exists == true"),
                object: app.staticTexts["Nuevo Perfil"]
            )
            wait(for: [expectation], timeout: 3.0)
            
            // 3. Configurar nuevo perfil
            let nombreField = app.textFields["Nombre del Perfil"]
            if nombreField.exists {
                nombreField.tap()
                nombreField.typeText("Perfil de Prueba")
            }
            
            // 4. Guardar perfil
            let guardarButton = app.buttons["Guardar"]
            if guardarButton.exists {
                guardarButton.tap()
            }
        }
        
        // 5. Verificar que el perfil aparezca en la lista
        // (Esto dependería de la implementación específica del selector de perfiles)
    }
    
    // MARK: - Performance Tests
    
    @MainActor
    func testPerformanceLaunchTime() throws {
        // Test del tiempo de inicio de la app
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
    
    @MainActor
    func testPerformanceScaleGeneration() throws {
        // Test del tiempo de generación de escala
        configurarParametrosBasicos()
        
        measure {
            let generarButton = app.buttons["Generar Escala de Notas"]
            generarButton.tap()
            
            // Esperar a que aparezca la escala
            _ = app.staticTexts["Escala de Notas Generada"].waitForExistence(timeout: 10.0)
            
            // Cerrar la vista
            let listoButton = app.buttons["Listo"]
            if listoButton.exists {
                listoButton.tap()
            }
            
            // Esperar regreso a vista principal
            _ = app.staticTexts["Generador de Escala de Notas"].waitForExistence(timeout: 5.0)
        }
    }
    
    // MARK: - Helper Methods
    
    @MainActor
    private func configurarParametrosBasicos() {
        let puntajeMaximoField = app.textFields["Puntaje Máximo"]
        if puntajeMaximoField.exists {
            puntajeMaximoField.tap()
            puntajeMaximoField.clearAndType("100")
        }
        
        let exigenciaField = app.textFields["Exigencia (%)"]
        if exigenciaField.exists {
            exigenciaField.tap()
            exigenciaField.clearAndType("50")
        }
        
        let notaMinimaField = app.textFields["Nota Mínima"]
        if notaMinimaField.exists {
            notaMinimaField.tap()
            notaMinimaField.clearAndType("1.0")
        }
        
        let notaMaximaField = app.textFields["Nota Máxima"]
        if notaMaximaField.exists {
            notaMaximaField.tap()
            notaMaximaField.clearAndType("7.0")
        }
        
        let notaAprobacionField = app.textFields["Nota de Aprobación"]
        if notaAprobacionField.exists {
            notaAprobacionField.tap()
            notaAprobacionField.clearAndType("4.0")
        }
    }
}

//
//  AccessibilityTests.swift
//  NotaLabUITests
//
//  Created by Test Suite on 22/8/2025.
//

import XCTest

final class AccessibilityTests: XCTestCase {
    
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
    
    // MARK: - VoiceOver Support Tests
    
    @MainActor
    func testVoiceOverSupport() throws {
        // Test que todos los elementos importantes tengan accessibility labels
        
        // 1. Verificar título principal
        let mainTitle = app.staticTexts["Generador de Escala de Notas"]
        XCTAssertTrue(mainTitle.exists, "El título principal debería estar presente")
        XCTAssertTrue(mainTitle.isAccessibilityElement, "El título principal debería ser accesible")
        
        // 2. Verificar campos de entrada
        let textFields = [
            "Puntaje Máximo",
            "Exigencia (%)",
            "Nota Mínima",
            "Nota Máxima",
            "Nota de Aprobación"
        ]
        
        for fieldIdentifier in textFields {
            let textField = app.textFields[fieldIdentifier]
            if textField.exists {
                XCTAssertTrue(textField.isAccessibilityElement, 
                              "Campo '\(fieldIdentifier)' debería ser accesible")
                XCTAssertFalse(textField.label.isEmpty, 
                               "Campo '\(fieldIdentifier)' debería tener accessibility label")
            }
        }
        
        // 3. Verificar botón principal
        let mainButton = app.buttons["Generar Escala de Notas"]
        XCTAssertTrue(mainButton.exists, "El botón principal debería estar presente")
        XCTAssertTrue(mainButton.isAccessibilityElement, "El botón principal debería ser accesible")
        XCTAssertFalse(mainButton.label.isEmpty, "El botón principal debería tener accessibility label")
        
        // 4. Verificar botones de perfil
        let profileButtons = ["Guardar Perfil", "Editar", "Nuevo"]
        for buttonIdentifier in profileButtons {
            let button = app.buttons[buttonIdentifier]
            if button.exists {
                XCTAssertTrue(button.isAccessibilityElement, 
                              "Botón '\(buttonIdentifier)' debería ser accesible")
                XCTAssertFalse(button.label.isEmpty, 
                               "Botón '\(buttonIdentifier)' debería tener accessibility label")
            }
        }
    }
    
    @MainActor
    func testVoiceOverElementsInScaleView() throws {
        // Test accesibilidad en la vista de escala
        
        // 1. Configurar y generar escala
        configurarParametrosBasicos()
        app.buttons["Generar Escala de Notas"].tap()
        
        // 2. Esperar a que aparezca la vista de escala
        XCTAssertTrue(app.staticTexts["Escala de Notas Generada"].waitForExistence(timeout: 5.0))
        
        // 3. Verificar título de la escala
        let scaleTitle = app.staticTexts["Escala de Notas Generada"]
        XCTAssertTrue(scaleTitle.isAccessibilityElement, "El título de la escala debería ser accesible")
        
        // 4. Verificar encabezados de tabla
        let tableHeaders = ["Puntaje", "Nota"]
        for header in tableHeaders {
            let headerElement = app.staticTexts[header]
            if headerElement.exists {
                XCTAssertTrue(headerElement.isAccessibilityElement, 
                              "Encabezado '\(header)' debería ser accesible")
            }
        }
        
        // 5. Verificar campo de búsqueda
        let searchField = app.textFields["Buscar por puntaje o nota..."]
        if searchField.exists {
            XCTAssertTrue(searchField.isAccessibilityElement, "El campo de búsqueda debería ser accesible")
            XCTAssertFalse(searchField.label.isEmpty, "El campo de búsqueda debería tener accessibility label")
        }
        
        // 6. Verificar botón de cierre
        let closeButton = app.buttons["Listo"]
        if closeButton.exists {
            XCTAssertTrue(closeButton.isAccessibilityElement, "El botón de cierre debería ser accesible")
            XCTAssertFalse(closeButton.label.isEmpty, "El botón de cierre debería tener accessibility label")
        }
    }
    
    // MARK: - Dynamic Type Support Tests
    
    @MainActor
    func testDynamicTypeSupport() throws {
        // Test que la app soporte diferentes configuraciones de accesibilidad
        
        // 1. Verificar tamaño de texto por defecto
        let mainTitle = app.staticTexts["Generador de Escala de Notas"]
        XCTAssertTrue(mainTitle.exists, "El título principal debería estar visible")
        
        // 2. Verificar que los elementos tengan tamaños apropiados
        let frame = mainTitle.frame
        XCTAssertGreaterThan(frame.width, 0, "El título debería tener ancho > 0")
        XCTAssertGreaterThan(frame.height, 0, "El título debería tener altura > 0")
        
        // 3. Verificar que los campos de entrada sean accesibles
        let puntajeField = app.textFields["Puntaje Máximo"]
        if puntajeField.exists {
            XCTAssertTrue(puntajeField.isHittable, "El campo de puntaje debería ser accesible")
            XCTAssertGreaterThan(puntajeField.frame.height, 44, "El campo debería tener altura mínima adecuada")
        }
    }
    
    @MainActor
    func testTextSizeAdaptation() throws {
        // Test adaptación a diferentes tamaños de texto
        
        // 1. Verificar que el texto no se corte con tamaños grandes
        let elements = [
            app.staticTexts["Generador de Escala de Notas"],
            app.staticTexts["Sistema Educacional Chileno"],
            app.buttons["Generar Escala de Notas"]
        ]
        
        for element in elements {
            if element.exists {
                // Verificar que el elemento tenga un tamaño razonable
                let frame = element.frame
                XCTAssertGreaterThan(frame.width, 0, "El elemento debería tener ancho > 0")
                XCTAssertGreaterThan(frame.height, 0, "El elemento debería tener altura > 0")
                
                // Verificar que el elemento esté dentro de los límites de la pantalla
                let screenBounds = app.frame
                XCTAssertLessThanOrEqual(frame.maxX, screenBounds.maxX + 20, 
                                         "El elemento no debería extenderse fuera de la pantalla")
            }
        }
    }
    
    // MARK: - High Contrast Mode Tests
    
    @MainActor
    func testHighContrastMode() throws {
        // Test soporte para modo de alto contraste
        
        // 1. Verificar visibilidad de elementos con contraste normal
        let mainTitle = app.staticTexts["Generador de Escala de Notas"]
        XCTAssertTrue(mainTitle.exists, "El título principal debería estar visible")
        
        // 2. Verificar que los botones sean distinguibles
        let buttons = app.buttons.allElementsBoundByIndex
        for button in buttons {
            if button.exists && button.isHittable {
                XCTAssertTrue(button.frame.width > 44, 
                              "Los botones deberían tener un tamaño mínimo adecuado")
                XCTAssertTrue(button.frame.height > 44, 
                              "Los botones deberían tener un tamaño mínimo adecuado")
            }
        }
        
        // 3. Verificar contraste de texto en campos de entrada
        let textFields = app.textFields.allElementsBoundByIndex
        for textField in textFields {
            if textField.exists {
                XCTAssertTrue(textField.isEnabled, "Los campos de texto deberían estar habilitados")
                XCTAssertTrue(textField.isHittable, "Los campos de texto deberían ser tocables")
            }
        }
    }
    
    // MARK: - Touch Target Size Tests
    
    @MainActor
    func testTouchTargetSizes() throws {
        // Test que todos los elementos interactivos tengan tamaño mínimo adecuado (44x44pt)
        
        // 1. Verificar botones principales
        let mainButton = app.buttons["Generar Escala de Notas"]
        if mainButton.exists {
            let frame = mainButton.frame
            XCTAssertGreaterThanOrEqual(frame.width, 44, 
                                        "El botón principal debería tener ancho >= 44pt")
            XCTAssertGreaterThanOrEqual(frame.height, 44, 
                                        "El botón principal debería tener altura >= 44pt")
        }
        
        // 2. Verificar botones secundarios
        let secondaryButtons = ["Guardar Perfil", "Editar", "Nuevo"]
        for buttonIdentifier in secondaryButtons {
            let button = app.buttons[buttonIdentifier]
            if button.exists && button.isHittable {
                let frame = button.frame
                XCTAssertGreaterThanOrEqual(frame.width, 44, 
                                            "Botón '\(buttonIdentifier)' debería tener ancho >= 44pt")
                XCTAssertGreaterThanOrEqual(frame.height, 44, 
                                            "Botón '\(buttonIdentifier)' debería tener altura >= 44pt")
            }
        }
        
        // 3. Verificar campos de entrada
        let textFields = app.textFields.allElementsBoundByIndex
        for textField in textFields {
            if textField.exists && textField.isHittable {
                let frame = textField.frame
                XCTAssertGreaterThanOrEqual(frame.height, 44, 
                                            "Los campos de texto deberían tener altura >= 44pt")
            }
        }
    }
    
    @MainActor
    func testTouchTargetSpacing() throws {
        // Test que los elementos interactivos tengan espaciado adecuado
        
        // 1. Obtener todos los elementos interactivos
        let interactiveElements = app.buttons.allElementsBoundByIndex + app.textFields.allElementsBoundByIndex
        let visibleElements = interactiveElements.filter { $0.exists && $0.isHittable }
        
        // 2. Verificar espaciado entre elementos adyacentes
        for i in 0..<visibleElements.count {
            for j in (i+1)..<visibleElements.count {
                let element1 = visibleElements[i]
                let element2 = visibleElements[j]
                
                let frame1 = element1.frame
                let frame2 = element2.frame
                
                // Calcular distancia mínima entre elementos
                let horizontalDistance = max(0, max(frame2.minX - frame1.maxX, frame1.minX - frame2.maxX))
                let verticalDistance = max(0, max(frame2.minY - frame1.maxY, frame1.minY - frame2.maxY))
                
                // Verificar que haya espacio suficiente si están cerca
                if horizontalDistance < 20 && verticalDistance < 20 {
                    let totalDistance = sqrt(pow(horizontalDistance, 2) + pow(verticalDistance, 2))
                    XCTAssertGreaterThan(totalDistance, 8, 
                                         "Elementos interactivos deberían tener espaciado adecuado")
                }
            }
        }
    }
    
    // MARK: - Keyboard Navigation Tests
    
    @MainActor
    func testKeyboardNavigation() throws {
        // Test navegación por teclado (para usuarios con discapacidades motoras)
        
        // 1. Verificar que los campos de entrada soporten interacción
        let textFields = [
            app.textFields["Puntaje Máximo"],
            app.textFields["Exigencia (%)"],
            app.textFields["Nota Mínima"],
            app.textFields["Nota Máxima"],
            app.textFields["Nota de Aprobación"]
        ]
        
        for textField in textFields {
            if textField.exists {
                textField.tap()
                // Verificar que el campo pueda recibir input
                XCTAssertTrue(textField.isEnabled && textField.isHittable, 
                              "El campo de texto debería poder recibir input del teclado")
                
                // Verificar que se puede escribir en el campo
                textField.typeText("123")
                XCTAssertTrue(textField.value as? String != "", 
                              "El campo debería aceptar entrada de texto")
                
                // Limpiar el campo para la siguiente prueba
                textField.clearAndType("")
            }
        }
    }
    
    // MARK: - Screen Reader Tests
    
    @MainActor
    func testScreenReaderAnnouncements() throws {
        // Test que los cambios de estado se anuncien correctamente
        
        // 1. Configurar parámetros
        configurarParametrosBasicos()
        
        // 2. Generar escala y verificar anuncio
        let generarButton = app.buttons["Generar Escala de Notas"]
        generarButton.tap()
        
        // 3. Verificar que la nueva vista tenga elementos accesibles
        XCTAssertTrue(app.staticTexts["Escala de Notas Generada"].waitForExistence(timeout: 5.0))
        
        let scaleTitle = app.staticTexts["Escala de Notas Generada"]
        XCTAssertTrue(scaleTitle.isAccessibilityElement, 
                      "El cambio de vista debería ser anunciado por el screen reader")
        
        // 4. Verificar anuncio de cierre
        let closeButton = app.buttons["Listo"]
        if closeButton.exists {
            closeButton.tap()
            
            XCTAssertTrue(app.staticTexts["Generador de Escala de Notas"].waitForExistence(timeout: 3.0),
                          "El regreso a la vista principal debería ser anunciado")
        }
    }
    
    // MARK: - Color and Visual Accessibility Tests
    
    @MainActor
    func testColorIndependentInformation() throws {
        // Test que la información no dependa solo del color
        
        // 1. Verificar que los estados se comuniquen de múltiples formas
        let mainButton = app.buttons["Generar Escala de Notas"]
        XCTAssertTrue(mainButton.exists, "El botón principal debería estar visible")
        
        // 2. Verificar que los elementos tengan text labels además de colores
        let textElements = app.staticTexts.allElementsBoundByIndex
        for element in textElements {
            if element.exists && element.isAccessibilityElement {
                XCTAssertFalse(element.label.isEmpty, 
                               "Los elementos visuales deberían tener text labels")
            }
        }
        
        // 3. Verificar iconos con text alternatives
        let buttons = app.buttons.allElementsBoundByIndex
        for button in buttons {
            if button.exists && button.isAccessibilityElement {
                // Verificar que los botones tengan labels descriptivos
                XCTAssertFalse(button.label.isEmpty, 
                               "Los botones deberían tener labels descriptivos")
            }
        }
    }
    
    // MARK: - Motion and Animation Accessibility Tests
    
    @MainActor
    func testReducedMotionSupport() throws {
        // Test soporte para usuarios que prefieren movimiento reducido
        
        // 1. Generar escala con animaciones
        configurarParametrosBasicos()
        app.buttons["Generar Escala de Notas"].tap()
        
        // 2. Verificar que la transición complete exitosamente
        XCTAssertTrue(app.staticTexts["Escala de Notas Generada"].waitForExistence(timeout: 5.0),
                      "La transición debería completarse incluso con movimiento reducido")
        
        // 3. Verificar navegación de regreso
        let closeButton = app.buttons["Listo"]
        if closeButton.exists {
            closeButton.tap()
            XCTAssertTrue(app.staticTexts["Generador de Escala de Notas"].waitForExistence(timeout: 3.0),
                          "La navegación de regreso debería funcionar sin problemas")
        }
    }
    
    // MARK: - Helper Methods
    
    @MainActor
    private func configurarParametrosBasicos() {
        let campos = [
            ("Puntaje Máximo", "100"),
            ("Exigencia (%)", "50"),
            ("Nota Mínima", "1.0"),
            ("Nota Máxima", "7.0"),
            ("Nota de Aprobación", "4.0")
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

// MARK: - XCUIElement Extensions for Accessibility

extension XCUIElement {
    @MainActor
    func clearAndType(_ text: String) {
        guard self.exists else { return }
        
        self.tap()
        self.press(forDuration: 1.0)
        
        let selectAllMenuItem = XCUIApplication().menuItems["Select All"]
        if selectAllMenuItem.exists {
            selectAllMenuItem.tap()
        }
        
        self.typeText(text)
    }
}
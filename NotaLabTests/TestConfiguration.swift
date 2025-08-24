//
//  TestConfiguration.swift
//  NotaLabTests
//
//  Created by Test Suite on 22/8/2025.
//

import XCTest
@testable import NotaLab

/// Configuración global para todos los tests
class TestConfiguration: NSObject {
    
    /// Configuración que se ejecuta antes de todos los tests
    class func setUp() {
        // Configurar timeouts por defecto
        UserDefaults.standard.set(["es"], forKey: "AppleLanguages")
        UserDefaults.standard.set("ES", forKey: "AppleLocale")
        UserDefaults.standard.synchronize()
        
        print("🧪 Test Configuration: Configuración global de tests completada")
    }
    
    /// Configuración que se ejecuta después de todos los tests
    class func tearDown() {
        // Limpiar configuraciones de test
        UserDefaults.standard.removeObject(forKey: "AppleLanguages")
        UserDefaults.standard.removeObject(forKey: "AppleLocale")
        UserDefaults.standard.synchronize()
        
        print("🧪 Test Configuration: Limpieza global de tests completada")
    }
}

// MARK: - Test Base Classes

/// Clase base para tests unitarios
class NotaLabUnitTestCase: XCTestCase {
    
    override func setUp() {
        super.setUp()
        print("🔧 Setup: \(type(of: self)) - \(self.name)")
    }
    
    override func tearDown() {
        print("🔚 Teardown: \(type(of: self)) - \(self.name)")
        super.tearDown()
    }
    
    /// Helper para crear configuraciones de prueba
    func createTestConfiguration(
        name: String = "Test Config",
        puntajeMaximo: Double = 100,
        porcentajeExigencia: Double = 50,
        notaMinima: Double = 1.0,
        notaMaxima: Double = 7.0,
        notaAprobacion: Double = 4.0
    ) -> ConfigurationProfile {
        return ConfigurationProfile(
            name: name,
            puntajeMaximo: puntajeMaximo,
            porcentajeExigencia: porcentajeExigencia,
            notaMinima: notaMinima,
            notaMaxima: notaMaxima,
            notaAprobacion: notaAprobacion,
            incremento: 0.1,
            ordenAscendente: true
        )
    }
    
    /// Helper para crear calculadora de prueba
    func createTestCalculadora(
        puntajeMaximo: Double = 100,
        porcentajeExigencia: Double = 50,
        puntajeObtenido: Double = 0,
        notaMinima: Double = 1.0,
        notaMaxima: Double = 7.0,
        notaAprobacion: Double = 4.0
    ) -> NotaCalculadora {
        return NotaCalculadora(
            puntajeMaximo: puntajeMaximo,
            porcentajeExigencia: porcentajeExigencia,
            puntajeObtenido: puntajeObtenido,
            notaMinima: notaMinima,
            notaMaxima: notaMaxima,
            notaAprobacion: notaAprobacion
        )
    }
}

/// Clase base para tests de integración
class NotaLabIntegrationTestCase: XCTestCase {
    
    override func setUp() {
        super.setUp()
        print("🔗 Integration Setup: \(type(of: self)) - \(self.name)")
    }
    
    override func tearDown() {
        print("🔗 Integration Teardown: \(type(of: self)) - \(self.name)")
        super.tearDown()
    }
}

/// Clase base para tests de UI
class NotaLabUITestCase: XCTestCase {
    
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        try super.setUpWithError()
        
        continueAfterFailure = false
        
        app = XCUIApplication()
        
        // Configurar argumentos de lanzamiento para tests
        app.launchArguments = ["--testing"]
        app.launchEnvironment = [
            "TESTING_MODE": "true",
            "DISABLE_ANIMATIONS": "true"
        ]
        
        app.launch()
        
        print("📱 UI Setup: \(type(of: self)) - \(self.name)")
    }
    
    override func tearDownWithError() throws {
        print("📱 UI Teardown: \(type(of: self)) - \(self.name)")
        
        app?.terminate()
        app = nil
        
        try super.tearDownWithError()
    }
    
    /// Helper para capturar screenshots en caso de fallo
    func captureScreenshotOnFailure(file: StaticString = #file, line: UInt = #line) {
        if let app = app {
            let screenshot = app.screenshot()
            let attachment = XCTAttachment(screenshot: screenshot)
            attachment.name = "Screenshot at failure"
            attachment.lifetime = .keepAlways
            add(attachment)
        }
    }
}

// MARK: - Global Test Extensions

extension XCTestCase {
    
    /// Helper para ejecutar pruebas con timeout personalizado
    func executeWithTimeout<T>(
        _ timeout: TimeInterval = 5.0,
        operation: @escaping () throws -> T
    ) throws -> T {
        var result: Result<T, Error>?
        
        let expectation = self.expectation(description: "Operation completion")
        
        DispatchQueue.global().async {
            do {
                let value = try operation()
                result = .success(value)
            } catch {
                result = .failure(error)
            }
            expectation.fulfill()
        }
        
        waitForExpectations(timeout: timeout)
        
        switch result {
        case .success(let value):
            return value
        case .failure(let error):
            throw error
        case .none:
            throw TestError.timeout
        }
    }
    
    /// Helper para verificar performance con métricas personalizadas
    func measurePerformance<T>(
        description: String = "Performance Test",
        metrics: [XCTMetric] = [XCTClockMetric()],
        operation: @escaping () throws -> T
    ) rethrows {
        measure(metrics: metrics) {
            do {
                _ = try operation()
            } catch {
                XCTFail("Performance test failed with error: \(error)")
            }
        }
    }
    
    /// Helper para verificar que una operación no cause memory leaks
    func measureMemoryUsage<T>(
        operation: @escaping () throws -> T
    ) rethrows {
        measure(metrics: [XCTMemoryMetric()]) {
            do {
                _ = try operation()
            } catch {
                XCTFail("Memory test failed with error: \(error)")
            }
        }
    }
}

// MARK: - Test Errors

enum TestError: Error, LocalizedError {
    case timeout
    case invalidConfiguration
    case unexpectedResult
    case networkError
    
    var errorDescription: String? {
        switch self {
        case .timeout:
            return "Test operation timed out"
        case .invalidConfiguration:
            return "Invalid test configuration"
        case .unexpectedResult:
            return "Unexpected test result"
        case .networkError:
            return "Network error during test"
        }
    }
}

// MARK: - Test Matchers

/// Matchers personalizados para tests más expresivos
struct TestMatchers {
    
    /// Verifica que una nota esté en el rango válido del sistema chileno
    static func isValidChileanGrade(_ nota: Double) -> Bool {
        return nota >= 1.0 && nota <= 7.0
    }
    
    /// Verifica que un puntaje esté en rango válido
    static func isValidScore(_ puntaje: Double, maximum: Double) -> Bool {
        return puntaje >= 0.0 && puntaje <= maximum
    }
    
    /// Verifica que un porcentaje esté en rango válido
    static func isValidPercentage(_ porcentaje: Double) -> Bool {
        return porcentaje >= 0.0 && porcentaje <= 100.0
    }
    
    /// Verifica que una escala esté ordenada correctamente
    static func isOrderedScale(_ escala: [(nota: Double, puntajeMinimo: Double, puntajeMaximo: Double)], ascending: Bool) -> Bool {
        guard escala.count > 1 else { return true }
        
        for i in 0..<(escala.count - 1) {
            let current = escala[i].nota
            let next = escala[i + 1].nota
            
            if ascending && current > next {
                return false
            } else if !ascending && current < next {
                return false
            }
        }
        
        return true
    }
}

// MARK: - Test Data Generators

/// Generadores de datos para tests
struct TestDataGenerator {
    
    /// Genera configuraciones aleatorias válidas
    static func randomValidConfigurations(count: Int) -> [ConfigurationProfile] {
        return (0..<count).map { index in
            ConfigurationProfile(
                name: "Random Config \(index)",
                puntajeMaximo: Double.random(in: 50...200),
                porcentajeExigencia: Double.random(in: 30...80),
                notaMinima: Double.random(in: 1.0...2.0),
                notaMaxima: Double.random(in: 6.0...7.0),
                notaAprobacion: Double.random(in: 3.5...4.5),
                incremento: [0.1, 0.2, 0.5].randomElement() ?? 0.1,
                ordenAscendente: Bool.random()
            )
        }
    }
    
    /// Genera casos de test para cálculos
    static func testCalculationCases() -> [(puntaje: Double, exigencia: Double, notaEsperada: Double)] {
        return [
            (0.0, 50.0, 1.0),
            (25.0, 50.0, 2.5),
            (50.0, 50.0, 4.0),
            (75.0, 50.0, 5.5),
            (100.0, 50.0, 7.0),
            (60.0, 60.0, 4.0),
            (80.0, 80.0, 4.0)
        ]
    }
}

// MARK: - Test Reporting

/// Utilidades para reportes de tests
struct TestReporter {
    
    /// Log estructurado para tests
    static func log(_ message: String, category: LogCategory = .info, file: String = #file, function: String = #function, line: Int = #line) {
        let fileName = (file as NSString).lastPathComponent
        let timestamp = DateFormatter.testTimestamp.string(from: Date())
        
        print("\(timestamp) [\(category.rawValue)] \(fileName):\(line) \(function) - \(message)")
    }
    
    enum LogCategory: String {
        case info = "INFO"
        case warning = "WARN"
        case error = "ERROR"
        case debug = "DEBUG"
        case performance = "PERF"
    }
}

// MARK: - Extensions

extension DateFormatter {
    static let testTimestamp: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss.SSS"
        return formatter
    }()
}

extension XCUIApplication {
    static var shared: XCUIApplication = XCUIApplication()
}
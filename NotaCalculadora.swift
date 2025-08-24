//
//  NotaCalculadora.swift
//  NotaLab
//
//  Created by Felipe on 19/8/2025.
//

import Foundation

struct NotaCalculadora {
    let puntajeMaximo: Double
    let porcentajeExigencia: Double
    let puntajeObtenido: Double
    let notaMinima: Double
    let notaMaxima: Double
    let notaAprobacion: Double
    
    init(puntajeMaximo: Double = 100.0, porcentajeExigencia: Double = 50.0, puntajeObtenido: Double = 0.0, notaMinima: Double = 1.0, notaMaxima: Double = 7.0, notaAprobacion: Double = 4.0) {
        self.puntajeMaximo = puntajeMaximo
        self.porcentajeExigencia = porcentajeExigencia
        self.puntajeObtenido = puntajeObtenido
        self.notaMinima = notaMinima
        self.notaMaxima = notaMaxima
        self.notaAprobacion = notaAprobacion
    }
    
    /// Calcula la nota según el sistema de escalas chileno
    func calcularNota() -> Double {
        // Validar entradas
        guard puntajeMaximo > 0 else { return notaMinima }
        guard puntajeObtenido >= 0 else { return notaMinima }
        guard puntajeObtenido <= puntajeMaximo else { return notaMaxima }
        
        // Calcular el umbral de aprobación (exigencia)
        let umbralAprobacion = puntajeMaximo * (porcentajeExigencia / 100.0)
        
        // Calcular nota usando el algoritmo del sistema chileno
        let nota = calcularNotaSegunAlgoritmo()
        
        // Asegurar que la nota esté dentro de los límites
        return max(notaMinima, min(notaMaxima, nota))
    }
    
    /// Algoritmo principal de cálculo según el sistema chileno
    private func calcularNotaSegunAlgoritmo() -> Double {
        // Calcular el umbral de aprobación
        let umbralAprobacion = puntajeMaximo * (porcentajeExigencia / 100.0)
        
        // Si el puntaje obtenido es menor o igual al umbral de aprobación
        if puntajeObtenido <= umbralAprobacion {
            // Fórmula para el tramo de aprobación (de notaMinima a notaAprobacion)
            let nota = notaMinima + 
                      ((puntajeObtenido / umbralAprobacion) * (notaAprobacion - notaMinima))
            return nota
        } else {
            // Fórmula para el tramo de aprobación (de notaAprobacion a notaMaxima)
            let nota = notaAprobacion + 
                      (((puntajeObtenido - umbralAprobacion) / (puntajeMaximo - umbralAprobacion)) * 
                       (notaMaxima - notaAprobacion))
            return nota
        }
    }
    
    /// Aproximación decimal según método chileno (redondear hacia arriba cuando la centésima es >= 5)
    func calcularNotaRedondeada() -> Double {
        let notaSinRedondear = calcularNota()
        return redondearSegunMetodoChileno(notaSinRedondear)
    }
    
    /// Método de redondeo específico para el sistema chileno
    private func redondearSegunMetodoChileno(_ nota: Double) -> Double {
        // Convertir a string con 4 decimales para poder acceder a la centésima
        let notaString = String(format: "%.4f", nota)
        
        // Extraer la parte decimal y verificar la centésima
        if let decimalPart = notaString.split(separator: ".").last {
            // Si hay más de 4 decimales, verificar la centésima (3ª posición después del punto)
            if decimalPart.count >= 3 {
                let centesima = Int(String(decimalPart.dropFirst(2).first ?? "0")) ?? 0
                
                // Si la centésima es >= 5, redondear hacia arriba
                if centesima >= 5 {
                    // Redondear hacia arriba usando el método chileno
                    return Double(String(format: "%.1f", nota + 0.05)) ?? nota
                }
            }
        }
        
        // Redondear a 1 decimal (método estándar)
        return Double(String(format: "%.1f", nota)) ?? nota
    }
    
    /// Genera la escala completa de notas según el sistema chileno
    func generarEscalaCompleta() -> [(nota: Double, puntajeMinimo: Double, puntajeMaximo: Double)] {
        // Calcular el umbral de aprobación
        let umbralAprobacion = puntajeMaximo * (porcentajeExigencia / 100.0)
        
        // Generar la escala completa de notas (notaMinima a notaMaxima)
        var escalas: [(nota: Double, puntajeMinimo: Double, puntajeMaximo: Double)] = []
        
        // Generar escalas con paso de 0.1 para mayor precisión
        for nota in stride(from: notaMinima, through: notaMaxima, by: 0.1) {
            let puntajeMinimo = calcularPuntajeMinimoParaNota(nota, umbralAprobacion: umbralAprobacion)
            let puntajeMaximo = calcularPuntajeMaximoParaNota(nota, umbralAprobacion: umbralAprobacion)
            
            escalas.append((nota: nota, puntajeMinimo: puntajeMinimo, puntajeMaximo: puntajeMaximo))
        }
        
        return escalas
    }
    
    /// Calcula el puntaje mínimo necesario para una nota específica
    private func calcularPuntajeMinimoParaNota(_ nota: Double, umbralAprobacion: Double) -> Double {
        // Para notas menores a notaAprobacion (tramo inferior)
        if nota < notaAprobacion {
            // Fórmula inversa para calcular puntaje mínimo
            let puntajeMin = (nota - notaMinima) / (notaAprobacion - notaMinima) * umbralAprobacion
            return puntajeMin
        } else {
            // Para notas mayores o iguales a notaAprobacion (tramo superior)
            let puntajeMin = umbralAprobacion + ((nota - notaAprobacion) / (notaMaxima - notaAprobacion)) * (puntajeMaximo - umbralAprobacion)
            return puntajeMin
        }
    }
    
    /// Calcula el puntaje máximo necesario para una nota específica
    private func calcularPuntajeMaximoParaNota(_ nota: Double, umbralAprobacion: Double) -> Double {
        // Para notas menores a notaAprobacion (tramo inferior)
        if nota < notaAprobacion {
            // Fórmula inversa para calcular puntaje máximo
            let puntajeMax = (nota - notaMinima) / (notaAprobacion - notaMinima) * umbralAprobacion
            return puntajeMax
        } else {
            // Para notas mayores o iguales a notaAprobacion (tramo superior)
            let puntajeMax = umbralAprobacion + ((nota - notaAprobacion) / (notaMaxima - notaAprobacion)) * (puntajeMaximo - umbralAprobacion)
            return puntajeMax
        }
    }
}

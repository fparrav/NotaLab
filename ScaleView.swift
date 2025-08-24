//
//  ScaleView.swift
//  NotaLab
//
//  Created by Felipe on 20/8/2025.
//  Modernized on 22/8/2025 - Modern UI with Glass Effects
//

import SwiftUI

struct ScaleView: View {
    let puntajeMaximo: Double
    let porcentajeExigencia: Double
    let notaMinima: Double
    let notaMaxima: Double
    let notaAprobacion: Double
    let incremento: Double
    let ordenAscendente: Bool
    
    @Environment(\.dismiss) private var dismiss
    @State private var isExporting: Bool = false
    @State private var searchText: String = ""
    @State private var showingShareSheet: Bool = false
    
    init(puntajeMaximo: Double, porcentajeExigencia: Double, notaMinima: Double, notaMaxima: Double, notaAprobacion: Double, incremento: Double, ordenAscendente: Bool) {
        self.puntajeMaximo = puntajeMaximo
        self.porcentajeExigencia = porcentajeExigencia
        self.notaMinima = notaMinima
        self.notaMaxima = notaMaxima
        self.notaAprobacion = notaAprobacion
        self.incremento = incremento
        self.ordenAscendente = ordenAscendente
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background Gradient
                LinearGradient(
                    colors: [Color.surfacePrimary, Color.surfaceSecondary],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    LazyVStack(spacing: 20) {
                        headerSection
                        configurationSummarySection
                        searchSection
                        scaleTableSection
                        exportSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                }
            }
            .navigationTitle("Escala de Notas")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Listo") {
                        dismiss()
                    }
                    .foregroundColor(Color.primaryBlue)
                    .font(.system(size: 16, weight: .medium))
                }
            }
        }
    }
    
    // MARK: - View Sections
    
    private var headerSection: some View {
        GlassCard {
            VStack(spacing: 12) {
                Text("Escala de Notas Generada")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(Color.textPrimary)
                
                Text("Sistema Educacional Chileno")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color.textSecondary)
                
                HStack(spacing: 16) {
                    VStack {
                        Text("\(generarEscalaCompleta().count)")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(Color.primaryBlue)
                        Text("Escalones")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Color.textSecondary)
                    }
                    
                    Rectangle()
                        .fill(Color.textSecondary.opacity(0.3))
                        .frame(width: 1, height: 30)
                    
                    VStack {
                        Text(String(format: "%.2f", incremento))
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(Color.tertiaryMint)
                        Text("Incremento")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Color.textSecondary)
                    }
                    
                    Rectangle()
                        .fill(Color.textSecondary.opacity(0.3))
                        .frame(width: 1, height: 30)
                    
                    VStack {
                        Text(String(format: "%.0f", porcentajeExigencia) + "%")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(Color.secondaryLavender)
                        Text("Exigencia")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Color.textSecondary)
                    }
                }
            }
        }
    }
    
    private var configurationSummarySection: some View {
        GlassCard {
            VStack(spacing: 16) {
                SectionHeader("Configuración Aplicada")
                
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                    ConfigSummaryCard(
                        title: "Puntaje Máximo",
                        value: String(format: "%.0f", puntajeMaximo),
                        color: Color.primaryBlue
                    )
                    
                    ConfigSummaryCard(
                        title: "Exigencia",
                        value: String(format: "%.0f", porcentajeExigencia) + "%",
                        color: Color.secondaryLavender
                    )
                    
                    ConfigSummaryCard(
                        title: "Rango de Notas",
                        value: String(format: "%.1f", notaMinima) + " - " + String(format: "%.1f", notaMaxima),
                        color: Color.tertiaryMint
                    )
                    
                    ConfigSummaryCard(
                        title: "Nota Aprobación",
                        value: String(format: "%.1f", notaAprobacion),
                        color: Color.profileActive
                    )
                }
            }
        }
    }
    
    private var searchSection: some View {
        GlassCard(padding: 16) {
            HStack(spacing: 12) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color.textSecondary)
                
                TextField("Buscar por puntaje o nota...", text: $searchText)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(Color.textPrimary)
                
                if !searchText.isEmpty {
                    Button(action: { searchText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Color.textSecondary)
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.surfaceSecondary)
            )
        }
    }
    
    private var scaleTableSection: some View {
        GlassCard {
            VStack(spacing: 16) {
                SectionHeader("Escala Completa de Notas")
                
                // Table Header
                HStack {
                    Text("Puntaje")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color.textPrimary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Text("Nota")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color.textPrimary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Text("Estado")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color.textPrimary)
                        .frame(maxWidth: .infinity, alignment: .center)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.primaryBlue.opacity(0.1))
                )
                
                // Table Content
                ScrollView {
                    LazyVStack(spacing: 4) {
                        ForEach(filteredScaleItems, id: \.id) { item in
                            ScaleTableRow(
                                puntaje: item.puntaje,
                                nota: item.nota,
                                isApproved: item.nota >= notaAprobacion
                            )
                        }
                    }
                }
                .frame(maxHeight: 400)
            }
        }
    }
    
    private var exportSection: some View {
        GlassCard {
            VStack(spacing: 16) {
                SectionHeader("Exportar y Compartir", subtitle: "Guarda o comparte esta escala de notas")
                
                HStack(spacing: 12) {
                    ModernButton(
                        title: "Compartir",
                        action: shareScale,
                        style: .primary,
                        size: .regular
                    )
                    
                    ModernButton(
                        title: "Copiar",
                        action: copyScaleToClipboard,
                        style: .secondary,
                        size: .regular
                    )
                    
                    ModernButton(
                        title: "Exportar",
                        action: exportScale,
                        style: .tertiary,
                        size: .regular,
                        isLoading: isExporting
                    )
                }
            }
        }
    }
    
    // MARK: - Computed Properties
    
    private var filteredScaleItems: [EscalaCompleta] {
        let allItems = generarEscalaCompleta()
        
        guard !searchText.isEmpty else { return allItems }
        
        return allItems.filter { item in
            String(format: "%.1f", item.puntaje).contains(searchText) ||
            String(format: "%.1f", item.nota).contains(searchText)
        }
    }
    
    // MARK: - Functions
    
    private func generarEscalaCompleta() -> [EscalaCompleta] {
        var items: [EscalaCompleta] = []
        
        // Generate scale from 0 to maximum score with specified increment
        var puntaje = 0.0
        while puntaje <= puntajeMaximo {
            let nota = calcularNotaParaPuntaje(puntaje)
            items.append(EscalaCompleta(puntaje: puntaje, nota: nota))
            puntaje += incremento
        }
        
        // Ensure maximum score is included
        if items.last?.puntaje != puntajeMaximo {
            let nota = calcularNotaParaPuntaje(puntajeMaximo)
            items.append(EscalaCompleta(puntaje: puntajeMaximo, nota: nota))
        }
        
        // Sort based on user preference
        if ordenAscendente {
            return items.sorted { $0.puntaje < $1.puntaje }
        } else {
            return items.sorted { $0.puntaje > $1.puntaje }
        }
    }
    
    private func shareScale() {
        let scaleText = generateScaleText()
        let activityVC = UIActivityViewController(activityItems: [scaleText], applicationActivities: nil)
        
        // Get the root view controller
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first {
            window.rootViewController?.present(activityVC, animated: true)
        }
    }
    
    private func copyScaleToClipboard() {
        let scaleText = generateScaleText()
        UIPasteboard.general.string = scaleText
        
        // Add haptic feedback
        let feedbackGenerator = UINotificationFeedbackGenerator()
        feedbackGenerator.notificationOccurred(.success)
    }
    
    private func exportScale() {
        isExporting = true
        
        // Simulate export process
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            isExporting = false
            
            // Add haptic feedback
            let feedbackGenerator = UINotificationFeedbackGenerator()
            feedbackGenerator.notificationOccurred(.success)
        }
    }
    
    private func generateScaleText() -> String {
        var text = "ESCALA DE NOTAS - SISTEMA CHILENO\n"
        text += "=========================================\n\n"
        text += "Configuración:\n"
        text += "- Puntaje Máximo: \(String(format: "%.0f", puntajeMaximo))\n"
        text += "- Exigencia: \(String(format: "%.0f", porcentajeExigencia))%\n"
        text += "- Rango de Notas: \(String(format: "%.1f", notaMinima)) - \(String(format: "%.1f", notaMaxima))\n"
        text += "- Nota Aprobación: \(String(format: "%.1f", notaAprobacion))\n"
        text += "- Incremento: \(String(format: "%.2f", incremento))\n\n"
        text += "Escala:\n"
        text += "Puntaje\tNota\tEstado\n"
        text += "------------------------\n"
        
        for item in generarEscalaCompleta() {
            let estado = item.nota >= notaAprobacion ? "Aprobado" : "Reprobado"
            text += "\(String(format: "%.1f", item.puntaje))\t\(String(format: "%.1f", item.nota))\t\(estado)\n"
        }
        
        text += "\n\nGenerado con NotaLab\n"
        text += "felipe@example.com"
        
        return text
    }
    
    private func calcularNotaParaPuntaje(_ puntaje: Double) -> Double {
        // Calculate the approval threshold
        let umbralAprobacion = puntajeMaximo * (porcentajeExigencia / 100.0)
        
        let nota: Double
        
        if puntaje <= umbralAprobacion {
            // Lower segment (notaMinima to notaAprobacion)
            let proporcion = puntaje / umbralAprobacion
            nota = notaMinima + (proporcion * (notaAprobacion - notaMinima))
        } else {
            // Upper segment (notaAprobacion to notaMaxima)
            let proporcion = (puntaje - umbralAprobacion) / (puntajeMaximo - umbralAprobacion)
            nota = notaAprobacion + (proporcion * (notaMaxima - notaAprobacion))
        }
        
        // Apply Chilean rounding method
        return redondearSegunMetodoChileno(nota)
    }
    
    private func redondearSegunMetodoChileno(_ nota: Double) -> Double {
        // Round to 1 decimal place using Chilean method
        let notaString = String(format: "%.4f", nota)
        
        if let decimalPart = notaString.split(separator: ".").last {
            if decimalPart.count >= 3 {
                let centesima = Int(String(decimalPart.dropFirst(2).first ?? "0")) ?? 0
                
                if centesima >= 5 {
                    return Double(String(format: "%.1f", nota + 0.05)) ?? nota
                }
            }
        }
        
        return Double(String(format: "%.1f", nota)) ?? nota
    }
}

// MARK: - Supporting Components

struct ConfigSummaryCard: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(Color.textSecondary)
                .multilineTextAlignment(.center)
            
            Text(value)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(color)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 8)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(color.opacity(0.1))
        )
    }
}

struct ScaleTableRow: View {
    let puntaje: Double
    let nota: Double
    let isApproved: Bool
    
    var body: some View {
        HStack {
            Text(String(format: "%.1f", puntaje))
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(Color.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            Text(String(format: "%.1f", nota))
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(isApproved ? Color.successGreen : Color.errorRed)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack(spacing: 4) {
                Circle()
                    .fill(isApproved ? Color.successGreen : Color.errorRed)
                    .frame(width: 6, height: 6)
                
                Text(isApproved ? "Aprobado" : "Reprobado")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(isApproved ? Color.successGreen : Color.errorRed)
            }
            .frame(maxWidth: .infinity, alignment: .center)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 6)
                .fill(
                    isApproved ? 
                    Color.successGreen.opacity(0.05) : 
                    Color.errorRed.opacity(0.05)
                )
        )
    }
}

struct EscalaCompleta: Identifiable {
    let id = UUID()
    let puntaje: Double
    let nota: Double
}

struct ScaleView_Previews: PreviewProvider {
    static var previews: some View {
        ScaleView(
            puntajeMaximo: 100.0,
            porcentajeExigencia: 50.0,
            notaMinima: 1.0,
            notaMaxima: 7.0,
            notaAprobacion: 4.0,
            incremento: 0.1,
            ordenAscendente: true
        )
    }
}
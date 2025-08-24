//
//  ModernUIComponents.swift
//  NotaLab
//
//  Created by Felipe on 22/8/2025.
//

import SwiftUI

// MARK: - Color System

extension Color {
    /// Colores principales
    static let primaryBlue = Color(red: 0.42, green: 0.62, blue: 1.0) // #6B9EFF
    static let secondaryLavender = Color(red: 0.66, green: 0.66, blue: 1.0) // #A8A8FF
    static let tertiaryMint = Color(red: 0.56, green: 1.0, blue: 0.66) // #8EFFA8
    
    /// Colores neutros
    static let surfacePrimary = Color(red: 0.996, green: 0.996, blue: 0.996) // #FEFEFE
    static let surfaceSecondary = Color(red: 0.973, green: 0.976, blue: 0.980) // #F8F9FA
    static let blurBackground = Color.white.opacity(0.8)
    static let textPrimary = Color(red: 0.176, green: 0.216, blue: 0.282) // #2D3748
    static let textSecondary = Color(red: 0.443, green: 0.502, blue: 0.588) // #718096
    
    /// Colores de perfil
    static let profileActive = Color(red: 1.0, green: 0.843, blue: 0.0) // #FFD700
    static let profileSaved = Color(red: 0.890, green: 0.949, blue: 0.992) // #E3F2FD
    
    /// Colores de estado
    static let successGreen = Color(red: 0.298, green: 0.686, blue: 0.314) // #4CAF50
    static let errorRed = Color(red: 0.937, green: 0.325, blue: 0.314) // #EF5350
    static let warningOrange = Color(red: 1.0, green: 0.596, blue: 0.0) // #FF9800
}

// MARK: - Modern Glass Card

struct GlassCard<Content: View>: View {
    let content: Content
    var padding: CGFloat = 20
    var cornerRadius: CGFloat = 16
    
    init(padding: CGFloat = 20, cornerRadius: CGFloat = 16, @ViewBuilder content: () -> Content) {
        self.content = content()
        self.padding = padding
        self.cornerRadius = cornerRadius
    }
    
    var body: some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .stroke(Color.white.opacity(0.2), lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(0.1), radius: 20, x: 0, y: 2)
            )
    }
}

// MARK: - Modern Button

struct ModernButton: View {
    let title: String
    let action: () -> Void
    var style: ButtonStyle = .primary
    var size: ButtonSize = .regular
    var isLoading: Bool = false
    var isDisabled: Bool = false
    
    enum ButtonStyle {
        case primary, secondary, tertiary, destructive
        
        var colors: (background: Color, foreground: Color) {
            switch self {
            case .primary:
                return (Color.primaryBlue, Color.white)
            case .secondary:
                return (Color.secondaryLavender, Color.white)
            case .tertiary:
                return (Color.clear, Color.primaryBlue)
            case .destructive:
                return (Color.errorRed, Color.white)
            }
        }
    }
    
    enum ButtonSize {
        case small, regular, large
        
        var dimensions: (height: CGFloat, fontSize: CGFloat) {
            switch self {
            case .small:
                return (40, 14)
            case .regular:
                return (50, 16)
            case .large:
                return (56, 18)
            }
        }
    }
    
    var body: some View {
        Button(action: action) {
            HStack {
                if isLoading {
                    ProgressView()
                        .scaleEffect(0.8)
                        .foregroundColor(style.colors.foreground)
                } else {
                    Text(title)
                        .font(.system(size: style == .tertiary ? size.dimensions.fontSize : size.dimensions.fontSize, weight: .medium))
                        .foregroundColor(isDisabled ? Color.textSecondary : style.colors.foreground)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: size.dimensions.height)
            .background(
                Group {
                    if style == .tertiary {
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isDisabled ? Color.textSecondary : Color.primaryBlue, lineWidth: 1.5)
                    } else {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(
                                LinearGradient(
                                    colors: isDisabled ? [Color.textSecondary] : [style.colors.background, style.colors.background.opacity(0.8)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .shadow(color: Color.black.opacity(isDisabled ? 0.05 : 0.15), radius: isDisabled ? 5 : 20, x: 0, y: isDisabled ? 1 : 4)
                    }
                }
            )
        }
        .disabled(isDisabled || isLoading)
        .scaleEffect(isDisabled ? 0.98 : 1.0)
        .animation(.easeInOut(duration: 0.2), value: isDisabled)
    }
}

// MARK: - Modern Text Field

struct ModernTextField: View {
    let title: String
    @Binding var text: String
    var placeholder: String = ""
    var keyboardType: UIKeyboardType = .default
    var isSecure: Bool = false
    var validation: ValidationState = .none
    var helpText: String? = nil
    
    @FocusState private var isFocused: Bool
    
    enum ValidationState {
        case none, valid, invalid
        
        var color: Color {
            switch self {
            case .none: return Color.clear
            case .valid: return Color.successGreen
            case .invalid: return Color.errorRed
            }
        }
        
        var icon: String? {
            switch self {
            case .none: return nil
            case .valid: return "checkmark.circle.fill"
            case .invalid: return "exclamationmark.circle.fill"
            }
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(Color.textPrimary)
            
            HStack {
                Group {
                    if isSecure {
                        SecureField(placeholder, text: $text)
                    } else {
                        TextField(placeholder, text: $text)
                    }
                }
                .font(.system(size: 16, weight: .regular))
                .foregroundColor(Color.textPrimary)
                .keyboardType(keyboardType)
                .focused($isFocused)
                
                if let icon = validation.icon {
                    Image(systemName: icon)
                        .foregroundColor(validation.color)
                        .font(.system(size: 16, weight: .medium))
                }
            }
            .padding(.horizontal, 16)
            .frame(height: 50)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(.thinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(
                                isFocused ? Color.primaryBlue : 
                                validation == .invalid ? Color.errorRed :
                                validation == .valid ? Color.successGreen :
                                Color.clear,
                                lineWidth: isFocused || validation != .none ? 2 : 0
                            )
                    )
            )
            
            if let helpText = helpText {
                Text(helpText)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(validation == .invalid ? Color.errorRed : Color.textSecondary)
            }
        }
    }
}

// MARK: - Profile Badge

struct ProfileBadge: View {
    let profile: ConfigurationProfile
    let isActive: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Circle()
                    .fill(isActive ? Color.profileActive : Color.profileSaved)
                    .frame(width: 8, height: 8)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(profile.name)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color.textPrimary)
                        .lineLimit(1)
                    
                    if let lastUsed = profile.lastUsed {
                        Text(lastUsed, style: .relative)
                            .font(.system(size: 12, weight: .regular))
                            .foregroundColor(Color.textSecondary)
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color.textSecondary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isActive ? Color.profileActive.opacity(0.1) : Color.surfaceSecondary)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Floating Action Button

struct FloatingActionButton: View {
    let icon: String
    let action: () -> Void
    var backgroundColor: Color = Color.primaryBlue
    var size: CGFloat = 56
    
    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: size * 0.4, weight: .medium))
                .foregroundColor(.white)
                .frame(width: size, height: size)
                .background(
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [backgroundColor, backgroundColor.opacity(0.8)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: Color.black.opacity(0.2), radius: 15, x: 0, y: 5)
                )
        }
        .scaleEffect(1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: 1.0)
    }
}

// MARK: - Loading Overlay

struct LoadingOverlay: View {
    let isLoading: Bool
    let message: String
    
    var body: some View {
        if isLoading {
            ZStack {
                Color.black.opacity(0.3)
                    .ignoresSafeArea()
                
                VStack(spacing: 16) {
                    ProgressView()
                        .scaleEffect(1.2)
                        .foregroundColor(Color.primaryBlue)
                    
                    Text(message)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color.textPrimary)
                }
                .padding(24)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(.ultraThinMaterial)
                )
            }
        }
    }
}

// MARK: - Section Header

struct SectionHeader: View {
    let title: String
    let subtitle: String?
    
    init(_ title: String, subtitle: String? = nil) {
        self.title = title
        self.subtitle = subtitle
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Color.textPrimary)
            
            if let subtitle = subtitle {
                Text(subtitle)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(Color.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Divider with Label

struct LabeledDivider: View {
    let label: String
    
    var body: some View {
        HStack {
            Rectangle()
                .fill(Color.textSecondary.opacity(0.3))
                .frame(height: 1)
            
            Text(label)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(Color.textSecondary)
                .padding(.horizontal, 12)
            
            Rectangle()
                .fill(Color.textSecondary.opacity(0.3))
                .frame(height: 1)
        }
    }
}

// MARK: - Custom Segmented Control

struct ModernSegmentedControl: View {
    let options: [String]
    @Binding var selection: Int
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<options.count, id: \.self) { index in
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selection = index
                    }
                }) {
                    Text(options[index])
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(selection == index ? .white : Color.textSecondary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(selection == index ? Color.primaryBlue : Color.clear)
                        )
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(4)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.surfaceSecondary)
        )
    }
}
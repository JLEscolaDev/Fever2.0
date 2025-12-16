import SwiftUI

public enum DesignColor {
    // MARK: - Backgrounds
    public static let background = Color(red: 0.051, green: 0.067, blue: 0.090) // #0D1117
    public static let backgroundSecondary = Color(red: 0.071, green: 0.090, blue: 0.118) // #12171E
    public static let surface = Color(red: 0.098, green: 0.122, blue: 0.157) // #191F28
    public static let surfaceElevated = Color(red: 0.133, green: 0.161, blue: 0.204) // #222934
    
    // MARK: - Brand
    public static let primary = Color(red: 0.0, green: 0.788, blue: 0.788) // #00C9C9 - Teal accent
    public static let primaryMuted = Color(red: 0.0, green: 0.788, blue: 0.788).opacity(0.15)
    public static let secondary = Color(red: 0.408, green: 0.475, blue: 0.569) // #6879A0
    
    // MARK: - Semantic
    public static let success = Color(red: 0.2, green: 0.78, blue: 0.55) // #33C78C
    public static let warning = Color(red: 0.97, green: 0.76, blue: 0.2)
    public static let error = Color(red: 0.92, green: 0.2, blue: 0.25)
    
    // MARK: - Text
    public static let textPrimary = Color.white
    public static let textSecondary = Color(red: 0.65, green: 0.70, blue: 0.78) // #A6B3C7
    public static let textMuted = Color(red: 0.45, green: 0.50, blue: 0.58) // #738094
    public static let textInverse = Color(red: 0.051, green: 0.067, blue: 0.090)
    
    // MARK: - UI Elements
    public static let divider = Color.white.opacity(0.08)
    public static let overlay = Color.black.opacity(0.6)
    public static let cardShadow = Color.black.opacity(0.25)
    
    // MARK: - Tab Bar
    public static let tabBarBackground = Color(red: 0.051, green: 0.067, blue: 0.090)
    public static let tabBarActive = primary
    public static let tabBarInactive = textMuted
    
    // MARK: - Legacy aliases
    public static let text = textPrimary
    public static let accent = primary
    public static let outline = divider
}

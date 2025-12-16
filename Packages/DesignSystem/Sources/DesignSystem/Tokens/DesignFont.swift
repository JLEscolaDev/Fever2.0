import SwiftUI

public enum DesignFont {
    // MARK: - Headlines
    public static let largeTitle = Font.system(.largeTitle, design: .rounded).weight(.bold)
    public static let title = Font.system(.title2, design: .rounded).weight(.bold)
    public static let title2 = Font.system(.title3, design: .rounded).weight(.semibold)
    public static let subtitle = Font.system(.headline, design: .rounded).weight(.medium)
    
    // MARK: - Body
    public static let body = Font.system(.body, design: .rounded)
    public static let bodyMedium = Font.system(.body, design: .rounded).weight(.medium)
    public static let callout = Font.system(.callout, design: .rounded)
    
    // MARK: - Small
    public static let caption = Font.system(.caption, design: .rounded)
    public static let captionMedium = Font.system(.caption, design: .rounded).weight(.medium)
    public static let footnote = Font.system(.footnote, design: .rounded)
    
    // MARK: - Buttons & Labels
    public static let button = Font.system(.headline, design: .rounded).weight(.semibold)
    public static let buttonSmall = Font.system(.subheadline, design: .rounded).weight(.medium)
    public static let tabLabel = Font.system(.caption2, design: .rounded).weight(.medium)
    
    // MARK: - Numbers
    public static let price = Font.system(.title3, design: .rounded).weight(.bold)
    public static let rating = Font.system(.caption, design: .rounded).weight(.semibold)
}

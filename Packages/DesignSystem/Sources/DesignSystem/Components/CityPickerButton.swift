import SwiftUI

public struct CityPickerButton: View {
    private let cityName: String
    private let action: () -> Void
    
    public init(cityName: String, action: @escaping () -> Void) {
        self.cityName = cityName
        self.action = action
    }
    
    public var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.xs) {
                Image(systemName: "mappin.circle.fill")
                    .font(.system(size: 16))
                    .foregroundStyle(DesignColor.primary)
                
                Text(cityName)
                    .font(DesignFont.bodyMedium)
                    .foregroundStyle(DesignColor.textPrimary)
                
                Image(systemName: "chevron.down")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(DesignColor.textMuted)
            }
        }
    }
}

#Preview {
    CityPickerButton(cityName: "Zaragoza") {
        print("Pick city")
    }
    .padding()
    .background(DesignColor.background)
}


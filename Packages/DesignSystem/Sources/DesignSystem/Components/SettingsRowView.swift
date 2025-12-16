import SwiftUI

public struct SettingsRowView: View {
    public enum Accessory {
        case chevron
        case toggle(isOn: Binding<Bool>)
        case value(String)
        case none
    }
    
    private let icon: String?
    private let iconColor: Color
    private let title: String
    private let subtitle: String?
    private let accessory: Accessory
    private let action: (() -> Void)?
    
    public init(
        icon: String? = nil,
        iconColor: Color = DesignColor.primary,
        title: String,
        subtitle: String? = nil,
        accessory: Accessory = .chevron,
        action: (() -> Void)? = nil
    ) {
        self.icon = icon
        self.iconColor = iconColor
        self.title = title
        self.subtitle = subtitle
        self.accessory = accessory
        self.action = action
    }
    
    public var body: some View {
        Button {
            action?()
        } label: {
            HStack(spacing: Spacing.md) {
                // Icon
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: 18))
                        .foregroundStyle(iconColor)
                        .frame(width: 28, height: 28)
                }
                
                // Title & Subtitle
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(DesignFont.body)
                        .foregroundStyle(DesignColor.textPrimary)
                    
                    if let subtitle {
                        Text(subtitle)
                            .font(DesignFont.caption)
                            .foregroundStyle(DesignColor.textMuted)
                    }
                }
                
                Spacer()
                
                // Accessory
                accessoryView
            }
            .padding(.vertical, Spacing.md)
            .padding(.horizontal, Spacing.screenHorizontal)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
    
    @ViewBuilder
    private var accessoryView: some View {
        switch accessory {
        case .chevron:
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(DesignColor.textMuted)
        case .toggle(let isOn):
            Toggle("", isOn: isOn)
                .labelsHidden()
                .tint(DesignColor.primary)
        case .value(let value):
            Text(value)
                .font(DesignFont.body)
                .foregroundStyle(DesignColor.textMuted)
        case .none:
            EmptyView()
        }
    }
}

public struct SettingsSectionView<Content: View>: View {
    private let title: String?
    private let content: Content
    
    public init(title: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let title {
                Text(title.uppercased())
                    .font(DesignFont.caption)
                    .foregroundStyle(DesignColor.textMuted)
                    .padding(.horizontal, Spacing.screenHorizontal)
                    .padding(.bottom, Spacing.sm)
            }
            
            VStack(spacing: 0) {
                content
            }
            .background(DesignColor.surface)
            .clipShape(RoundedRectangle(cornerRadius: CornerRadius.md))
            .padding(.horizontal, Spacing.screenHorizontal)
        }
    }
}

#Preview {
    ScrollView {
        VStack(spacing: Spacing.xl) {
            SettingsSectionView(title: "Cuenta") {
                SettingsRowView(
                    icon: "person.circle",
                    title: "Editar perfil",
                    action: {}
                )
                Divider().padding(.leading, 56)
                SettingsRowView(
                    icon: "bell",
                    title: "Notificaciones",
                    accessory: .toggle(isOn: .constant(true))
                )
            }
            
            SettingsSectionView(title: "Preferencias") {
                SettingsRowView(
                    icon: "globe",
                    title: "Idioma",
                    accessory: .value("Español")
                )
            }
        }
        .padding(.vertical)
    }
    .background(DesignColor.background)
}


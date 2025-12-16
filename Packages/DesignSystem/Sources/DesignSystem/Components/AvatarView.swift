import SwiftUI

public struct AvatarView: View {
    public enum Size {
        case small   // 32
        case medium  // 48
        case large   // 80
        case xlarge  // 120
        
        var dimension: CGFloat {
            switch self {
            case .small: return 32
            case .medium: return 48
            case .large: return 80
            case .xlarge: return 120
            }
        }
        
        var iconSize: CGFloat {
            switch self {
            case .small: return 14
            case .medium: return 20
            case .large: return 32
            case .xlarge: return 48
            }
        }
    }
    
    private let imageURL: String?
    private let initials: String?
    private let size: Size
    
    public init(imageURL: String? = nil, initials: String? = nil, size: Size = .medium) {
        self.imageURL = imageURL
        self.initials = initials
        self.size = size
    }
    
    public var body: some View {
        Group {
            if let imageURL, let url = URL(string: imageURL) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    case .failure, .empty:
                        placeholderView
                    @unknown default:
                        placeholderView
                    }
                }
            } else {
                placeholderView
            }
        }
        .frame(width: size.dimension, height: size.dimension)
        .clipShape(Circle())
    }
    
    private var placeholderView: some View {
        ZStack {
            Circle()
                .fill(DesignColor.primaryMuted)
            
            if let initials {
                Text(initials.prefix(2).uppercased())
                    .font(.system(size: size.iconSize, weight: .semibold, design: .rounded))
                    .foregroundStyle(DesignColor.primary)
            } else {
                Image(systemName: "person.fill")
                    .font(.system(size: size.iconSize))
                    .foregroundStyle(DesignColor.primary)
            }
        }
    }
}

#Preview {
    HStack(spacing: Spacing.lg) {
        AvatarView(size: .small)
        AvatarView(initials: "JL", size: .medium)
        AvatarView(imageURL: "https://picsum.photos/100/100", size: .large)
        AvatarView(size: .xlarge)
    }
    .padding()
    .background(DesignColor.background)
}


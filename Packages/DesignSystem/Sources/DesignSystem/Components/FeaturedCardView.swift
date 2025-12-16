import SwiftUI

/// Large featured card for "Top 5" carousel style
public struct FeaturedCardView: View {
    public struct Model: Identifiable, Hashable {
        public let id: String
        public let rank: Int?
        public let title: String
        public let subtitle: String?
        public let imageURL: String
        public let badge: String?
        
        public init(
            id: String,
            rank: Int? = nil,
            title: String,
            subtitle: String? = nil,
            imageURL: String,
            badge: String? = nil
        ) {
            self.id = id
            self.rank = rank
            self.title = title
            self.subtitle = subtitle
            self.imageURL = imageURL
            self.badge = badge
        }
    }
    
    private let model: Model
    private let width: CGFloat
    private let height: CGFloat
    
    public init(model: Model, width: CGFloat = 160, height: CGFloat = 200) {
        self.model = model
        self.width = width
        self.height = height
    }
    
    public var body: some View {
        ZStack(alignment: .bottomLeading) {
            // Background image
            AsyncImage(url: URL(string: model.imageURL)) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .failure:
                    Rectangle()
                        .fill(DesignColor.surface)
                        .overlay(
                            Image(systemName: "photo")
                                .foregroundStyle(DesignColor.textMuted)
                        )
                case .empty:
                    Rectangle()
                        .fill(DesignColor.surface)
                        .overlay(ProgressView().tint(DesignColor.primary))
                @unknown default:
                    Rectangle().fill(DesignColor.surface)
                }
            }
            .frame(width: width, height: height)
            .clipped()
            
            // Gradient overlay
            LinearGradient(
                colors: [.clear, DesignColor.background.opacity(0.9)],
                startPoint: .top,
                endPoint: .bottom
            )
            
            // Content
            VStack(alignment: .leading, spacing: Spacing.xs) {
                if let badge = model.badge {
                    Text(badge)
                        .font(DesignFont.captionMedium)
                        .foregroundStyle(DesignColor.textInverse)
                        .padding(.horizontal, Spacing.sm)
                        .padding(.vertical, Spacing.xxs)
                        .background(DesignColor.primary)
                        .clipShape(Capsule())
                }
                
                Text(model.title)
                    .font(DesignFont.subtitle)
                    .foregroundStyle(DesignColor.textPrimary)
                    .lineLimit(2)
                
                if let subtitle = model.subtitle {
                    Text(subtitle)
                        .font(DesignFont.caption)
                        .foregroundStyle(DesignColor.textSecondary)
                        .lineLimit(1)
                }
            }
            .padding(Spacing.md)
            
            // Rank number
            if let rank = model.rank {
                Text("\(rank)")
                    .font(.system(size: 72, weight: .black, design: .rounded))
                    .foregroundStyle(DesignColor.textPrimary.opacity(0.15))
                    .offset(x: -8, y: 12)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
        }
        .frame(width: width, height: height)
        .clipShape(RoundedRectangle(cornerRadius: CornerRadius.card))
    }
}

#Preview {
    ScrollView(.horizontal, showsIndicators: false) {
        HStack(spacing: Spacing.md) {
            FeaturedCardView(model: .init(
                id: "1",
                rank: 1,
                title: "Génesis Tribute",
                subtitle: "Zaragoza",
                imageURL: "https://picsum.photos/200/300",
                badge: "Trending"
            ))
            FeaturedCardView(model: .init(
                id: "2",
                rank: 2,
                title: "The Jazz Room",
                subtitle: "Live Music",
                imageURL: "https://picsum.photos/201/300"
            ))
            FeaturedCardView(model: .init(
                id: "3",
                rank: 3,
                title: "Wine & Jazz",
                imageURL: "https://picsum.photos/202/300"
            ))
        }
        .padding()
    }
    .background(DesignColor.background)
}


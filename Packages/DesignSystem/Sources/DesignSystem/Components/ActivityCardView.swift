import SwiftUI

/// Horizontal activity card for lists and grids
public struct ActivityCardView: View {
    public struct Model: Identifiable, Hashable {
        public let id: String
        public let title: String
        public let venue: String
        public let date: String?
        public let time: String?
        public let price: String
        public let originalPrice: String?
        public let imageURL: String
        public let rating: Double?
        public let reviewCount: Int?
        public let tags: [String]
        public let isFavorite: Bool
        
        public init(
            id: String,
            title: String,
            venue: String,
            date: String? = nil,
            time: String? = nil,
            price: String,
            originalPrice: String? = nil,
            imageURL: String,
            rating: Double? = nil,
            reviewCount: Int? = nil,
            tags: [String] = [],
            isFavorite: Bool = false
        ) {
            self.id = id
            self.title = title
            self.venue = venue
            self.date = date
            self.time = time
            self.price = price
            self.originalPrice = originalPrice
            self.imageURL = imageURL
            self.rating = rating
            self.reviewCount = reviewCount
            self.tags = tags
            self.isFavorite = isFavorite
        }
    }
    
    private let model: Model
    private let onFavorite: (() -> Void)?
    
    public init(model: Model, onFavorite: (() -> Void)? = nil) {
        self.model = model
        self.onFavorite = onFavorite
    }
    
    public var body: some View {
        HStack(alignment: .top, spacing: Spacing.md) {
            // Image
            ZStack(alignment: .topTrailing) {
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
                .frame(width: 100, height: 100)
                .clipShape(RoundedRectangle(cornerRadius: CornerRadius.sm))
                
                // Favorite button
                if onFavorite != nil {
                    Button {
                        onFavorite?()
                    } label: {
                        Image(systemName: model.isFavorite ? "heart.fill" : "heart")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(model.isFavorite ? DesignColor.error : .white)
                            .padding(Spacing.xs)
                            .background(.ultraThinMaterial)
                            .clipShape(Circle())
                    }
                    .padding(Spacing.xs)
                }
            }
            
            // Content
            VStack(alignment: .leading, spacing: Spacing.xs) {
                // Tags
                if !model.tags.isEmpty {
                    HStack(spacing: Spacing.xs) {
                        ForEach(model.tags.prefix(2), id: \.self) { tag in
                            Text(tag)
                                .font(DesignFont.caption)
                                .foregroundStyle(DesignColor.primary)
                        }
                    }
                }
                
                // Title
                Text(model.title)
                    .font(DesignFont.bodyMedium)
                    .foregroundStyle(DesignColor.textPrimary)
                    .lineLimit(2)
                
                // Venue & Date
                VStack(alignment: .leading, spacing: 2) {
                    Text(model.venue)
                        .font(DesignFont.caption)
                        .foregroundStyle(DesignColor.textSecondary)
                    
                    if let date = model.date {
                        HStack(spacing: Spacing.xs) {
                            Text(date)
                            if let time = model.time {
                                Text("·")
                                Text(time)
                            }
                        }
                        .font(DesignFont.caption)
                        .foregroundStyle(DesignColor.textMuted)
                    }
                }
                
                Spacer(minLength: 0)
                
                // Price & Rating
                HStack {
                    // Price
                    HStack(spacing: Spacing.xs) {
                        Text(model.price)
                            .font(DesignFont.price)
                            .foregroundStyle(DesignColor.textPrimary)
                        
                        if let originalPrice = model.originalPrice {
                            Text(originalPrice)
                                .font(DesignFont.caption)
                                .foregroundStyle(DesignColor.textMuted)
                                .strikethrough()
                        }
                    }
                    
                    Spacer()
                    
                    // Rating
                    if let rating = model.rating {
                        HStack(spacing: 2) {
                            Image(systemName: "star.fill")
                                .font(.system(size: 10))
                                .foregroundStyle(DesignColor.warning)
                            Text(String(format: "%.1f", rating))
                                .font(DesignFont.rating)
                                .foregroundStyle(DesignColor.textSecondary)
                            if let count = model.reviewCount {
                                Text("(\(count))")
                                    .font(DesignFont.caption)
                                    .foregroundStyle(DesignColor.textMuted)
                            }
                        }
                    }
                }
            }
        }
        .padding(Spacing.cardPadding)
        .background(DesignColor.surface)
        .clipShape(RoundedRectangle(cornerRadius: CornerRadius.card))
    }
}

/// Vertical activity card for carousels
public struct ActivityCardVertical: View {
    public let model: ActivityCardView.Model
    public let width: CGFloat
    public let onFavorite: (() -> Void)?
    
    public init(model: ActivityCardView.Model, width: CGFloat = 180, onFavorite: (() -> Void)? = nil) {
        self.model = model
        self.width = width
        self.onFavorite = onFavorite
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            // Image
            ZStack(alignment: .topTrailing) {
                AsyncImage(url: URL(string: model.imageURL)) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFill()
                    case .failure:
                        Rectangle().fill(DesignColor.surface)
                    case .empty:
                        Rectangle().fill(DesignColor.surface)
                            .overlay(ProgressView().tint(DesignColor.primary))
                    @unknown default:
                        Rectangle().fill(DesignColor.surface)
                    }
                }
                .frame(width: width, height: width * 0.75)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: CornerRadius.sm))
                
                if onFavorite != nil {
                    Button {
                        onFavorite?()
                    } label: {
                        Image(systemName: model.isFavorite ? "heart.fill" : "heart")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(model.isFavorite ? DesignColor.error : .white)
                            .padding(Spacing.xs)
                            .background(.ultraThinMaterial)
                            .clipShape(Circle())
                    }
                    .padding(Spacing.xs)
                }
            }
            
            // Content
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(model.title)
                    .font(DesignFont.captionMedium)
                    .foregroundStyle(DesignColor.textPrimary)
                    .lineLimit(2)
                
                Text(model.venue)
                    .font(DesignFont.caption)
                    .foregroundStyle(DesignColor.textMuted)
                    .lineLimit(1)
                
                Text(model.price)
                    .font(DesignFont.captionMedium)
                    .foregroundStyle(DesignColor.primary)
            }
        }
        .frame(width: width)
    }
}

#Preview {
    ScrollView {
        VStack(spacing: Spacing.lg) {
            ActivityCardView(model: .init(
                id: "1",
                title: "Candlelight: Tributo a Coldplay",
                venue: "Palacio de la Aljafería",
                date: "Sáb, 15 dic",
                time: "19:00",
                price: "15 €",
                originalPrice: "20 €",
                imageURL: "https://picsum.photos/200/200",
                rating: 4.8,
                reviewCount: 234,
                tags: ["Música", "Candlelight"],
                isFavorite: true
            )) {
                print("Toggle favorite")
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Spacing.md) {
                    ForEach(0..<4) { i in
                        ActivityCardVertical(model: .init(
                            id: "\(i)",
                            title: "Event \(i + 1)",
                            venue: "Venue",
                            price: "\(15 + i * 5) €",
                            imageURL: "https://picsum.photos/20\(i)/200"
                        ))
                    }
                }
                .padding(.horizontal)
            }
        }
        .padding(.vertical)
    }
    .background(DesignColor.background)
}

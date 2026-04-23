import SwiftUI

enum CraFitFont {
    case largeTitle
    case title
    case headline
    case body
    case subheadline
    case caption
    case button
    
    var font: Font {
        switch self {
        case .largeTitle:
            return .system(size: 44, weight: .black)
        case .title:
            return .system(size: 36, weight: .bold)
        case .headline:
            return .system(size: 22, weight: .semibold)
        case .body:
            return .system(size: 18, weight: .regular)
        case .subheadline:
            return .system(size: 16, weight: .regular)
        case .caption:
            return .system(size: 14, weight: .regular)
        case .button:
            return .system(size: 18, weight: .semibold)
        }
    }
}

extension View {
    func craFitFont(_ style: CraFitFont) -> some View {
        self.font(style.font)
    }
}

#Preview {
    VStack(spacing: 20) {
        Text("LargeTitle").craFitFont(.largeTitle)
        Text("Title").craFitFont(.title)
        Text("Headline").craFitFont(.headline)
        Text("Body").craFitFont(.body)
        Text("Subheadline").craFitFont(.subheadline)
        Text("Caption").craFitFont(.caption)
        Text("Button").craFitFont(.button)
    }
    .padding()
}
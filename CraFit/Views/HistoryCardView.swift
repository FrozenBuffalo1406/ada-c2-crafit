import SwiftUI

struct HistoryCardView: View {
    let item: TrackNode
    
    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(item.time)
                    .font(CraFitFont.subheadline.font)
                    .foregroundColor(.primary)
                
                Text(formattedDate)
                    .font(CraFitFont.caption.font)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Text(item.description)
                .font(CraFitFont.subheadline.font)
                .foregroundColor(.primary)
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 120)
            
            Spacer()
            
            statusIcon
        }
        .padding(16)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    private var statusIcon: some View {
        Circle()
            .fill(statusColor)
            .frame(width: 12, height: 12)
            .overlay(
                Image(systemName: statusIconName)
                    .font(.system(size: 8, weight: .bold))
                    .foregroundColor(.white)
            )
    }
    
    private var statusIconName: String {
        switch item.status {
        case .success: return "checkmark"
        case .failed: return "xmark"
        case .future: return "clock"
        }
    }
    
    private var statusColor: Color {
        switch item.status {
        case .success: return Color.statusSuccess
        case .failed: return Color.statusFailed
        case .future: return Color.statusFuture
        }
    }
    
    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM d, yyyy"
        return formatter.string(from: item.date)
    }
}

#Preview {
    HistoryCardView(item: TrackNode(
        time: "06:00",
        status: TrackStatus.success,
        description: "Hydration Check",
        date: Date()
    ))
    .padding()
}
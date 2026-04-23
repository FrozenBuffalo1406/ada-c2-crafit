import SwiftUI

struct ProgressionCard: View {
    let steps: Int
    let stepsGoal: Int
    let objectsFound: Int
    let objectsGoal: Int
    
    @Binding var isExpanded: Bool
    
    var stepsProgress: Double {
        min(Double(steps) / Double(stepsGoal), 1.0)
    }
    
    var objectsProgress: Double {
        min(Double(objectsFound) / Double(objectsGoal), 1.0)
    }
    
    var body: some View {
        cardContent
            .scaleEffect(isExpanded ? 1.0 : 0.85)
            .animation(.spring(response: 0.4, dampingFraction: 0.7), value: isExpanded)
            .onTapGesture {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                    isExpanded.toggle()
                }
            }
    }
    
    private var cardContent: some View {
        VStack(spacing: isExpanded ? 20 : 12) {
            HStack(spacing: isExpanded ? 48 : 20) {
                ProgressionCircle(
                    title: "Steps",
                    value: "\(steps)",
                    progress: stepsProgress,
                    goal: stepsGoal,
                    isExpanded: isExpanded,
                    circleColor: Color.primaryBackground
                )
                
                ProgressionCircle(
                    title: "",
                    value: "\(objectsFound)",
                    progress: objectsProgress,
                    goal: objectsGoal,
                    isExpanded: isExpanded,
                    circleColor: Color.complementary
                )
            }
            .padding(.vertical, isExpanded ? 28 : 14)
            .padding(.horizontal, isExpanded ? 36 : 18)
        }
        .frame(width: isExpanded ? 300 : 200)
        .background(
            RoundedRectangle(cornerRadius: isExpanded ? 28 : 16)
                .fill(.ultraThinMaterial)
        )
        .overlay(
            RoundedRectangle(cornerRadius: isExpanded ? 28 : 16)
                .stroke(Color.primaryBackground.opacity(0.5), lineWidth: 2)
        )
        .shadow(color: .black.opacity(0.15), radius: isExpanded ? 14 : 8, x: 0, y: isExpanded ? 8 : 4)
    }
    
    struct ProgressionCircle: View {
        let title: String
        let value: String
        let progress: Double
        let goal: Int
        let isExpanded: Bool
        let circleColor: Color
        
        var circleSize: CGFloat {
            isExpanded ? 110 : 56
        }
        
        var body: some View {
            VStack(spacing: 0) {
                ZStack {
                    Circle()
                        .stroke(circleColor.opacity(0.2), lineWidth: isExpanded ? 12 : 5)
                        .frame(width: circleSize, height: circleSize)
                    
                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(circleColor, style: StrokeStyle(lineWidth: isExpanded ? 12 : 5, lineCap: .round))
                        .frame(width: circleSize, height: circleSize)
                        .rotationEffect(.degrees(-90))
                    
                    Text(value)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.primary)
                        .opacity(isExpanded ? 1 : 0)
                        .scaleEffect(isExpanded ? 1 : 0.3)
                }
                .animation(.spring(response: 0.35, dampingFraction: 0.6), value: isExpanded)
                
                if isExpanded {
                    VStack(spacing: 2) {
                        Text("Goal: \(goal)")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(circleColor)
                        
                        Text(title == "Steps" ? "steps" : "objects")
                            .font(.system(size: 10, weight: .regular))
                            .foregroundColor(.gray)
                    }
                    .offset(y: 8)
                    .opacity(isExpanded ? 1 : 0)
                    .scaleEffect(isExpanded ? 1 : 0.5)
                    .animation(.spring(response: 0.1, dampingFraction: 1.6).delay(0.1), value: isExpanded)
                } else {
                    Text("\(title): \(goal)")
                        .font(.system(size: 9, weight: .medium))
                        .foregroundColor(.secondary)
                        .offset(y: 8)
                        .opacity(isExpanded ? 0 : 1)
                }
            }
            .frame(minWidth: 80)
        }
    }
    
}
#Preview {
    ProgressionCard(
        steps: 40,
        stepsGoal: 500,
        objectsFound: 4,
        objectsGoal: 10,
        isExpanded: .constant(false)
    )
    
}

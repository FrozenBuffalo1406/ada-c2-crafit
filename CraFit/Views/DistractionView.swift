import SwiftUI

struct DistractionView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = DistractionViewModel()
    @Binding var showHome: Bool
    @State private var cardExpanded: Bool = false
    @State private var buttonExpanded: Bool = false
    @State private var giveUpTaps: Int = 0
    @State private var showSucceed: Bool = false
    @State private var showFailed: Bool = false
    @State private var directionHint: String = "Look around..."
    
    var body: some View {
        ZStack {
            ARViewContainer(
                directionHint: $directionHint,
                onObjectFound: {
                    viewModel.incrementObjects()
                },
                onStepCountChanged: { steps in
                    viewModel.steps = steps
                }
            )
            .ignoresSafeArea()
            .onTapGesture {
                collapseUI()
            }
            
            VStack {
                HStack {
                    Spacer()
                    directionHintView
                        .padding()
                }
                Spacer()
                HStack {
                    ProgressionCard(
                        steps: viewModel.steps,
                        stepsGoal: viewModel.stepsGoal,
                        objectsFound: viewModel.objectsFound,
                        objectsGoal: viewModel.objectsGoal,
                        isExpanded: $cardExpanded
                    )
                    .padding()
                    .onTapGesture {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            cardExpanded.toggle()
                        }
                    }
                    Spacer()
                }
            }
        }
        .onAppear {
            checkGoalCompletion()
        }
        .onChange(of: viewModel.steps) { _, _ in checkGoalCompletion() }
        .onChange(of: viewModel.objectsFound) { _, _ in checkGoalCompletion() }
        .onChange(of: showFailed) { _, newValue in
            if !newValue {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    buttonExpanded = false
                }
            }
        }
        .onChange(of: showSucceed) { _, newValue in
            if !newValue {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    buttonExpanded = false
                }
            }
        }
        .fullScreenCover(isPresented: $showSucceed) {
            SucceedView(showHome: $showHome)
        }
        .fullScreenCover(isPresented: $showFailed) {
            FailedView(
                showHome: $showHome,
                onTryAgain: {
                    showFailed = false
                    viewModel.reset()
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        cardExpanded = false
                        buttonExpanded = false
                    }
                }
            )
        }
    }
    
    private func checkGoalCompletion() {
        if viewModel.isSucceeded && !showSucceed && !showFailed {
            showSucceed = true
        }
    }
    
    private func collapseUI() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            if cardExpanded {
                cardExpanded = false
            }
            if buttonExpanded {
                buttonExpanded = false
            }
        }
    }
    
    var directionHintView: some View {
        HStack(spacing: 8) {
            Image(systemName: directionHint.contains("Right") ? "arrow.turn.right.up" : 
                                 directionHint.contains("Left") ? "arrow.turn.left.up" :
                                 directionHint.contains("Forward") || directionHint.contains("Walking") ? "arrow.up" :
                                 directionHint.contains("Back") || directionHint.contains("Behind") ? "arrow.down" :
                                 "location.circle")
                .font(.system(size: 16, weight: .semibold))
            
            Text(directionHint)
                .font(.subheadline)
                .fontWeight(.medium)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial)
        .clipShape(Capsule())
    }
}

#Preview {
    DistractionView(showHome: .constant(true))
}
import SwiftUI
import ARKit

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
    @State private var showToast: Bool = false
    @State private var toastMessage: String = ""
    
    private var hasLiDAR: Bool {
        ARWorldTrackingConfiguration.supportsSceneReconstruction(.mesh)
    }
    
    var body: some View {
        ZStack {
            ARViewContainer(
                directionHint: $directionHint,
                onObjectFound: {
                    viewModel.incrementObjects()
                },
                onStepCountChanged: { steps in
                    viewModel.steps = steps
                },
                onMilestone: { message in
                    toastMessage = message
                    showToast = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        showToast = false
                    }
                },
                hasLiDAR: hasLiDAR
            )
            .ignoresSafeArea()
            .onTapGesture {
                collapseUI()
            }
            
            VStack {
                HStack {
                    directionHintView
                        .padding()
                    Spacer()
                    giveUpButton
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
            
            if showToast {
                VStack {
                    Spacer()
                    Text(toastMessage)
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .background(Color.black.opacity(0.8))
                        .cornerRadius(12)
                        .padding(.bottom, 120)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .animation(.spring(response: 0.3, dampingFraction: 0.8), value: showToast)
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
    
    private func handleGiveUp() {
        if buttonExpanded {
            showFailed = true
            giveUpTaps = 0
        } else {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                buttonExpanded = true
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [self] in
                if buttonExpanded {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        buttonExpanded = false
                    }
                }
            }
        }
    }
    
    var giveUpButton: some View {
        Button(action: handleGiveUp) {
            if !buttonExpanded {
                Image(systemName: "xmark")
                    .font(.system(size: 18, weight: .bold))
                    .frame(width: 44, height: 44)
            } else {
                VStack(spacing: 4) {
                    Text("Give up")
                        .font(.body)
                        .fontWeight(.bold)
                    
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
            }
        }
        .buttonStyle(.borderedProminent)
        .tint(Color.primaryBackground)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: buttonExpanded)
    }
}

#Preview {
    DistractionView(showHome: .constant(true))
}

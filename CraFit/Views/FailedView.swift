import SwiftUI

struct FailedView: View {
    @Binding var showHome: Bool
    var onTryAgain: (() -> Void)?
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.9)
                .ignoresSafeArea()
            
            VStack(spacing: 32) {
                Spacer()
                
                Image(systemName: "heart.fill")
                    .font(.system(size: 100))
                    .foregroundColor(.buttonPrimary)
                
                Text("It's Okay!")
                    .font(CraFitFont.title.font)
                    .foregroundColor(.white)
                
                Text("Cravings are tough.\nTry again next time!")
                    .font(CraFitFont.body.font)
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                
                Spacer()
                
                VStack(spacing: 16) {
                    Button {
                        onTryAgain?()
                    } label: {
                        Text("Try Again")
                            .font(CraFitFont.button.font)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Color.buttonPrimary)
                    
                    Button {
                        showHome = false
                    } label: {
                        Text("Back to Home")
                            .font(CraFitFont.button.font)
                            .frame(maxWidth: .infinity)
                            .foregroundStyle(.buttonPrimary)
                            .padding(.vertical, 18)
                    }
                    .buttonStyle(.bordered)
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 48)
            }
        }
    }
}

#Preview {
    FailedView(showHome: .constant(false))
}

import SwiftUI

struct SucceedView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var showHome: Bool
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.9)
                .ignoresSafeArea()
            
            VStack(spacing: 32) {
                Spacer()
                
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 100))
                    .foregroundColor(.buttonPrimary)
                 
                Text("Great Job!")
                    .font(CraFitFont.title.font)
                    .foregroundColor(.white)
                
                Text("You successfully distracted yourself\nfrom food cravings!")
                    .font(CraFitFont.body.font)
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                
                Spacer()
                
                Button {
                    showHome = false
                } label: {
                    Text("Back to Home")
                        .font(CraFitFont.button.font)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                }
                .buttonStyle(.borderedProminent)
                .tint(Color.buttonPrimary)
                .padding(.horizontal, 32)
                .padding(.bottom, 48)
            }
        }
    }
}

#Preview {
    SucceedView(showHome: .constant(false))
}

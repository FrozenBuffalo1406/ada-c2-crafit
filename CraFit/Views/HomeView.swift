import SwiftUI

struct HomeView: View {
    @State private var showDistraction: Bool = false
    
    var body: some View {
        ZStack {

            
            VStack(spacing: 30) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("CraFit")
                        .font(CraFitFont.largeTitle.font)
                        .foregroundColor(.primaryBackground)
                    
                    Text("Fight Food Cravings")
                        .font(CraFitFont.headline.font)
                        .foregroundColor(.primary)
                    
                    Text("When cravings hit, let's get moving! Complete activities to distract yourself and earn rewards.")
                        .font(CraFitFont.subheadline.font)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.leading)
                        .padding(.top, 8)
                }
                .padding(.horizontal, 24)
                .padding(.top, 60)
                
                Spacer()
                
                VStack(spacing: 16) {
                    Image(systemName: "figure.run")
                        .font(.system(size: 80))
                        .foregroundColor(.primaryBackground)
                        .padding(.bottom, 8)
                    
                    Text("Ready to get moving?")
                        .font(CraFitFont.body.font)
                        .foregroundColor(.primary)
                }
                
                Spacer()
                
                Button {
                    showDistraction = true
                } label: {
                    HStack {
                        Image(systemName: "camera.fill")
                        Text("Distract Me!")
                    }
                    .font(CraFitFont.button.font)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                }
                .buttonStyle(.borderedProminent)
                .tint(Color.primaryBackground)
                .fullScreenCover(isPresented: $showDistraction) {
                    DistractionView(showHome: $showDistraction)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
    }
}

#Preview {
    HomeView()
}

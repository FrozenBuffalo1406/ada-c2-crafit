import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 1
    
    var body: some View {
        TabView{
            HomeView()
                .tabItem {
                    Image(systemName: "house")
                    Text("Home")
                }.tag(0)
            
            HistoryView()
                .tabItem {
                    Image(systemName: "book")
                    Text("History")
                }.tag(1)
        }.tint(Color.primaryBackground)
    }
}


#Preview {
    ContentView()
}

import SwiftUI

// MARK: - 1. DATA MODELS & MOCK DATA
enum TrackStatus {
    case success    // Pohon rimbun
    case failed     // Pohon terbakar
    case future     // Jalan gelap/belum dilewati
}

struct TrackNode: Identifiable {
    let id = UUID()
    let time: String
    let status: TrackStatus
    let description: String
}

let mockHistoryData: [TrackNode] = [
    TrackNode(time: "18:00", status: .future, description: "Upcoming Session"),
    TrackNode(time: "15:00", status: .future, description: "Upcoming Session"),
    TrackNode(time: "12:00", status: .success, description: "Fokus 2 Jam!"),
    TrackNode(time: "09:30", status: .failed, description: "Terdistraksi Sosmed"),
    TrackNode(time: "08:00", status: .success, description: "Morning Routine"),
    TrackNode(time: "06:00", status: .success, description: "Bangun Pagi"),
    TrackNode(time: "18:00", status: .failed, description: "Upcoming Session"),
    TrackNode(time: "15:00", status: .failed, description: "Upcoming Session"),
    TrackNode(time: "12:00", status: .success, description: "Fokus 2 Jam!")
]

// MARK: - 2. MAIN APP CONTAINER
struct ContentView: View {
    @State private var selectedTab = 1
    
    var body: some View {
        TabView(selection: $selectedTab) {
            
            // TAB 1: HOME (Dashboard Darurat)
            HomeView()
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Home")
                }
                .tag(1)
            
            // TAB 2: HISTORY (Jalur Perjalanan)
            HistoryTrackView()
                .tabItem {
                    Image(systemName: "book.fill")
                    Text("History")
                }
                .tag(2)
        }
    }
}

// MARK: - 3. HOME VIEW (The Emergency Dashboard)
struct HomeView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 30) {
                    
                    // ZONA 1: Header & Streak
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Good Morning, Wak!")
                            .font(.largeTitle)
                            .fontWeight(.heavy)
                        
                        HStack {
                            Image(systemName: "flame.fill")
                                .foregroundColor(.orange)
                            Text("5 Days Craving-Free Streak")
                                .font(.subheadline)
                                .fontWeight(.bold)
                                .foregroundColor(.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                    .padding(.top, 10)
                    
                    // ZONA 2: Progress Harian (Memanggil Minimalist Card)
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Today's AR Effort")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        // Memanggil Card yang lu bikin di awal
                        MinimalistCardDummy()
                            .padding(.horizontal)
                    }
                    
                    // ZONA 2.5: Mini Stats
                    HStack(spacing: 15) {
                        StatBox(title: "Trees Planted", value: "12", icon: "tree.fill", color: .green)
                        StatBox(title: "Missions", value: "8", icon: "target", color: .blue)
                    }
                    .padding(.horizontal)
                    
                    Spacer(minLength: 40)
                    
                    // ZONA 3: The Panic Button
                    Button(action: {
                        triggerHaptic()
                        print("AR Mission Triggered!")
                        // Nanti logika navigasi ke layar ARKit taruh di sini
                    }) {
                        HStack(spacing: 12) {
                            Image(systemName: "bolt.fill")
                                .font(.title2)
                            Text("DISTRACT ME NOW")
                                .font(.title3)
                                .fontWeight(.black)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 22)
                        .background(
                            LinearGradient(colors: [.blue, .indigo], startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .foregroundColor(.white)
                        .cornerRadius(25)
                        .shadow(color: .blue.opacity(0.4), radius: 15, x: 0, y: 10)
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 20)
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Dashboard")
            .navigationBarHidden(true)
        }
    }
    
    private func triggerHaptic() {
        let impact = UIImpactFeedbackGenerator(style: .heavy)
        impact.impactOccurred()
    }
}

// MARK: - 4. HISTORY TRACK VIEW
struct HistoryTrackView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(mockHistoryData.indices, id: \.self) { index in
                        let node = mockHistoryData[index]
                        let isLast = index == mockHistoryData.count - 1
                        
                        HistoryRow(node: node, isLast: isLast)
                    }
                }
                .padding(.vertical, 20)
            }
            .navigationTitle("Journey Track")
            .background(Color(.systemGroupedBackground))
        }
    }
}

// MARK: - 5. SUB-COMPONENTS

// Komponen Baris untuk History (Jalan & Pohon)
struct HistoryRow: View {
    let node: TrackNode
    let isLast: Bool
    
    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            
            Text(node.time)
                .font(.subheadline)
                .fontWeight(.bold)
                .foregroundColor(node.status == .future ? .gray : .primary)
                .frame(width: 60, alignment: .trailing)
                .padding(.top, 25)
            
            ZStack(alignment: .top) {
                if !isLast {
                    Rectangle()
                        .fill(roadColor(for: node.status))
                        .frame(width: 6)
                        .padding(.top, 25)
                }
                
                Circle()
                    .fill(Color(.systemBackground))
                    .frame(width: 24, height: 24)
                    .overlay(
                        Circle().stroke(roadColor(for: node.status), lineWidth: 4)
                    )
                    .padding(.top, 20)
            }
            .frame(width: 40)
            
            HStack(spacing: 15) {
                Image(systemName: iconName(for: node.status))
                    .resizable()
                    .scaledToFit()
                    .frame(width: 30, height: 30)
                    .foregroundColor(iconColor(for: node.status))
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(node.status == .future ? "Belum Terjadi" : (node.status == .success ? "Berhasil" : "Gagal"))
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(iconColor(for: node.status))
                    
                    Text(node.description)
                        .font(.body)
                        .foregroundColor(node.status == .future ? .gray : .primary)
                }
                Spacer()
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
            .padding([.trailing, .bottom], 20)
        }
    }
    
    private func roadColor(for status: TrackStatus) -> Color {
        switch status {
        case .success, .failed: return Color.blue
        case .future: return Color.gray.opacity(0.3)
        }
    }
    
    private func iconName(for status: TrackStatus) -> String {
        switch status {
        case .success: return "tree.fill"
        case .failed: return "flame.fill"
        case .future: return "moon.zzz.fill"
        }
    }
    
    private func iconColor(for status: TrackStatus) -> Color {
        switch status {
        case .success: return .green
        case .failed: return .red
        case .future: return .gray
        }
    }
}

// Kotak Statistik Mini di HomeView
struct StatBox: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text(title)
                    .font(.caption2)
                    .fontWeight(.medium)
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color(.systemBackground))
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.04), radius: 5, x: 0, y: 2)
    }
}

// Dummy Minimalist Card (Ganti dengan kode asli lu nanti kalau mau)
struct MinimalistCardDummy: View {
    var body: some View {
        HStack(spacing: 30) {
            VStack {
                ZStack {
                    Circle().stroke(Color.blue.opacity(0.2), lineWidth: 8)
                    Circle().trim(from: 0, to: 0.7).stroke(Color.blue, style: StrokeStyle(lineWidth: 8, lineCap: .round)).rotationEffect(.degrees(-90))
                    Text("8.4k").font(.headline)
                }
                .frame(width: 70, height: 70)
                Text("Steps").font(.caption).foregroundColor(.secondary)
            }
            
            VStack {
                ZStack {
                    Circle().stroke(Color.orange.opacity(0.2), lineWidth: 8)
                    Circle().trim(from: 0, to: 0.4).stroke(Color.orange, style: StrokeStyle(lineWidth: 8, lineCap: .round)).rotationEffect(.degrees(-90))
                    Text("12m").font(.headline)
                }
                .frame(width: 70, height: 70)
                Text("Time").font(.caption).foregroundColor(.secondary)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(Color(.systemBackground))
        .cornerRadius(24)
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
    }
}

#Preview {
    ContentView()
}

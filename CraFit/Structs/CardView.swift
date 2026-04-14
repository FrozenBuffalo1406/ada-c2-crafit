import SwiftUI

// 1. Parent View (Tempat lo naruh kartunya)
import SwiftUI

// 1. Parent View (Tempat lo naruh kartunya)
struct CardContentView: View {
    var body: some View {
        // ZStack dengan alignment topTrailing untuk mengunci posisi di kanan atas
        ZStack(alignment: .topTrailing) {
            
            // Background layar utama
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            // Konten utama aplikasi
            VStack {
                Spacer()
                Text("Aplikasi Lo Di Sini")
                    .foregroundColor(.gray)
                Spacer()
            }
            .frame(maxWidth: .infinity)
            
            // Memanggil Card View
            MinimalistCard()
                .padding(.trailing, 16)
                // Padding atas untuk Safe Area
                .padding(.top, 8)
        }
    }
}

// 2. Komponen Utama: Minimalist Card
struct MinimalistCard: View {
    @State private var isExpanded = false
    
    // Data dummy
    var stepProgress: Double = 0.8
    var timeProgress: Double = 0.3
    
    var body: some View {
        VStack {
            // Jarak antar progress bar dinamis
            HStack(spacing: isExpanded ? 40 : 16) {
                CircularProgress(
                    progress: stepProgress,
                    label: "Steps",
                    value: "8.4k",
                    isExpanded: isExpanded,
                    color: .blue
                )
                
                CircularProgress(
                    progress: timeProgress,
                    label: "Time",
                    value: "12:45",
                    isExpanded: isExpanded,
                    color: .orange
                )
            }
        }
        // Padding dalam dinamis
        .padding(isExpanded ? 24 : 12)
        .background(
            RoundedRectangle(cornerRadius: isExpanded ? 24 : 16)
                .fill(Color(.systemBackground))
                // Bayangan ikut dinamis
                .shadow(
                    color: Color.black.opacity(isExpanded ? 0.15 : 0.05),
                    radius: isExpanded ? 15 : 5,
                    x: 0,
                    y: isExpanded ? 10 : 2
                )
        )
        // KUNCI FRAME: Membesar dari pojok kanan atas
        .frame(alignment: .topTrailing)
        .onTapGesture {
            // Spring animation yang responsif
            withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
                isExpanded.toggle()
            }
        }
    }
}

// 3. Sub-komponen: Circular Progress Bar dengan Transisi "Pop Up"
struct CircularProgress: View {
    let progress: Double
    let label: String
    let value: String
    let isExpanded: Bool
    let color: Color
    
    var body: some View {
        // Spacing dinamis: lebih lega saat membesar
        VStack(spacing: isExpanded ? 12 : 0) {
            ZStack {
                // Background Track
                Circle()
                    .stroke(color.opacity(0.15), lineWidth: isExpanded ? 12 : 5)
                
                // Foreground Progress
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(color, style: StrokeStyle(lineWidth: isExpanded ? 12 : 5, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                
                // KUNCI TRANSISI PUSAT: Nilai Angka
                // 1. Tidak pakai 'if', view selalu ada di hierarki
                Text(value)
                    .font(.system(size: isExpanded ? 16 : 0, weight: .bold, design: .rounded)) // Ukuran font ikut membesar
                    .foregroundColor(color)
                    // 2. Opacity dinamis
                    .opacity(isExpanded ? 1 : 0)
                    // 3. ScaleEffect dari pusat lingkaran, sinkron dengan membesarnya lingkaran
                    .scaleEffect(isExpanded ? 1 : 0.1)
            }
            // Perubahan ukuran lingkaran
            .frame(width: isExpanded ? 80 : 36, height: isExpanded ? 80 : 36)
            
            // KUNCI TRANSISI LABEL: Keterangan
            // 1. View selalu ada
            Text(label)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.secondary)
                // 2. Opacity dinamis
                .opacity(isExpanded ? 1 : 0)
                // 3. Scale & Offset: "Pop up" dari area lingkaran
                .scaleEffect(isExpanded ? 1 : 0.2, anchor: .top) // Scale dari atas
                .offset(y: isExpanded ? 0 : -20) // Pop up dari atas
                // 4. Frame dinamis: Tinggi label jadi 0 saat mengecil
                .frame(height: isExpanded ? nil : 0)
        }
    }
}
#Preview {
    CardContentView()
}

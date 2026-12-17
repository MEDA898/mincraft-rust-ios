import SwiftUI

enum VoxelTheme {
    static let bg = Color(red: 0.045, green: 0.06, blue: 0.08)
    static let card = Color(red: 0.095, green: 0.12, blue: 0.16)
    static let cardDark = Color(red: 0.07, green: 0.09, blue: 0.12)
    static let border = Color.white.opacity(0.08)
    static let green = Color(red: 0.18, green: 0.86, blue: 0.53)
    static let greenDark = Color(red: 0.10, green: 0.45, blue: 0.28)
    static let textMain = Color.white
    static let textSub = Color.white.opacity(0.55)
    static let yellow = Color(red: 0.95, green: 0.82, blue: 0.25)
}

struct VoxelCard<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }
    var body: some View {
        content
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(VoxelTheme.card)
            .overlay(RoundedRectangle(cornerRadius: 18).stroke(VoxelTheme.border, lineWidth: 1))
            .cornerRadius(18)
    }
}

struct SnowOverlay: View {
    @State private var phase = false
    let count: Int

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(0..<count, id: \.self) { i in
                    Circle()
                        .fill(Color.white.opacity(0.35))
                        .frame(width: CGFloat(2 + (i % 4)), height: CGFloat(2 + (i % 4)))
                        .position(
                            x: CGFloat((i * 37) % 100) / 100 * geo.size.width + (phase ? 18 : -18),
                            y: CGFloat((i * 53) % 100) / 100 * geo.size.height + (phase ? 30 : -30)
                        )
                        .animation(
                            Animation.linear(duration: Double(4 + (i % 5)))
                                .repeatForever(autoreverses: true)
                                .delay(Double(i % 3) * 0.3),
                            value: phase
                        )
                }
            }
            .onAppear { phase = true }
            .allowsHitTesting(false)
        }
    }
}

struct VoxelHeader: View {
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12).fill(VoxelTheme.green)
                    .frame(width: 44, height: 44)
                    .shadow(color: VoxelTheme.green.opacity(0.5), radius: 10)
                Image(systemName: "cube.fill")
                    .foregroundColor(.white)
                    .font(.system(size: 22))
            }
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text("VOXEL").font(.system(size: 22, weight: .black)).foregroundColor(.white)
                    Text("ios")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(Color(red: 0.5, green: 0.8, blue: 1.0))
                        .padding(.horizontal, 6).padding(.vertical, 2)
                        .background(Color.blue.opacity(0.25))
                        .cornerRadius(6)
                    Text("❄️").font(.system(size: 13))
                }
                Text("Minecraft Java • Metal & Rust")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(VoxelTheme.textSub)
            }
            Spacer()
            Link(destination: URL(string: "https://t.me/Voxel_MC_IOS")!) {
                HStack(spacing: 4) {
                    Image(systemName: "paperplane.fill")
                    Text("TG")
                }
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(Color(red: 0.45, green: 0.78, blue: 1.0))
                .padding(.horizontal, 12).padding(.vertical, 8)
                .background(Color.blue.opacity(0.18))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.blue.opacity(0.4), lineWidth: 1))
                .cornerRadius(12)
            }
        }
    }
}

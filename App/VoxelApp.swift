import SwiftUI

@main
struct VoxelApp: App {
    @StateObject private var app = AppState()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(app)
                .preferredColorScheme(.dark)
                .fullScreenCover(isPresented: $app.showGame) {
                    GameView()
                        .environmentObject(app)
                }
                .overlay(alignment: .top) {
                    if let msg = app.toastMessage {
                        Text(msg)
                            .font(.system(size: 13, weight: .bold))
                            .padding(.horizontal, 14).padding(.vertical, 10)
                            .background(VoxelTheme.card)
                            .foregroundColor(VoxelTheme.green)
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(VoxelTheme.green.opacity(0.5), lineWidth: 1))
                            .cornerRadius(12)
                            .padding(.top, 8)
                            .transition(.move(edge: .top).combined(with: .opacity))
                            .onAppear {
                                DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                                    withAnimation { app.toastMessage = nil }
                                }
                            }
                    }
                }
        }
    }
}

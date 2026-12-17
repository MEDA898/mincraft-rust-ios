import SwiftUI
import MetalKit

struct MetalGameView: UIViewRepresentable {
    let renderer: VoxelMetalRenderer

    func makeUIView(context: Context) -> MTKView {
        let view = MTKView(frame: .zero, device: renderer.device)
        view.delegate = renderer
        view.colorPixelFormat = .bgra8Unorm
        view.depthStencilPixelFormat = .depth32Float
        view.clearColor = MTLClearColor(red: 0.45, green: 0.72, blue: 0.95, alpha: 1)
        view.preferredFramesPerSecond = 120
        view.isMultipleTouchEnabled = true
        return view
    }

    func updateUIView(_ uiView: MTKView, context: Context) {}
}

struct GameView: View {
    @EnvironmentObject var app: AppState
    @StateObject private var holder = RendererHolder()
    @State private var breakProgress: Float = 0
    @State private var hasTarget: Bool = false
    @State private var sneakToggleState = false
    @State private var lookDrag: CGSize = .zero
    @State private var joyOffset: CGSize = .zero
    @State private var joyActive = false
    @State private var showInventory = false
    @State private var selectedBlock: UInt32 = 3

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            MetalGameView(renderer: holder.renderer)
                .ignoresSafeArea()
                .onAppear {
                    holder.renderer.holdDelayMs = UInt32(app.holdBreakDelay)
                    holder.renderer.onUpdateHUD = { prog, hit in
                        DispatchQueue.main.async {
                            self.breakProgress = prog
                            self.hasTarget = hit
                        }
                    }
                    applyControlSettings()
                }

            // Область обзора (свайп)
            Color.clear
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 1)
                        .onChanged { val in
                            let dx = Float(val.translation.width - lookDrag.width)
                            let dy = Float(val.translation.height - lookDrag.height)
                            holder.renderer.lookDX += dx * 0.12
                            holder.renderer.lookDY += dy * 0.12
                            lookDrag = val.translation
                        }
                        .onEnded { _ in lookDrag = .zero }
                )

            // Прицел
            VStack {
                Spacer()
                ZStack {
                    Circle().stroke(Color.white.opacity(0.8), lineWidth: 1.5).frame(width: 22, height: 22)
                    Circle().fill(hasTarget ? VoxelTheme.green : Color.white.opacity(0.8)).frame(width: 5, height: 5)
                }
                if breakProgress > 0.01 {
                    ProgressView(value: Double(breakProgress))
                        .frame(width: 70)
                        .tint(VoxelTheme.green)
                        .padding(.top, 4)
                }
                Spacer()
            }
            .allowsHitTesting(false)

            // Верхняя панель
            VStack {
                HStack {
                    Button {
                        app.showGame = false
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "xmark")
                            Text("Выход")
                        }
                        .font(.system(size: 13, weight: .bold))
                        .padding(.horizontal, 12).padding(.vertical, 8)
                        .background(Color.black.opacity(0.55))
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                    Spacer()
                    Text("Java 1.12.2 • Rust+Metal")
                        .font(.system(size: 12, weight: .bold))
                        .padding(.horizontal, 10).padding(.vertical, 6)
                        .background(Color.black.opacity(0.45))
                        .foregroundColor(VoxelTheme.green)
                        .cornerRadius(10)
                }
                .padding(.horizontal, 14)
                .padding(.top, 10)
                Spacer()
            }

            // Нижнее сенсорное управление
            VStack {
                Spacer()
                HStack(alignment: .bottom) {
                    // Джойстик / крестовина
                    ZStack {
                        Circle()
                            .fill(Color.black.opacity(0.45))
                            .frame(width: 130, height: 130)
                            .overlay(Circle().stroke(Color.white.opacity(0.25), lineWidth: 1.5))
                        Circle()
                            .fill(VoxelTheme.green.opacity(0.75))
                            .frame(width: 54, height: 54)
                            .offset(joyOffset)
                    }
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { val in
                                let maxR: CGFloat = 42
                                let dx = val.translation.width
                                let dy = val.translation.height
                                let len = max(1, sqrt(dx*dx + dy*dy))
                                let clamped = min(len, maxR)
                                let ox = dx / len * clamped
                                let oy = dy / len * clamped
                                joyOffset = CGSize(width: ox, height: oy)
                                holder.renderer.inputMX = Float(ox / maxR)
                                holder.renderer.inputMZ = Float(-oy / maxR)
                            }
                            .onEnded { _ in
                                joyOffset = .zero
                                holder.renderer.inputMX = 0
                                holder.renderer.inputMZ = 0
                            }
                    )

                    Spacer()

                    // Кнопки действий справа
                    VStack(alignment: .trailing, spacing: 12) {
                        HStack(spacing: 12) {
                            actionButton("Ломать", icon: "hammer.fill", active: false)
                                .onLongPressGesture(minimumDuration: 0.01, maximumDistance: 50, pressing: { pressing in
                                    holder.renderer.breakActive = pressing
                                }, perform: {})
                            actionButton("Ставить", icon: "square.stack.3d.up.fill", active: false)
                                .onTapGesture {
                                    holder.renderer.placeQueued = true
                                }
                        }
                        HStack(spacing: 12) {
                            actionButton("Блоки", icon: "square.grid.2x2.fill", active: showInventory) {
                                showInventory.toggle()
                            }
                            actionButton("Shift", icon: "figure.walk", active: sneakToggleState) {
                                handleSneakPress()
                            }
                            actionButton("Прыжок", icon: "arrow.up.circle.fill", active: false) {
                                holder.renderer.jumpQueued = true
                            }
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 24)
            }

            // Выбор блока
            if showInventory {
                VStack {
                    Spacer()
                    HStack(spacing: 10) {
                        ForEach([(1, "🌿", "Трава"), (2, "🟫", "Земля"), (3, "🪨", "Камень"), (4, "🪵", "Дерево"), (5, "🍃", "Листва"), (6, "🟨", "Песок")], id: \.0) { b in
                            Button {
                                selectedBlock = UInt32(b.0)
                                voxel_select_block(selectedBlock)
                            } label: {
                                VStack(spacing: 2) {
                                    Text(b.1).font(.title2)
                                    Text(b.2).font(.system(size: 10, weight: .bold)).foregroundColor(.white)
                                }
                                .padding(8)
                                .background(selectedBlock == UInt32(b.0) ? VoxelTheme.green.opacity(0.4) : Color.black.opacity(0.65))
                                .cornerRadius(10)
                            }
                        }
                    }
                    .padding(.bottom, 175)
                }
            }
        }
    }

    private func handleSneakPress() {
        if app.sneakMode.contains("Tap") {
            sneakToggleState.toggle()
            holder.renderer.sneakActive = sneakToggleState
        }
    }

    private func applyControlSettings() {
        holder.renderer.holdDelayMs = UInt32(app.holdBreakDelay)
        voxel_select_block(selectedBlock)
    }

    private func actionButton(_ title: String, icon: String, active: Bool, action: @escaping () -> Void = {}) -> some View {
        Button(action: action) {
            VStack(spacing: 3) {
                Image(systemName: icon).font(.system(size: 18))
                Text(title).font(.system(size: 10, weight: .bold))
            }
            .frame(width: 64, height: 64)
            .background(active ? VoxelTheme.green.opacity(0.55) : Color.black.opacity(0.5))
            .foregroundColor(.white)
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.22), lineWidth: 1))
            .cornerRadius(16)
        }
    }
}

final class RendererHolder: ObservableObject {
    let renderer = VoxelMetalRenderer()
}

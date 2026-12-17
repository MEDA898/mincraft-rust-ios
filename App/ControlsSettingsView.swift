import SwiftUI

struct ControlsSettingsView: View {
    @EnvironmentObject var app: AppState
    @State private var tapSneak = false

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                HStack(spacing: 10) {
                    ForEach(["Сенсор", "Джойстик"], id: \.self) { mode in
                        Button {
                            app.controlMode = mode
                        } label: {
                            HStack {
                                Image(systemName: mode == "Сенсор" ? "hand.tap.fill" : "gamecontroller.fill")
                                Text(mode).fontWeight(.bold)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(app.controlMode == mode ? VoxelTheme.greenDark : VoxelTheme.card)
                            .foregroundColor(app.controlMode == mode ? VoxelTheme.green : VoxelTheme.textSub)
                            .cornerRadius(14)
                        }
                    }
                }

                VoxelCard {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: "square.grid.2x2.fill").foregroundColor(VoxelTheme.green)
                            Text("СТИЛЬ КНОПОК").font(.system(size: 13, weight: .bold)).foregroundColor(.white)
                        }
                        HStack(spacing: 10) {
                            styleButton("Классика")
                            styleButton("Bedrock")
                        }
                        Text("Текущие полупрозрачные тёмные скруглённые кнопки и круглый джойстик.")
                            .font(.system(size: 12)).foregroundColor(VoxelTheme.textSub)
                    }
                }

                VoxelCard {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: "figure.walk").foregroundColor(VoxelTheme.green)
                            Text("Режим Sneak (Shift)").font(.system(size: 15, weight: .bold)).foregroundColor(.white)
                        }
                        Text("Выберите, как работает приседание: удерживать кнопку пальцем или переключать одним тапом.")
                            .font(.system(size: 12)).foregroundColor(VoxelTheme.textSub)
                        HStack(spacing: 10) {
                            sneakButton("Удержание (Hold)")
                            sneakButton("Нажатие (Tap)")
                        }
                    }
                }

                VoxelCard {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: "hand.point.up.left.fill").foregroundColor(VoxelTheme.green)
                            Text("Ломание удержанием").font(.system(size: 15, weight: .bold)).foregroundColor(.white)
                            Spacer()
                            Toggle("", isOn: $app.holdBreakEnabled).labelsHidden().tint(VoxelTheme.green)
                        }
                        HStack {
                            Text("Ломание/атака удержанием").font(.system(size: 13)).foregroundColor(VoxelTheme.textSub)
                            Spacer()
                        }
                        HStack {
                            Text("Задержка срабатывания:").font(.system(size: 13)).foregroundColor(.white)
                            Spacer()
                            Text("\(Int(app.holdBreakDelay)) мс")
                                .font(.system(size: 14, weight: .bold, design: .monospaced))
                                .foregroundColor(VoxelTheme.green)
                        }
                        Slider(value: $app.holdBreakDelay, in: 100...1000, step: 10)
                            .tint(VoxelTheme.green)
                        Text("Задержка перед началом ломания блока при удержании пальца")
                            .font(.system(size: 12)).foregroundColor(VoxelTheme.textSub)
                    }
                }

                VoxelCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("УПРАВЛЕНИЕ В ИНВЕНТАРЕ")
                            .font(.system(size: 12, weight: .bold)).foregroundColor(VoxelTheme.textSub)
                        Text("В игре доступна панель выбора блоков (камень, трава, дерево, листва, песок).")
                            .font(.system(size: 13)).foregroundColor(VoxelTheme.textSub)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 90)
        }
    }

    private func styleButton(_ title: String) -> some View {
        Button {
            app.buttonStyle = title
        } label: {
            HStack(spacing: 6) {
                Image(systemName: app.buttonStyle == title ? "checkmark.circle.fill" : "circle")
                Text(title).fontWeight(.bold)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(app.buttonStyle == title ? VoxelTheme.greenDark : VoxelTheme.cardDark)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(app.buttonStyle == title ? VoxelTheme.green : Color.clear, lineWidth: 1))
            .foregroundColor(app.buttonStyle == title ? VoxelTheme.green : VoxelTheme.textSub)
            .cornerRadius(12)
        }
    }

    private func sneakButton(_ title: String) -> some View {
        Button {
            app.sneakMode = title
        } label: {
            HStack(spacing: 6) {
                Image(systemName: app.sneakMode == title ? "checkmark.circle.fill" : "circle")
                Text(title).fontWeight(.bold)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(app.sneakMode == title ? VoxelTheme.greenDark : VoxelTheme.cardDark)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(app.sneakMode == title ? VoxelTheme.green : Color.clear, lineWidth: 1))
            .foregroundColor(app.sneakMode == title ? VoxelTheme.green : VoxelTheme.textSub)
            .cornerRadius(12)
        }
    }
}

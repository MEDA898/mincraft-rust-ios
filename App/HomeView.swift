import SwiftUI

struct HomeView: View {
    @EnvironmentObject var app: AppState

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                VoxelCard {
                    HStack {
                        Circle().fill(VoxelTheme.green).frame(width: 10, height: 10)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Готово к запуску")
                                .font(.system(size: 16, weight: .bold)).foregroundColor(.white)
                            Text(app.resourceStatus)
                                .font(.system(size: 12)).foregroundColor(VoxelTheme.textSub)
                        }
                        Spacer()
                        Text("AArch64")
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundColor(VoxelTheme.green)
                            .padding(.horizontal, 8).padding(.vertical, 4)
                            .background(VoxelTheme.green.opacity(0.15))
                            .cornerRadius(8)
                    }
                }

                Button {
                    app.showGame = true
                } label: {
                    HStack {
                        Image(systemName: "play.fill").font(.system(size: 22))
                        VStack(alignment: .leading, spacing: 2) {
                            Text("ИГРАТЬ").font(.system(size: 22, weight: .black))
                            Text(app.installedVersionLabel).font(.system(size: 12, weight: .semibold)).opacity(0.85)
                        }
                        Spacer()
                        Image(systemName: "chevron.down").font(.system(size: 16, weight: .bold))
                    }
                    .padding(.horizontal, 20).padding(.vertical, 16)
                    .background(
                        LinearGradient(colors: [VoxelTheme.green, Color(red: 0.1, green: 0.72, blue: 0.42)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .foregroundColor(.black)
                    .cornerRadius(20)
                    .shadow(color: VoxelTheme.green.opacity(0.35), radius: 14, y: 6)
                }

                // Кнопка установки ресурсов 26.3 / 1.12.2
                VoxelCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("РЕСУРСЫ JAVA EDITION")
                            .font(.system(size: 12, weight: .bold)).foregroundColor(VoxelTheme.textSub)
                        HStack(spacing: 10) {
                            Button {
                                app.installVersionResources("Java 26.3")
                            } label: {
                                HStack {
                                    Image(systemName: "arrow.down.circle.fill")
                                    Text("Установить 26.3")
                                }
                                .font(.system(size: 13, weight: .bold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(VoxelTheme.greenDark)
                                .foregroundColor(VoxelTheme.green)
                                .cornerRadius(12)
                            }
                            Button {
                                app.installVersionResources("Java 1.12.2")
                            } label: {
                                HStack {
                                    Image(systemName: "shippingbox.fill")
                                    Text("Установить 1.12.2")
                                }
                                .font(.system(size: 13, weight: .bold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(VoxelTheme.cardDark)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                            }
                        }
                        if app.resourcesDownloading {
                            ProgressView(value: app.resourceProgress).tint(VoxelTheme.green)
                        }
                    }
                }

                VoxelCard {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("> ТЕКУЩИЙ РЕЛИЗ: v0.16.1-b1")
                                .font(.system(size: 13, weight: .bold, design: .monospaced))
                                .foregroundColor(VoxelTheme.yellow)
                            Spacer()
                            Text("ALPHA")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(VoxelTheme.yellow)
                                .padding(.horizontal, 8).padding(.vertical, 3)
                                .background(VoxelTheme.yellow.opacity(0.2))
                                .cornerRadius(6)
                        }
                        Text("• Исправлена загрузка ресурсов с нового сервера\n• Стабильное скачивание с поддержкой докачки\n• Улучшена производительность и исправлены вылеты")
                            .font(.system(size: 12))
                            .foregroundColor(Color.white.opacity(0.8))
                    }
                    .padding(14)
                    .background(VoxelTheme.cardDark)
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(VoxelTheme.yellow.opacity(0.45), lineWidth: 1))
                    .cornerRadius(16)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("ДРУЗЬЯ И ЧАТ")
                        .font(.system(size: 12, weight: .bold)).foregroundColor(VoxelTheme.textSub)
                    VoxelCard {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack(spacing: 12) {
                                Image(systemName: "person.2.fill")
                                    .foregroundColor(VoxelTheme.green)
                                    .font(.system(size: 22))
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(app.voxelLoggedIn ? "Вы вошли как \(app.voxelNick)" : "Аккаунт не подключён")
                                        .font(.system(size: 15, weight: .bold)).foregroundColor(.white)
                                    Text("Войдите или зарегистрируйтесь в «Профиле», чтобы искать игроков, добавлять друзей и общаться в чате.")
                                        .font(.system(size: 12)).foregroundColor(VoxelTheme.textSub)
                                }
                            }
                            Text("Открыть Профиль")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(VoxelTheme.green)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(VoxelTheme.greenDark.opacity(0.6))
                                .cornerRadius(12)
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 90)
        }
    }
}

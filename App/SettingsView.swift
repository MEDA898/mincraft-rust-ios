import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var app: AppState

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                VoxelCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("MICROSOFT АККАУНТ")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(VoxelTheme.textSub)
                        HStack {
                            Image(systemName: "key.fill").foregroundColor(VoxelTheme.textSub)
                            Text("Вход через Microsoft (лицензия)")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(.white)
                            Spacer()
                            Toggle("", isOn: $app.microsoftLogin)
                                .labelsHidden()
                                .tint(VoxelTheme.green)
                        }
                        Text("По стоку выключено: игра запускается с вашим оффлайн-ником, как обычно.")
                            .font(.system(size: 12))
                            .foregroundColor(VoxelTheme.textSub)
                    }
                }

                VoxelCard {
                    VStack(alignment: .leading, spacing: 14) {
                        Text("ИНТЕРФЕЙС И СОБЫТИЯ")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(VoxelTheme.textSub)

                        HStack {
                            Text("Язык лаунчера:").font(.system(size: 15, weight: .semibold)).foregroundColor(.white)
                            Spacer()
                            Picker("", selection: $app.launcherLang) {
                                Text("Русский").tag("Русский")
                                Text("English").tag("English")
                            }
                            .pickerStyle(.menu)
                            .tint(VoxelTheme.green)
                            .padding(.horizontal, 8)
                            .background(VoxelTheme.green.opacity(0.12))
                            .cornerRadius(10)
                        }

                        Divider().background(Color.white.opacity(0.08))

                        HStack {
                            Text("❄️").font(.title3)
                            Text("Зимний ивент").font(.system(size: 15, weight: .bold)).foregroundColor(.white)
                            Spacer()
                            Toggle("", isOn: $app.winterEvent).labelsHidden().tint(VoxelTheme.green)
                        }
                        Text("Плавный снегопад и зимние акценты в шапке лаунчера.")
                            .font(.system(size: 12)).foregroundColor(VoxelTheme.textSub)
                    }
                }

                VoxelCard {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Image(systemName: "speedometer").foregroundColor(VoxelTheme.green)
                            Text("ProMotion 120Hz").font(.system(size: 15, weight: .bold)).foregroundColor(.white)
                            Spacer()
                            Toggle("", isOn: $app.proMotion).labelsHidden().tint(VoxelTheme.green)
                        }
                        Text("Частота кадров разблокирована до 120 FPS.")
                            .font(.system(size: 12)).foregroundColor(VoxelTheme.textSub)
                    }
                }

                VoxelCard {
                    VStack(alignment: .leading, spacing: 14) {
                        Text("ПРОИЗВОДИТЕЛЬНОСТЬ")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(VoxelTheme.textSub)
                        HStack {
                            Text("Масштаб рендера:").font(.system(size: 15, weight: .semibold)).foregroundColor(.white)
                            Spacer()
                            Picker("", selection: $app.renderScale) {
                                Text("50%").tag("50%")
                                Text("75%").tag("75%")
                                Text("100% (Нативное)").tag("100% (Нативное)")
                            }
                            .pickerStyle(.menu)
                            .tint(VoxelTheme.green)
                            .padding(.horizontal, 8)
                            .background(VoxelTheme.green.opacity(0.12))
                            .cornerRadius(10)
                        }
                        Divider().background(Color.white.opacity(0.08))
                        HStack {
                            Text("Выделение памяти RAM:").font(.system(size: 15, weight: .semibold)).foregroundColor(.white)
                            Spacer()
                            Picker("", selection: $app.ramAlloc) {
                                Text("Авто (Реком.)").tag("Авто (Реком.)")
                                Text("2 ГБ").tag("2 ГБ")
                                Text("4 ГБ").tag("4 ГБ")
                            }
                            .pickerStyle(.menu)
                            .tint(VoxelTheme.green)
                            .padding(.horizontal, 8)
                            .background(VoxelTheme.green.opacity(0.12))
                            .cornerRadius(10)
                        }
                        Text(app.ramLabel)
                            .font(.system(size: 12)).foregroundColor(VoxelTheme.textSub)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 90)
        }
    }
}

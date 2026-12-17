import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var app: AppState
    @State private var tab = 0

    var body: some View {
        ZStack {
            VoxelTheme.bg.ignoresSafeArea()

            if app.winterEvent {
                SnowOverlay(count: 28).ignoresSafeArea()
            }

            VStack(spacing: 0) {
                VoxelHeader()
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 10)

                Group {
                    switch tab {
                    case 0: HomeView()
                    case 1: ControlsSettingsView()
                    case 2: AddonsView()
                    case 3: ProfileView()
                    default: SettingsView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }

            VStack {
                Spacer()
                HStack(spacing: 0) {
                    tabButton(0, "Главная", "play.circle.fill")
                    tabButton(1, "Управление", "gamecontroller.fill")
                    tabButton(2, "Дополнения", "puzzlepiece.fill")
                    tabButton(3, "Профиль", "person.crop.circle.fill")
                    tabButton(4, "Настройки", "gearshape.fill")
                }
                .padding(.vertical, 8)
                .padding(.horizontal, 8)
                .background(Color(red: 0.07, green: 0.09, blue: 0.12).opacity(0.95))
                .overlay(RoundedRectangle(cornerRadius: 24).stroke(VoxelTheme.border, lineWidth: 1))
                .cornerRadius(24)
                .padding(.horizontal, 12)
                .padding(.bottom, 6)
            }
        }
    }

    private func tabButton(_ index: Int, _ title: String, _ icon: String) -> some View {
        Button {
            tab = index
        } label: {
            VStack(spacing: 3) {
                Image(systemName: icon).font(.system(size: 18))
                Text(title).font(.system(size: 10, weight: .semibold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(tab == index ? VoxelTheme.greenDark.opacity(0.8) : Color.clear)
            .foregroundColor(tab == index ? VoxelTheme.green : VoxelTheme.textSub)
            .cornerRadius(14)
        }
    }
}

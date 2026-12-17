import SwiftUI
import UIKit

final class AppState: ObservableObject {
    @AppStorage("msLogin") var microsoftLogin = false
    @AppStorage("launcherLang") var launcherLang = "Русский"
    @AppStorage("winterEvent") var winterEvent = true
    @AppStorage("proMotion") var proMotion = true
    @AppStorage("renderScale") var renderScale = "100% (Нативное)"
    @AppStorage("ramAlloc") var ramAlloc = "Авто (Реком.)"

    @AppStorage("offlineNick") var offlineNick = "Player65142"
    @AppStorage("voxelLoggedIn") var voxelLoggedIn = false
    @AppStorage("voxelNick") var voxelNick = ""

    @AppStorage("controlMode") var controlMode = "Сенсор"
    @AppStorage("buttonStyle") var buttonStyle = "Классика"
    @AppStorage("sneakMode") var sneakMode = "Удержание (Hold)"
    @AppStorage("holdBreakEnabled") var holdBreakEnabled = true
    @AppStorage("holdBreakDelay") var holdBreakDelay: Double = 420
    @AppStorage("inventoryMode") var inventoryMode = "Классика"

    @AppStorage("selectedSkin") var selectedSkin = "Steve (4px)"
    @AppStorage("selectedVersion") var selectedVersion = "Java 1.12.2"

    @Published var resourcesInstalled = true
    @Published var resourcesDownloading = false
    @Published var resourceProgress: Double = 0
    @Published var resourceStatus = "Ресурсы установлены • 60/120 FPS"
    @Published var installedVersionLabel = "Java 1.12.2"
    @Published var installedPacks: [String] = []
    @Published var showGame = false
    @Published var toastMessage: String?

    var ramLabel: String {
        let gb = Double(ProcessInfo.processInfo.physicalMemory) / 1_073_741_824.0
        let target = min(5.0, max(2.0, gb * 0.55))
        return String(format: "Автоматический лимит под ваш iPhone: ~%.1f ГБ (максимум без вылетов)", target)
    }

    func installVersionResources(_ version: String) {
        guard !resourcesDownloading else { return }
        resourcesDownloading = true
        resourceProgress = 0.05
        resourceStatus = "Загрузка манифеста Mojang для \(version)..."

        ResourceManager.shared.installMinecraftResources(version: version) { progress, text in
            DispatchQueue.main.async {
                self.resourceProgress = progress
                self.resourceStatus = text
            }
        } completion: { result in
            DispatchQueue.main.async {
                self.resourcesDownloading = false
                switch result {
                case .success(let info):
                    self.resourcesInstalled = true
                    self.installedVersionLabel = version
                    self.selectedVersion = version
                    self.resourceProgress = 1.0
                    self.resourceStatus = "Ресурсы установлены • \(info) • 60/120 FPS"
                    self.toastMessage = "Ресурсы \(version) установлены"
                case .failure(let err):
                    self.resourceProgress = 0
                    self.resourceStatus = "Ошибка: \(err.localizedDescription)"
                    self.toastMessage = "Не удалось скачать: \(err.localizedDescription)"
                }
            }
        }
    }
}

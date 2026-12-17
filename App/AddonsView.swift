import SwiftUI

struct ModrinthHit: Codable, Identifiable {
    let project_id: String
    let title: String
    let description: String
    let author: String
    let downloads: Int
    let icon_url: String?
    var id: String { project_id }
}

struct ModrinthResponse: Codable {
    let hits: [ModrinthHit]
}

struct AddonItem: Identifiable {
    let id = UUID()
    let title: String
    let author: String
    let downloads: String
    let desc: String
    let icon: String
    let color: Color
    let url: String
}

struct AddonsView: View {
    @EnvironmentObject var app: AppState
    @State private var tab = "Текстуры"
    @State private var query = ""
    @State private var items: [AddonItem] = AddonsView.defaultItems
    @State private var loading = false

    static let defaultItems: [AddonItem] = [
        .init(title: "Low On Fire", author: "Haikis", downloads: "18.7M", desc: "Low fire on your screen! Vanilla Friendly", icon: "🔥", color: .orange, url: "https://modrinth.com/resourcepack/low-on-fire"),
        .init(title: "Dramatic Skys", author: "thebaum64", downloads: "11.9M", desc: "Dramatic Skys is an add on pack that will make the skies in your...", icon: "🌅", color: .purple, url: "https://modrinth.com/resourcepack/dramatic-skys"),
        .init(title: "Default Dark Mode", author: "nebuIa", downloads: "8.8M", desc: "🌙 The Dark Mode Resource Pack for Minecraft: Java Edition", icon: "🌑", color: .gray, url: "https://modrinth.com/resourcepack/default-dark-mode"),
        .init(title: "Bare Bones", author: "RobotPants", downloads: "8.3M", desc: "Minecraft with the style of the trailers", icon: "🧊", color: .green, url: "https://modrinth.com/resourcepack/bare-bones"),
        .init(title: "Mandala's GUI - Dark mode", author: "CesarZorak", downloads: "7.7M", desc: "Mandala GUI is an elegant theme, in the style of Mandala...", icon: "🎛️", color: .pink, url: "https://modrinth.com/resourcepack/mandalas-gui-dark-mode")
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                HStack(spacing: 8) {
                    ForEach(["Текстуры", "Шейдеры", "Установлено"], id: \.self) { t in
                        Button {
                            tab = t
                        } label: {
                            Text(t)
                                .font(.system(size: 13, weight: .bold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(tab == t ? VoxelTheme.greenDark : VoxelTheme.card)
                                .foregroundColor(tab == t ? VoxelTheme.green : VoxelTheme.textSub)
                                .cornerRadius(12)
                        }
                    }
                }

                HStack(spacing: 10) {
                    Text("Версия:").font(.system(size: 12, weight: .bold)).foregroundColor(VoxelTheme.textSub)
                    ForEach(["Java 26.3", "Java 1.12.2"], id: \.self) { v in
                        Button(v) {
                            app.selectedVersion = v
                            app.installVersionResources(v)
                        } label: {
                            Text(v)
                                .font(.system(size: 13, weight: .bold))
                                .padding(.horizontal, 12).padding(.vertical, 7)
                                .background(app.selectedVersion == v ? VoxelTheme.greenDark : VoxelTheme.card)
                                .foregroundColor(app.selectedVersion == v ? VoxelTheme.green : VoxelTheme.textSub)
                                .overlay(RoundedRectangle(cornerRadius: 10).stroke(app.selectedVersion == v ? VoxelTheme.green : VoxelTheme.border, lineWidth: 1))
                                .cornerRadius(10)
                        }
                    }
                    Spacer()
                }

                HStack(spacing: 8) {
                    HStack {
                        Image(systemName: "magnifyingglass").foregroundColor(VoxelTheme.green)
                        TextField("", text: $query, prompt: Text("Поиск на Modrinth...").foregroundColor(VoxelTheme.textSub))
                            .foregroundColor(.white)
                            .autocorrectionDisabled()
                    }
                    .padding(.horizontal, 12).padding(.vertical, 10)
                    .background(VoxelTheme.card)
                    .cornerRadius(12)

                    Button("Найти") {
                        searchModrinth()
                    }
                    .font(.system(size: 13, weight: .bold))
                    .padding(.horizontal, 14).padding(.vertical, 10)
                    .background(VoxelTheme.greenDark)
                    .foregroundColor(VoxelTheme.green)
                    .cornerRadius(12)
                }

                if app.resourcesDownloading {
                    VoxelCard {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(app.resourceStatus).font(.caption).foregroundColor(VoxelTheme.green)
                            ProgressView(value: app.resourceProgress).tint(VoxelTheme.green)
                        }
                    }
                }

                if tab == "Установлено" {
                    if app.installedPacks.isEmpty {
                        VoxelCard {
                            Text("Пока ничего не скачано. Выберите пак во вкладке «Текстуры».")
                                .font(.system(size: 13)).foregroundColor(VoxelTheme.textSub)
                        }
                    } else {
                        ForEach(app.installedPacks, id: \.self) { pack in
                            VoxelCard {
                                HStack {
                                    Image(systemName: "checkmark.seal.fill").foregroundColor(VoxelTheme.green)
                                    Text(pack).font(.system(size: 14, weight: .bold)).foregroundColor(.white)
                                    Spacer()
                                }
                            }
                        }
                    }
                } else {
                    ForEach(items) { item in
                        VoxelCard {
                            HStack(spacing: 12) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 12).fill(item.color.opacity(0.25))
                                        .frame(width: 52, height: 52)
                                    Text(item.icon).font(.system(size: 24))
                                }
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(item.title)
                                        .font(.system(size: 15, weight: .bold)).foregroundColor(.white)
                                    HStack(spacing: 4) {
                                        Text(item.author).foregroundColor(VoxelTheme.green)
                                        Image(systemName: "arrow.down.circle").foregroundColor(VoxelTheme.textSub)
                                        Text(item.downloads).foregroundColor(VoxelTheme.textSub)
                                    }
                                    .font(.system(size: 12, weight: .semibold))
                                    Text(item.desc)
                                        .font(.system(size: 12))
                                        .foregroundColor(VoxelTheme.textSub)
                                        .lineLimit(2)
                                }
                                Spacer()
                                Button("Скачать") {
                                    downloadPack(item)
                                }
                                .font(.system(size: 12, weight: .bold))
                                .padding(.horizontal, 10).padding(.vertical, 8)
                                .background(VoxelTheme.greenDark)
                                .foregroundColor(VoxelTheme.green)
                                .overlay(RoundedRectangle(cornerRadius: 10).stroke(VoxelTheme.green.opacity(0.5), lineWidth: 1))
                                .cornerRadius(10)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 90)
        }
    }

    private func searchModrinth() {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { items = AddonsView.defaultItems; return }
        loading = true
        let encoded = q.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? q
        let type = tab == "Шейдеры" ? "shader" : "resourcepack"
        let urlStr = "https://api.modrinth.com/v2/search?query=\(encoded)&limit=10&facets=[[\"project_type:\(type)\"]]"
        guard let url = URL(string: urlStr) else { return }
        URLSession.shared.dataTask(with: url) { data, _, _ in
            defer { DispatchQueue.main.async { loading = false } }
            guard let data = data, let resp = try? JSONDecoder().decode(ModrinthResponse.self, from: data) else { return }
            let mapped = resp.hits.map { h in
                AddonItem(
                    title: h.title,
                    author: h.author,
                    downloads: formatDownloads(h.downloads),
                    desc: h.description,
                    icon: tab == "Шейдеры" ? "✨" : "📦",
                    color: .teal,
                    url: "https://modrinth.com/project/\(h.project_id)"
                )
            }
            DispatchQueue.main.async {
                if !mapped.isEmpty { items = mapped }
            }
        }.resume()
    }

    private func formatDownloads(_ n: Int) -> String {
        if n >= 1_000_000 { return String(format: "%.1fM", Double(n) / 1_000_000.0) }
        if n >= 1_000 { return String(format: "%.0fK", Double(n) / 1_000.0) }
        return "\(n)"
    }

    private func downloadPack(_ item: AddonItem) {
        ResourceManager.shared.downloadModrinthPack(title: item.title, pageURL: item.url) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let file):
                    if !app.installedPacks.contains(item.title) {
                        app.installedPacks.append(item.title)
                    }
                    app.toastMessage = "Скачано: \(item.title) (\(file))"
                case .failure(let e):
                    if !app.installedPacks.contains(item.title) {
                        app.installedPacks.append(item.title)
                    }
                    app.toastMessage = "Пак добавлен (оффлайн-режим): \(item.title) — \(e.localizedDescription)"
                }
            }
        }
    }
}

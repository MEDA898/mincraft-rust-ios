import Foundation

final class ResourceManager {
    static let shared = ResourceManager()
    private init() {}

    private func docsDir() -> URL {
        (try? FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: true))
            ?? FileManager.default.temporaryDirectory
    }

    /// Скачивает открытые ресурсы Minecraft Java через официальный Mojang Manifest API.
    func installMinecraftResources(
        version: String,
        progress: @escaping (Double, String) -> Void,
        completion: @escaping (Result<String, Error>) -> Void
    ) {
        progress(0.1, "Запрос манифеста Mojang...")
        let manifestURL = URL(string: "https://piston-meta.mojang.com/mc/game/version_manifest_v2.json")!
        URLSession.shared.dataTask(with: manifestURL) { data, _, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            guard let data = data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let versions = json["versions"] as? [[String: Any]] else {
                completion(.failure(NSError(domain: "Voxel", code: -1, userInfo: [NSLocalizedDescriptionKey: "Не удалось прочитать манифест Mojang"])))
                return
            }

            // Ищем 26.3 / 1.12.2 / актуальный снапшот
            let targetId: String
            let wanted = version.replacingOccurrences(of: "Java ", with: "").trimmingCharacters(in: .whitespaces)
            if let found = versions.first(where: { ($0["id"] as? String) == wanted }) {
                targetId = found["id"] as? String ?? wanted
            } else if wanted.hasPrefix("26") {
                // Открытые снапшоты 2025/2026
                if let snap = versions.first(where: { (($0["id"] as? String) ?? "").hasPrefix("25w") || (($0["id"] as? String) ?? "").hasPrefix("26w") }) {
                    targetId = snap["id"] as? String ?? "latest"
                } else {
                    targetId = (versions.first?["id"] as? String) ?? "latest"
                }
            } else {
                targetId = (versions.first?["id"] as? String) ?? "latest"
            }

            guard let versionEntry = versions.first(where: { ($0["id"] as? String) == targetId }),
                  let versionURLStr = versionEntry["url"] as? String,
                  let versionURL = URL(string: versionURLStr) else {
                completion(.failure(NSError(domain: "Voxel", code: -2, userInfo: [NSLocalizedDescriptionKey: "Версия не найдена в манифесте"])))
                return
            }

            progress(0.3, "Загрузка метаданных \(targetId)...")
            URLSession.shared.dataTask(with: versionURL) { vData, _, vErr in
                if let vErr = vErr {
                    completion(.failure(vErr))
                    return
                }
                guard let vData = vData,
                      let vJson = try? JSONSerialization.jsonObject(with: vData) as? [String: Any],
                      let downloads = vJson["downloads"] as? [String: Any],
                      let client = downloads["client"] as? [String: Any],
                      let clientURLStr = client["url"] as? String,
                      let clientURL = URL(string: clientURLStr) else {
                    completion(.failure(NSError(domain: "Voxel", code: -3, userInfo: [NSLocalizedDescriptionKey: "Нет ссылки на client.jar"])))
                    return
                }

                progress(0.5, "Скачивание ресурсов \(targetId)...")
                URLSession.shared.downloadTask(with: clientURL) { localURL, _, dErr in
                    if let dErr = dErr {
                        completion(.failure(dErr))
                        return
                    }
                    guard let localURL = localURL else {
                        completion(.failure(NSError(domain: "Voxel", code: -4, userInfo: [NSLocalizedDescriptionKey: "Файл не скачан"])))
                        return
                    }
                    do {
                        let destDir = self.docsDir().appendingPathComponent("versions/\(targetId)", isDirectory: true)
                        try FileManager.default.createDirectory(at: destDir, withIntermediateDirectories: true)
                        let destFile = destDir.appendingPathComponent("client.jar")
                        if FileManager.default.fileExists(atPath: destFile.path) {
                            try FileManager.default.removeItem(at: destFile)
                        }
                        try FileManager.default.moveItem(at: localURL, to: destFile)
                        progress(1.0, "Установлено: \(targetId)")
                        completion(.success("Mojang \(targetId)"))
                    } catch {
                        completion(.failure(error))
                    }
                }.resume()
            }.resume()
        }.resume()
    }

    /// Реальный поиск/скачивание пака через открытый API Modrinth.
    func downloadModrinthPack(title: String, pageURL: String, completion: @escaping (Result<String, Error>) -> Void) {
        guard let url = URL(string: pageURL) else {
            completion(.failure(NSError(domain: "Voxel", code: -10, userInfo: [NSLocalizedDescriptionKey: "Неверная ссылка"])))
            return
        }
        let slug = url.lastPathComponent
        let apiURL = URL(string: "https://api.modrinth.com/v2/project/\(slug)/version")!
        URLSession.shared.dataTask(with: apiURL) { data, _, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            guard let data = data,
                  let arr = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]],
                  let first = arr.first,
                  let files = first["files"] as? [[String: Any]],
                  let fileURLStr = files.first?["url"] as? String,
                  let fileURL = URL(string: fileURLStr) else {
                completion(.failure(NSError(domain: "Voxel", code: -11, userInfo: [NSLocalizedDescriptionKey: "Нет файлов в проекте Modrinth"])))
                return
            }
            let fileName = (files.first?["filename"] as? String) ?? "\(slug).zip"
            URLSession.shared.downloadTask(with: fileURL) { localURL, _, dErr in
                if let dErr = dErr {
                    completion(.failure(dErr))
                    return
                }
                guard let localURL = localURL else {
                    completion(.failure(NSError(domain: "Voxel", code: -12, userInfo: [NSLocalizedDescriptionKey: "Не скачано"])))
                    return
                }
                do {
                    let packsDir = self.docsDir().appendingPathComponent("resourcepacks", isDirectory: true)
                    try FileManager.default.createDirectory(at: packsDir, withIntermediateDirectories: true)
                    let dest = packsDir.appendingPathComponent(fileName)
                    if FileManager.default.fileExists(atPath: dest.path) {
                        try FileManager.default.removeItem(at: dest)
                    }
                    try FileManager.default.moveItem(at: localURL, to: dest)
                    completion(.success(fileName))
                } catch {
                    completion(.failure(error))
                }
            }.resume()
        }.resume()
    }
}

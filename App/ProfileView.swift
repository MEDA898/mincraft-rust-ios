import SwiftUI
import SceneKit

struct ProfileView: View {
    @EnvironmentObject var app: AppState
    @State private var nickInput = ""
    @State private var passInput = ""
    @State private var isRegister = false
    @State private var errorText = ""

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                VoxelCard {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            Text("АККАУНТ VOXEL")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(VoxelTheme.textSub)
                            Spacer()
                            HStack(spacing: 4) {
                                Button("Вход") { isRegister = false }
                                    .padding(.horizontal, 10).padding(.vertical, 5)
                                    .background(isRegister ? Color.clear : VoxelTheme.greenDark)
                                    .foregroundColor(isRegister ? VoxelTheme.textSub : VoxelTheme.green)
                                    .cornerRadius(8)
                                Button("Регистрация") { isRegister = true }
                                    .padding(.horizontal, 10).padding(.vertical, 5)
                                    .background(isRegister ? VoxelTheme.greenDark : Color.clear)
                                    .foregroundColor(isRegister ? VoxelTheme.green : VoxelTheme.textSub)
                                    .cornerRadius(8)
                            }
                            .font(.system(size: 12, weight: .semibold))
                            .background(VoxelTheme.cardDark)
                            .cornerRadius(9)
                        }

                        TextField("", text: $nickInput, prompt: Text("Никнейм (3–24, A–Z, 0–9, _)").foregroundColor(VoxelTheme.textSub))
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .padding(12)
                            .background(VoxelTheme.cardDark)
                            .cornerRadius(12)
                            .foregroundColor(.white)

                        SecureField("", text: $passInput, prompt: Text("Пароль").foregroundColor(VoxelTheme.textSub))
                            .padding(12)
                            .background(VoxelTheme.cardDark)
                            .cornerRadius(12)
                            .foregroundColor(.white)

                        if !errorText.isEmpty {
                            Text(errorText).font(.caption).foregroundColor(.red)
                        }

                        Button {
                            loginAction()
                        } label: {
                            HStack {
                                Image(systemName: "arrow.right.circle.fill")
                                Text(isRegister ? "Зарегистрироваться" : "Войти в аккаунт")
                                    .fontWeight(.bold)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(VoxelTheme.green)
                            .foregroundColor(.black)
                            .cornerRadius(14)
                        }
                    }
                }

                VoxelCard {
                    HStack {
                        Text("Оффлайн ник:")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                        Spacer()
                        TextField("", text: $app.offlineNick)
                            .multilineTextAlignment(.trailing)
                            .font(.system(size: 15, weight: .bold, design: .monospaced))
                            .foregroundColor(VoxelTheme.green)
                            .padding(.horizontal, 10).padding(.vertical, 8)
                            .background(VoxelTheme.cardDark)
                            .cornerRadius(10)
                            .frame(maxWidth: 180)
                    }
                }

                VoxelCard {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("3D ПРЕДПРОСМОТР\nСКИНА")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(VoxelTheme.textSub)
                            Spacer()
                            HStack(spacing: 4) {
                                ForEach(["Steve (4px)", "Alex (3px)"], id: \.self) { skin in
                                    Button(skin) { app.selectedSkin = skin }
                                        .font(.system(size: 12, weight: .semibold))
                                        .padding(.horizontal, 10).padding(.vertical, 6)
                                        .background(app.selectedSkin == skin ? VoxelTheme.greenDark : Color.clear)
                                        .foregroundColor(app.selectedSkin == skin ? VoxelTheme.green : VoxelTheme.textSub)
                                        .cornerRadius(8)
                                }
                            }
                            .background(VoxelTheme.cardDark)
                            .cornerRadius(10)
                        }

                        SkinPreviewView(isAlex: app.selectedSkin.contains("Alex"))
                            .frame(height: 260)
                            .frame(maxWidth: .infinity)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 90)
        }
    }

    private func loginAction() {
        let pattern = "^[A-Za-z0-9_]{3,24}$"
        guard nickInput.range(of: pattern, options: .regularExpression) != nil else {
            errorText = "Ник: 3–24 символа (A-Z, 0-9, _)"
            return
        }
        guard passInput.count >= 3 else {
            errorText = "Пароль минимум 3 символа"
            return
        }
        errorText = ""
        app.voxelNick = nickInput
        app.offlineNick = nickInput
        app.voxelLoggedIn = true
        app.toastMessage = isRegister ? "Аккаунт создан (локально)" : "Вход выполнен"
    }
}

struct SkinPreviewView: UIViewRepresentable {
    let isAlex: Bool

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        view.backgroundColor = .clear
        view.allowsCameraControl = true
        view.autoenablesDefaultLighting = false
        view.scene = buildScene()
        return view
    }

    func updateUIView(_ uiView: SCNView, context: Context) {
        uiView.scene = buildScene()
    }

    private func box(w: CGFloat, h: CGFloat, d: CGFloat, color: UIColor, pos: SCNVector3) -> SCNNode {
        let geo = SCNBox(width: w, height: h, length: d, chamferRadius: 0)
        geo.firstMaterial?.diffuse.contents = color
        let node = SCNNode(geometry: geo)
        node.position = pos
        return node
    }

    private func buildScene() -> SCNScene {
        let scene = SCNScene()
        let root = SCNNode()
        scene.rootNode.addChildNode(root)

        let armW: CGFloat = isAlex ? 0.18 : 0.24
        let skin = UIColor(red: 0.78, green: 0.58, blue: 0.45, alpha: 1)
        let shirt = UIColor(red: 0.0, green: 0.68, blue: 0.68, alpha: 1)
        let pants = UIColor(red: 0.22, green: 0.20, blue: 0.55, alpha: 1)
        let shoes = UIColor(red: 0.35, green: 0.35, blue: 0.38, alpha: 1)
        let hair = UIColor(red: 0.32, green: 0.20, blue: 0.12, alpha: 1)

        let head = box(w: 0.5, h: 0.5, d: 0.5, color: skin, pos: SCNVector3(0, 1.25, 0))
        head.addChildNode(box(w: 0.52, h: 0.14, d: 0.52, color: hair, pos: SCNVector3(0, 0.2, 0)))
        head.addChildNode(box(w: 0.1, h: 0.08, d: 0.02, color: .white, pos: SCNVector3(-0.12, 0.03, 0.25)))
        head.addChildNode(box(w: 0.1, h: 0.08, d: 0.02, color: .white, pos: SCNVector3(0.12, 0.03, 0.25)))
        head.addChildNode(box(w: 0.05, h: 0.05, d: 0.02, color: UIColor(red: 0.2, green: 0.25, blue: 0.7, alpha: 1), pos: SCNVector3(-0.12, 0.03, 0.26)))
        head.addChildNode(box(w: 0.05, h: 0.05, d: 0.02, color: UIColor(red: 0.2, green: 0.25, blue: 0.7, alpha: 1), pos: SCNVector3(0.12, 0.03, 0.26)))
        root.addChildNode(head)

        root.addChildNode(box(w: 0.5, h: 0.72, d: 0.28, color: shirt, pos: SCNVector3(0, 0.62, 0)))
        root.addChildNode(box(w: armW, h: 0.72, d: 0.26, color: shirt, pos: SCNVector3(-0.25 - armW/2 + 0.02, 0.62, 0)))
        root.addChildNode(box(w: armW, h: 0.28, d: 0.26, color: skin, pos: SCNVector3(-0.25 - armW/2 + 0.02, 0.14, 0)))
        root.addChildNode(box(w: armW, h: 0.72, d: 0.26, color: shirt, pos: SCNVector3(0.25 + armW/2 - 0.02, 0.62, 0)))
        root.addChildNode(box(w: armW, h: 0.28, d: 0.26, color: skin, pos: SCNVector3(0.25 + armW/2 - 0.02, 0.14, 0)))

        root.addChildNode(box(w: 0.23, h: 0.68, d: 0.26, color: pants, pos: SCNVector3(-0.13, -0.05, 0)))
        root.addChildNode(box(w: 0.23, h: 0.68, d: 0.26, color: pants, pos: SCNVector3(0.13, -0.05, 0)))
        root.addChildNode(box(w: 0.24, h: 0.18, d: 0.27, color: shoes, pos: SCNVector3(-0.13, -0.48, 0)))
        root.addChildNode(box(w: 0.24, h: 0.18, d: 0.27, color: shoes, pos: SCNVector3(0.13, -0.48, 0)))

        root.eulerAngles.y = 0.35

        let cam = SCNNode()
        cam.camera = SCNCamera()
        cam.camera?.fieldOfView = 32
        cam.position = SCNVector3(0, 0.55, 3.6)
        cam.look(at: SCNVector3(0, 0.45, 0))
        scene.rootNode.addChildNode(cam)

        let light = SCNNode()
        light.light = SCNLight()
        light.light?.type = .omni
        light.position = SCNVector3(1.5, 2.5, 2.5)
        scene.rootNode.addChildNode(light)

        let ambient = SCNNode()
        ambient.light = SCNLight()
        ambient.light?.type = .ambient
        ambient.light?.intensity = 450
        scene.rootNode.addChildNode(ambient)

        let spin = SCNAction.rotateBy(x: 0, y: CGFloat.pi * 2, z: 0, duration: 9)
        root.runAction(SCNAction.repeatForever(spin))
        return scene
    }
}

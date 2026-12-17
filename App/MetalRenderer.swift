import MetalKit
import simd

struct VoxelVertex {
    var x: Float
    var y: Float
    var z: Float
    var r: Float
    var g: Float
    var b: Float
}

struct Uniforms {
    var mvp: simd_float4x4
}

final class VoxelMetalRenderer: NSObject, MTKViewDelegate {
    let device: MTLDevice
    let commandQueue: MTLCommandQueue
    var pipeline: MTLRenderPipelineState?
    var depthState: MTLDepthStencilState?

    var vertexBuffer: MTLBuffer?
    var maxFloats = 500_000
    var lastTime: CFTimeInterval = CACurrentMediaTime()
    var onUpdateHUD: ((Float, Bool) -> Void)?

    var inputMX: Float = 0
    var inputMZ: Float = 0
    var lookDX: Float = 0
    var lookDY: Float = 0
    var jumpQueued = false
    var sneakActive = false
    var sprintActive = false
    var breakActive = false
    var placeQueued = false
    var holdDelayMs: UInt32 = 420

    override init() {
        guard let dev = MTLCreateSystemDefaultDevice(),
              let queue = dev.makeCommandQueue() else {
            fatalError("Metal не поддерживается")
        }
        self.device = dev
        self.commandQueue = queue
        super.init()

        let shaderSource = """
        #include <metal_stdlib>
        using namespace metal;

        struct VertexIn {
            packed_float3 pos;
            packed_float3 color;
        };

        struct VertexOut {
            float4 position [[position]];
            float3 color;
        };

        struct Uniforms {
            float4x4 mvp;
        };

        vertex VertexOut vertex_main(const device VertexIn* vertices [[buffer(0)]],
                                     constant Uniforms& u [[buffer(1)]],
                                     uint vid [[vertex_id]]) {
            VertexOut out;
            float4 p = float4(float3(vertices[vid].pos), 1.0);
            out.position = u.mvp * p;
            out.color = float3(vertices[vid].color);
            return out;
        }

        fragment float4 fragment_main(VertexOut in [[stage_in]]) {
            return float4(in.color, 1.0);
        }
        """

        if let lib = try? device.makeLibrary(source: shaderSource, options: nil),
           let vfn = lib.makeFunction(name: "vertex_main"),
           let ffn = lib.makeFunction(name: "fragment_main") {
            let desc = MTLRenderPipelineDescriptor()
            desc.vertexFunction = vfn
            desc.fragmentFunction = ffn
            desc.colorAttachments[0].pixelFormat = .bgra8Unorm
            desc.depthAttachmentPixelFormat = .depth32Float
            pipeline = try? device.makeRenderPipelineState(descriptor: desc)
        }

        let dsDesc = MTLDepthStencilDescriptor()
        dsDesc.depthCompareFunction = .less
        dsDesc.isDepthWriteEnabled = true
        depthState = device.makeDepthStencilState(descriptor: dsDesc)

        vertexBuffer = device.makeBuffer(length: maxFloats * MemoryLayout<Float>.size, options: .storageModeShared)
        voxel_init()
    }

    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

    func draw(in view: MTKView) {
        let now = CACurrentMediaTime()
        let dt = Float(min(max(now - lastTime, 0.001), 0.05))
        lastTime = now

        voxel_set_input(
            inputMX, inputMZ,
            lookDX, lookDY,
            jumpQueued, sneakActive, sprintActive
        )
        lookDX = 0
        lookDY = 0
        jumpQueued = false

        voxel_set_actions(breakActive, placeQueued, holdDelayMs)
        placeQueued = false

        voxel_update(dt)

        var count = voxel_build_mesh(
            vertexBuffer!.contents().bindMemory(to: Float.self, capacity: maxFloats),
            maxFloats
        )

        var px: Float = 0, py: Float = 0, pz: Float = 0
        var yaw: Float = 0, pitch: Float = 0
        var sneak = false, hasTarget = false
        var breakProgress: Float = 0
        voxel_get_player(&px, &py, &pz, &yaw, &pitch, &sneak, &hasTarget, &breakProgress)
        onUpdateHUD?(breakProgress, hasTarget)

        guard let drawable = view.currentDrawable,
              let passDesc = view.currentRenderPassDescriptor,
              let cmd = commandQueue.makeCommandBuffer(),
              let enc = cmd.makeRenderCommandEncoder(descriptor: passDesc),
              let pipeline = pipeline,
              let vbuf = vertexBuffer else { return }

        let aspect = Float(view.drawableSize.width / max(view.drawableSize.height, 1))
        let proj = perspective(fovy: 70 * .pi / 180, aspect: aspect, near: 0.1, far: 150)
        let viewMat = lookAt(eye: SIMD3<Float>(px, py, pz), target: SIMD3<Float>(
            px + sin(yaw) * cos(pitch),
            py + sin(pitch),
            pz + cos(yaw) * cos(pitch)
        ), up: SIMD3<Float>(0, 1, 0))
        var uniforms = Uniforms(mvp: proj * viewMat)

        enc.setRenderPipelineState(pipeline)
        if let ds = depthState { enc.setDepthStencilState(ds) }
        enc.setCullMode(.none)
        enc.setVertexBuffer(vbuf, offset: 0, index: 0)
        enc.setVertexBytes(&uniforms, length: MemoryLayout<Uniforms>.stride, index: 1)
        if count > 0 {
            enc.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: Int(count))
        }
        enc.endEncoding()
        cmd.present(drawable)
        cmd.commit()
    }

    private func perspective(fovy: Float, aspect: Float, near: Float, far: Float) -> simd_float4x4 {
        let y = 1 / tan(fovy * 0.5)
        let x = y / aspect
        let z = far / (near - far)
        return simd_float4x4(columns: (
            SIMD4<Float>(x, 0, 0, 0),
            SIMD4<Float>(0, y, 0, 0),
            SIMD4<Float>(0, 0, z, -1),
            SIMD4<Float>(0, 0, z * near, 0)
        ))
    }

    private func lookAt(eye: SIMD3<Float>, target: SIMD3<Float>, up: SIMD3<Float>) -> simd_float4x4 {
        let z = normalize(eye - target)
        let x = normalize(cross(up, z))
        let y = cross(z, x)
        return simd_float4x4(columns: (
            SIMD4<Float>(x.x, y.x, z.x, 0),
            SIMD4<Float>(x.y, y.y, z.y, 0),
            SIMD4<Float>(x.z, y.z, z.z, 0),
            SIMD4<Float>(-dot(x, eye), -dot(y, eye), -dot(z, eye), 1)
        ))
    }
}

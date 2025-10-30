//
//  Renderer.swift
//  libsm64visionos
//
//  Created by Max Thomas on 10/29/25.
//

import CompositorServices
import Metal
import MetalKit
import simd
import GameController
import AVFoundation


let TERRAIN_GRASS  : UInt16 = 0x0000
let TERRAIN_STONE  : UInt16 = 0x0001
let TERRAIN_SNOW   : UInt16 = 0x0002
let TERRAIN_SAND   : UInt16 = 0x0003
let TERRAIN_SPOOKY : UInt16 = 0x0004
let TERRAIN_WATER  : UInt16 = 0x0005
let TERRAIN_SLIDE  : UInt16 = 0x0006
let TERRAIN_MASK   : UInt16 = 0x0007

let SURFACE_DEFAULT                  : Int16 = 0x0000 // Environment default
let SURFACE_BURNING                  : Int16 = 0x0001 // Lava / Frostbite (in SL), but is used mostly for Lava
let SURFACE_0004                     : Int16 = 0x0004 // Unused, has no function and has parameters
let SURFACE_HANGABLE                 : Int16 = 0x0005 // Ceiling that Mario can climb on
let SURFACE_SLOW                     : Int16 = 0x0009 // Slow down Mario, unused
let SURFACE_DEATH_PLANE              : Int16 = 0x000A // Death floor
let SURFACE_CLOSE_CAMERA             : Int16 = 0x000B // Close camera
let SURFACE_WATER                    : Int16 = 0x000D // Water, has no action, used on some waterboxes below
let SURFACE_FLOWING_WATER            : Int16 = 0x000E // Water (flowing), has parameters
let SURFACE_INTANGIBLE               : Int16 = 0x0012 // Intangible (Separates BBH mansion from merry-go-round, for room usage)
let SURFACE_VERY_SLIPPERY            : Int16 = 0x0013 // Very slippery, mostly used for slides
let SURFACE_SLIPPERY                 : Int16 = 0x0014 // Slippery
let SURFACE_NOT_SLIPPERY             : Int16 = 0x0015 // Non-slippery, climbable
let SURFACE_TTM_VINES                : Int16 = 0x0016 // TTM vines, has no action defined
let SURFACE_MGR_MUSIC                : Int16 = 0x001A // Plays the Merry go round music, see handle_merry_go_round_music in bbh_merry_go_round.inc.c for more details
let SURFACE_INSTANT_WARP_1B          : Int16 = 0x001B // Instant warp to another area, used to warp between areas in WDW and the endless stairs to warp back
let SURFACE_INSTANT_WARP_1C          : Int16 = 0x001C // Instant warp to another area, used to warp between areas in WDW
let SURFACE_INSTANT_WARP_1D          : Int16 = 0x001D // Instant warp to another area, used to warp between areas in DDD, SSL and TTM
let SURFACE_INSTANT_WARP_1E          : Int16 = 0x001E // Instant warp to another area, used to warp between areas in DDD, SSL and TTM
let SURFACE_SHALLOW_QUICKSAND        : Int16 = 0x0021 // Shallow Quicksand (depth of 10 units)
let SURFACE_DEEP_QUICKSAND           : Int16 = 0x0022 // Quicksand (lethal, slow, depth of 160 units)
let SURFACE_INSTANT_QUICKSAND        : Int16 = 0x0023 // Quicksand (lethal, instant)
let SURFACE_DEEP_MOVING_QUICKSAND    : Int16 = 0x0024 // Moving quicksand (flowing, depth of 160 units)
let SURFACE_SHALLOW_MOVING_QUICKSAND : Int16 = 0x0025 // Moving quicksand (flowing, depth of 25 units)
let SURFACE_QUICKSAND                : Int16 = 0x0026 // Moving quicksand (60 units)
let SURFACE_MOVING_QUICKSAND         : Int16 = 0x0027 // Moving quicksand (flowing, depth of 60 units)
let SURFACE_WALL_MISC                : Int16 = 0x0028 // Used for some walls, Cannon to adjust the camera, and some objects like Warp Pipe
let SURFACE_NOISE_DEFAULT            : Int16 = 0x0029 // Default floor with noise
let SURFACE_NOISE_SLIPPERY           : Int16 = 0x002A // Slippery floor with noise
let SURFACE_HORIZONTAL_WIND          : Int16 = 0x002C // Horizontal wind, has parameters
let SURFACE_INSTANT_MOVING_QUICKSAND : Int16 = 0x002D // Quicksand (lethal, flowing)
let SURFACE_ICE                      : Int16 = 0x002E // Slippery Ice, in snow levels and THI's water floor
let SURFACE_LOOK_UP_WARP             : Int16 = 0x002F // Look up and warp (Wing cap entrance)
let SURFACE_HARD                     : Int16 = 0x0030 // Hard floor (Always has fall damage)
let SURFACE_WARP                     : Int16 = 0x0032 // Surface warp
let SURFACE_TIMER_START              : Int16 = 0x0033 // Timer start (Peach's secret slide)
let SURFACE_TIMER_END                : Int16 = 0x0034 // Timer stop (Peach's secret slide)
let SURFACE_HARD_SLIPPERY            : Int16 = 0x0035 // Hard and slippery (Always has fall damage)
let SURFACE_HARD_VERY_SLIPPERY       : Int16 = 0x0036 // Hard and very slippery (Always has fall damage)
let SURFACE_HARD_NOT_SLIPPERY        : Int16 = 0x0037 // Hard and Non-slippery (Always has fall damage)
let SURFACE_VERTICAL_WIND            : Int16 = 0x0038 // Death at bottom with vertical wind
let SURFACE_BOSS_FIGHT_CAMERA        : Int16 = 0x0065 // Wide camera for BOB and WF bosses
let SURFACE_CAMERA_FREE_ROAM         : Int16 = 0x0066 // Free roam camera for THI and TTC
let SURFACE_THI3_WALLKICK            : Int16 = 0x0068 // Surface where there's a wall kick section in THI 3rd area, has no action defined
let SURFACE_CAMERA_8_DIR             : Int16 = 0x0069 // Surface that enables far camera for platforms, used in THI
let SURFACE_CAMERA_MIDDLE            : Int16 = 0x006E // Surface camera that returns to the middle, used on the 4 pillars of SSL
let SURFACE_CAMERA_ROTATE_RIGHT      : Int16 = 0x006F // Surface camera that rotates to the right (Bowser 1 & THI)
let SURFACE_CAMERA_ROTATE_LEFT       : Int16 = 0x0070 // Surface camera that rotates to the left (BOB & TTM)
let SURFACE_CAMERA_BOUNDARY          : Int16 = 0x0072 // Intangible Area, only used to restrict camera movement
let SURFACE_NOISE_VERY_SLIPPERY_73   : Int16 = 0x0073 // Very slippery floor with noise, unused
let SURFACE_NOISE_VERY_SLIPPERY_74   : Int16 = 0x0074 // Very slippery floor with noise, unused
let SURFACE_NOISE_VERY_SLIPPERY      : Int16 = 0x0075 // Very slippery floor with noise, used in CCM
let SURFACE_NO_CAM_COLLISION         : Int16 = 0x0076 // Surface with no cam collision flag
let SURFACE_NO_CAM_COLLISION_77      : Int16 = 0x0077 // Surface with no cam collision flag, unused
let SURFACE_NO_CAM_COL_VERY_SLIPPERY : Int16 = 0x0078 // Surface with no cam collision flag, very slippery with noise (THI)
let SURFACE_NO_CAM_COL_SLIPPERY      : Int16 = 0x0079 // Surface with no cam collision flag, slippery with noise (CCM, PSS and TTM slides)
let SURFACE_SWITCH                   : Int16 = 0x007A // Surface with no cam collision flag, non-slippery with noise, used by switches and Dorrie
let SURFACE_VANISH_CAP_WALLS         : Int16 = 0x007B // Vanish cap walls, pass through them with Vanish Cap

let SM64_BUFFER_SIZE = (9 * SM64_GEO_MAX_TRIANGLES * 3) + (6 * SM64_GEO_MAX_TRIANGLES)
let SM64_VTX_SIZE = 9 * SM64_GEO_MAX_TRIANGLES
let SM64_UV_SIZE = 6 * SM64_GEO_MAX_TRIANGLES

let SM64_VTX_OFFS = 0
let SM64_NORMAL_OFFS = 9 * SM64_GEO_MAX_TRIANGLES
let SM64_COLOR_OFFS = 9 * SM64_GEO_MAX_TRIANGLES * 2
let SM64_UV_OFFS = 9 * SM64_GEO_MAX_TRIANGLES * 3

// The 256 byte aligned size of our uniform structure
nonisolated let alignedUniformsSize = (MemoryLayout<Uniforms>.size + 0xFF) & -0x100
nonisolated let alignedViewProjectionArraySize = (MemoryLayout<ViewProjectionArray>.size + 0xFF) & -0x100

let alignedPlaneUniformSize = (MemoryLayout<PlaneUniform>.size + 0xFF) & -0x100

nonisolated let maxBuffersInFlight = 6
let maxPlanesDrawn = 512

extension Float {
    func isUnsanitary() -> Bool {
        return self.isNaN || self.isInfinite || self.isSubnormal
    }
    
    func asSanitized() -> Float {
        return self.isUnsanitary() ? 0.0 : self
    }
}

extension Double {
    func isUnsanitary() -> Bool {
        return self.isNaN || self.isInfinite || self.isSubnormal
    }
    
    func asSanitized() -> Double {
        return self.isUnsanitary() ? 0.0 : self
    }
}

extension simd_float3
{
    func asArray3() -> (Float, Float, Float)
    {
        return (self.x, self.y, self.z)
    }
    
    func asFloat4() -> simd_float4
    {
        return simd_float4(self.x, self.y, self.z, 0.0)
    }
    
    func asFloat4_1() -> simd_float4
    {
        return simd_float4(self.x, self.y, self.z, 1.0)
    }
    
    func asFloat4x4() -> matrix_float4x4
    {
        var ret = matrix_identity_float4x4
        ret.columns.3 = self.asFloat4_1()
        return ret
    }
    
    func isUnsanitary() -> Bool {
        return self.x.isUnsanitary() || self.y.isUnsanitary() || self.z.isUnsanitary()
    }
    
    func asSanitized() -> simd_float3 {
        return simd_float3((self.x.isUnsanitary()) ? 0.0 : self.x,
            (self.y.isUnsanitary()) ? 0.0 : self.y,
            (self.z.isUnsanitary()) ? 0.0 : self.z)
    }
}

extension simd_float4
{
    func asArray3() -> (Float, Float, Float)
    {
        return (self.x, self.y, self.z)
    }
    
    func asFloat3() -> simd_float3
    {
        return simd_float3(self.x, self.y, self.z)
    }
    
    func isUnsanitary() -> Bool {
        return self.x.isUnsanitary() || self.y.isUnsanitary() || self.z.isUnsanitary() || self.w.isUnsanitary()
    }
    
    func asSanitized() -> simd_float4 {
        return simd_float4((self.x.isUnsanitary()) ? 0.0 : self.x,
            (self.y.isUnsanitary()) ? 0.0 : self.y,
            (self.z.isUnsanitary()) ? 0.0 : self.z,
            (self.w.isUnsanitary()) ? 0.0 : self.w)
    }
}

func loadResourceAsRawPtr(named name: String, withExtension ext: String) -> (UnsafePointer<UInt8>, Int)? {
    guard let url = Bundle.main.url(forResource: name, withExtension: ext) else {
        print("File not found in bundle.")
        return nil
    }

    guard let data = try? Data(contentsOf: url) else {
        print("Could not read file data.")
        return nil
    }

    let count = data.count
    let buffer = UnsafeMutablePointer<UInt8>.allocate(capacity: count)
    data.copyBytes(to: buffer, count: count)

    return (UnsafePointer(buffer), count)
}

func makeTexture(from rgbaData: UnsafeRawPointer,
                 width: Int,
                 height: Int,
                 device: MTLDevice) -> MTLTexture? {
    let descriptor = MTLTextureDescriptor.texture2DDescriptor(
        pixelFormat: .rgba8Unorm,
        width: width,
        height: height,
        mipmapped: false
    )
    descriptor.usage = [.shaderRead]
    descriptor.storageMode = .shared

    guard let texture = device.makeTexture(descriptor: descriptor) else {
        return nil
    }

    let bytesPerPixel = 4
    let bytesPerRow = width * bytesPerPixel

    let region = MTLRegionMake2D(0, 0, width, height)
    texture.replace(region: region,
                    mipmapLevel: 0,
                    withBytes: rgbaData,
                    bytesPerRow: bytesPerRow)

    return texture
}

func movementRelativeToCamera(stick: simd_float2,
                              cameraTransform: simd_float4x4) -> simd_float2 {
    let forward = simd_normalize(simd_float3(cameraTransform.columns.2.x,
                                             0.0,
                                             cameraTransform.columns.2.z))
    let right = simd_normalize(simd_float3(-cameraTransform.columns.0.x,
                                           0.0,
                                           -cameraTransform.columns.0.z))

    let direction = (right * stick.x) + (forward * stick.y)

    var moveDir = simd_normalize(simd_float2(direction.x, direction.z))

    if moveDir.x == -0.0 || moveDir.x.isNaN || moveDir.x.isInfinite || moveDir.x.isSubnormal {
        moveDir.x = 0.0
    }
    if moveDir.y == -0.0 || moveDir.y.isNaN || moveDir.y.isInfinite || moveDir.y.isSubnormal {
        moveDir.y = 0.0
    }

    return moveDir
}

// Ensure that the audio session is direct stereo, so that SteamVR can handle
// all the fancy effects as it pleases.
// Also ensures that the microphone uses the right noise cancellation.
func fixAudioForDirectStereo() {
    //audioIsOff = false
    let audioSession = AVAudioSession.sharedInstance()
    do {
        try audioSession.setActive(true)
        try audioSession.setCategory(.playAndRecord, options: [.mixWithOthers, .allowBluetoothA2DP, .allowAirPlay])
        try audioSession.setMode(.voiceChat)
        try audioSession.setPreferredOutputNumberOfChannels(2)
        try audioSession.setIntendedSpatialExperience(.bypassed)
    } catch {
        print("Failed to set the audio session configuration?")
    }
}

// From https://github.com/johnhaney/ARUnderstanding/blob/d41d3ead378c841acf80eb70179225af2cb9de16/Sources/ARUnderstanding/CapturedAnchor/CapturedPlaneAnchor.swift#L221
extension PlaneAnchor.Geometry {
    func vertex(at index: UInt32) -> simd_float3 {
        assert(meshVertices.format == MTLVertexFormat.float3, "Expected three floats (twelve bytes) per vertex.")
        let vertexPointer = meshVertices.buffer.contents().advanced(by: meshVertices.offset + (meshVertices.stride * Int(index)))
        let vertex = vertexPointer.assumingMemoryBound(to: simd_float3.self).pointee
        return vertex
    }
    
    func vertexIndicesOf(faceWithIndex faceIndex: Int) -> [UInt32] {
        let vertexCountPerFace = 3 // assume triangles
        var vertexIndices = [UInt32]()
        vertexIndices.reserveCapacity(vertexCountPerFace)
        
        let vertexIndicesPointer = meshFaces.buffer.contents()
        
        if meshFaces.bytesPerIndex == 2 {
            for vertexOffset in 0..<vertexCountPerFace {
                let vertexIndexPointer = vertexIndicesPointer.advanced(by: (faceIndex * vertexCountPerFace + vertexOffset) * MemoryLayout<UInt16>.size)
                vertexIndices.append(UInt32(vertexIndexPointer.assumingMemoryBound(to: UInt16.self).pointee))
            }
        } else if meshFaces.bytesPerIndex == 4 {
            for vertexOffset in 0..<vertexCountPerFace {
                let vertexIndexPointer = vertexIndicesPointer.advanced(by: (faceIndex * vertexCountPerFace + vertexOffset) * MemoryLayout<UInt32>.size)
                vertexIndices.append(vertexIndexPointer.assumingMemoryBound(to: UInt32.self).pointee)
            }
        }
        else {
            print("???? weird vertices")
        }
        
        return vertexIndices
    }
}

extension MeshAnchor.Geometry {
    func classification(at index: Int) -> SurfaceClassification {
        guard let classifications else { return .none }
        assert(classifications.format == MTLVertexFormat.uchar, "Expected unsigned int per classification.")
        let classificationPointer = classifications.buffer.contents().advanced(by: classifications.offset + (classifications.stride * index))
        let classification = classificationPointer.assumingMemoryBound(to: UInt8.self).pointee
        return SurfaceClassification(rawValue: Int(classification)) ?? .none
    }
    
    func vertex(at index: UInt32) -> simd_float3 {
        assert(vertices.format == MTLVertexFormat.float3, "Expected three floats (twelve bytes) per vertex.")
        let vertexPointer = vertices.buffer.contents().advanced(by: vertices.offset + (vertices.stride * Int(index)))
        let vertex = vertexPointer.assumingMemoryBound(to: simd_float3.self).pointee
        return vertex
    }
    
    func vertexIndicesOf(faceWithIndex faceIndex: Int) -> [UInt32] {
        assert(faces.bytesPerIndex == MemoryLayout<UInt32>.size, "Expected one UInt32 (four bytes) per vertex index")
        let vertexCountPerFace = 3 // assume triangles
        let vertexIndicesPointer = faces.buffer.contents()
        var vertexIndices = [UInt32]()
        vertexIndices.reserveCapacity(vertexCountPerFace)
        for vertexOffset in 0..<vertexCountPerFace {
            let vertexIndexPointer = vertexIndicesPointer.advanced(by: (faceIndex * vertexCountPerFace + vertexOffset) * MemoryLayout<UInt32>.size)
            vertexIndices.append(vertexIndexPointer.assumingMemoryBound(to: UInt32.self).pointee)
        }
        return vertexIndices
    }
    
    func verticesOf(faceWithIndex index: Int) -> [simd_float3] {
        let vertexIndices = vertexIndicesOf(faceWithIndex: index)
        let vertices = vertexIndices.map { vertex(at: $0) }
        return vertices
    }
    
    func normalsOf(at index: UInt32) -> simd_float3 {
        assert(normals.format == MTLVertexFormat.float3, "Expected three floats (twelve bytes) per vertex.")
        
        let normalPointer = normals.buffer.contents().advanced(by: normals.offset + (normals.stride * Int(index)))
        
        let normal = normalPointer.assumingMemoryBound(to: simd_float3.self).pointee
        return normal
    }
}

func extractPlaneTriangles(from planeAnchor: PlaneAnchor) -> [(simd_float3, simd_float3, simd_float3)] {
    let geom = planeAnchor.geometry
    var triangles: [(simd_float3, simd_float3, simd_float3)] = []
    triangles.reserveCapacity(geom.meshFaces.count)
    let tf = planeAnchor.originFromAnchorTransform
    
    for i in 0..<geom.meshFaces.count {
        let vertIdxs = geom.vertexIndicesOf(faceWithIndex: i)
        let v0 = geom.vertex(at: vertIdxs[0])
        let v1 = geom.vertex(at: vertIdxs[1])
        let v2 = geom.vertex(at: vertIdxs[2])
        
        let wv0 = (tf * simd_float4(v0, 1)).asFloat3()
        let wv1 = (tf * simd_float4(v1, 1)).asFloat3()
        let wv2 = (tf * simd_float4(v2, 1)).asFloat3()
        
        let lo = simd_float3(-1000000,-1000000,-1000000)
        let hi = simd_float3(1000000,1000000,1000000)
        
        if wv0.isUnsanitary() || wv1.isUnsanitary() || wv2.isUnsanitary() {
            continue
        }
        
        let scale: Float = 1000.0
        triangles.append(((wv0 * scale).clamped(lowerBound: lo, upperBound: hi),
            (wv1 * scale).clamped(lowerBound: lo, upperBound: hi),
            (wv2 * scale).clamped(lowerBound: lo, upperBound: hi)))
    }
    
    return triangles
}

func extractMeshTriangles(from meshAnchor: MeshAnchor) -> [(simd_float3, simd_float3, simd_float3)] {
    let geom = meshAnchor.geometry
    var triangles: [(simd_float3, simd_float3, simd_float3)] = []
    triangles.reserveCapacity(geom.faces.count)
    let tf = meshAnchor.originFromAnchorTransform
    
    for i in 0..<geom.faces.count {
        let verts = geom.verticesOf(faceWithIndex: i)
        let v0 = verts[0]
        let v1 = verts[1]
        let v2 = verts[2]
        
        let wv0 = (tf * simd_float4(v0, 1)).asFloat3()
        let wv1 = (tf * simd_float4(v1, 1)).asFloat3()
        let wv2 = (tf * simd_float4(v2, 1)).asFloat3()
        
        if wv0.isUnsanitary() || wv1.isUnsanitary() || wv2.isUnsanitary() {
            //continue
            triangles.append((simd_float3(),simd_float3(),simd_float3()))
            continue
        }
        
        let scale: Float = 1000.0
        triangles.append(((wv0 * scale),
            (wv1 * scale),
            (wv2 * scale)))
    }
    
    return triangles
}

func extractMeshTriangleClassifications(from meshAnchor: MeshAnchor) -> [SurfaceClassification] {
    let geom = meshAnchor.geometry
    var triangles: [SurfaceClassification] = []
    triangles.reserveCapacity(geom.faces.count)
    
    for i in 0..<geom.faces.count {
        triangles.append(geom.classification(at: i))
    }
    
    return triangles
}

enum RendererError: Error {
    case badVertexDescriptor
}

extension MTLDevice {
    nonisolated var supportsMSAA: Bool {
        false//supports32BitMSAA && supportsTextureSampleCount(4)
    }

    nonisolated var rasterSampleCount: Int {
        supportsMSAA ? 4 : 1
    }
}

extension LayerRenderer.Clock.Instant {
    nonisolated var timeInterval: TimeInterval {
        let components = LayerRenderer.Clock.Instant.epoch.duration(to: self).components
        let nanoseconds = TimeInterval(components.attoseconds / 1_000_000_000)
        return TimeInterval(components.seconds) + (nanoseconds / TimeInterval(NSEC_PER_SEC))
    }
}

final class RendererTaskExecutor: TaskExecutor {
    private let queue = DispatchQueue(label: "RenderThreadQueue", qos: .userInteractive)

    func enqueue(_ job: UnownedJob) {
        queue.async {
          job.runSynchronously(on: self.asUnownedSerialExecutor())
        }
    }

    nonisolated func asUnownedSerialExecutor() -> UnownedTaskExecutor {
        return UnownedTaskExecutor(ordinary: self)
    }

    static var shared: RendererTaskExecutor = RendererTaskExecutor()
}

actor Renderer {

    let device: MTLDevice
    let commandQueue: MTLCommandQueue
    #if !targetEnvironment(simulator)
    let residencySets: [MTLResidencySet]
    let commandQueueResidencySet: MTLResidencySet
    #endif

    let dynamicUniformBuffer: MTLBuffer
    let pipelineState: MTLRenderPipelineState
    let planePipelineState: MTLRenderPipelineState
    let depthState: MTLDepthStencilState
    let colorMap: MTLTexture

    let endFrameEvent: MTLSharedEvent
    var committedFrameIndex: UInt64 = 0

    var uniformBufferOffset = 0
    var uniformBufferIndex = 0
    var uniforms: UnsafeMutablePointer<Uniforms>

    var perDrawableTarget = [LayerRenderer.Drawable.Target: DrawableTarget]()

    var rotation: Float = 0

    let layerRenderer: LayerRenderer
    let appModel: AppModel
    
    // libsm64
    var marioId: Int32 = -1
    var lastTickTime: Double = 0.0
    var rolloverTime: Double = 0.0
    var marioInputs: SM64MarioInputs = SM64MarioInputs()
    var marioState: SM64MarioState = SM64MarioState()
    var marioGeometry: SM64MarioGeometryBuffers = SM64MarioGeometryBuffers()
    var surfaces: [SM64Surface] = [
        SM64Surface(type: SURFACE_CLOSE_CAMERA, force: 0, terrain: TERRAIN_GRASS, vertices: ((-15350,0,15360),(-7670,0,-7670),(-28150,0,2560))),
        SM64Surface(type: SURFACE_CLOSE_CAMERA, force: 0, terrain: TERRAIN_GRASS, vertices: ((-7670,0,-7670),(-15350,0,15360),(11860,0,-1490)))
    ];
    var marioGeometryAlloc: UnsafeMutablePointer<Float>? = nil
    var marioGeometryBuffer: MTLBuffer? = nil
    var marioTexture: MTLTexture? = nil
    var lastHeadsetTransform: matrix_float4x4 = matrix_identity_float4x4
    
    var audioFormat: AVAudioFormat
    var audioEngine = AVAudioEngine()
    var audioPlayerA = AVAudioPlayerNode()
    var audioPlayerB = AVAudioPlayerNode()
    var whichAudioPlayer = false
    
    var dynamicPlaneUniformBuffer: MTLBuffer
    var planeUniformBufferOffset = 0
    var planeUniformBufferIndex = 0
    var planeUniforms: UnsafeMutablePointer<PlaneUniform>
    
    var marioSurfacesPool: UnsafeMutablePointer<SM64Surface>
    var marioSurfaceObjectPool: UnsafeMutablePointer<SM64SurfaceObject>
    var marioSurfaceIds: UnsafeMutablePointer<UInt32>
    var marioSurfacesPoolSize = 4096*64
    var marioSurfacesPoolIdx = 0
    var marioSurfaceObjectPoolIdx = 0
    
    var lastMeshUpdateTime: Double = 0.0

    init(_ layerRenderer: LayerRenderer, appModel: AppModel) {
        self.layerRenderer = layerRenderer
        self.device = layerRenderer.device
        self.appModel = appModel

        let device = self.device
        self.commandQueue = self.device.makeCommandQueue()!

        #if !targetEnvironment(simulator)
        let residencySetDesc = MTLResidencySetDescriptor()
        residencySetDesc.initialCapacity = 3 // color + depth + view projection buffer
        self.residencySets = (0...maxBuffersInFlight).map { _ in try! device.makeResidencySet(descriptor: residencySetDesc) }
        #endif

        self.endFrameEvent = device.makeSharedEvent()!
        // Start the signal value + committed frames index at
        // max buffers in flight to avoid negative values
        self.endFrameEvent.signaledValue = UInt64(maxBuffersInFlight)
        committedFrameIndex = UInt64(maxBuffersInFlight)

        let uniformBufferSize = alignedUniformsSize * maxBuffersInFlight
        self.dynamicUniformBuffer = self.device.makeBuffer(length: uniformBufferSize,
                                                           options: [MTLResourceOptions.storageModeShared])!
        self.dynamicUniformBuffer.label = "UniformBuffer"
        uniforms = UnsafeMutableRawPointer(dynamicUniformBuffer.contents()).bindMemory(to: Uniforms.self, capacity: 1)
        
        let planeUniformBufferSize = alignedPlaneUniformSize * maxPlanesDrawn
        self.dynamicPlaneUniformBuffer = self.device.makeBuffer(length:planeUniformBufferSize,
                                                           options:[MTLResourceOptions.storageModeShared])!
        self.dynamicPlaneUniformBuffer.label = "PlaneUniformBuffer"
        planeUniforms = UnsafeMutableRawPointer(dynamicPlaneUniformBuffer.contents()).bindMemory(to:PlaneUniform.self, capacity:1)

        let mtlVertexDescriptor = Self.buildMetalVertexDescriptor()

        do {
            pipelineState = try Self.buildRenderPipeline(device: device,
                                                         layerRenderer: layerRenderer,
                                                         mtlVertexDescriptor: mtlVertexDescriptor)
        } catch {
            fatalError("Unable to compile render pipeline state.  Error info: \(error)")
        }
        
        do {
            planePipelineState = try Self.buildPlaneRenderPipeline(device: device,
                                                         layerRenderer: layerRenderer,
                                                         mtlVertexDescriptor: mtlVertexDescriptor)
        } catch {
            fatalError("Unable to compile render pipeline state.  Error info: \(error)")
        }

        self.depthState = Self.buildDepthStencilState(device: device)

        do {
            colorMap = try Self.loadTexture(device: device, textureName: "ColorMap")
        } catch {
            fatalError("Unable to load texture. Error info: \(error)")
        }

#if !targetEnvironment(simulator)
        // Add all persistent resources to the command queue residency set,
        // must be done after loading all resources.
        residencySetDesc.initialCapacity = 2 // color map + uniforms buffer
        let residencySet = try! self.device.makeResidencySet(descriptor: residencySetDesc)
        residencySet.addAllocations([colorMap, dynamicUniformBuffer])
        residencySet.commit()
        commandQueueResidencySet = residencySet
        commandQueue.addResidencySet(residencySet)
#endif

        
        sm64_global_terminate()
        
        //self.marioSurfacesPoolSize = 512
        self.marioSurfacesPool = UnsafeMutablePointer<SM64Surface>.allocate(capacity: self.marioSurfacesPoolSize)
        self.marioSurfacesPool.initialize(repeating: SM64Surface(), count: self.marioSurfacesPoolSize)
        self.marioSurfaceObjectPool = UnsafeMutablePointer<SM64SurfaceObject>.allocate(capacity: self.marioSurfacesPoolSize)
        self.marioSurfaceObjectPool.initialize(repeating: SM64SurfaceObject(), count: self.marioSurfacesPoolSize)
        self.marioSurfaceIds = UnsafeMutablePointer<UInt32>.allocate(capacity: self.marioSurfacesPoolSize)
        self.marioSurfaceIds.initialize(repeating: 0xFFFFFFFF, count: self.marioSurfacesPoolSize)
        
        if let (rom, romsz) = loadResourceAsRawPtr(named: "baserom.us", withExtension: "z64") {
            let texsz = 4 * SM64_TEXTURE_WIDTH * SM64_TEXTURE_HEIGHT
            let textureData = UnsafeMutablePointer<UInt8>.allocate(capacity: texsz)
            textureData.initialize(repeating: 0, count: texsz)
        
            sm64_global_init(rom, textureData)
            sm64_audio_init(rom)
            sm64_static_surfaces_load(self.surfaces, UInt32(self.surfaces.count) );
            self.marioId = sm64_mario_create( 0, 1000, 0 );
            
            rom.deallocate()
            self.lastTickTime = CACurrentMediaTime()
            
            self.marioTexture = makeTexture(from: textureData, width: SM64_TEXTURE_WIDTH, height: SM64_TEXTURE_HEIGHT, device: device)
            
            self.marioGeometryAlloc = UnsafeMutablePointer<Float>.allocate(capacity: SM64_BUFFER_SIZE)
            self.marioGeometryBuffer = device.makeBuffer(bytes: self.marioGeometryAlloc!, length: SM64_BUFFER_SIZE * MemoryLayout<Float>.size)
            self.marioGeometryBuffer?.label = "Mario Geometry"
            
            // TODO: One buffer
            self.marioGeometry = SM64MarioGeometryBuffers(position: self.marioGeometryAlloc!.advanced(by: SM64_VTX_OFFS),
                normal: self.marioGeometryAlloc!.advanced(by: SM64_NORMAL_OFFS),
                color: self.marioGeometryAlloc!.advanced(by: SM64_COLOR_OFFS),
                uv: self.marioGeometryAlloc!.advanced(by: SM64_UV_OFFS),
                numTrianglesUsed: 0)
            self.marioState = SM64MarioState()
            self.marioInputs = SM64MarioInputs()
            
            sm64_play_music(0, 0x05 | 0x80, 0) // Dire Dire Docks
            
            fixAudioForDirectStereo()
            
            print("Initialized libsm64")
        }
        else {
            print("Failed to open baserom.us.z64")
            self.marioId = -1
        }
        
        self.audioEngine = AVAudioEngine()
        self.audioPlayerA = AVAudioPlayerNode()
        self.audioPlayerB = AVAudioPlayerNode()
        self.audioEngine.attach(self.audioPlayerA)
        self.audioEngine.attach(self.audioPlayerB)

        self.audioFormat = AVAudioFormat(commonFormat: .pcmFormatInt16,
                                   sampleRate: 32000,
                                   channels: 2,
                                   interleaved: true)!

        self.audioEngine.connect(self.audioPlayerA, to: self.audioEngine.mainMixerNode, format: self.audioFormat)
        self.audioEngine.connect(self.audioPlayerB, to: self.audioEngine.mainMixerNode, format: self.audioFormat)

        do {
            try self.audioEngine.start()
        } catch {
            print("Engine start failed: \(error)")
        }
    }
    
    deinit {
        self.audioPlayerA.stop()
        self.audioPlayerB.stop()
        self.marioSurfacesPool.deallocate()
        self.marioSurfaceIds.deallocate()
    }

    private func startARSession(_ arSession: ARKitSession) async {
        /*await objc_sync_enter(WorldTracker.shared.arkitLock)
        if await WorldTracker.shared.arRunning {
            await WorldTracker.shared.arSession.stop()
            await WorldTracker.shared.arRunning = false
        }
        await objc_sync_exit(WorldTracker.shared.arkitLock)*/
        
        WorldTracker.shared.arSession = arSession
        await WorldTracker.shared.initializeAr()
    }

    @MainActor
    static func startRenderLoop(_ layerRenderer: LayerRenderer, appModel: AppModel, arSession: ARKitSession) {
        Task(executorPreference: RendererTaskExecutor.shared) {
            let renderer = Renderer(layerRenderer, appModel: appModel)
            await renderer.startARSession(arSession)
            await renderer.renderLoop()
        }
    }

    static func buildMetalVertexDescriptor() -> MTLVertexDescriptor {
        // Create a Metal vertex descriptor specifying how vertices will by laid out for input into our render
        //   pipeline and how we'll layout our Model IO vertices

        let mtlVertexDescriptor = MTLVertexDescriptor()

        mtlVertexDescriptor.attributes[VertexAttribute.position.rawValue].format = MTLVertexFormat.float3
        mtlVertexDescriptor.attributes[VertexAttribute.position.rawValue].offset = 0
        mtlVertexDescriptor.attributes[VertexAttribute.position.rawValue].bufferIndex = BufferIndex.meshPositions.rawValue
        
        mtlVertexDescriptor.attributes[VertexAttribute.normal.rawValue].format = MTLVertexFormat.float3
        mtlVertexDescriptor.attributes[VertexAttribute.normal.rawValue].offset = 0
        mtlVertexDescriptor.attributes[VertexAttribute.normal.rawValue].bufferIndex = BufferIndex.meshNormals.rawValue
        
        mtlVertexDescriptor.attributes[VertexAttribute.color.rawValue].format = MTLVertexFormat.float3
        mtlVertexDescriptor.attributes[VertexAttribute.color.rawValue].offset = 0
        mtlVertexDescriptor.attributes[VertexAttribute.color.rawValue].bufferIndex = BufferIndex.meshColors.rawValue

        mtlVertexDescriptor.attributes[VertexAttribute.texcoord.rawValue].format = MTLVertexFormat.float2
        mtlVertexDescriptor.attributes[VertexAttribute.texcoord.rawValue].offset = 0
        mtlVertexDescriptor.attributes[VertexAttribute.texcoord.rawValue].bufferIndex = BufferIndex.meshTexcoord.rawValue

        mtlVertexDescriptor.layouts[BufferIndex.meshPositions.rawValue].stride = 3 * MemoryLayout<Float>.size
        mtlVertexDescriptor.layouts[BufferIndex.meshPositions.rawValue].stepRate = 1
        mtlVertexDescriptor.layouts[BufferIndex.meshPositions.rawValue].stepFunction = MTLVertexStepFunction.perVertex

        mtlVertexDescriptor.layouts[BufferIndex.meshNormals.rawValue].stride = 3 * MemoryLayout<Float>.size
        mtlVertexDescriptor.layouts[BufferIndex.meshNormals.rawValue].stepRate = 1
        mtlVertexDescriptor.layouts[BufferIndex.meshNormals.rawValue].stepFunction = MTLVertexStepFunction.perVertex
        
        mtlVertexDescriptor.layouts[BufferIndex.meshColors.rawValue].stride = 3 * MemoryLayout<Float>.size
        mtlVertexDescriptor.layouts[BufferIndex.meshColors.rawValue].stepRate = 1
        mtlVertexDescriptor.layouts[BufferIndex.meshColors.rawValue].stepFunction = MTLVertexStepFunction.perVertex
        
        mtlVertexDescriptor.layouts[BufferIndex.meshTexcoord.rawValue].stride = 2 * MemoryLayout<Float>.size
        mtlVertexDescriptor.layouts[BufferIndex.meshTexcoord.rawValue].stepRate = 1
        mtlVertexDescriptor.layouts[BufferIndex.meshTexcoord.rawValue].stepFunction = MTLVertexStepFunction.perVertex

        return mtlVertexDescriptor
    }

    static func buildRenderPipeline(device: MTLDevice,
                                    layerRenderer: LayerRenderer,
                                    mtlVertexDescriptor: MTLVertexDescriptor) throws -> MTLRenderPipelineState {
        /// Build a render state pipeline object

        let library = device.makeDefaultLibrary()

        let vertexFunction = library?.makeFunction(name: "vertexShader")
        let fragmentFunction = library?.makeFunction(name: "fragmentShader")

        let pipelineDescriptor = MTLRenderPipelineDescriptor()
        pipelineDescriptor.label = "RenderPipeline"
        pipelineDescriptor.vertexFunction = vertexFunction
        pipelineDescriptor.fragmentFunction = fragmentFunction
        pipelineDescriptor.vertexDescriptor = mtlVertexDescriptor
        pipelineDescriptor.rasterSampleCount = device.rasterSampleCount

        pipelineDescriptor.colorAttachments[0].pixelFormat = layerRenderer.configuration.colorFormat
        pipelineDescriptor.depthAttachmentPixelFormat = layerRenderer.configuration.depthFormat

        pipelineDescriptor.maxVertexAmplificationCount = layerRenderer.properties.viewCount

        return try device.makeRenderPipelineState(descriptor: pipelineDescriptor)
    }
    
    static func buildPlaneRenderPipeline(device: MTLDevice,
                                    layerRenderer: LayerRenderer,
                                    mtlVertexDescriptor: MTLVertexDescriptor) throws -> MTLRenderPipelineState {
        /// Build a render state pipeline object

        let library = device.makeDefaultLibrary()

        let vertexFunction = library?.makeFunction(name: "planeVertexShader")
        let fragmentFunction = library?.makeFunction(name: "planeFragmentShader")

        let pipelineDescriptor = MTLRenderPipelineDescriptor()
        pipelineDescriptor.label = "PlaneRenderPipeline"
        pipelineDescriptor.vertexFunction = vertexFunction
        pipelineDescriptor.fragmentFunction = fragmentFunction
        pipelineDescriptor.vertexDescriptor = mtlVertexDescriptor
        pipelineDescriptor.rasterSampleCount = device.rasterSampleCount

        pipelineDescriptor.colorAttachments[0].pixelFormat = layerRenderer.configuration.colorFormat
        pipelineDescriptor.depthAttachmentPixelFormat = layerRenderer.configuration.depthFormat

        pipelineDescriptor.maxVertexAmplificationCount = layerRenderer.properties.viewCount

        return try device.makeRenderPipelineState(descriptor: pipelineDescriptor)
    }

    static func buildDepthStencilState(device: MTLDevice) -> MTLDepthStencilState {
        let depthStateDescriptor = MTLDepthStencilDescriptor()
        depthStateDescriptor.depthCompareFunction = MTLCompareFunction.greater
        depthStateDescriptor.isDepthWriteEnabled = true
        return device.makeDepthStencilState(descriptor: depthStateDescriptor)!
    }

    static func loadTexture(device: MTLDevice,
                            textureName: String) throws -> MTLTexture {
        /// Load texture data with optimal parameters for sampling

        let textureLoader = MTKTextureLoader(device: device)

        let textureLoaderOptions = [
            MTKTextureLoader.Option.textureUsage: NSNumber(value: MTLTextureUsage.shaderRead.rawValue),
            MTKTextureLoader.Option.textureStorageMode: NSNumber(value: MTLStorageMode.`private`.rawValue)
        ]

        return try textureLoader.newTexture(name: textureName,
                                            scaleFactor: 1.0,
                                            bundle: nil,
                                            options: textureLoaderOptions)
    }

    private func updateDynamicBufferState(frameIndex: UInt64) {
        /// Update the state of our uniform buffers before rendering

        uniformBufferIndex = (uniformBufferIndex + 1) % maxBuffersInFlight

        uniformBufferOffset = alignedUniformsSize * uniformBufferIndex

        uniforms = UnsafeMutableRawPointer(dynamicUniformBuffer.contents() + uniformBufferOffset).bindMemory(to: Uniforms.self, capacity: 1)

        /// Reset resources used in previous frame

        #if !targetEnvironment(simulator)
        residencySets[uniformBufferIndex].removeAllAllocations()
        residencySets[uniformBufferIndex].commit()
        #endif

        /// Remove all per drawable target resources that are older than 90 frames

        perDrawableTarget = perDrawableTarget.filter { $0.value.lastUsedFrameIndex + 90 > frameIndex }
    }
    
    func collectGamepadInputs(headsetTransform: matrix_float4x4) {
        // TODO: keyboards? trackpads?
        /*
        if let keyboard = GCKeyboard.coalesced?.keyboardInput {
              // bind to any key-up/-down
              keyboard.keyChangedHandler = {
                (keyboard, key, keyCode, pressed) in
                // compare buttons to GCKeyCode
                print(keyboard, key, keyCode, pressed)
              }
            }
         */
         
        var buttonA = false
        var buttonB = false
        var buttonZ = false
        var respawn = false
        var stickX: Float = 0.0
        var stickY: Float = 0.0
        var camStickX: Float = 0.0
    
        /*
        if GCController.spatialControllers() != self.trackedAccessories {
            self.trackedAccessories = GCController.spatialControllers()
            Task {
                //self.arSession.stop()
                await self.initializeAr()
            }
        }
        */
        
        
        var skipRightController = false
        /*if #available(visionOS 26.0, *) {
            if GCStylus.styli != self.trackedStylii as! [GCStylus] {
                self.trackedStylii = GCStylus.styli
                Task {
                    //self.arSession.stop()
                    await self.initializeAr()
                }
            }
            for stylus in GCStylus.styli {
                let isLeft = false // TODO left handedness
                stylus.input?.inputStateQueueDepth = 1
                guard let capturedInput = stylus.input?.nextInputState() else {
                    continue
                }
                let buttons = capturedInput.buttons
                let dpads = capturedInput.dpads
                let axes = capturedInput.axes
                
                let rightAssociatedButtons = ["Tip", "Primary Button", "Secondary Button"]
                
                /*if let inputs = stylus.input {
                    print("BEGIN")
                    print("----------")
                    for element in inputs.buttons {
                        print("Button:", element.aliases, "element.touchedInput?.isTouched=", element.touchedInput?.isTouched, "element.forceInput?.value=",element.forceInput?.value, element.pressedInput)
                    }
                    for element in inputs.axes {
                        print("Axis:", element.aliases, element, "absolute=", element.absoluteInput, "relative=", element.relativeInput)
                    }
                    for element in inputs.dpads {
                        print("Dpad:", element.aliases, element)
                    }
                    for element in inputs.switches {
                        print("Switch:", element.aliases, element, element.positionInput)
                    }
                    print("----------")
                    print("END")
                }*/
                
                alvr_send_button(WorldTracker.rightButtonA, boolVal(buttons["Primary Button"]?.pressedInput.isPressed ?? false))
                //alvr_send_button(WorldTracker.rightButtonB, boolVal(buttons["Button B"]?.pressedInput.isPressed ?? false))
                //alvr_send_button(WorldTracker.rightButtonX, boolVal(buttons["Button X"]?.pressedInput.isPressed ?? false))
                //alvr_send_button(WorldTracker.rightButtonY, boolVal(buttons["Button Y"]?.pressedInput.isPressed ?? false))
                //alvr_send_button(WorldTracker.rightThumbstickClick, boolVal(buttons["Right Thumbstick Button"]?.pressedInput.isPressed ?? false))
                //alvr_send_button(WorldTracker.rightThumbstickX, scalarVal(axes["Right Thumbstick X Axis"]?.absoluteInput?.value ?? 0.0))
                //alvr_send_button(WorldTracker.rightThumbstickY, scalarVal(axes["Right Thumbstick Y Axis"]?.absoluteInput?.value ?? 0.0))
                //alvr_send_button(WorldTracker.rightSystemClick, boolVal((buttons["Button Options"]?.pressedInput.isPressed ?? false) ||
                //                                                        (buttons["Button Share"]?.pressedInput.isPressed ?? false) ))
                //alvr_send_button(WorldTracker.rightMenuClick, boolVal((buttons["Button Options"]?.pressedInput.isPressed ?? false) ||
                //                                                      (buttons["Button Share"]?.pressedInput.isPressed ?? false) ))

                if rightPinchTrigger <= 0.0 {
                    alvr_send_button(WorldTracker.rightTriggerValue, scalarVal(buttons["Secondary Button"]?.pressedInput.value ?? 0.0))
                    alvr_send_button(WorldTracker.rightTriggerClick, boolVal(buttons["Secondary Button"]?.pressedInput.isPressed ?? false))
                    alvr_send_button(WorldTracker.rightTriggerTouched, boolVal(buttons["Secondary Button"]?.touchedInput?.isTouched ?? false))
                }
                
                alvr_send_button(WorldTracker.rightSqueezeClick, boolVal(buttons["Tip"]?.pressedInput.isPressed ?? false))
                alvr_send_button(WorldTracker.rightSqueezeValue, scalarVal(buttons["Tip"]?.pressedInput.value ?? 0.0))
                alvr_send_button(WorldTracker.rightSqueezeForce, scalarVal((buttons["Tip"]?.forceInput?.value ?? ((buttons["Tip"]?.pressedInput.isPressed ?? false) ? 1.0 : 0.0))))
                alvr_send_button(WorldTracker.rightSqueezeTouched, boolVal((buttons["Tip"]?.forceInput?.value ?? 0.0) > 0.0))
                
                for val in rightAssociatedButtons {
                    if buttons[val]?.pressedInput.isPressed ?? false {
                        rightSkeletonDisableHysteresis = defaultSkeletonDisableHysteresis
                    }
                }
                
                if let haptics = stylus.haptics {
                    sendGamepadHaptics(isLeft: false, isBoth: false, isPsvr: false, haptics: haptics)
                }
                
                skipRightController = true
            }
        }
        */
        
        for controller in GCController.controllers() {
            let isLeft = (controller.vendorName == "Joy-Con (L)") || (controller.vendorName == "PlayStation VR2 Sense Controller (L)")
            var isBoth = (controller.vendorName == "Joy-Con (L/R)") || !(controller.vendorName?.contains("Joy-Con") ?? true)
            var isPsvr = false
            if controller.vendorName?.contains("PlayStation VR") ?? false {
                isBoth = false
                isPsvr = true
            }
            if controller.vendorName?.contains("(L/R)") ?? false {
                isBoth = true
            }
            if (!isLeft || isBoth) && skipRightController {
                continue
            }
            //print(controller.vendorName)
            //print(controller.vendorName, controller.physicalInputProfile.elements, controller.physicalInputProfile.allButtons)

            controller.input.inputStateQueueDepth = 1
            guard let capturedInput = controller.input.nextInputState() else {
                continue
            }
            let buttons = capturedInput.buttons
            let dpads = capturedInput.dpads
            let axes = capturedInput.axes

            // PSVR buttons:
            // Thumbstick Left, Thumbstick Right, Grip, Trigger, Thumbstick Button, Button B, Button A, Button Menu, Thumbstick Down, Thumbstick Up
            // PSVR Axis:
            // Thumbstick X Axis, Thumbstick Y Axis
            
            // Special-case PSVR controllers because we plan to support them specifically
            // Need to check visionOS 26 here because forceInputs e.g. for triggers, are a 26-only feature.
            if isPsvr && !isBoth {
                if isLeft {
                    stickX = dpads["Thumbstick"]?.xAxis.value ?? 0.0
                    stickY = dpads["Thumbstick"]?.yAxis.value ?? 0.0
                    buttonZ = buttonZ || (buttons["Trigger"]?.pressedInput.isPressed ?? false)
                    respawn = respawn || (buttons["Grip"]?.pressedInput.isPressed ?? false)
                }
                else {
                    buttonA = buttons["Button A"]?.pressedInput.isPressed ?? false
                    buttonB = buttons["Button B"]?.pressedInput.isPressed ?? false
                    buttonZ = buttonZ || (buttons["Trigger"]?.pressedInput.isPressed ?? false)
                    respawn = respawn || (buttons["Grip"]?.pressedInput.isPressed ?? false)
                    
                    stickX = dpads["Thumbstick"]?.xAxis.value ?? 0.0
                    stickY = dpads["Thumbstick"]?.yAxis.value ?? 0.0

                    camStickX = dpads["Thumbstick"]?.xAxis.value ?? 0.0
                }
            }
            else {
                if let gp = controller.extendedGamepad {
                    isBoth = true
                    
                    buttonA = buttonA || gp.buttonA.isPressed
                    buttonB = buttonB || gp.buttonB.isPressed
                    buttonZ = buttonZ || gp.rightTrigger.isPressed || gp.leftTrigger.isPressed
                    respawn = respawn || gp.rightShoulder.isPressed || gp.leftShoulder.isPressed
                    
                    stickX = gp.leftThumbstick.xAxis.value
                    stickY = gp.leftThumbstick.yAxis.value
                    camStickX = gp.rightThumbstick.xAxis.value;
                }
                else {
                    // At some point we might want to use this (for separate motion), but at the moment we cannot, because it is incomplete

                    //print(controller.vendorName, controller.physicalInputProfile.allButtons)
                    buttonA = buttonA || (buttons["Button A"]?.pressedInput.isPressed ?? false)
                    buttonB = buttonB || (buttons["Button B"]?.pressedInput.isPressed ?? false)
                    buttonZ = buttonZ || ((buttons["Left Trigger"]?.pressedInput.isPressed ?? false) || (buttons["Right Trigger"]?.pressedInput.isPressed ?? false))
                    respawn = respawn || ((buttons["Left Shoulder"]?.pressedInput.isPressed ?? false) || (buttons["Right Shoulder"]?.pressedInput.isPressed ?? false))
                    
                    stickX = axes["Left Thumbstick X Axis"]?.absoluteInput?.value ?? 0.0
                    stickY = axes["Left Thumbstick Y Axis"]?.absoluteInput?.value ?? 0.0
                    camStickX = axes["Right Thumbstick X Axis"]?.absoluteInput?.value ?? 0.0
                }
            }
            
            // TODO: Frequency
            /*if let haptics = controller.haptics {
                sendGamepadHaptics(isLeft: isLeft, isBoth: isBoth, isPsvr: isPsvr, haptics: haptics)
            }*/
        }
        
        if stickX == -0.0 || stickX.isNaN || stickX.isInfinite || stickX.isSubnormal {
            stickX = 0.0
        }
        if stickY == -0.0 || stickY.isNaN || stickY.isInfinite || stickY.isSubnormal {
            stickY = 0.0
        }
        
        let stickViewRelative = movementRelativeToCamera(stick: simd_float2(stickX, stickY), cameraTransform: headsetTransform)
        
        //print(stickX, stickY, stickViewRelative.x, stickViewRelative.y)
        
        self.marioInputs.buttonA = buttonA ? 1 : 0
        self.marioInputs.buttonB = buttonB ? 1 : 0
        self.marioInputs.buttonZ = buttonZ ? 1 : 0
        self.marioInputs.stickX = stickViewRelative.x
        self.marioInputs.stickY = stickViewRelative.y
        
        if respawn {
            sm64_set_mario_position(self.marioId, self.lastHeadsetTransform.columns.3.x * 1000.0, self.lastHeadsetTransform.columns.3.y * 1000.0, self.lastHeadsetTransform.columns.3.z * 1000.0)
            sm64_set_mario_health(self.marioId, 2176)
        }
    }

    func playSamples(_ samples: UnsafePointer<Int16>, count: Int) {
        let frameCount = AVAudioFrameCount(count / Int(self.audioFormat.channelCount))
        guard let pcmBuffer = AVAudioPCMBuffer(pcmFormat: self.audioFormat, frameCapacity: frameCount) else { return }

        // Copy data
        memcpy(pcmBuffer.int16ChannelData![0], samples, count * MemoryLayout<Int16>.size)
        pcmBuffer.frameLength = frameCount

        if whichAudioPlayer {
            self.audioPlayerA.scheduleBuffer(pcmBuffer, at: nil, options: [], completionHandler: nil)
            if !self.audioPlayerA.isPlaying {
                self.audioPlayerA.play()
            }
        }
        else {
            self.audioPlayerB.scheduleBuffer(pcmBuffer, at: nil, options: [], completionHandler: nil)
            if !self.audioPlayerB.isPlaying {
                self.audioPlayerB.play()
            }
        }
        //whichAudioPlayer = !whichAudioPlayer
        
    }

    var resetAudio = false
    var resetAudioOnce = true
    var lastAudioResetTime = 0.0
    private func updateGameState(headsetTransform: matrix_float4x4) {
        /// Update any game state before rendering

        let rotationAxis = SIMD3<Float>(1, 1, 0)
        let modelRotationMatrix = matrix_identity_float4x4//matrix4x4_rotation(radians: rotation, axis: rotationAxis)
        let modelTranslationMatrix = matrix4x4_translation(0.0, 0.0, 0.0)
        let modelMatrix = modelTranslationMatrix * modelRotationMatrix

        self.uniforms[0].modelMatrix = modelMatrix

        rotation += 0.01
        
        let currentTime = CACurrentMediaTime()
        var deltaTime = currentTime - self.lastTickTime + self.rolloverTime
        var ticksTicked = 0
        
        let cameraRot: Float = 0.0;//Float(CACurrentMediaTime())
        var cameraPos: (Float, Float, Float) = (0,0,0)
        cameraPos.0 = marioState.position.0// + 1000.0 * cosf( cameraRot );
        cameraPos.1 = marioState.position.1// + 200.0;
        cameraPos.2 = marioState.position.2// + 1000.0 * sinf( cameraRot );
        
        //marioInputs.camLookX = marioState.position.0 - cameraPos.0;
        //marioInputs.camLookZ = marioState.position.2 - cameraPos.2;
        
        collectGamepadInputs(headsetTransform: headsetTransform)
        
        while deltaTime > 1.0/30.0 {
            sm64_mario_tick(self.marioId, &marioInputs, &marioState, &marioGeometry)
            deltaTime -= 1.0/30.0
            ticksTicked += 1
            
            if CACurrentMediaTime() - self.lastAudioResetTime > 60.0 || resetAudio {
                self.audioPlayerA.stop()
                self.audioPlayerB.stop()
                resetAudio = false
                lastAudioResetTime = CACurrentMediaTime()
            }
            
            let maxNumSamples = 544 * 2 * 2;
            let audioBuffer = UnsafeMutablePointer<Int16>.allocate(capacity: maxNumSamples)
            audioBuffer.initialize(repeating: 0, count: maxNumSamples)
            let numSamples = sm64_audio_tick(0, UInt32(maxNumSamples/2), audioBuffer) * 2 * 2;
            playSamples(audioBuffer, count: Int(numSamples))
            audioBuffer.deallocate()
        }
        self.rolloverTime = deltaTime
        
#if false
        WorldTracker.shared.lockPlaneAnchors()
        
        if WorldTracker.shared.planesDirty {
            for i in 0..<self.marioSurfacesPoolSize {
                if self.marioSurfaceIds[i] != 0xFFFFFFFF {
                    sm64_surface_object_delete(self.marioSurfaceIds[i])
                }
            }
            self.marioSurfacesPoolIdx = 0
            self.marioSurfaceObjectPoolIdx = 0

            var dummyGeoAlloc = 0

            for plane in WorldTracker.shared.planeAnchors {
                let tris = extractPlaneTriangles(from: plane.value)
                
                var surfaceType = SURFACE_CLOSE_CAMERA
                var terrain = TERRAIN_GRASS
                switch(plane.value.surfaceClassification) {
                    case .bed, .seat:
                        terrain = TERRAIN_SNOW
                        surfaceType = SURFACE_NOT_SLIPPERY
                        break
                    case .table, .cabinet, .homeAppliance, .stairs, .window:
                        terrain = TERRAIN_STONE
                        break
                    case .ceiling:
                        terrain = TERRAIN_STONE
                        surfaceType = SURFACE_HANGABLE
                        break
                    case .tv:
                        terrain = TERRAIN_STONE
                        surfaceType = SURFACE_SLIPPERY
                        break
                    default:
                        surfaceType = SURFACE_CLOSE_CAMERA
                        terrain = TERRAIN_GRASS
                        break
                }
                
                let surfaceIdx = self.marioSurfacesPoolIdx
                let surfaceObjIdx = self.marioSurfaceObjectPoolIdx
                if self.marioSurfacesPoolIdx + tris.count > self.marioSurfacesPoolSize {
                    self.marioSurfacesPoolIdx = 0
                }
                self.marioSurfacesPoolIdx = ((self.marioSurfacesPoolIdx + tris.count) % self.marioSurfacesPoolSize)
                self.marioSurfaceObjectPoolIdx = ((self.marioSurfaceObjectPoolIdx + 1) % self.marioSurfacesPoolSize)
                
                let planeTransform = SM64ObjectTransform()
                let surfacePtr = self.marioSurfacesPool.advanced(by: surfaceIdx)
                let surfaceObjectPtr = self.marioSurfaceObjectPool.advanced(by: surfaceIdx)
                for i in 0..<tris.count {
                    let tri = tris[i]
                    surfacePtr[i] = SM64Surface(type: surfaceType, force: 0, terrain: terrain, vertices: ((Int32(tri.0.x), Int32(tri.0.y), Int32(tri.0.z)),(Int32(tri.1.x), Int32(tri.1.y), Int32(tri.1.z)),(Int32(tri.2.x),Int32(tri.2.y),Int32(tri.2.z))))
                    
                    /*
                    
                    self.marioGeometryAlloc![dummyGeoAlloc] = tri.0.x
                    dummyGeoAlloc = (dummyGeoAlloc+1) % (50*3*3)
                    self.marioGeometryAlloc![dummyGeoAlloc] = tri.0.y
                    dummyGeoAlloc = (dummyGeoAlloc+1) % (50*3*3)
                    self.marioGeometryAlloc![dummyGeoAlloc] = tri.0.z
                    dummyGeoAlloc = (dummyGeoAlloc+1) % (50*3*3)
                    
                    self.marioGeometryAlloc![dummyGeoAlloc] = tri.1.x
                    dummyGeoAlloc = (dummyGeoAlloc+1) % (50*3*3)
                    self.marioGeometryAlloc![dummyGeoAlloc] = tri.1.y
                    dummyGeoAlloc = (dummyGeoAlloc+1) % (50*3*3)
                    self.marioGeometryAlloc![dummyGeoAlloc] = tri.1.z
                    dummyGeoAlloc = (dummyGeoAlloc+1) % (50*3*3)
                    
                    self.marioGeometryAlloc![dummyGeoAlloc] = tri.2.x
                    dummyGeoAlloc = (dummyGeoAlloc+1) % (50*3*3)
                    self.marioGeometryAlloc![dummyGeoAlloc] = tri.2.y
                    dummyGeoAlloc = (dummyGeoAlloc+1) % (50*3*3)
                    self.marioGeometryAlloc![dummyGeoAlloc] = tri.2.z
                    dummyGeoAlloc = (dummyGeoAlloc+1) % (50*3*3)
                    
                    print(i, tri)
                     */
                }
                surfaceObjectPtr.pointee = SM64SurfaceObject(transform: planeTransform, surfaceCount: UInt32(tris.count), surfaces: surfacePtr)
                
                if self.marioSurfaceIds[surfaceObjIdx] != 0xFFFFFFFF {
                    sm64_surface_object_delete(self.marioSurfaceIds[surfaceObjIdx])
                }
                
                let id = sm64_surface_object_create(surfaceObjectPtr)
                self.marioSurfaceIds[surfaceObjIdx] = id
            }
        }
        
        WorldTracker.shared.planesDirty = false
        
        WorldTracker.shared.unlockPlaneAnchors()
#endif

#if true
        WorldTracker.shared.lockMeshAnchors()
        
        if WorldTracker.shared.meshesDirty && CACurrentMediaTime() - self.lastMeshUpdateTime >= 7.0 {
            self.lastMeshUpdateTime = CACurrentMediaTime()
            if resetAudioOnce {
                resetAudio = true
                resetAudioOnce = false
                
                sm64_set_mario_position(self.marioId, self.lastHeadsetTransform.columns.3.x * 1000.0, self.lastHeadsetTransform.columns.3.y * 1000.0, self.lastHeadsetTransform.columns.3.z * 1000.0)
                sm64_set_mario_health(self.marioId, 2176)
            }
            for i in 0..<self.marioSurfacesPoolSize {
                if self.marioSurfaceIds[i] != 0xFFFFFFFF {
                    sm64_surface_object_delete(self.marioSurfaceIds[i])
                }
            }
            self.marioSurfacesPoolIdx = 0
            self.marioSurfaceObjectPoolIdx = 0

            var dummyGeoAlloc = 0

            for mesh in WorldTracker.shared.meshAnchors {
                let tris = extractMeshTriangles(from: mesh.value)
                let classifications = extractMeshTriangleClassifications(from: mesh.value)
                
                let surfaceIdx = self.marioSurfacesPoolIdx
                let surfaceObjIdx = self.marioSurfaceObjectPoolIdx
                if self.marioSurfacesPoolIdx + tris.count > self.marioSurfacesPoolSize {
                    self.marioSurfacesPoolIdx = 0
                }
                self.marioSurfacesPoolIdx = ((self.marioSurfacesPoolIdx + tris.count) % self.marioSurfacesPoolSize)
                self.marioSurfaceObjectPoolIdx = ((self.marioSurfaceObjectPoolIdx + 1) % self.marioSurfacesPoolSize)
                
                let meshTransform = SM64ObjectTransform()
                let surfacePtr = self.marioSurfacesPool.advanced(by: surfaceIdx)
                let surfaceObjectPtr = self.marioSurfaceObjectPool.advanced(by: surfaceIdx)
                for i in 0..<tris.count {
                    let tri = tris[i]
                    
                    var surfaceType = SURFACE_CLOSE_CAMERA
                    var terrain = TERRAIN_GRASS
                    switch(classifications[i]) {
                        case .bed, .seat:
                            terrain = TERRAIN_SNOW
                            surfaceType = SURFACE_NOT_SLIPPERY
                            break
                        case .table, .cabinet, .homeAppliance, .stairs, .window:
                            terrain = TERRAIN_STONE
                            break
                        case .ceiling:
                            terrain = TERRAIN_STONE
                            surfaceType = SURFACE_HANGABLE
                            break
                        case .tv:
                            terrain = TERRAIN_STONE
                            surfaceType = SURFACE_SLIPPERY
                            break
                        case .floor:
                            surfaceType = SURFACE_CLOSE_CAMERA
                            terrain = TERRAIN_GRASS
                            break
                        default:
                            surfaceType = SURFACE_NOT_SLIPPERY
                            terrain = TERRAIN_GRASS
                            break
                    }
                    
                    surfacePtr[i] = SM64Surface(type: surfaceType, force: 0, terrain: terrain, vertices: ((Int32(tri.0.x), Int32(tri.0.y), Int32(tri.0.z)),(Int32(tri.1.x), Int32(tri.1.y), Int32(tri.1.z)),(Int32(tri.2.x),Int32(tri.2.y),Int32(tri.2.z))))
                    
                    /*
                    
                    self.marioGeometryAlloc![dummyGeoAlloc] = tri.0.x
                    dummyGeoAlloc = (dummyGeoAlloc+1) % (50*3*3)
                    self.marioGeometryAlloc![dummyGeoAlloc] = tri.0.y
                    dummyGeoAlloc = (dummyGeoAlloc+1) % (50*3*3)
                    self.marioGeometryAlloc![dummyGeoAlloc] = tri.0.z
                    dummyGeoAlloc = (dummyGeoAlloc+1) % (50*3*3)
                    
                    self.marioGeometryAlloc![dummyGeoAlloc] = tri.1.x
                    dummyGeoAlloc = (dummyGeoAlloc+1) % (50*3*3)
                    self.marioGeometryAlloc![dummyGeoAlloc] = tri.1.y
                    dummyGeoAlloc = (dummyGeoAlloc+1) % (50*3*3)
                    self.marioGeometryAlloc![dummyGeoAlloc] = tri.1.z
                    dummyGeoAlloc = (dummyGeoAlloc+1) % (50*3*3)
                    
                    self.marioGeometryAlloc![dummyGeoAlloc] = tri.2.x
                    dummyGeoAlloc = (dummyGeoAlloc+1) % (50*3*3)
                    self.marioGeometryAlloc![dummyGeoAlloc] = tri.2.y
                    dummyGeoAlloc = (dummyGeoAlloc+1) % (50*3*3)
                    self.marioGeometryAlloc![dummyGeoAlloc] = tri.2.z
                    dummyGeoAlloc = (dummyGeoAlloc+1) % (50*3*3)
                    
                    print(i, tri)
                     */
                }
                surfaceObjectPtr.pointee = SM64SurfaceObject(transform: meshTransform, surfaceCount: UInt32(tris.count), surfaces: surfacePtr)
                
                if self.marioSurfaceIds[surfaceObjIdx] != 0xFFFFFFFF {
                    sm64_surface_object_delete(self.marioSurfaceIds[surfaceObjIdx])
                }
                
                let id = sm64_surface_object_create(surfaceObjectPtr)
                self.marioSurfaceIds[surfaceObjIdx] = id
            }
        }
        
        WorldTracker.shared.meshesDirty = false
        
        WorldTracker.shared.unlockMeshAnchors()
#endif
        
        //print(ticksTicked, cameraRot, self.marioGeometry.numTrianglesUsed, self.marioState.position, self.marioState.velocity)
        
        // Each frame, before encoding commands:
        let ptr = self.marioGeometryBuffer!.contents().bindMemory(to: Float.self, capacity: SM64_BUFFER_SIZE)
        ptr.update(from: self.marioGeometryAlloc!, count: SM64_BUFFER_SIZE)
        
        self.lastTickTime = currentTime
        
        
        /*
        int16_t audioBuffer[544 * 2 * 2];
		uint32_t numSamples = sm64_audio_tick(SDL_GetQueuedAudioSize(dev)/4, 1100, audioBuffer);
		if (SDL_GetQueuedAudioSize(dev)/4 < 6000)
			SDL_QueueAudio(dev, audioBuffer, numSamples * 2 * 4);
         */
    }

    func renderFrame() {
        /// Per frame updates hare

        guard let frame = layerRenderer.queryNextFrame() else { return }

        guard self.endFrameEvent.wait(untilSignaledValue: committedFrameIndex - UInt64(maxBuffersInFlight), timeoutMS: 10000) else {
            return
        }

        frame.startUpdate()

        // Perform frame independent work

        self.updateDynamicBufferState(frameIndex: frame.frameIndex)

        self.updateGameState(headsetTransform: self.lastHeadsetTransform)

        frame.endUpdate()

        guard let timing = frame.predictTiming() else { return }
        LayerRenderer.Clock().wait(until: timing.optimalInputTime)

        guard let commandBuffer = commandQueue.makeCommandBuffer() else {
            fatalError("Failed to create command buffer")
        }

        #if !targetEnvironment(simulator)
        commandBuffer.useResidencySet(self.residencySets[uniformBufferIndex])
        #endif

        let drawables = frame.queryDrawables()
        guard !drawables.isEmpty else { return }

        frame.startSubmission()

        for drawable in drawables {
            render(drawable: drawable, commandBuffer: commandBuffer, frameIndex: frame.frameIndex)
            renderOverlay(drawable: drawable, commandBuffer: commandBuffer, frameIndex: frame.frameIndex)
            drawable.encodePresent(commandBuffer: commandBuffer)
        }

        committedFrameIndex += 1

        commandBuffer.encodeSignalEvent(self.endFrameEvent, value: committedFrameIndex)

        commandBuffer.commit()

        frame.endSubmission()
    }
    
    // Advances the Plane uniform buffer, values can be written to `planeUniforms`
    // after this is called.
    private func selectNextPlaneUniformBuffer() {
        /// Update the state of our uniform buffers before rendering

        planeUniformBufferIndex = (planeUniformBufferIndex + 1) % maxPlanesDrawn
        planeUniformBufferOffset = alignedPlaneUniformSize * planeUniformBufferIndex
        planeUniforms = UnsafeMutableRawPointer(dynamicPlaneUniformBuffer.contents() + planeUniformBufferOffset).bindMemory(to:PlaneUniform.self, capacity:1)
    }
    
    // Can draw planes with debug colors, or with a subtle transparency change based on the type.
    func planeToColor(classification: SurfaceClassification, idHash: Int) -> simd_float4 {
        let planeAlpha: Float = 0.5
        var subtleChange = 0.75 + ((Float(idHash & 0xFF) / Float(0xff)) * 0.25)
        
        switch(classification) {
            case .bed: // #62ea80
                return simd_float4(0.3843137254901961, 0.9176470588235294, 0.5019607843137255, 1.0) * subtleChange * planeAlpha
            case .cabinet: // #1a5ff4
                return simd_float4(0.10196078431372549, 0.37254901960784315, 0.9568627450980393, 1.0) * subtleChange * planeAlpha
            case .ceiling: // #bf6505
                return simd_float4(0.7490196078431373, 0.396078431372549, 0.0196078431372549, 1.0) * subtleChange * planeAlpha
            case .door: // #ef67af
                return simd_float4(0.9372549019607843, 0.403921568627451, 0.6862745098039216, 1.0) * subtleChange * planeAlpha
            case .floor: // #c937d3
                return simd_float4(0.788235294117647, 0.21568627450980393, 0.8274509803921568, 1.0) * subtleChange * planeAlpha
            case .homeAppliance: // #dced5e
                return simd_float4(0.8627450980392157, 0.9294117647058824, 0.3686274509803922, 1.0) * subtleChange * planeAlpha
            case .none: // #4aefce
                return simd_float4(0.2901960784313726, 0.9372549019607843, 0.807843137254902, 1.0) * subtleChange * planeAlpha
            case .plant: // #0e576b
                return simd_float4(0.054901960784313725, 0.3411764705882353, 0.4196078431372549, 1.0) * subtleChange * planeAlpha
            case .seat: // #749606
                return simd_float4(0.4549019607843137, 0.5882352941176471, 0.023529411764705882, 1.0) * subtleChange * planeAlpha
                
            case .stairs: // #dced5e
                return simd_float4(0.9294117647058824, 0.3686274509803922, 0.8627450980392157, 1.0) * subtleChange * planeAlpha
            case .table: // #4aefce
                return simd_float4(0.9372549019607843, 0.807843137254902, 0.2901960784313726, 1.0) * subtleChange * planeAlpha
            case .tv: // #0e576b
                return simd_float4(0.3411764705882353, 0.4196078431372549, 0.054901960784313725, 1.0) * subtleChange * planeAlpha
            case .wall: // #749606
                return simd_float4(0.5882352941176471, 0.023529411764705882, 0.4549019607843137, 1.0) * subtleChange * planeAlpha
            case .window: // #62ea80
                return simd_float4(0.9176470588235294, 0.5019607843137255, 0.3843137254901961, 1.0) * subtleChange * planeAlpha
            
            
            default:
                return simd_float4(1.0, 0.0, 0.0, 1.0) * subtleChange * planeAlpha // red
        }
    }
    
    // Line color for a given ARKit Plane
    func planeToLineColor(plane: PlaneAnchor) -> simd_float4 {
        let planeAlpha = 0.5
        let subtleChange = 0.75 + ((Float(plane.id.hashValue & 0xFF) / Float(0xff)) * 0.25)
        
        return planeToColor(classification: plane.surfaceClassification, idHash: plane.id.hashValue)
    }

    func render(drawable: LayerRenderer.Drawable, commandBuffer: MTLCommandBuffer, frameIndex: UInt64) {
        let time = drawable.frameTiming.presentationTime.timeInterval
        let deviceAnchor = WorldTracker.shared.worldTracking.queryDeviceAnchor(atTimestamp: time)
        
        self.lastHeadsetTransform = deviceAnchor?.originFromAnchorTransform ?? matrix_identity_float4x4

        drawable.deviceAnchor = deviceAnchor

        if perDrawableTarget[drawable.target] == nil {
            perDrawableTarget[drawable.target] = .init(drawable: drawable)
        }
        let drawableTarget = perDrawableTarget[drawable.target]!

        drawableTarget.updateBufferState(uniformBufferIndex: uniformBufferIndex, frameIndex: frameIndex)

        drawableTarget.updateViewProjectionArray(drawable: drawable)

        let renderPassDescriptor = MTLRenderPassDescriptor()

        if device.supportsMSAA {
            let renderTargets = drawableTarget.memorylessTargets[uniformBufferIndex]
            assert(renderTargets.color.width == drawable.colorTextures[0].width)
            assert(renderTargets.color.height == drawable.colorTextures[0].height)

            renderPassDescriptor.colorAttachments[0].resolveTexture = drawable.colorTextures[0]
            renderPassDescriptor.colorAttachments[0].texture = renderTargets.color
            renderPassDescriptor.depthAttachment.resolveTexture = drawable.depthTextures[0]
            renderPassDescriptor.depthAttachment.texture = renderTargets.depth

            renderPassDescriptor.colorAttachments[0].storeAction = .multisampleResolve
            renderPassDescriptor.depthAttachment.storeAction = .multisampleResolve
        } else {
            renderPassDescriptor.colorAttachments[0].texture = drawable.colorTextures[0]
            renderPassDescriptor.depthAttachment.texture = drawable.depthTextures[0]

            renderPassDescriptor.colorAttachments[0].storeAction = .store
            renderPassDescriptor.depthAttachment.storeAction = .store
        }

        renderPassDescriptor.colorAttachments[0].loadAction = .clear
        renderPassDescriptor.colorAttachments[0].clearColor = MTLClearColor(red: 0.0, green: 0.0, blue: 0.0, alpha: 0.0)
        renderPassDescriptor.depthAttachment.loadAction = .clear
        renderPassDescriptor.depthAttachment.clearDepth = 0.0
        renderPassDescriptor.rasterizationRateMap = drawable.rasterizationRateMaps.first
        if layerRenderer.configuration.layout == .layered {
            renderPassDescriptor.renderTargetArrayLength = drawable.views.count
        }

        #if !targetEnvironment(simulator)
        let residencySet = self.residencySets[uniformBufferIndex]
        residencySet.addAllocations([
            drawable.colorTextures[0],
            drawable.depthTextures[0],
            drawableTarget.viewProjectionBuffer
        ])
        residencySet.commit()
        #endif

        /// Final pass rendering code here
        guard let renderEncoder = commandBuffer.makeRenderCommandEncoder(descriptor: renderPassDescriptor) else {
            fatalError("Failed to create render encoder")
        }

        renderEncoder.label = "Primary Render Encoder"

        renderEncoder.pushDebugGroup("Draw Mario")

        renderEncoder.setCullMode(.back)
        renderEncoder.setFrontFacing(.counterClockwise)
        renderEncoder.setRenderPipelineState(pipelineState)
        renderEncoder.setDepthStencilState(depthState)

        let viewports = drawable.views.map { $0.textureMap.viewport }
        renderEncoder.setViewports(viewports)

        if drawable.views.count > 1 {
            var viewMappings = (0..<drawable.views.count).map {
                MTLVertexAmplificationViewMapping(viewportArrayIndexOffset: UInt32($0),
                                                  renderTargetArrayIndexOffset: UInt32($0))
            }
            renderEncoder.setVertexAmplificationCount(viewports.count, viewMappings: &viewMappings)
        }

        renderEncoder.setVertexBuffer(dynamicUniformBuffer, offset: uniformBufferOffset, index: BufferIndex.uniforms.rawValue)

        renderEncoder.setVertexBuffer(drawableTarget.viewProjectionBuffer, offset: drawableTarget.viewProjectionBufferOffset, index: BufferIndex.viewProjection.rawValue)

        /*for (index, element) in mesh.vertexDescriptor.layouts.enumerated() {
            guard let layout = element as? MDLVertexBufferLayout else {
                return
            }

            if layout.stride != 0 {
                let buffer = mesh.vertexBuffers[index]
                renderEncoder.setVertexBuffer(buffer.buffer, offset: buffer.offset, index: index)
            }
        }*/
        
        renderEncoder.setVertexBuffer(self.marioGeometryBuffer, offset: SM64_VTX_OFFS * MemoryLayout<Float>.size, index: VertexAttribute.position.rawValue)
        renderEncoder.setVertexBuffer(self.marioGeometryBuffer, offset: SM64_NORMAL_OFFS * MemoryLayout<Float>.size, index: VertexAttribute.normal.rawValue)
        renderEncoder.setVertexBuffer(self.marioGeometryBuffer, offset: SM64_COLOR_OFFS * MemoryLayout<Float>.size, index: VertexAttribute.color.rawValue)
        renderEncoder.setVertexBuffer(self.marioGeometryBuffer, offset: SM64_UV_OFFS * MemoryLayout<Float>.size, index: VertexAttribute.texcoord.rawValue)

        renderEncoder.setFragmentTexture(self.marioTexture, index: TextureIndex.color.rawValue)

        /*for submesh in mesh.submeshes {
            renderEncoder.drawIndexedPrimitives(type: submesh.primitiveType,
                                                indexCount: submesh.indexCount,
                                                indexType: submesh.indexType,
                                                indexBuffer: submesh.indexBuffer.buffer,
                                                indexBufferOffset: submesh.indexBuffer.offset)
        }*/
        
        renderEncoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: Int(self.marioGeometry.numTrianglesUsed * 3))

        renderEncoder.popDebugGroup()
        renderEncoder.endEncoding()
    }
    
    func renderOverlay(drawable: LayerRenderer.Drawable, commandBuffer: MTLCommandBuffer, frameIndex: UInt64) {
        if perDrawableTarget[drawable.target] == nil {
            perDrawableTarget[drawable.target] = .init(drawable: drawable)
        }
        let drawableTarget = perDrawableTarget[drawable.target]!

        drawableTarget.updateBufferState(uniformBufferIndex: uniformBufferIndex, frameIndex: frameIndex)

        drawableTarget.updateViewProjectionArray(drawable: drawable)

        let renderPassDescriptor = MTLRenderPassDescriptor()

        if device.supportsMSAA {
            let renderTargets = drawableTarget.memorylessTargets[uniformBufferIndex]
            assert(renderTargets.color.width == drawable.colorTextures[0].width)
            assert(renderTargets.color.height == drawable.colorTextures[0].height)

            renderPassDescriptor.colorAttachments[0].resolveTexture = drawable.colorTextures[0]
            renderPassDescriptor.colorAttachments[0].texture = renderTargets.color
            renderPassDescriptor.depthAttachment.resolveTexture = drawable.depthTextures[0]
            renderPassDescriptor.depthAttachment.texture = renderTargets.depth

            renderPassDescriptor.colorAttachments[0].storeAction = .multisampleResolve
            renderPassDescriptor.depthAttachment.storeAction = .multisampleResolve
        } else {
            renderPassDescriptor.colorAttachments[0].texture = drawable.colorTextures[0]
            renderPassDescriptor.depthAttachment.texture = drawable.depthTextures[0]

            renderPassDescriptor.colorAttachments[0].storeAction = .store
            renderPassDescriptor.depthAttachment.storeAction = .store
        }

        renderPassDescriptor.colorAttachments[0].loadAction = .load
        renderPassDescriptor.colorAttachments[0].clearColor = MTLClearColor(red: 0.0, green: 0.0, blue: 0.0, alpha: 0.0)
        renderPassDescriptor.depthAttachment.loadAction = .load
        renderPassDescriptor.depthAttachment.clearDepth = 0.0
        renderPassDescriptor.rasterizationRateMap = drawable.rasterizationRateMaps.first
        if layerRenderer.configuration.layout == .layered {
            renderPassDescriptor.renderTargetArrayLength = drawable.views.count
        }

        #if !targetEnvironment(simulator)
        let residencySet = self.residencySets[uniformBufferIndex]
        residencySet.addAllocations([
            drawable.colorTextures[0],
            drawable.depthTextures[0],
            drawableTarget.viewProjectionBuffer
        ])
        residencySet.commit()
        #endif

        /// Final pass rendering code here
        guard let renderEncoder = commandBuffer.makeRenderCommandEncoder(descriptor: renderPassDescriptor) else {
            fatalError("Failed to create render encoder")
        }
        renderEncoder.label = "Plane Render Encoder"
        renderEncoder.pushDebugGroup("Draw planes")
        renderEncoder.setCullMode(.back)
        renderEncoder.setFrontFacing(.counterClockwise)
        renderEncoder.setVertexBuffer(dynamicUniformBuffer, offset:uniformBufferOffset, index: BufferIndex.uniforms.rawValue)
        renderEncoder.setVertexBuffer(dynamicPlaneUniformBuffer, offset:planeUniformBufferOffset, index: BufferIndex.planeUniforms.rawValue) // unused
        
        renderEncoder.setVertexBuffer(drawableTarget.viewProjectionBuffer, offset: drawableTarget.viewProjectionBufferOffset, index: BufferIndex.viewProjection.rawValue)
        
        let viewports = drawable.views.map { $0.textureMap.viewport }
        renderEncoder.setViewports(viewports)

        if drawable.views.count > 1 {
            var viewMappings = (0..<drawable.views.count).map {
                MTLVertexAmplificationViewMapping(viewportArrayIndexOffset: UInt32($0),
                                                  renderTargetArrayIndexOffset: UInt32($0))
            }
            renderEncoder.setVertexAmplificationCount(viewports.count, viewMappings: &viewMappings)
        }
        
        renderEncoder.setRenderPipelineState(planePipelineState)
        renderEncoder.setDepthStencilState(depthState)
#if !targetEnvironment(simulator)
        renderEncoder.setDepthClipMode(.clamp)
#endif

        WorldTracker.shared.lockPlaneAnchors()
        
        var firstBind = true
        if false {
            // Render planes
            for plane in WorldTracker.shared.planeAnchors {
                let plane = plane.value
                let faces = plane.geometry.meshFaces
                
                // VRR can't do lines
                if faces.primitive != GeometryElement.Primitive.triangle {
                    continue
                }
                
                renderEncoder.setVertexBuffer(plane.geometry.meshVertices.buffer, offset: 0, index: VertexAttribute.position.rawValue)
                renderEncoder.setVertexBuffer(plane.geometry.meshVertices.buffer, offset: 0, index: VertexAttribute.normal.rawValue)
                renderEncoder.setVertexBuffer(plane.geometry.meshVertices.buffer, offset: 0, index: VertexAttribute.color.rawValue)
                renderEncoder.setVertexBuffer(plane.geometry.meshVertices.buffer, offset: 0, index: VertexAttribute.texcoord.rawValue)
                
                //self.updateGameStateForVideoFrame(drawable: drawable, framePose: framePose, planeTransform: plane.originFromAnchorTransform)
                selectNextPlaneUniformBuffer()
                self.planeUniforms[0].planeTransform = plane.originFromAnchorTransform
                self.planeUniforms[0].planeColor = planeToColor(classification: plane.surfaceClassification, idHash: plane.id.hashValue)
                self.planeUniforms[0].planeDoProximity = 1.0
                if firstBind {
                    renderEncoder.setVertexBuffer(dynamicPlaneUniformBuffer, offset:planeUniformBufferOffset, index: BufferIndex.planeUniforms.rawValue)
                    firstBind = false
                } else {
                    renderEncoder.setVertexBufferOffset(planeUniformBufferOffset, index: BufferIndex.planeUniforms.rawValue)
                }
                
                renderEncoder.setTriangleFillMode(.fill)
                renderEncoder.drawIndexedPrimitives(type: faces.primitive == .triangle ? MTLPrimitiveType.triangle : MTLPrimitiveType.line,
                                                    indexCount: faces.count*3,
                                                    indexType: faces.bytesPerIndex == 2 ? MTLIndexType.uint16 : MTLIndexType.uint32,
                                                    indexBuffer: faces.buffer,
                                                    indexBufferOffset: 0)
            }
            
            // Render lines
            for plane in WorldTracker.shared.planeAnchors {
                let plane = plane.value
                let faces = plane.geometry.meshFaces
                
                // VRR can't do lines
                if faces.primitive != GeometryElement.Primitive.triangle {
                    continue
                }
                
                renderEncoder.setVertexBuffer(plane.geometry.meshVertices.buffer, offset: 0, index: VertexAttribute.position.rawValue)
                renderEncoder.setVertexBuffer(plane.geometry.meshVertices.buffer, offset: 0, index: VertexAttribute.texcoord.rawValue)
                
                //self.updateGameStateForVideoFrame(drawable: drawable, framePose: framePose, planeTransform: plane.originFromAnchorTransform)
                selectNextPlaneUniformBuffer()
                self.planeUniforms[0].planeTransform = plane.originFromAnchorTransform
                self.planeUniforms[0].planeColor = planeToLineColor(plane: plane)
                self.planeUniforms[0].planeDoProximity = 0.0
                if firstBind {
                    renderEncoder.setVertexBuffer(dynamicPlaneUniformBuffer, offset:planeUniformBufferOffset, index: BufferIndex.planeUniforms.rawValue)
                    firstBind = false
                } else {
                    renderEncoder.setVertexBufferOffset(planeUniformBufferOffset, index: BufferIndex.planeUniforms.rawValue)
                }
                
                renderEncoder.setTriangleFillMode(.lines)
                renderEncoder.drawIndexedPrimitives(type: faces.primitive == .triangle ? MTLPrimitiveType.triangle : MTLPrimitiveType.line,
                                                    indexCount: faces.count*3,
                                                    indexType: faces.bytesPerIndex == 2 ? MTLIndexType.uint16 : MTLIndexType.uint32,
                                                    indexBuffer: faces.buffer,
                                                    indexBufferOffset: 0)
            }
        }
        
        WorldTracker.shared.unlockPlaneAnchors()
        
        
        WorldTracker.shared.lockMeshAnchors()
        
        if true {
            // Render planes
            for mesh in WorldTracker.shared.meshAnchors {
                let mesh = mesh.value
                let faces = mesh.geometry.faces
                
                // VRR can't do lines
                if faces.primitive != GeometryElement.Primitive.triangle {
                    continue
                }
                
                renderEncoder.setVertexBuffer(mesh.geometry.vertices.buffer, offset: 0, index: VertexAttribute.position.rawValue)
                renderEncoder.setVertexBuffer(mesh.geometry.normals.buffer, offset: 0, index: VertexAttribute.normal.rawValue)
                renderEncoder.setVertexBuffer(mesh.geometry.vertices.buffer, offset: 0, index: VertexAttribute.color.rawValue)
                renderEncoder.setVertexBuffer(mesh.geometry.vertices.buffer, offset: 0, index: VertexAttribute.texcoord.rawValue)
                
                //self.updateGameStateForVideoFrame(drawable: drawable, framePose: framePose, planeTransform: plane.originFromAnchorTransform)
                selectNextPlaneUniformBuffer()
                self.planeUniforms[0].planeTransform = mesh.originFromAnchorTransform
                self.planeUniforms[0].planeColor = simd_float4(0.0, 0.0, 0.0, 0.0);//planeToColor(plane: plane)
                self.planeUniforms[0].planeDoProximity = 1.0
                if firstBind {
                    renderEncoder.setVertexBuffer(dynamicPlaneUniformBuffer, offset:planeUniformBufferOffset, index: BufferIndex.planeUniforms.rawValue)
                    firstBind = false
                } else {
                    renderEncoder.setVertexBufferOffset(planeUniformBufferOffset, index: BufferIndex.planeUniforms.rawValue)
                }
                
                renderEncoder.setTriangleFillMode(.fill)
                renderEncoder.drawIndexedPrimitives(type: faces.primitive == .triangle ? MTLPrimitiveType.triangle : MTLPrimitiveType.line,
                                                    indexCount: faces.count*3,
                                                    indexType: faces.bytesPerIndex == 2 ? MTLIndexType.uint16 : MTLIndexType.uint32,
                                                    indexBuffer: faces.buffer,
                                                    indexBufferOffset: 0)
            }
        }
        
        WorldTracker.shared.unlockMeshAnchors()
        
#if false
        WorldTracker.shared.lockDebuggables()
        
        // Render lines
        for i in 0..<WorldTracker.shared.debuggableMats.count {
            let matTransform = WorldTracker.shared.debuggableMats[i]
            let basisColors = [simd_float4(1.0, 0.0, 0.0, 1.0), simd_float4(0.0, 1.0, 0.0, 1.0), simd_float4(0.0, 0.0, 1.0, 1.0)]
            let basisScaleFactor: Float = WorldTracker.shared.debuggableScales[i]
            let basisScale = simd_float3x3(basisScaleFactor).asFloat4x4()
            
            for i in 0..<3 {
                renderEncoder.setVertexBuffer(unitVectorXYZBuffer, offset: 0, index: VertexAttribute.position.rawValue)
                renderEncoder.setVertexBuffer(unitVectorXYZBuffer, offset: (3*4)*4, index: VertexAttribute.texcoord.rawValue)
                
                selectNextPlaneUniformBuffer()
                self.planeUniforms[0].planeTransform = (matTransform.columns.3.asFloat3()).asFloat4x4() * (basisScale * matTransform.orientationOnly().asFloat4x4())
                self.planeUniforms[0].planeColor = basisColors[i]
                self.planeUniforms[0].planeDoProximity = 0.0
                if firstBind {
                    renderEncoder.setVertexBuffer(dynamicPlaneUniformBuffer, offset:planeUniformBufferOffset, index: BufferIndex.planeUniforms.rawValue)
                    firstBind = false
                } else {
                    renderEncoder.setVertexBufferOffset(planeUniformBufferOffset, index: BufferIndex.planeUniforms.rawValue)
                }
                
                renderEncoder.setTriangleFillMode(.lines)
                renderEncoder.drawPrimitives(type: .triangle, vertexStart: 3*i, vertexCount: 3)
            }
        }
        
        WorldTracker.shared.debuggableMats = []
        WorldTracker.shared.debuggableScales = []
        WorldTracker.shared.unlockDebuggables()
#endif
        
        renderEncoder.popDebugGroup()
        renderEncoder.endEncoding()
    }

    func renderLoop() {
        while true {
            if layerRenderer.state == .invalidated {
                print("Layer is invalidated")
                Task { @MainActor in
                    appModel.immersiveSpaceState = .closed
                }
                return
            } else if layerRenderer.state == .paused {
                Task { @MainActor in
                    appModel.immersiveSpaceState = .inTransition
                }
                layerRenderer.waitUntilRunning()
                continue
            } else {
                Task { @MainActor in
                    if appModel.immersiveSpaceState != .open {
                        appModel.immersiveSpaceState = .open
                    }
                }
                autoreleasepool {
                    self.renderFrame()
                }
            }
        }
    }
}

extension Renderer {
    class DrawableTarget {
        var lastUsedFrameIndex: UInt64

        let memorylessTargets: [(color: MTLTexture, depth: MTLTexture)]

        let viewProjectionBuffer: MTLBuffer

        var viewProjectionBufferOffset = 0

        var viewProjectionArray: UnsafeMutablePointer<ViewProjectionArray>

        nonisolated init(drawable: LayerRenderer.Drawable) {
            lastUsedFrameIndex = 0

            let device = drawable.colorTextures[0].device
            nonisolated func renderTarget(resolveTexture: MTLTexture) -> MTLTexture {
                assert(device.supportsMSAA)

                let descriptor = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: resolveTexture.pixelFormat,
                                                                          width: resolveTexture.width,
                                                                          height: resolveTexture.height,
                                                                          mipmapped: false)
                descriptor.usage = .renderTarget
                descriptor.textureType = .type2DMultisampleArray
                descriptor.sampleCount = device.rasterSampleCount
                descriptor.storageMode = .memoryless
                descriptor.arrayLength = resolveTexture.arrayLength
                return device.makeTexture(descriptor: descriptor)!
            }

            if device.supportsMSAA {
                memorylessTargets = .init(repeating: (renderTarget(resolveTexture: drawable.colorTextures[0]),
                                                      renderTarget(resolveTexture: drawable.depthTextures[0])),
                                          count: maxBuffersInFlight)
            } else {
                memorylessTargets = []
            }

            let bufferSize = alignedViewProjectionArraySize * maxBuffersInFlight

            viewProjectionBuffer = device.makeBuffer(length: bufferSize,
                                                     options: [MTLResourceOptions.storageModeShared])!
            viewProjectionArray = UnsafeMutableRawPointer(viewProjectionBuffer.contents() + viewProjectionBufferOffset).bindMemory(to: ViewProjectionArray.self, capacity: 1)
        }
    }
}

extension Renderer.DrawableTarget {
    nonisolated func updateBufferState(uniformBufferIndex: Int, frameIndex: UInt64) {
        viewProjectionBufferOffset = alignedViewProjectionArraySize * uniformBufferIndex

        viewProjectionArray = UnsafeMutableRawPointer(viewProjectionBuffer.contents() + viewProjectionBufferOffset).bindMemory(to: ViewProjectionArray.self, capacity: 1)

        lastUsedFrameIndex = frameIndex
    }

    nonisolated func updateViewProjectionArray(drawable: LayerRenderer.Drawable) {
        let simdDeviceAnchor = drawable.deviceAnchor?.originFromAnchorTransform ?? matrix_identity_float4x4

        nonisolated func viewProjection(forViewIndex viewIndex: Int) -> float4x4 {
            let view = drawable.views[viewIndex]
            let viewMatrix = (simdDeviceAnchor * view.transform).inverse
            let projectionMatrix = drawable.computeProjection(viewIndex: viewIndex)

            return projectionMatrix * viewMatrix
        }

        viewProjectionArray[0].viewProjectionMatrix.0 = viewProjection(forViewIndex: 0)
        if drawable.views.count > 1 {
            viewProjectionArray[0].viewProjectionMatrix.1 = viewProjection(forViewIndex: 1)
        }
    }
}

// Generic matrix math utility functions
nonisolated func matrix4x4_rotation(radians: Float, axis: SIMD3<Float>) -> matrix_float4x4 {
    let unitAxis = normalize(axis)
    let ct = cosf(radians)
    let st = sinf(radians)
    let ci = 1 - ct
    let x = unitAxis.x, y = unitAxis.y, z = unitAxis.z
    return .init(columns: (vector_float4(    ct + x * x * ci, y * x * ci + z * st, z * x * ci - y * st, 0),
                           vector_float4(x * y * ci - z * st, ct + y * y * ci, z * y * ci + x * st, 0),
                           vector_float4(x * z * ci + y * st, y * z * ci - x * st, ct + z * z * ci, 0),
                           vector_float4(                  0, 0, 0, 1)))
}

nonisolated func matrix4x4_translation(_ translationX: Float, _ translationY: Float, _ translationZ: Float) -> matrix_float4x4 {
    return .init(columns: (vector_float4(1, 0, 0, 0),
                           vector_float4(0, 1, 0, 0),
                           vector_float4(0, 0, 1, 0),
                           vector_float4(translationX, translationY, translationZ, 1)))
}
